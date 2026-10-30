package py.gov.mitic.htv.service;

import java.util.*;
import org.springframework.beans.factory.ObjectProvider;
import org.springframework.stereotype.Service;
import lombok.RequiredArgsConstructor;
import py.gov.mitic.htv.integration.SiiPersonaClient;
import py.gov.mitic.htv.dto.FormularioDTO.Funcion;
import py.gov.mitic.htv.exceptions.TramiteException;

@Service
@RequiredArgsConstructor
public class FuncionFormularioRegistry {
    public static final String LOCAL = "LOCAL_SESION";
    public static final Map<String, String> SALIDAS_LOCAL = Map.of(
        "filial", "TEXT",
        "nombreOrganizacion", "TEXT", "numeroDocumentoOrganizacion", "TEXT", "departamento", "TEXT", "distrito", "TEXT");
    private final ObjectProvider<SiiPersonaClient> sii;
    private final DatosSesionLocalService local;

    public static boolean esLocal(Funcion f) { return LOCAL.equals(f.funcion()); }

    public List<Map<String, Object>> catalogo() {
        return List.of(Map.of(
            "codigo", "SII_CONSULTAR_PERSONA", "version", 1,
            "nombre", "SII: consultar datos del solicitante", "disponible", sii.getIfAvailable() != null,
            "entradas", Map.of("numeroDocumento", "TEXT"),
            "salidas", Map.of("nombres", "TEXT", "apellidos", "TEXT", "fechaNacimiento", "DATE"),
            "ejemplo", Map.of("nombres", "Persona de prueba", "apellidos", "Ejemplo simulado", "fechaNacimiento", "1990-01-15")), Map.of(
            "codigo", LOCAL, "version", 1, "nombre", "Local: datos de la institución y filial", "disponible", true,
            "entradas", Map.of(), "salidas", SALIDAS_LOCAL,
            "ejemplo", Map.of("filial", "Filial de prueba", "nombreOrganizacion", "Institución de prueba",
                "numeroDocumentoOrganizacion", "80000000-0", "departamento", "Central", "distrito", "San Lorenzo")));
    }

    public void exigirDisponible(Funcion f) {
        if (esLocal(f) && f.versionFuncion() == 1) return;
        if (!"SII_CONSULTAR_PERSONA".equals(f.funcion()) || f.versionFuncion() != 1)
            throw new TramiteException(400, "Función desconocida");
        if (sii.getIfAvailable() == null)
            throw new TramiteException(503, "La conexión SII no está configurada. Puede guardar el borrador y usar la vista previa simulada; aún no puede publicarlo con esta función.");
    }

    public Map<String, String> ejecutar(Funcion f, Map<String, String> entradas) {
        exigirDisponible(f);
        if (esLocal(f)) return local.actuales();
        var persona = sii.getObject().consultar(entradas.get("numeroDocumento"));
        if (persona.isEmpty()) return Map.of();
        var p = persona.get();
        if (p.nombres() == null || p.nombres().isBlank() || p.apellidos() == null || p.apellidos().isBlank() || p.fechaNacimiento() == null)
            throw new TramiteException(502, "SII devolvió datos incompletos");
        return Map.of("nombres", p.nombres(), "apellidos", p.apellidos(), "fechaNacimiento", p.fechaNacimiento().toString());
    }
}
