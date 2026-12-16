# =============================================================================
# Rehearsal Migrasi Lokal pada Salinan Data Toko #1 (AMAN — tidak mengubah DB asal)
# Jalankan dari root repo: powershell -ExecutionPolicy Bypass -File deploy/staging/rehearsal-migrate.ps1
# =============================================================================
param(
  [string]$SourceHost = "localhost",
  [int]$SourcePort = 5433,
  [string]$DbUser = "pos",
  [string]$SourceDb = "pos",
  [string]$TargetDb = "pos_rehearsal_verify"
)

$ErrorActionPreference = "Stop"

if ($TargetDb -notmatch "(test|bench|verify)") {
  throw "DITOLAK: TargetDb ($TargetDb) wajib mengandung kata 'test', 'bench', atau 'verify'."
}
if (-not $env:PGPASSWORD) {
  throw "Set dulu `$env:PGPASSWORD sebelum menjalankan skrip ini (jangan hardcode password)."
}

$dumpFile = Join-Path $env:TEMP "pos-rehearsal-$(Get-Date -Format 'yyyyMMdd-HHmmss').dump"
Write-Host "[1/5] Backup database sumber '$SourceDb' ke $dumpFile ..."
pg_dump -h $SourceHost -p $SourcePort -U $DbUser -d $SourceDb -Fc -f $dumpFile
pg_restore --list $dumpFile | Out-Null

Write-Host "[2/5] Siapkan database kosong '$TargetDb' dan restore ..."
psql -h $SourceHost -p $SourcePort -U $DbUser -d postgres -c "DROP DATABASE IF EXISTS $TargetDb WITH (FORCE);"
psql -h $SourceHost -p $SourcePort -U $DbUser -d postgres -c "CREATE DATABASE $TargetDb;"
pg_restore -h $SourceHost -p $SourcePort -U $DbUser -d $TargetDb --no-owner --no-privileges $dumpFile

$countSql = @"
SELECT 'stores' AS tbl, count(*) FROM stores
UNION ALL SELECT 'employees', count(*) FROM employees
UNION ALL SELECT 'products', count(*) FROM products
UNION ALL SELECT 'product_categories', count(*) FROM product_categories
UNION ALL SELECT 'sales', count(*) FROM sales
UNION ALL SELECT 'sale_items', count(*) FROM sale_items
UNION ALL SELECT 'shifts', count(*) FROM shifts
UNION ALL SELECT 'discounts', count(*) FROM discounts
UNION ALL SELECT 'leave_requests', count(*) FROM leave_requests
UNION ALL SELECT 'payment_proofs', count(*) FROM payment_proofs
ORDER BY tbl;
"@

Write-Host "[3/5] Jumlah baris SEBELUM migrasi di '$TargetDb':"
psql -h $SourceHost -p $SourcePort -U $DbUser -d $TargetDb -c $countSql

Write-Host "[4/5] Jalankan migrasi sampai versi terakhir ..."
$targetUrl = "postgres://${DbUser}:$($env:PGPASSWORD)@${SourceHost}:${SourcePort}/${TargetDb}?sslmode=disable"
migrate -path backend/db/migrations -database $targetUrl up

Write-Host "[5/5] Jumlah baris SESUDAH migrasi & versi schema_migrations:"
psql -h $SourceHost -p $SourcePort -U $DbUser -d $TargetDb -c "SELECT version, dirty FROM schema_migrations;"
psql -h $SourceHost -p $SourcePort -U $DbUser -d $TargetDb -c $countSql

Write-Host ""
Write-Host "Rehearsal migrasi selesai. Lanjutkan smoke test dengan mengarahkan DATABASE_URL lokal ke '$TargetDb'."
Write-Host "Setelah selesai, hapus DB sementara dengan:"
Write-Host "  psql -h $SourceHost -p $SourcePort -U $DbUser -d postgres -c `"DROP DATABASE IF EXISTS $TargetDb WITH (FORCE);`""
Remove-Item -Force $dumpFile -ErrorAction SilentlyContinue
