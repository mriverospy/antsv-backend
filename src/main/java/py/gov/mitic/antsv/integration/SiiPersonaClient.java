package py.gov.mitic.htv.integration;

import java.time.LocalDate;
import java.util.Optional;

/** Adaptador del contrato real SII. Registrar un bean al disponer del servicio autorizado.
 * Debe imponer tiempos máximos de conexión/lectura y no registrar credenciales ni datos crudos.
 * Optional.empty significa persona no encontrada; los errores de transporte deben propagarse.
 */
public interface SiiPersonaClient {
    Optional<Persona> consultar(String numeroDocumento);
    record Persona(String nombres, String apellidos, LocalDate fechaNacimiento) {}
}
