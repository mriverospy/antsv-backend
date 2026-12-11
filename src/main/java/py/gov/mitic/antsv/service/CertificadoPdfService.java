package py.gov.mitic.htv.service;

import com.lowagie.text.*;
import com.lowagie.text.pdf.*;
import com.google.zxing.BarcodeFormat;
import com.google.zxing.qrcode.QRCodeWriter;
import java.awt.Color;
import java.awt.image.BufferedImage;
import java.io.ByteArrayOutputStream;
import java.time.Instant;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.util.List;
import javax.imageio.ImageIO;
import org.springframework.core.io.ClassPathResource;
import org.springframework.stereotype.Service;
import py.gov.mitic.htv.dto.CertificadoPlantilla;
import py.gov.mitic.htv.exceptions.TramiteException;

@Service
public class CertificadoPdfService {
    public record Item(String etiqueta, String valor) {}
    public record Grupo(String titulo, List<Item> campos) {}
    /** La imagen no se serializa en los datos registrados del certificado; queda en el PDF y en el expediente. */
    public record Foto(String etiqueta, @com.fasterxml.jackson.annotation.JsonIgnore byte[] imagen) {}
    public record Contenido(List<Grupo> secciones, List<Item> firmantes, Foto foto) {}
    private static final Font NORMAL = new Font(Font.HELVETICA, 10);
    private static final Font NEGRITA = new Font(Font.HELVETICA, 10, Font.BOLD);
    private static final DateTimeFormatter FECHA = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm:ss").withZone(ZoneId.of("America/Asuncion"));

    public byte[] generar(CertificadoPlantilla plantilla, Contenido contenido, String folio, String codigo,
                          Instant emitido, String urlVerificacion) {
        try {
            var salida = new ByteArrayOutputStream();
            var doc = new Document(PageSize.A4, 28, 28, 25, 40);
            var writer = PdfWriter.getInstance(doc, salida);
            writer.setPageEvent(new PdfPageEventHelper() {
                @Override public void onEndPage(PdfWriter w, Document d) {
                    ColumnText.showTextAligned(w.getDirectContent(), Element.ALIGN_RIGHT,
                        new Phrase("Página " + w.getPageNumber(), new Font(Font.HELVETICA, 8)), 566, 23, 0);
                }
            });
            doc.addTitle(plantilla.titulo()); doc.addAuthor("Agencia Nacional de Tránsito y Seguridad Vial");
            doc.open();
            var cabecera = new PdfPTable(new float[]{23, 54, 23}); cabecera.setWidthPercentage(100);
            var logo = Image.getInstance(new ClassPathResource("certificados/logo.jpg").getContentAsByteArray());
            logo.scaleToFit(112, 52);
            var cLogo = new PdfPCell(logo); cLogo.setBorder(Rectangle.NO_BORDER); cabecera.addCell(cLogo);
            var titulo = new PdfPCell(new Phrase("AGENCIA NACIONAL DE TRÁNSITO Y SEGURIDAD VIAL", new Font(Font.HELVETICA, 14, Font.BOLD)));
            titulo.setBorder(Rectangle.NO_BORDER); titulo.setHorizontalAlignment(Element.ALIGN_CENTER); cabecera.addCell(titulo);
            var folioCelda = new PdfPCell(); folioCelda.setBorder(Rectangle.NO_BORDER);
            folioCelda.addElement(new Phrase("Folio: " + folio, new Font(Font.HELVETICA, 8)));
            var barras = new Barcode128(); barras.setCode(folio); barras.setBarHeight(22); barras.setFont(null);
            var imagenBarras = barras.createImageWithBarcode(writer.getDirectContent(), Color.BLACK, Color.WHITE);
            imagenBarras.scaleToFit(115, 28); folioCelda.addElement(imagenBarras); cabecera.addCell(folioCelda);
            cabecera.setSpacingAfter(20); doc.add(cabecera);
            centrado(doc, plantilla.titulo(), new Font(Font.HELVETICA, 18, Font.BOLD));
            centrado(doc, plantilla.subtitulo(), NORMAL);
            if (plantilla.leyenda() != null && !plantilla.leyenda().isBlank()) centrado(doc, plantilla.leyenda(), new Font(Font.HELVETICA, 8));
            if (contenido.foto() == null) for (var seccion : contenido.secciones()) doc.add(seccion(seccion));
            else {
                // Con foto: los datos a la izquierda y la imagen (proporción 3x4) a la derecha.
                var cuerpo = new PdfPTable(new float[]{78, 22}); cuerpo.setWidthPercentage(100);
                var datos = new PdfPCell(); datos.setBorder(Rectangle.NO_BORDER); datos.setPaddingRight(8);
                for (var seccion : contenido.secciones()) datos.addElement(seccion(seccion));
                cuerpo.addCell(datos);
                var imagen = Image.getInstance(reducir(contenido.foto().imagen())); imagen.scaleToFit(96, 128);
                imagen.setAlignment(Element.ALIGN_CENTER);
                var foto = new PdfPCell(); foto.setBorder(Rectangle.NO_BORDER); foto.setPaddingTop(9);
                foto.addElement(imagen);
                var leyenda = new Paragraph(contenido.foto().etiqueta(), new Font(Font.HELVETICA, 8));
                leyenda.setAlignment(Element.ALIGN_CENTER); foto.addElement(leyenda);
                cuerpo.addCell(foto); doc.add(cuerpo);
            }
            if (!contenido.firmantes().isEmpty()) {
                var firmas = new PdfPTable(contenido.firmantes().size()); firmas.setWidthPercentage(100); firmas.setSpacingBefore(24);
                for (var firma : contenido.firmantes()) {
                    var c = new PdfPCell(); c.setBorder(Rectangle.NO_BORDER); c.setHorizontalAlignment(Element.ALIGN_CENTER);
                    var nombre = new Paragraph(firma.valor(), NORMAL); nombre.setAlignment(Element.ALIGN_CENTER); c.addElement(nombre);
                    var cargo = new Paragraph(firma.etiqueta(), NEGRITA); cargo.setAlignment(Element.ALIGN_CENTER); c.addElement(cargo); firmas.addCell(c);
                }
                doc.add(firmas);
            }
            var verificacion = new PdfPTable(new float[]{22, 78}); verificacion.setWidthPercentage(100); verificacion.setSpacingBefore(24);
            var qr = new QRCodeWriter().encode(urlVerificacion, BarcodeFormat.QR_CODE, 240, 240);
            var bitmap = new BufferedImage(qr.getWidth(), qr.getHeight(), BufferedImage.TYPE_INT_RGB);
            for (int y = 0; y < qr.getHeight(); y++) for (int x = 0; x < qr.getWidth(); x++) bitmap.setRGB(x, y, qr.get(x,y) ? 0x000000 : 0xffffff);
            var png = new ByteArrayOutputStream(); ImageIO.write(bitmap, "png", png);
            var qrImagen = Image.getInstance(png.toByteArray()); qrImagen.scaleToFit(92,92);
            var qrCelda = new PdfPCell(qrImagen); qrCelda.setBorder(Rectangle.TOP); qrCelda.setPaddingTop(8); verificacion.addCell(qrCelda);
            var info = new PdfPCell(); info.setBorder(Rectangle.TOP); info.setPadding(8);
            info.addElement(new Paragraph("Fecha de emisión: " + FECHA.format(emitido), NORMAL));
            info.addElement(new Paragraph("Código de verificación: " + codigo, new Font(Font.HELVETICA, 8)));
            info.addElement(new Paragraph("Verifique este documento en:\n" + urlVerificacion, new Font(Font.HELVETICA, 8)));
            verificacion.addCell(info); doc.add(verificacion);
            doc.close(); return salida.toByteArray();
        } catch (Exception e) {
            throw new TramiteException(500, "No se pudo generar el certificado. El trámite conserva su estado; vuelva a intentarlo.");
        }
    }
    /** Reduce a 360x480 como máximo y normaliza a JPEG RGB para acotar el tamaño del PDF. */
    static byte[] reducir(byte[] original) throws java.io.IOException {
        var origen = ImageIO.read(new java.io.ByteArrayInputStream(original));
        if (origen == null) throw new java.io.IOException("Imagen ilegible");
        double escala = Math.min(1d, Math.min(360d / origen.getWidth(), 480d / origen.getHeight()));
        int ancho = Math.max(1, (int) Math.round(origen.getWidth() * escala));
        int alto = Math.max(1, (int) Math.round(origen.getHeight() * escala));
        var destino = new BufferedImage(ancho, alto, BufferedImage.TYPE_INT_RGB);
        var g = destino.createGraphics();
        try {
            g.setRenderingHint(java.awt.RenderingHints.KEY_INTERPOLATION, java.awt.RenderingHints.VALUE_INTERPOLATION_BICUBIC);
            g.setColor(Color.WHITE); g.fillRect(0, 0, ancho, alto);
            g.drawImage(origen, 0, 0, ancho, alto, null);
        } finally { g.dispose(); }
        var salida = new ByteArrayOutputStream();
        ImageIO.write(destino, "jpg", salida);
        return salida.toByteArray();
    }
    private PdfPTable seccion(Grupo seccion) {
        var tabla = new PdfPTable(1); tabla.setWidthPercentage(100); tabla.setSpacingBefore(9);
        tabla.setHeaderRows(1);
        var encabezado = new PdfPCell(new Phrase(seccion.titulo(), NEGRITA)); encabezado.setBackgroundColor(new Color(220, 220, 220));
        encabezado.setBorder(Rectangle.NO_BORDER); encabezado.setPadding(4); tabla.addCell(encabezado);
        for (var campo : seccion.campos()) {
            var texto = new Phrase(); texto.add(new Chunk(campo.etiqueta() + ": ", NEGRITA)); texto.add(new Chunk(campo.valor(), NORMAL));
            var celda = new PdfPCell(texto); celda.setBorder(Rectangle.NO_BORDER); celda.setPadding(3); tabla.addCell(celda);
        }
        return tabla;
    }
    private void centrado(Document d, String texto, Font font) throws DocumentException {
        if (texto == null || texto.isBlank()) return;
        var p = new Paragraph(texto, font); p.setAlignment(Element.ALIGN_CENTER); p.setSpacingAfter(12); d.add(p);
    }
}
