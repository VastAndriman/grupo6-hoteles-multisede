\set ON_ERROR_STOP on

-- Ejecutar con psql en hotel_manta despues de crear las tablas de las tres sedes.
-- Proporcionar las variables mysql_password y montanita_lector_password.
-- En SQL Server, manta_lector debe tener SELECT sobre dbo.habitaciones.

BEGIN;

CREATE EXTENSION IF NOT EXISTS mysql_fdw;
CREATE EXTENSION IF NOT EXISTS tds_fdw;

CREATE SCHEMA IF NOT EXISTS remoto_crucita;
CREATE SCHEMA IF NOT EXISTS remoto_montanita;

CREATE SERVER IF NOT EXISTS crucita_mysql
    FOREIGN DATA WRAPPER mysql_fdw
    OPTIONS (host 'hotel_crucita_playa', port '3306');

CREATE SERVER IF NOT EXISTS montanita_sqlserver
    FOREIGN DATA WRAPPER tds_fdw
    OPTIONS (
        servername 'hotel_montanita_hostal',
        port '1433',
        database 'hotel_montanita',
        tds_version '7.4'
    );

CREATE USER MAPPING IF NOT EXISTS FOR hotel_admin
    SERVER crucita_mysql
    OPTIONS (username 'hotel_app', password :'mysql_password');

CREATE USER MAPPING IF NOT EXISTS FOR hotel_admin
    SERVER montanita_sqlserver
    OPTIONS (username 'manta_lector', password :'montanita_lector_password');

CREATE FOREIGN TABLE IF NOT EXISTS remoto_crucita.habitaciones (
    habitacion_id integer,
    tarifa_noche numeric(10,2)
)
SERVER crucita_mysql
OPTIONS (dbname 'hotel_crucita', table_name 'habitaciones');

CREATE FOREIGN TABLE IF NOT EXISTS remoto_montanita.habitaciones (
    habitacion_id integer,
    tarifa_noche numeric(10,2)
)
SERVER montanita_sqlserver
OPTIONS (query 'SELECT habitacion_id, tarifa_noche FROM dbo.habitaciones');

CREATE OR REPLACE VIEW public.v_habitaciones_global AS
    SELECT 'Manta' AS sede, habitacion_id, tarifa_noche
    FROM public.habitaciones
    UNION ALL
    SELECT 'Crucita', habitacion_id, tarifa_noche
    FROM remoto_crucita.habitaciones
    UNION ALL
    SELECT U&'Monta\00F1ita', habitacion_id, tarifa_noche
    FROM remoto_montanita.habitaciones;

COMMIT;
