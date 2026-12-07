BEGIN;
INSERT INTO public.hoteles (hotel_id, nombre, ciudad)
VALUES (1, 'Manta Resort', 'Manta') ON CONFLICT (hotel_id) DO NOTHING;
INSERT INTO public.habitaciones (habitacion_id, hotel_id, tipo, tarifa_noche, activa)
VALUES (101, 1, 'Estandar', 89.00, true), (102, 1, 'Suite', 145.00, true)
ON CONFLICT (habitacion_id) DO NOTHING;
COMMIT;
