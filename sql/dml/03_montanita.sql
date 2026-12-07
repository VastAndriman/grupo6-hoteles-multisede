SET XACT_ABORT ON;
BEGIN TRANSACTION;
IF NOT EXISTS (SELECT 1 FROM dbo.hoteles WHERE hotel_id = 3)
    INSERT INTO dbo.hoteles (hotel_id, nombre, ciudad) VALUES (3, N'Montanita Hostal', N'Montanita');
IF NOT EXISTS (SELECT 1 FROM dbo.habitaciones WHERE habitacion_id = 301)
    INSERT INTO dbo.habitaciones (habitacion_id, hotel_id, tipo, tarifa_noche, activa)
    VALUES (301, 3, N'Compartida', 32.00, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.habitaciones WHERE habitacion_id = 302)
    INSERT INTO dbo.habitaciones (habitacion_id, hotel_id, tipo, tarifa_noche, activa)
    VALUES (302, 3, N'Privada', 58.00, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.reservas WHERE huesped_nombre = N'Demo check-in')
    INSERT INTO dbo.reservas (hotel_id, habitacion_id, huesped_nombre, fecha_inicio, fecha_fin, estado)
    VALUES (3, 301, N'Demo check-in', '20300110', '20300112', 'CONFIRMADA');
COMMIT;
GO
