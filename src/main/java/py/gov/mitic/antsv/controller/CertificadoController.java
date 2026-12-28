package py.gov.mitic.htv.controller;

import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.*;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.util.HtmlUtils;
import py.gov.mitic.htv.dto.TramiteDTO.Pago;
import py.gov.mitic.htv.service.CertificadoService;
import java.nio.charset.StandardCharsets;

@RestController
@RequiredArgsConstructor
public class CertificadoController {
    private final CertificadoService certificados;
    @GetMapping("/certificados/plantilla-primeros-auxilios")
    @PreAuthorize("@usuarioUtil.isAdmin() and hasAuthority('formularios:administrar')")
    public ResponseEntity<py.gov.mitic.htv.dto.shared.ResponseDTO> plantilla() throws java.io.IOException {
        var p = new com.fasterxml.jackson.databind.ObjectMapper().readValue(
            new org.springframework.core.io.ClassPathResource("certificados/primeros-auxilios-v1.json").getContentAsByteArray(),
            py.gov.mitic.htv.dto.CertificadoPlantilla.class);
        return new py.gov.mitic.htv.dto.shared.ResponseDTO(p, HttpStatus.OK).build();
    }
    @PostMapping("/tramite/{id}/certificado")
    @PreAuthorize("hasAnyAuthority('tramites:ver','bandejas:ver','tramites:operar-presencial')")
    public ResponseEntity<byte[]> emitir(@PathVariable Long id, @Valid @RequestBody Pago peticion) {
        return archivo(certificados.emitir(id, peticion.version()));
    }
    @GetMapping("/tramite/{id}/certificado")
    @PreAuthorize("hasAnyAuthority('tramites:ver','bandejas:ver','tramites:operar-presencial')")
    public ResponseEntity<byte[]> descargar(@PathVariable Long id) { return archivo(certificados.descargar(id)); }
    private ResponseEntity<byte[]> archivo(CertificadoService.Archivo a) {
        return ResponseEntity.ok().contentType(MediaType.APPLICATION_PDF)
            .header(HttpHeaders.CONTENT_DISPOSITION, ContentDisposition.attachment().filename(a.nombre(), StandardCharsets.UTF_8).build().toString())
            .header(HttpHeaders.CACHE_CONTROL,"no-store").body(a.bytes());
    }
    @GetMapping(value="/certificados/validar/{codigo}", produces=MediaType.TEXT_HTML_VALUE)
    public ResponseEntity<String> verificar(@PathVariable String codigo) throws java.io.IOException {
        var datos = certificados.verificar(codigo);
        String fecha = java.time.format.DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm:ss")
            .withZone(java.time.ZoneId.of("America/Asuncion")).format(java.time.Instant.parse(datos.get("emitidoEn").toString()));
        String html = recurso("certificados/validacion.html")
            .replace("{{logo}}", java.util.Base64.getEncoder().encodeToString(
                new org.springframework.core.io.ClassPathResource("certificados/logo-blanco.png").getContentAsByteArray()))
            .replace("{{folio}}", HtmlUtils.htmlEscape(datos.get("folio").toString()))
            .replace("{{tramite}}", HtmlUtils.htmlEscape(datos.get("tramite").toString()))
            .replace("{{fecha}}", fecha)
            .replace("{{sha256}}", HtmlUtils.htmlEscape(datos.get("sha256").toString()));
        return ResponseEntity.ok().header(HttpHeaders.CACHE_CONTROL,"no-store")
            .header("X-Content-Type-Options", "nosniff")
            .header("Content-Security-Policy", "default-src 'none'; style-src 'unsafe-inline'; img-src data:; frame-ancestors 'none'")
            .body(html);
    }
    private String recurso(String ruta) throws java.io.IOException {
        return new org.springframework.core.io.ClassPathResource(ruta).getContentAsString(StandardCharsets.UTF_8);
    }
}
