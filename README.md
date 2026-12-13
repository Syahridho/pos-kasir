Run docker
docker compose up -d
cd backend
migrate -path db/migrations -database "postgres://pos:pos123@localhost:5433/pos?sslmode=disable" up
cd backend
go run ./cmd/server
cd web
npm run dev

## Foto Bukti Transfer QRIS (Env, Docker Volume & Backup)

Konfigurasi environment backend (lihat `backend/.env.example`):
- `PROOF_STORAGE_DIR`: direktori penyimpanan file bukti (default: `./uploads/proofs`).
- `PROOF_MAX_BYTES`: batas ukuran file bukti dalam byte (default: `1048576` / 1 MB).
- `PROOF_URL_TTL`: masa berlaku token URL sementara `/proofs/{token}` (default: `5m`).
- `PUBLIC_BASE_URL`: base URL publik opsional untuk membentuk URL bukti (kosong = relative `/proofs/{token}`).

### Docker Volume & Backup
- Pastikan direktori `PROOF_STORAGE_DIR` di-mount ke persistent volume (misalnya `pos-proofs:/data/proofs` dengan `PROOF_STORAGE_DIR=/data/proofs`) agar foto bukti tidak hilang saat container backend di-rebuild/restart.
- Sertakan direktori `PROOF_STORAGE_DIR` ke dalam jadwal backup rutin bersama dump PostgreSQL karena metadata tersimpan di tabel `payment_proofs` dan file gambar tersimpan di disk.

