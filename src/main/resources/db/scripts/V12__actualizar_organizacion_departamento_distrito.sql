-- Eliminar campos en desuso y agregar ubicación a las organizaciones.
-- Las nuevas columnas permiten NULL para hacer compatible con las organizaciones existentes.
ALTER TABLE public.organizacion
    DROP COLUMN id_catalogo_htv,
    DROP COLUMN id_rubro,
    DROP COLUMN estado_proyecto,
    DROP COLUMN tiempo_dedicado_actividad,
    DROP COLUMN cantidad_alumnos,
    DROP COLUMN id_seccion_contenido,
    ADD COLUMN id_departamento integer,
    ADD COLUMN id_distrito integer;

ALTER TABLE public.organizacion RENAME COLUMN dependencia TO filial;

ALTER TABLE public.organizacion
    ADD CONSTRAINT fk_organizacion_departamento
        FOREIGN KEY (id_departamento) REFERENCES public.departamento(id),
    ADD CONSTRAINT fk_organizacion_distrito
        FOREIGN KEY (id_distrito) REFERENCES public.distrito(id);

CREATE INDEX idx_organizacion_id_departamento ON public.organizacion (id_departamento);
CREATE INDEX idx_organizacion_id_distrito ON public.organizacion (id_distrito);

-- Completar la ubicación de la organización inicial una vez creados los catálogos.
UPDATE public.organizacion SET id_departamento = 20, id_distrito = 214
WHERE id_organizacion = 1 AND nombre = 'ANTSV'
    AND id_departamento IS NULL AND id_distrito IS NULL;
