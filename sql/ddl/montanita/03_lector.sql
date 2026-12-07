-- Ejecutar en SQL Server despues de crear las tablas de hotel_montanita.
-- En una copia local, reemplazar TU_CLAVE_NUEVA antes de ejecutar.
-- Usar esa misma clave en la variable montanita_lector_password del script 13.

USE master;
GO

IF SUSER_ID(N'manta_lector') IS NULL
BEGIN
    CREATE LOGIN manta_lector WITH PASSWORD = 'TU_CLAVE_NUEVA';
END;
GO

USE hotel_montanita;
GO

IF DATABASE_PRINCIPAL_ID(N'manta_lector') IS NULL
BEGIN
    CREATE USER manta_lector FOR LOGIN manta_lector;
END;

GRANT SELECT ON OBJECT::dbo.habitaciones TO manta_lector;
GRANT SELECT ON OBJECT::dbo.reservas TO manta_lector;
GO
