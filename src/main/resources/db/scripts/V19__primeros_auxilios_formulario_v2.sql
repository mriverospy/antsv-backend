-- OT 9 · Primeros Auxilios presencial: versión 2 del formulario.
-- Las versiones publicadas son inmutables: se copia la versión 1 publicada, se corrige la copia,
-- se publica como versión 2 y se retira la versión 1. Los expedientes existentes conservan
-- su versión y la plantilla de certificado copiada al crearse.
DO $v19$
DECLARE
 id_tipo bigint;
 v1 bigint;
 v2 bigint;
BEGIN
 SELECT id_tipo_tramite INTO id_tipo FROM public.tipo_tramite WHERE codigo = 'CERT_PRIMEROS_AUX';
 IF id_tipo IS NULL THEN RETURN; END IF;
 SELECT id_formulario INTO v1 FROM public.formulario
  WHERE id_tipo_tramite = id_tipo AND numero_version = 1 AND estado = 'PUBLICADO';
 IF v1 IS NULL OR EXISTS (SELECT 1 FROM public.formulario WHERE id_tipo_tramite = id_tipo AND numero_version > 1) THEN
  RAISE NOTICE 'V19: CERT_PRIMEROS_AUX sin versión 1 publicada o con versiones posteriores; sin cambios';
  RETURN;
 END IF;

 -- Solo puede existir un formulario publicado por tipo.
 UPDATE public.formulario SET estado = 'RETIRADO', actualizado_en = now() WHERE id_formulario = v1;
 INSERT INTO public.formulario(id_tipo_tramite, nombre, numero_version, estado, version, funciones,
   fundamento_publicacion, publicado_en, creado_por, actualizado_por)
 SELECT id_tipo_tramite, nombre, 2, 'PUBLICADO', 0, funciones,
   'OT 9: corrección de obligatoriedad, tipos, etiquetas, límites y evidencia fotográfica', now(),
   creado_por, actualizado_por
 FROM public.formulario WHERE id_formulario = v1
 RETURNING id_formulario INTO v2;

 INSERT INTO public.formulario_seccion(id_formulario, codigo, titulo, orden)
 SELECT v2, codigo, titulo, orden FROM public.formulario_seccion WHERE id_formulario = v1;
 INSERT INTO public.formulario_grupo(id_formulario, seccion, codigo, nombre, minimo, maximo, orden)
 SELECT v2, seccion, codigo, nombre, minimo, maximo, orden FROM public.formulario_grupo WHERE id_formulario = v1;
 -- Se omite "Resultado": no figura en la OT.
 INSERT INTO public.formulario_campo(id_formulario, seccion, grupo, codigo, etiqueta, ayuda, tipo, requerido,
   longitud_maxima, minimo, maximo, orden, catalogo)
 SELECT v2, seccion, grupo, codigo, btrim(etiqueta, E' \t\r\n'), ayuda, tipo, requerido,
   longitud_maxima, minimo, maximo, orden, catalogo
 FROM public.formulario_campo WHERE id_formulario = v1 AND codigo <> 'campo_resultado';
 INSERT INTO public.campo_opcion(id_formulario, campo, codigo, etiqueta, orden)
 SELECT v2, campo, codigo, etiqueta, orden FROM public.campo_opcion
  WHERE id_formulario = v1 AND campo <> 'campo_resultado';
 INSERT INTO public.formulario_requisito(id_formulario, codigo, nombre, descripcion, minimo, maximo,
   tamanio_maximo_mb, extensiones, orden)
 SELECT v2, codigo, nombre, descripcion, minimo, maximo, tamanio_maximo_mb, extensiones, orden
 FROM public.formulario_requisito WHERE id_formulario = v1;
 INSERT INTO public.formulario_regla(id_formulario, origen, destino, operador, valor, accion)
 SELECT v2, origen, destino, operador, valor, accion FROM public.formulario_regla
  WHERE id_formulario = v1 AND 'campo_resultado' NOT IN (origen, destino);

 -- Correo de la filial: código corregido y validación de formato.
 UPDATE public.formulario_campo SET codigo = 'campo_correo_institucion', tipo = 'EMAIL'
  WHERE id_formulario = v2 AND codigo = 'campo_correo_insitucion';
 -- Todos los datos del formulario son obligatorios según la OT (los precargados se completan desde la organización).
 UPDATE public.formulario_campo SET requerido = true WHERE id_formulario = v2;
 UPDATE public.formulario_campo SET etiqueta = 'Ciudad de residencia'
  WHERE id_formulario = v2 AND codigo = 'campo_residencia_alumno';
 -- Carga horaria numérica entre 1 y 40 horas.
 UPDATE public.formulario_campo
  SET tipo = 'NUMBER', minimo = 1, maximo = 40, longitud_maxima = NULL, etiqueta = 'Carga horaria (horas)'
  WHERE id_formulario = v2 AND codigo = 'campo_carga_horaria';
 -- Fecha de capacitación: no posterior a la fecha actual (días relativos a hoy).
 UPDATE public.formulario_campo SET minimo = NULL, maximo = 0
  WHERE id_formulario = v2 AND codigo = 'campo_fecha_capacitacion';

 -- Foto del alumno: admite .jpg además de .jpeg y .png.
 UPDATE public.formulario_requisito
  SET extensiones = 'jpg,jpeg,png', descripcion = 'Adjunte la foto del alumno (jpg o png). Se imprime en el certificado.'
  WHERE id_formulario = v2 AND codigo = 'documento_foto_alumno';
 -- Evidencia fotográfica de la capacitación (validación EXIF pendiente en una etapa posterior).
 INSERT INTO public.formulario_requisito(id_formulario, codigo, nombre, descripcion, minimo, maximo,
   tamanio_maximo_mb, extensiones, orden)
 SELECT v2, 'evidencia_capacitacion', 'Evidencia fotográfica de la capacitación',
   'Adjunte fotografías de la capacitación tomadas en el lugar (jpg o png), preferentemente con fecha, hora y ubicación.',
   1, 5, 10, 'jpg,jpeg,png', coalesce(max(orden), -1) + 1
 FROM public.formulario_requisito WHERE id_formulario = v2
 HAVING NOT EXISTS (SELECT 1 FROM public.formulario_requisito WHERE id_formulario = v2 AND codigo = 'evidencia_capacitacion');

 -- Plantilla del certificado para nuevas solicitudes.
 UPDATE public.tipo_tramite SET actualizado_en = now(), certificado_plantilla = $plantilla$
{"version": 2, "titulo": "CERTIFICADO",
 "subtitulo": "Capacitación en Conocimientos Básicos de Primeros Auxilios para el Manejo de Escenas de Siniestros Viales",
 "leyenda": "Este documento será el único válido para trámites relacionados con la licencia de conducir, como uno de los requisitos establecidos en el Art. 25 de la Ley 5016/2014 “Ley Nacional de Tránsito y Seguridad Vial”.",
 "secciones": [
  {"titulo": "1. Datos de la Institución Habilitada", "campos": [
   {"etiqueta": "1.1 Nombre de la Institución", "origen": "campo_nombre_institucion", "obligatorio": true},
   {"etiqueta": "1.2 Departamento", "origen": "campo_departamento_institucion", "obligatorio": true},
   {"etiqueta": "1.3 Ciudad", "origen": "campo_municipio_institucion", "obligatorio": true},
   {"etiqueta": "1.4 Filial", "origen": "campo_filial_institucion", "obligatorio": true},
   {"etiqueta": "1.5 Responsable de la filial", "origen": "campo_responsable_institucion", "obligatorio": true},
   {"etiqueta": "1.6 Capacitador", "origen": "campo_nombre_capacitador campo_apellido_capacitador", "obligatorio": true},
   {"etiqueta": "1.7 CI del Capacitador", "origen": "campo_ci_capacitador", "obligatorio": true}]},
  {"titulo": "2. Datos del Alumno", "campos": [
   {"etiqueta": "2.1 Nombre y Apellido", "origen": "campo_nombre_alumno campo_apellido_alumno", "obligatorio": true},
   {"etiqueta": "2.2 Fecha de Nacimiento", "origen": "campo_nacimiento_alumno", "obligatorio": true},
   {"etiqueta": "2.3 CI del Alumno", "origen": "campo_ci_alumno", "obligatorio": true},
   {"etiqueta": "2.4 Nacionalidad", "origen": "campo_nacionalidad_alumno", "obligatorio": true}]},
  {"titulo": "3. Datos de la Capacitación", "campos": [
   {"etiqueta": "3.1 Modalidad", "origen": "modalidadAtencion", "obligatorio": true},
   {"etiqueta": "3.2 Fecha de la Capacitación", "origen": "campo_fecha_capacitacion", "obligatorio": true},
   {"etiqueta": "3.3 Carga horaria (horas)", "origen": "campo_carga_horaria", "obligatorio": true}]}],
 "firmantes": [
  {"etiqueta": "Autoridad o Responsable de la Filial", "origen": "campo_responsable_institucion", "obligatorio": false},
  {"etiqueta": "Capacitador", "origen": "campo_nombre_capacitador campo_apellido_capacitador", "obligatorio": false}],
 "foto": {"etiqueta": "Foto del alumno", "requisito": "documento_foto_alumno", "obligatorio": true}}
$plantilla$::jsonb
 WHERE id_tipo_tramite = id_tipo;
END $v19$;
