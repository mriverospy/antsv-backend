-- El cobro presencial solo requiere marcar el expediente como abonado, no se controla el medio de pago
ALTER TABLE public.tramite DROP COLUMN medio_pago;
