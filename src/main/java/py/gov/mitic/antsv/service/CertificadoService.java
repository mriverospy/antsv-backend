package py.gov.mitic.htv.service;

import com.fasterxml.jackson.databind.ObjectMapper;
import java.security.MessageDigest;
import java.time.*;
import java.time.format.DateTimeFormatter;
import java.util.*;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import py.gov.mitic.htv.dto.CertificadoPlantilla;
import py.gov.mitic.htv.dto.FormularioDTO;
import py.gov.mitic.htv.exceptions.TramiteException;
import py.gov.mitic.htv.model.Tramite;
import py.gov.mitic.htv.repository.TramiteRepository;
import static py.gov.mitic.htv.service.FormularioValidacionService.exigir;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class CertificadoService {
    private final TramiteService tramites;
    private final TramiteRepository repositorio;
    private final TramiteAccesoService acceso;
    private final FormularioService formularios;
    private final CatalogoService catalogos;
    private final CertificadoPdfService pdf;
    private final TramiteArchivoStorage almacenamiento;
    private final JdbcTemplate jdbc;
    private final ObjectMapper mapper;
    @Value("${certificados.url-publica:http://localhost:8085/api/certificados/validar}")
    private String urlPublica;
    public record Archivo(String nombre, byte[] bytes) {}

    public Archivo descargar(Long id) {
        var t = tramites.buscar(id); acceso.lectura(t);
        return existente(t).orElseThrow(() -> new TramiteException(404, "El certificado todavía no fue emitido"));
    }

    @Transactional
    public Archivo emitir(Long id, Long version) {
        // Bloqueo incluso al repetir: una sola emisión por expediente.
        var t = repositorio.bloquear(id).orElseThrow(() -> new TramiteException(404, "Trámite inexistente"));
        acceso.lectura(t);
        var previo = existente(t);
        if (previo.isPresent()) return previo.get();
        if ("PRESENCIAL".equals(t.getModalidadAtencion())) {
            if (!acceso.operadorPresencial(t)) throw new TramiteException(403, "Solo el operador del expediente puede emitir el certificado");
        } else if (!(acceso.propietario(t) && acceso.permiso("tramites:ver"))) {
            acceso.funcionario(t, "tramites:resolver");
        }
        if (!Objects.equals(t.getVersion(), version)) throw new TramiteException(409, "El expediente cambió. Vuelva a cargarlo");
        exigir(Set.of("ABONADO", "LISTO_PARA_CERTIFICADO", "FINALIZADO").contains(t.getEstado()), "El trámite no está habilitado para emitir su certificado");
        exigir(!t.isRequierePago() || t.getAbonadoEn() != null, "Debe registrar el pago antes de emitir el certificado");
        var plantilla = t.getCertificadoPlantilla();
        exigir(plantilla != null, "Este expediente no tiene un certificado configurado"); plantilla.validar();
        var f = formularios.obtener(t.getIdFormulario());
        var contenido = contenido(t, f, plantilla);
        var fecha = Instant.now(); var codigo = UUID.randomUUID().toString();
        var folio = "CERT-" + t.getNumero();
        var bytes = pdf.generar(plantilla, contenido, folio, codigo, fecha, urlPublica.replaceAll("/$", "") + "/" + codigo);
        try {
            var hash = HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(bytes));
            jdbc.update("""
                INSERT INTO tramite_certificado(id_tramite,folio,codigo,emitido_en,emitido_por,nombre_tramite,plantilla,datos,sha256,pdf)
                VALUES (?,?,?, ?,?,?,cast(? as jsonb),cast(? as jsonb),?,?)
                """, id, folio, codigo, java.sql.Timestamp.from(fecha), acceso.usuario(), f.nombre(),
                mapper.writeValueAsString(plantilla), mapper.writeValueAsString(contenido), hash, bytes);
        } catch (java.security.NoSuchAlgorithmException | com.fasterxml.jackson.core.JsonProcessingException e) {
            throw new TramiteException(500, "No se pudo almacenar el certificado");
        }
        if (!"FINALIZADO".equals(t.getEstado())) tramites.finalizarPorCertificado(t, folio);
        else tramites.evento(t, "EMITIR_CERTIFICADO", t.getEstado(), t.getEstado(), "Certificado emitido: " + folio, true);
        repositorio.flush();
        return new Archivo(folio + ".pdf", bytes);
    }

    private Optional<Archivo> existente(Tramite t) {
        return jdbc.query("SELECT folio,pdf FROM tramite_certificado WHERE id_tramite=?",
            (rs, row) -> new Archivo(rs.getString("folio") + ".pdf", rs.getBytes("pdf")), t.getId()).stream().findFirst();
    }

    CertificadoPdfService.Contenido contenido(Tramite t, FormularioDTO f, CertificadoPlantilla plantilla) {
        var valores = new HashMap<String, String>();
        var campos = new HashMap<String, FormularioDTO.Campo>(); f.campos().forEach(c -> campos.put(c.codigo(), c));
        for (var r : tramites.respuestas(t.getId())) {
            var v = r.valor();
            if (v == null || v.isNull()) continue;
            var c = campos.get(r.campo());
            var opciones = c == null ? List.<FormularioDTO.Opcion>of() :
                c.catalogo() == null || c.catalogo().isBlank() ? c.opciones() : catalogos.opciones(c.catalogo());
            var partes = new ArrayList<String>();
            var elementos = v.isArray() ? v : mapper.createArrayNode().add(v);
            for (var item : elementos) {
                String texto = item.isValueNode() ? item.asText() : item.toString();
                String codigo = texto;
                if (opciones != null) texto = opciones.stream().filter(o -> o.codigo().equals(codigo)).map(FormularioDTO.Opcion::etiqueta).findFirst().orElse(texto);
                if (c != null && "DATE".equals(c.tipo()) && texto.matches("\\d{4}-\\d{2}-\\d{2}"))
                    texto = LocalDate.parse(texto).format(DateTimeFormatter.ofPattern("dd/MM/yyyy"));
                partes.add(texto);
            }
            valores.merge(r.campo(), String.join(", ", partes), (a,b) -> a + "; " + b);
        }
        valores.put("modalidadAtencion", "PRESENCIAL".equals(t.getModalidadAtencion()) ? "Presencial" : "Online");
        valores.put("numeroTramite", t.getNumero());
        if (t.getDocumentoBeneficiario() != null) valores.put("documentoBeneficiario", t.getDocumentoBeneficiario());
        var grupos = plantilla.secciones().stream().map(s -> new CertificadoPdfService.Grupo(s.titulo(),
            s.campos().stream().map(c -> resolver(c, valores)).toList())).toList();
        var firmas = plantilla.firmantes().stream().map(c -> resolver(c, valores)).toList();
        return new CertificadoPdfService.Contenido(grupos, firmas, foto(t, plantilla.foto()));
    }
    private CertificadoPdfService.Foto foto(Tramite t, CertificadoPlantilla.Foto foto) {
        if (foto == null) return null;
        // Primer archivo vigente del requisito; las imágenes ya fueron validadas por contenido al adjuntarse.
        var archivo = tramites.archivos(t.getId()).stream()
            .filter(a -> a.isActivo() && foto.requisito().equals(a.getRequisito())
                && Set.of("image/png", "image/jpeg").contains(a.getMime()))
            .min(Comparator.comparing(py.gov.mitic.htv.model.TramiteArchivo::getId));
        exigir(!foto.obligatorio() || archivo.isPresent(), "Falta un dato obligatorio del certificado: " + foto.etiqueta());
        return archivo.map(a -> new CertificadoPdfService.Foto(foto.etiqueta(), almacenamiento.leer(a.getReferencia()))).orElse(null);
    }
    private CertificadoPdfService.Item resolver(CertificadoPlantilla.Campo c, Map<String,String> valores) {
        var partes = new ArrayList<String>();
        for (String origen : c.origen().split(" ")) {
            String valor = valores.getOrDefault(origen, "").strip();
            exigir(!c.obligatorio() || !valor.isBlank(), "Falta un dato obligatorio del certificado: " + c.etiqueta());
            if (!valor.isBlank()) partes.add(valor);
        }
        String valor = String.join(" ", partes);
        exigir(valor.length() <= 20000, "El contenido del certificado excede el tamaño permitido");
        return new CertificadoPdfService.Item(c.etiqueta(), valor.isBlank() ? "No informado" : valor);
    }
    public Map<String,Object> verificar(String codigo) {
        if (!codigo.matches("[a-f0-9-]{36}")) throw new TramiteException(404, "Certificado no encontrado");
        return jdbc.query("""
            SELECT c.folio,c.emitido_en,c.nombre_tramite,c.sha256 FROM tramite_certificado c
            JOIN tramite t USING(id_tramite) WHERE c.codigo=? AND NOT t.eliminado AND t.estado='FINALIZADO'
            """, (rs, row) -> Map.<String,Object>of("folio",rs.getString(1),"emitidoEn",rs.getTimestamp(2).toInstant().toString(),
                "tramite",rs.getString(3),"sha256",rs.getString(4)), codigo).stream().findFirst()
            .orElseThrow(() -> new TramiteException(404,"Certificado no encontrado"));
    }
}
