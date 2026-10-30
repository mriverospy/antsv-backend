package py.gov.mitic.htv.bootstrap;

import java.nio.charset.StandardCharsets;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;
import lombok.RequiredArgsConstructor;

/** Provisión explícita y de una sola vez; no modifica usuarios ya existentes. */
@Component
@RequiredArgsConstructor
@ConditionalOnProperty(name="antsv.bootstrap.admin.enabled", havingValue="true")
public class AdministradorInicial implements ApplicationRunner {
    private final JdbcTemplate jdbc;
    private final PasswordEncoder encoder;
    @Value("${antsv.bootstrap.admin.username:}") private String username;
    @Value("${antsv.bootstrap.admin.password:}") private String password;
    @Value("${antsv.bootstrap.admin.nombre:}") private String nombre;
    @Value("${antsv.bootstrap.admin.apellido:}") private String apellido;
    @Value("${antsv.bootstrap.admin.email:}") private String email;

    @Override @Transactional
    public void run(ApplicationArguments args) {
        jdbc.execute("SELECT pg_advisory_xact_lock(782463941)");
        Integer administradores = jdbc.queryForObject("""
            SELECT count(*) FROM usuario u JOIN usuario_rol ur ON ur.id_usuario=u.id_usuario JOIN rol r ON r.id_rol=ur.id_rol
            WHERE r.codigo='ADMINISTRADOR' AND r.estado=true AND u.estado=true
            """, Integer.class);
        if (administradores != null && administradores > 0) return;
        if (username.isBlank() || username.length()>255 || nombre.isBlank() || nombre.length()>255
            || apellido.isBlank() || apellido.length()>255 || !email.matches("[^\\s@]+@[^\\s@]+\\.[^\\s@]+")
            || email.length()>255 || password.length()<12 || password.getBytes(StandardCharsets.UTF_8).length>72)
            throw new IllegalStateException("Provisión inicial: configure usuario, nombre, apellido, email y contraseña de 12 caracteres o más (máximo 72 bytes) mediante ANTSV_BOOTSTRAP_ADMIN_*. No hay credenciales predeterminadas.");
        Integer coincidencias = jdbc.queryForObject("SELECT count(*) FROM usuario WHERE usuario=? OR email=?", Integer.class,username,email);
        if (coincidencias != null && coincidencias>0)
            throw new IllegalStateException("Provisión inicial: el usuario o correo ya existe; no se modificará ni elevará su rol automáticamente.");
        Long id = jdbc.queryForObject("""
            INSERT INTO usuario(usuario,nombre,apellido,email,password,salt,estado,estado_registro,fecha_expiracion)
            VALUES (?,?,?,?,?,'',true,'APROBADO',NULL) RETURNING id_usuario
            """,Long.class,username,nombre,apellido,email,encoder.encode(password));
        int roles = jdbc.update("INSERT INTO usuario_rol(id_usuario,id_rol) SELECT ?,id_rol FROM rol WHERE codigo='ADMINISTRADOR' AND estado=true",id);
        if (roles!=1) throw new IllegalStateException("Provisión inicial: falta el rol administrador activo");
        jdbc.update("""
            INSERT INTO usuario_metodo_registro(id_usuario,id_metodo_registro)
            SELECT ?,id_metodo_registro FROM metodo_registro WHERE codigo='MU' AND estado=true
            """,id);
    }
}
