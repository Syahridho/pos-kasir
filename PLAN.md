# PLAN

## Selesai: login Google + sesi cookie + peran (backend)

Frontend (Google Identity Services) dikerjakan terpisah; backend hanya menerima ID token.

### Database (`backend/db/migrations/000004_auth`)
- `employees` (role owner/cashier, unique `lower(email)`, nonaktif bukan hapus).
- `sessions` (hash token SHA-256, `expires_at`, `last_seen_at`, index `expires_at`).
- `sales.cashier_id` nullable (transaksi lama tanpa kasir).
- Migrasi **tidak** dijalankan otomatis.

### Proto & sqlc
- `proto/pos/v1/employee.proto`: `EmployeeService` (`GetMe`, `ListEmployees`, `CreateEmployee`, `UpdateEmployee`).
- `CreateSaleResponse` menambah `cashier_id` dan `cashier_name`; `CreateSaleRequest` sengaja tidak punya field kasir.
- Query baru: `db/queries/employee.sql`, `db/queries/session.sql`; `sale.sql` menyertakan kasir.
- `sqlc generate` + `buf generate` sudah dijalankan (file gen tidak diedit manual).

### Auth (`backend/internal/auth`)
- `TokenVerifier` + `GoogleVerifier` memakai `google.golang.org/api/idtoken` (audience `GOOGLE_CLIENT_ID`, wajib `email_verified`).
- `POST /auth/google`: 401 token invalid, 403 email tidak terdaftar/nonaktif, sukses set cookie `pos_session` (HttpOnly, SameSite=Lax, Path=/, Max-Age = `SESSION_TTL_HOURS`, Secure = `COOKIE_SECURE`).
- `POST /auth/logout`: hapus sesi + cookie.
- Middleware sesi: hash cookie, join `is_active`, cek expiry, update `last_seen_at` bila > 5 menit, karyawan di context (`auth.FromContext`).
- CSRF: request non-GET/HEAD/OPTIONS dengan `Origin` asing ditolak 403.
- Rate limit login 10/menit/IP, cleaner sesi tiap jam, bootstrap owner dari `OWNER_EMAIL` bila tabel kosong.

### Otorisasi
- Owner: semua. Cashier: produk (lihat), transaksi (buat). `CreateProduct`, upload, dan seluruh EmployeeService butuh owner.
- `cashier_id` transaksi diisi server dari sesi.
- Owner aktif terakhir tidak bisa dinonaktifkan/diturunkan (guard atomik di query `UpdateEmployee`).
- Menonaktifkan karyawan menghapus sesinya; middleware juga menolak lewat join `is_active`.

### Konfigurasi (`backend/cmd/server`)
`GOOGLE_CLIENT_ID` (wajib), `OWNER_EMAIL`, `ALLOWED_ORIGINS`, `SESSION_TTL_HOURS`, `COOKIE_SECURE`, `DATABASE_URL`; `backend/.env` dimuat via godotenv saat dev. CORS `AllowCredentials` dengan origin eksplisit.

---

## Selesai: login Google di frontend (`web/`)

- Skrip resmi `https://accounts.google.com/gsi/client?hl=id` dimuat async oleh `hooks/useGoogleSignIn.ts` (tipe TypeScript lokal, tanpa library). Tombol resmi dirender di `LoginView` lewat molecule `GoogleSignInButton`.
- `api.ts`: transport ConnectRPC memakai fetch dengan `credentials: "include"`; `getMe()`, `loginWithGoogle()`, `logout()`. `uploadImage` juga mengirim cookie. Balasan 401 dari RPC memicu handler yang mengembalikan status ke belum login.
- `hooks/AuthProvider.tsx` + `hooks/useAuth.ts`: status `memuat | belum-login | ditolak | siap`; saat dibuka memanggil `GetMe` untuk memulihkan sesi dari cookie.
- `pages/RootPage.tsx` jadi gate: skeleton saat memuat, `LoginPage` saat belum login/ditolak, `PosPage` saat siap. Tanpa react-router karena baru ada satu halaman; halaman Pengaturan nanti cukup menambah satu kondisi di sini (atau router bila jumlah halaman bertambah).
- `LoginPage`/`LoginView`: nama aplikasi, tombol Google, pesan penolakan "Email belum terdaftar sebagai karyawan. Hubungi pemilik toko." + ajakan mencoba akun lain.
- Header kasir (`PosLayout` + molecule `UserMenu`): nama karyawan, email/peran, menu dropdown "Keluar". Tombol "Tambah produk" (termasuk unggah gambar) disembunyikan untuk cashier; backend tetap penegak aturan.
- `vite.config.ts`: proxy dev `/auth`, `/pos.v1.`, `/upload`, `/uploads` ke `localhost:8080` (same-origin, cookie ikut).
- `package.json` tidak menambah library; hanya komponen shadcn `dropdown-menu` (dan `skeleton` sebelumnya).

### Verifikasi
`cd web && npm run build` lulus. `npm run lint` bersih untuk kode baru; tersisa error lama `components/ui/button.tsx` dan warning file generate.

### Tes manual
1. Pastikan migrasi 000004 sudah dijalankan, backend jalan, `web/.env` berisi `VITE_GOOGLE_CLIENT_ID`, dan origin `http://localhost:5173` terdaftar di Google OAuth client.
2. `cd web && npm run dev`, buka `http://localhost:5173`.
3. Login dengan email pemilik → masuk ke halaman kasir, nama tampil di header.
4. Refresh → tetap login (sempat tampil skeleton, bukan halaman login).
5. Login dengan Gmail lain yang belum terdaftar → pesan penolakan jelas dan tombol Google tetap ada untuk akun lain.
6. Klik "Keluar" → kembali ke login; buka ulang aplikasi → tetap di login.
7. Login sebagai cashier → tombol "Tambah produk" tidak ada.
8. DevTools → Network: `/auth/google` membalas `Set-Cookie: pos_session=...; HttpOnly`; Application → Storage kosong dari token.

## Belum
- Halaman Pengaturan (butuh router atau gate tambahan).
- RPC riwayat transaksi belum ada, jadi "cashier melihat transaksi miliknya" menunggu RPC tersebut.
- Migrasi 000004 dijalankan manual (bukan otomatis).
