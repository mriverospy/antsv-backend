package py.gov.mitic.htv.service;

import java.util.LinkedHashMap;
import java.util.Map;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import py.gov.mitic.htv.model.Organizacion;
import py.gov.mitic.htv.model.Usuario;
import py.gov.mitic.htv.repository.UsuarioOrganizacionRepository;
import py.gov.mitic.htv.util.UsuarioUtil;

@Service
@RequiredArgsConstructor
public class DatosSesionLocalService {
    private final UsuarioUtil usuarios;
    private final UsuarioOrganizacionRepository organizaciones;
    private final JdbcTemplate jdbc;

    public Map<String, String> ubicacion(Organizacion organizacion) {
        var datos = new LinkedHashMap<String, String>();
        descripcion(datos, "departamento", "departamento", organizacion.getIdDepartamento());
        descripcion(datos, "distrito", "distrito", organizacion.getIdDistrito());
        return datos;
    }

    private void descripcion(Map<String, String> datos, String atributo, String tabla, Integer id) {
        if (id == null) return;
        // tabla proviene exclusivamente de las constantes de ubicacion().
        jdbc.query("SELECT descripcion FROM public." + tabla + " WHERE id = ?",
            (org.springframework.jdbc.core.RowCallbackHandler) rs -> poner(datos, atributo, rs.getString(1)), id);
    }

    @Transactional(readOnly = true)
    public Map<String, String> actuales() {
        return datos(usuarios.getUsuarioActual());
    }

    public Map<String, String> datos(Usuario usuario) {
        var datos = new LinkedHashMap<String, String>();
        var organizacion = organizaciones.findFirstOrganizacionByUsuario(usuario);
        if (organizacion != null) {
            poner(datos, "nombreOrganizacion", organizacion.getNombre());
            poner(datos, "numeroDocumentoOrganizacion", organizacion.getNroDocumento());
            poner(datos, "filial", organizacion.getFilial());
            datos.putAll(ubicacion(organizacion));
        }
        return datos;
    }

    private static void poner(Map<String, String> datos, String clave, String valor) {
        if (valor != null && !valor.isBlank()) datos.put(clave, valor.trim());
    }

}
