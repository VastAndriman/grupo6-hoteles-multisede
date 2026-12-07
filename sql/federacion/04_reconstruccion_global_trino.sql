-- Reconstrucción lógica de los fragmentos horizontales en Trino.
-- Ejecutar dentro de hotel_federation con el CLI Trino.
SELECT 'Manta' AS hotel, hotel_id, habitacion_id, tipo, tarifa_noche, CAST(activa AS integer) AS activa
FROM manta.public.habitaciones WHERE hotel_id = 1
UNION ALL
SELECT 'Crucita', hotel_id, habitacion_id, tipo, tarifa_noche, CAST(activa AS integer)
FROM crucita.hotel_crucita.habitaciones WHERE hotel_id = 2
UNION ALL
SELECT 'Montanita', hotel_id, habitacion_id, tipo, tarifa_noche, CAST(activa AS integer)
FROM montanita.dbo.habitaciones WHERE hotel_id = 3
ORDER BY hotel_id, habitacion_id;

-- Ocupación/reservas de toda la cadena: une reservas locales con sus habitaciones.
SELECT 'Manta' AS hotel, r.reserva_id, r.huesped_nombre, r.fecha_inicio, r.fecha_fin,
       h.habitacion_id, h.tipo, h.tarifa_noche, r.estado
FROM manta.public.reservas r JOIN manta.public.habitaciones h
  ON r.hotel_id = h.hotel_id AND r.habitacion_id = h.habitacion_id
WHERE r.hotel_id = 1
UNION ALL
SELECT 'Crucita', r.reserva_id, r.huesped_nombre, r.fecha_inicio, r.fecha_fin,
       h.habitacion_id, h.tipo, h.tarifa_noche, r.estado
FROM crucita.hotel_crucita.reservas r JOIN crucita.hotel_crucita.habitaciones h
  ON r.hotel_id = h.hotel_id AND r.habitacion_id = h.habitacion_id
WHERE r.hotel_id = 2
UNION ALL
SELECT 'Montanita', r.reserva_id, r.huesped_nombre, r.fecha_inicio, r.fecha_fin,
       h.habitacion_id, h.tipo, h.tarifa_noche, r.estado
FROM montanita.dbo.reservas r JOIN montanita.dbo.habitaciones h
  ON r.hotel_id = h.hotel_id AND r.habitacion_id = h.habitacion_id
WHERE r.hotel_id = 3
ORDER BY fecha_inicio, hotel;
