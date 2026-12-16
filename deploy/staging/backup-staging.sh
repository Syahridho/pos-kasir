#!/usr/bin/env bash
# =============================================================================
# Skrip Backup Terjadwal Staging (PostgreSQL + Uploads)
# Retensi: 14 harian + 8 mingguan, enkripsi opsional (age/gpg), offsite (rclone).
# Rahasia dibaca dari environment / file env terpisah — TIDAK ADA rahasia di file ini.
# =============================================================================
set -euo pipefail

BACKUP_ROOT="${BACKUP_ROOT:-/var/backups/pos-kasir}"
DB_CONTAINER="${DB_CONTAINER:-pos-staging-db}"
POSTGRES_USER="${POSTGRES_USER:-pos}"
POSTGRES_DB="${POSTGRES_DB:-pos}"
UPLOADS_VOLUME="${UPLOADS_VOLUME:-staging_pos_uploads}"

STAMP="$(date +%Y%m%d-%H%M%S)"
DOW="$(date +%u)" # 7 = Minggu

mkdir -p "${BACKUP_ROOT}/daily" "${BACKUP_ROOT}/weekly"
chmod 700 "${BACKUP_ROOT}" "${BACKUP_ROOT}/daily" "${BACKUP_ROOT}/weekly"

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "${TMP_DIR}"' EXIT

DB_FILE="${TMP_DIR}/pos-${STAMP}.dump"
UP_FILE="${TMP_DIR}/uploads-${STAMP}.tar.gz"
BUNDLE="${TMP_DIR}/pos-full-${STAMP}.tar"

# 1. Dump PostgreSQL (custom format) & verifikasi header dump
docker exec -i "${DB_CONTAINER}" pg_dump -U "${POSTGRES_USER}" -d "${POSTGRES_DB}" -Fc > "${DB_FILE}"
docker exec -i "${DB_CONTAINER}" pg_restore --list < "${DB_FILE}" >/dev/null

# 2. Arsipkan volume uploads (gambar produk, lampiran cuti, bukti QRIS)
docker run --rm \
  -v "${UPLOADS_VOLUME}:/source:ro" \
  -v "${TMP_DIR}:/backup" \
  alpine:3.21 \
  tar -czf "/backup/$(basename "${UP_FILE}")" -C /source .

# 3. Gabungkan DB + uploads jadi satu bundel
tar -cf "${BUNDLE}" -C "${TMP_DIR}" "$(basename "${DB_FILE}")" "$(basename "${UP_FILE}")"

# 4. Enkripsi opsional (age atau gpg)
TARGET="${BACKUP_ROOT}/daily/pos-full-${STAMP}.tar"
if [[ -n "${AGE_RECIPIENT:-}" ]]; then
  age -r "${AGE_RECIPIENT}" -o "${TARGET}.age" "${BUNDLE}"
  FINAL_FILE="${TARGET}.age"
elif [[ -n "${GPG_RECIPIENT:-}" ]]; then
  gpg --batch --yes --encrypt --recipient "${GPG_RECIPIENT}" -o "${TARGET}.gpg" "${BUNDLE}"
  FINAL_FILE="${TARGET}.gpg"
else
  mv "${BUNDLE}" "${TARGET}"
  FINAL_FILE="${TARGET}"
fi
chmod 600 "${FINAL_FILE}"

# 5. Salin ke retensi mingguan setiap hari Minggu
if [[ "${DOW}" == "7" ]]; then
  cp -p "${FINAL_FILE}" "${BACKUP_ROOT}/weekly/"
fi

# 6. Retensi: 14 harian dan 8 mingguan (~56 hari)
find "${BACKUP_ROOT}/daily"  -type f -mtime +14 -delete
find "${BACKUP_ROOT}/weekly" -type f -mtime +56 -delete

# 7. Salin offsite memakai rclone (bila RCLONE_REMOTE diset, mis. "r2:pos-backups/staging")
if [[ -n "${RCLONE_REMOTE:-}" ]]; then
  rclone copy "${FINAL_FILE}" "${RCLONE_REMOTE}/daily/" --transfers 2
  if [[ "${DOW}" == "7" ]]; then
    rclone copy "${FINAL_FILE}" "${RCLONE_REMOTE}/weekly/" --transfers 2
  fi
fi

# 8. Dead-man switch alert (Healthchecks.io) bila HEALTHCHECKS_URL diset
if [[ -n "${HEALTHCHECKS_URL:-}" ]]; then
  curl -fsS -m 10 --retry 3 "${HEALTHCHECKS_URL}" >/dev/null || true
fi

echo "Backup berhasil: ${FINAL_FILE} ($(stat -c%s "${FINAL_FILE}") bytes)"
