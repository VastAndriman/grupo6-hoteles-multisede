SELECT
    'Manta' AS hotel,
    r.huesped_nombre,
    r.fecha_inicio,
    r.fecha_fin,
    h.tipo,
    h.tarifa_noche
FROM manta.public.reservas r
JOIN manta.public.habitaciones h
    ON r.habitacion_id = h.habitacion_id

UNION ALL

SELECT
    'Crucita',
    r.huesped_nombre,
    r.fecha_inicio,
    r.fecha_fin,
    h.tipo,
    h.tarifa_noche
FROM crucita.hotel_crucita.reservas r
JOIN crucita.hotel_crucita.habitaciones h
    ON r.habitacion_id = h.habitacion_id

UNION ALL

SELECT
    'Montanita',
    r.huesped_nombre,
    r.fecha_inicio,
    r.fecha_fin,
    h.tipo,
    h.tarifa_noche
FROM montanita.dbo.reservas r
JOIN montanita.dbo.habitaciones h
    ON r.habitacion_id = h.habitacion_id;