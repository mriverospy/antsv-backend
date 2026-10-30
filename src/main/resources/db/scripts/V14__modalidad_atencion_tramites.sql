-- Modificación de la tabla tipo_tramite y tramite para agregar modalidad de atención y datos de pago.
ALTER TABLE tipo_tramite ADD COLUMN modalidad_atencion varchar(20) NOT NULL DEFAULT 'ONLINE'
    CHECK (modalidad_atencion IN ('ONLINE', 'PRESENCIAL'));
ALTER TABLE tramite ADD COLUMN modalidad_atencion varchar(20) NOT NULL DEFAULT 'ONLINE'
    CHECK (modalidad_atencion IN ('ONLINE', 'PRESENCIAL'));
ALTER TABLE tramite ADD COLUMN documento_beneficiario varchar(80);
ALTER TABLE tramite ADD COLUMN medio_pago varchar(20) CHECK (medio_pago IN ('ONLINE', 'EFECTIVO', 'TRANSFERENCIA'));
ALTER TABLE tramite ADD COLUMN pago_registrado_por bigint REFERENCES usuario(id_usuario);
ALTER TABLE tramite ADD CONSTRAINT tramite_beneficiario_presencial_check CHECK
    (modalidad_atencion <> 'PRESENCIAL' OR nullif(btrim(documento_beneficiario), '') IS NOT NULL);
INSERT INTO permiso(nombre, descripcion)
SELECT 'tramites:operar-presencial', 'Gestionar solicitudes presenciales de beneficiarios'
WHERE NOT EXISTS (SELECT 1 FROM permiso WHERE nombre = 'tramites:operar-presencial');
INSERT INTO permiso(nombre, descripcion)
SELECT 'tramites:registrar-pago', 'Registrar cobros presenciales'
WHERE NOT EXISTS (SELECT 1 FROM permiso WHERE nombre = 'tramites:registrar-pago');
INSERT INTO rol_permiso(id_rol, id_permiso)
SELECT r.id_rol, p.id_permiso FROM rol r CROSS JOIN permiso p
WHERE r.nombre = 'Instructor' AND p.nombre IN
 ('tramites:operar-presencial','tramites:registrar-pago','tramites:ver','tramites:crear',
  'tramites:editar','tramites:presentar')
AND NOT EXISTS (SELECT 1 FROM rol_permiso rp WHERE rp.id_rol = r.id_rol AND rp.id_permiso = p.id_permiso);
