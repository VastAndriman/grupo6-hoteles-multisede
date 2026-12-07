# Grupo 6 — Red de hoteles y reservas multisede
Laboratorio de bases de datos distribuidas de la Universidad Laica Eloy Alfaro de Manabí.

1. Inicia Docker Desktop con contenedores Linux.
2. Copia `.env.example` a `.env` y completa los cinco valores con contraseñas distintas. Usa mayúsculas, minúsculas, números y símbolos para SQL Server. El lector requiere 12 caracteres o más de este conjunto: letras, números y `_!@#%+=.-`.
3. Ejecuta `docker compose config --quiet` y `docker compose up -d --build`.
4. Ejecuta `docker compose ps -a`. Los tres motores deben estar saludables y los dos servicios de preparación deben terminar con código 0. Trino puede tardar un minuto adicional.
5. Ejecuta `docker compose exec -T trino trino --execute "SHOW CATALOGS"` y la comprobación siguiente.

```powershell
docker compose exec -T manta psql -X -U hotel_admin -d hotel_manta -c "SELECT sede, habitacion_id, tarifa_noche FROM public.v_habitaciones_global ORDER BY habitacion_id;"
```

Se esperan seis habitaciones, dos por sede. Las bases usan un proyecto Docker separado y volúmenes propios. Para detener los servicios conservando los datos ejecuta `docker compose stop`.

- `sql/ddl`: esquemas y permisos por motor.
- `sql/dml`: carga de datos sintéticos.
- `sql/federacion`: consulta global desde PostgreSQL y consultas Trino.
- `coordinador-jdbc`: coordinador XA y replicador VIP.
- [Sustentación en vivo](SUSTENTACION.md)

[Informe técnico del laboratorio](informe/Informe_Tecnico_Grupo_6.docx)
