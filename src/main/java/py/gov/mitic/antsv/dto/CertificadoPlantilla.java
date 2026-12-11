package py.gov.mitic.htv.dto;

import java.util.List;
import static py.gov.mitic.htv.service.FormularioValidacionService.exigir;

/** Diseño declarativo, sin HTML ni código ejecutable. Se copia al crear el expediente. */
public record CertificadoPlantilla(int version, String titulo, String subtitulo, String leyenda,
                                  List<Seccion> secciones, List<Campo> firmantes, Foto foto) {
    public record Seccion(String titulo, List<Campo> campos) {}
    /** origen contiene uno o más códigos de campo separados por espacios. */
    public record Campo(String etiqueta, String origen, boolean obligatorio) {}
    /** Imagen opcional tomada del primer archivo activo (png/jpg) del requisito indicado. */
    public record Foto(String etiqueta, String requisito, boolean obligatorio) {}
    public void validar() {
        exigir(version > 0 && titulo != null && !titulo.isBlank() && titulo.length() <= 250, "Título o versión del certificado inválido");
        exigir(subtitulo == null || subtitulo.length() <= 1000, "Subtítulo demasiado largo");
        exigir(leyenda == null || leyenda.length() <= 4000, "Leyenda demasiado larga");
        exigir(secciones != null && !secciones.isEmpty() && secciones.size() <= 15, "Configure entre 1 y 15 secciones del certificado");
        for (var s : secciones) {
            exigir(s != null && s.titulo() != null && s.titulo().length() <= 250 && s.campos() != null && s.campos().size() <= 50,
                "Sección de certificado inválida");
            s.campos().forEach(CertificadoPlantilla::validarCampo);
        }
        exigir(firmantes != null && firmantes.size() <= 4, "Configure como máximo cuatro responsables");
        firmantes.forEach(CertificadoPlantilla::validarCampo);
        exigir(foto == null || (foto.etiqueta() != null && !foto.etiqueta().isBlank() && foto.etiqueta().length() <= 250
            && foto.requisito() != null && foto.requisito().matches("[A-Za-z][A-Za-z0-9_]{0,79}")),
            "Configure la etiqueta y el requisito de la foto del certificado");
    }
    private static void validarCampo(Campo c) {
        exigir(c != null && c.etiqueta() != null && !c.etiqueta().isBlank() && c.etiqueta().length() <= 250
            && c.origen() != null && c.origen().length() <= 1000 && c.origen().matches("[A-Za-z][A-Za-z0-9_]*( [A-Za-z][A-Za-z0-9_]*)*"),
            "Configure la etiqueta y los códigos de origen del certificado");
    }
}
