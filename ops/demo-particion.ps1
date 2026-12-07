$ErrorActionPreference = 'Stop'
Set-Location (Split-Path -Parent $PSScriptRoot)
function Show-Global {
    docker compose exec -T manta psql -X -v ON_ERROR_STOP=1 -U hotel_admin -d hotel_manta -c 'SELECT sede, habitacion_id, tarifa_noche FROM public.v_habitaciones_global ORDER BY habitacion_id'
}
$node = docker compose ps -q montanita
if (-not $node) { throw 'Inicia primero el laboratorio.' }
$project = docker inspect --format '{{index .Config.Labels "com.docker.compose.project"}}' $node
if ($LASTEXITCODE -ne 0) { throw 'No se pudo identificar el proyecto.' }
$network = "${project}_default"
Show-Global
if ($LASTEXITCODE -ne 0) { throw 'Falló la consulta inicial.' }
docker network disconnect $network $node
if ($LASTEXITCODE -ne 0) { throw 'No se pudo aislar Montañita.' }
try {
    docker compose exec -T trino trino --client-request-timeout 12s --execute 'SELECT habitacion_id FROM montanita.dbo.habitaciones'
    if ($LASTEXITCODE -eq 0) { throw 'La consulta remota debía fallar.' }
    Get-Content -Raw ./sql/dml/04_checkin_demo.sql | docker compose exec -T montanita sh -c 'export SQLCMDPASSWORD=$MSSQL_SA_PASSWORD; exec /opt/mssql-tools18/bin/sqlcmd -C -b -S tcp:127.0.0.1,1433 -U sa -d hotel_montanita'
    if ($LASTEXITCODE -ne 0) { throw 'Falló el check-in local.' }
} finally {
    docker network connect --alias montanita --alias hotel_montanita_hostal $network $node
    if ($LASTEXITCODE -ne 0) { throw 'No se pudo restaurar la red.' }
}
Show-Global
if ($LASTEXITCODE -ne 0) { throw 'Falló la consulta global tras reconectar.' }
