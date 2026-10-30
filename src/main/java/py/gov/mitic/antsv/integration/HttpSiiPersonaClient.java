package py.gov.mitic.htv.integration;

import java.net.URI;
import java.time.*;
import java.time.format.DateTimeFormatter;
import java.util.*;
import com.fasterxml.jackson.databind.JsonNode;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Condition;
import org.springframework.context.annotation.ConditionContext;
import org.springframework.context.annotation.Conditional;
import org.springframework.core.type.AnnotatedTypeMetadata;
import org.springframework.http.*;
import org.springframework.http.client.SimpleClientHttpRequestFactory;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestTemplate;
import org.springframework.web.util.UriComponentsBuilder;
import py.gov.mitic.htv.exceptions.TramiteException;

/** Contrato de autenticación e Identificaciones utilizado por Minna. */
@Component
@Conditional(HttpSiiPersonaClient.Configurado.class)
public class HttpSiiPersonaClient implements SiiPersonaClient {
    static class Configurado implements Condition {
        @Override
        public boolean matches(ConditionContext context, AnnotatedTypeMetadata metadata) {
            return List.of("sii.server", "sii.username", "sii.password").stream()
                .allMatch(key -> !context.getEnvironment().getProperty(key, "").isBlank());
        }
    }

    private final RestTemplate http;
    private final String server;
    private final String username;
    private final String password;

    public HttpSiiPersonaClient(@Value("${sii.server}") String server,
            @Value("${sii.username}") String username, @Value("${sii.password}") String password,
            @Value("${sii.connect-timeout-ms:5000}") int connectTimeout,
            @Value("${sii.read-timeout-ms:10000}") int readTimeout) {
        this.server = server.replaceAll("/+$", "");
        this.username = username;
        this.password = password;
        var factory = new SimpleClientHttpRequestFactory();
        factory.setConnectTimeout(connectTimeout);
        factory.setReadTimeout(readTimeout);
        this.http = new RestTemplate(factory);
    }

    // Visible al paquete para probar el contrato HTTP sin consultar el servicio real.
    RestTemplate http() { return http; }

    @Override
    public Optional<Persona> consultar(String numeroDocumento) {
        if (numeroDocumento == null || numeroDocumento.isBlank() || numeroDocumento.length() > 80)
            throw new TramiteException(400, "Número de documento inválido");
        var headers = new HttpHeaders();
        headers.setContentType(MediaType.APPLICATION_JSON);
        headers.setAccept(List.of(MediaType.APPLICATION_JSON));
        var token = http.postForObject(server + "/mbohape-core/sii/security",
            new HttpEntity<>(Map.of("username", username, "password", password), headers), JsonNode.class);
        if (token == null || !token.path("success").asBoolean() || token.path("token").asText().isBlank())
            throw new TramiteException(503, "No fue posible autenticar la consulta SII");
        headers.setBearerAuth(token.path("token").asText());
        URI uri = UriComponentsBuilder.fromUriString(server)
            .path("/frontend-identificaciones/api/persona/obtenerPersonaPorCedula/{documento}")
            .buildAndExpand(numeroDocumento.trim().toUpperCase(Locale.ROOT)).encode().toUri();
        var response = http.exchange(uri, HttpMethod.GET, new HttpEntity<>(headers), JsonNode.class).getBody();
        if (response == null) throw incompleto();
        var wrapper = response.path("obtenerPersonaPorNroCedulaResponse");
        var persona = wrapper.has("return") ? wrapper.path("return") : wrapper.path("Return");
        if (persona.isMissingNode() || persona.isNull()) throw incompleto();
        String error = persona.path("error").asText("").trim();
        if (!error.isEmpty()) {
            String normalizado = error.toLowerCase(Locale.ROOT);
            if (normalizado.contains("no se encontr") || normalizado.contains("no existe")) return Optional.empty();
            throw new TramiteException(503, "SII no pudo completar la consulta");
        }
        String nombres = persona.path("nombres").asText("").trim();
        String apellidos = persona.path("apellido").asText("").trim();
        if (nombres.isEmpty() || apellidos.isEmpty()) throw incompleto();
        return Optional.of(new Persona(nombres, apellidos, fecha(persona.path("fechNacim"))));
    }

    private LocalDate fecha(JsonNode value) {
        if (value.isNumber()) return Instant.ofEpochMilli(value.asLong()).atZone(ZoneOffset.UTC).toLocalDate();
        String text = value.asText("");
        for (var formato : List.of(DateTimeFormatter.ISO_LOCAL_DATE,
                DateTimeFormatter.ofPattern("dd/MM/uuuu").withResolverStyle(java.time.format.ResolverStyle.STRICT),
                DateTimeFormatter.ofPattern("dd-MM-uuuu").withResolverStyle(java.time.format.ResolverStyle.STRICT))) {
            try { return LocalDate.parse(text, formato); } catch (java.time.format.DateTimeParseException ignored) { }
        }
        try { return OffsetDateTime.parse(text).toLocalDate(); }
        catch (java.time.format.DateTimeParseException ex) { throw incompleto(); }
    }

    private TramiteException incompleto() { return new TramiteException(502, "SII devolvió datos incompletos"); }
}
