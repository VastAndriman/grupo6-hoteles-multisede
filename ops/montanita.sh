#!/usr/bin/env bash
set -euo pipefail
sql=(/opt/mssql-tools18/bin/sqlcmd -C -b -S tcp:montanita,1433 -U sa)
if [[ ! "$LECTOR_PASSWORD" =~ ^[A-Za-z0-9_!@#%+=.-]{12,}$ ]]; then
    echo "MONTANITA_LECTOR_PASSWORD requiere al menos 12 caracteres ASCII compatibles." >&2
    exit 1
fi
if ! "${sql[@]}" -d hotel_montanita -Q "SELECT TOP (0) * FROM dbo.socios_vip; SELECT TOP (0) * FROM dbo.reservas;" >/dev/null 2>&1; then
    "${sql[@]}" -d master -i /sql/ddl/montanita/01_esquema.sql
fi
"${sql[@]}" -d hotel_montanita -i /sql/ddl/montanita/02_checkin.sql
sed "s/TU_CLAVE_NUEVA/$LECTOR_PASSWORD/g" /sql/ddl/montanita/03_lector.sql | "${sql[@]}" -d master
"${sql[@]}" -d hotel_montanita -i /sql/dml/03_montanita.sql
"${sql[@]}" -d master -Q 'EXEC sys.sp_sqljdbc_xa_install;'
