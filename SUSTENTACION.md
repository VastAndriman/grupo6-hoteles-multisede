# Sustentación en vivo

## Arquitectura y consulta inicial

Muestra los tres motores en `docker compose ps -a`. Explica los CHECK por sede y ejecuta la consulta de aceptación del README. Señala los seis identificadores obtenidos.

## Partición y continuidad local

Ejecuta `.\ops\demo-particion.ps1` en PowerShell. El script muestra las seis habitaciones, aísla Montañita, comprueba el error remoto, registra el check-in por conexión local y restablece la red. Al repetir, el check-in previo se conserva.

## Interrupción del coordinador después de decidir

```powershell
docker compose build coordinador
Get-Content -Raw ./sql/dml/05_solicitud_demo.sql | docker compose exec -T manta psql -X -v ON_ERROR_STOP=1 -U hotel_admin -d hotel_manta
$solicitud = Read-Host 'Identificador devuelto por CALL'
docker compose run --rm --no-deps -e "SOLICITUD_ID=$solicitud" -e MODO=confirmar -e SIMULAR_CAIDA_2PC=1 coordinador
docker compose run --rm --no-deps -e "SOLICITUD_ID=$solicitud" -e MODO=confirmar -e SIMULAR_CAIDA_2PC=0 coordinador
```

El primer proceso debe terminar tras dejar guardada la decisión CONFIRMAR. El segundo debe terminar la confirmación de las ramas. Verifica la reserva por huésped en los tres motores. Para repetir la prueba cambia el huésped y las fechas de los tres tramos.

## Replicación VIP con un destino detenido

Inicia el replicador con `docker compose --profile demo up -d --build vip`. Inserta en Manta un socio sintético, consulta sus entregas en `public.cola_socios_vip`, detén Montañita con `docker compose stop montanita` y cambia el descuento. Muestra la entrega a Crucita y el pendiente de Montañita. Vuelve a iniciar la sede con `docker compose start montanita` y comprueba la entrega y el descuento en SQL Server.
