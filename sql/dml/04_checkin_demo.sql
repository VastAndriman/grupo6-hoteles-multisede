SET NOCOUNT ON;
UPDATE dbo.reservas SET checkin_en = SYSUTCDATETIME()
WHERE huesped_nombre = N'Demo check-in' AND estado = 'CONFIRMADA' AND checkin_en IS NULL;
SELECT @@ROWCOUNT AS checkins_nuevos;
SELECT reserva_id, habitacion_id, estado, checkin_en
FROM dbo.reservas WHERE huesped_nombre = N'Demo check-in';
IF NOT EXISTS (SELECT 1 FROM dbo.reservas WHERE huesped_nombre = N'Demo check-in' AND checkin_en IS NOT NULL)
    THROW 50001, 'No se registro el check-in local.', 1;
GO
