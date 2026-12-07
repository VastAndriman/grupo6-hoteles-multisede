START TRANSACTION;
INSERT INTO hoteles (hotel_id, nombre, ciudad) VALUES (2, 'Crucita Playa', 'Crucita')
ON DUPLICATE KEY UPDATE hotel_id = hoteles.hotel_id;
INSERT INTO habitaciones (habitacion_id, hotel_id, tipo, tarifa_noche, activa)
VALUES (201, 2, 'Familiar', 72.00, 1), (202, 2, 'Cabana', 110.00, 1)
ON DUPLICATE KEY UPDATE habitacion_id = habitaciones.habitacion_id;
COMMIT;
