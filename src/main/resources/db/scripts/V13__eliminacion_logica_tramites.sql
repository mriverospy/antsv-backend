-- Agregamos la eliminacion logica a los tramites.
ALTER TABLE public.tramite ADD COLUMN eliminado boolean NOT NULL DEFAULT false;
