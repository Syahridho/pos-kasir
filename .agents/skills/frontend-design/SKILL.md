---
name: frontend-design
description: Panduan desain tampilan untuk frontend pos-kasir (React + TypeScript + Vite). Pakai saat membuat atau mengubah halaman, komponen, layout, warna, tipografi, atau teks antarmuka, misalnya layar kasir, daftar produk, keranjang, pembayaran, riwayat, dan laporan.
---

# Frontend Design: pos-kasir

Letakkan file ini di `.agents/skills/frontend-design/SKILL.md`.

## Konteks pemakai

Aplikasi ini dipakai **kasir toko** berjam-jam, sering di tablet atau layar sentuh, kadang dengan barcode scanner, dalam keadaan antrean ramai. Desain yang bagus di sini artinya **cepat dibaca, cepat ditekan, sulit salah**, bukan paling mencolok.

## Prinsip utama

1. **Kecepatan di atas hiasan.** Aksi yang paling sering (tambah item, bayar) harus bisa dicapai dalam satu atau dua ketukan.
2. **Satu hal jadi pusat perhatian.** Di layar kasir, pusatnya adalah total belanja dan tombol bayar. Semua yang lain tenang.
3. **Struktur adalah informasi.** Garis, kotak, dan label hanya dipakai kalau menjelaskan sesuatu. Jangan dekorasi.
4. **Ciri umum desain buatan AI yang dihindari:** semua konten dipecah jadi kartu identik dengan radius dan bayangan sama, gradien sebagai hiasan, label huruf besar di atas setiap judul, penomoran 01/02/03 untuk konten yang bukan urutan, animasi masuk di setiap bagian.

## Aturan khusus aplikasi kasir

### Layout

- Layar kasir memakai dua area: **daftar/pencarian produk** di kiri, **keranjang dan total** di kanan. Total dan tombol bayar selalu terlihat tanpa scroll.
- Navigasi utama sempit dan tetap (kasir, riwayat, produk, laporan). Jangan menyembunyikannya dalam menu hamburger di layar tablet.
- Responsif sampai lebar tablet (768px) sebagai prioritas, lalu desktop. Ponsel cukup berfungsi.

### Target sentuh dan input

- Tombol dan item yang bisa diketuk minimal **44×44px**, jarak antar tombol cukup agar tidak salah tekan.
- Field pencarian/barcode otomatis fokus saat halaman kasir dibuka dan setelah item ditambahkan, supaya scanner langsung bisa dipakai.
- Sediakan pintasan keyboard untuk aksi utama (misalnya `Enter` tambah item, `F2` bayar) dan tampilkan petunjuknya.
- Aksi destruktif (hapus item, batalkan transaksi) butuh konfirmasi atau tombol urungkan.

### Angka dan uang

- Format rupiah dengan `Intl.NumberFormat('id-ID', { style: 'currency', currency: 'IDR', maximumFractionDigits: 0 })`.
- Pakai angka sejajar (`font-variant-numeric: tabular-nums`) di tabel, keranjang, dan total supaya kolom rapi.
- Nilai uang dari backend adalah integer (satuan terkecil). Format hanya di lapisan tampilan, jangan hitung dengan float.
- Total, kembalian, dan sisa tagihan ditampilkan besar dan jelas, dengan kontras tinggi.

### Status dan umpan balik

- Setiap layar punya tiga keadaan yang dirancang: **memuat**, **kosong**, **gagal**.
- Kosong = ajakan bertindak ("Belum ada item. Scan barcode atau pilih produk."), bukan layar putih.
- Gagal = jelaskan apa yang salah dan apa yang bisa dilakukan. Tanpa kata maaf berlebihan, tanpa pesan samar.
- Stok menipis, stok habis, dan pembayaran kurang punya penanda yang tidak hanya bergantung pada warna (tambahkan ikon atau teks).

## Tipografi dan warna

- Satu keluarga huruf sans-serif yang mudah dibaca di ukuran kecil dan punya angka jelas. Boleh dua keluarga kalau perannya benar-benar berbeda. Pilih dengan sengaja, bukan font bawaan sistem karena malas.
- Skala ukuran yang konsisten (misal 14 / 16 / 20 / 28 / 40px). Ukuran 40px ke atas dipakai khusus untuk total belanja.
- Palet kecil: 4 sampai 6 warna bernama dalam variabel CSS: latar, permukaan, teks, aksen utama (aksi), serta warna untuk berhasil, peringatan, dan bahaya. Aksen utama dipakai hemat, terutama untuk tombol bayar.
- Pastikan kontras teks minimal WCAG AA. Sediakan tema terang; tema gelap opsional.

## Teks antarmuka (Bahasa Indonesia)

- Bahasa sehari-hari yang jelas, kalimat huruf kecil biasa (sentence case), kata kerja aktif.
- Tombol menyebut hasilnya: "Bayar", "Simpan produk", "Batalkan transaksi", bukan "Submit" atau "OK".
- Istilah konsisten di seluruh alur: kalau tombolnya "Bayar", notifikasinya "Pembayaran berhasil".
- Gunakan istilah kasir, bukan istilah teknis: "stok", "harga satuan", "kembalian", bukan "inventory" atau "payload".

## Implementasi (React + TypeScript + Vite)

- Pakai komponen fungsional, tipe eksplisit, hindari `any`.
- Warna, jarak, dan ukuran huruf didefinisikan sekali sebagai **CSS variables** (di `index.css` atau file token), lalu dipakai ulang. Jangan hardcode nilai warna di komponen.
- Jangan menambah library UI atau ikon besar tanpa alasan. Cek dulu apa yang sudah ada di `package.json` dan pakai itu.
- Panggilan API lewat `web/src/api.ts`, bukan di dalam komponen tampilan.
- Hati-hati dengan spesifisitas CSS agar kelas tidak saling menimpa, terutama padding dan margin antar bagian.
- Animasi hanya untuk menjawab aksi pengguna (item masuk keranjang, panel terbuka) dan hormati `prefers-reduced-motion`. Tanpa animasi dekoratif.
- Fokus keyboard harus terlihat jelas. Elemen interaktif memakai tag yang benar (`button`, `a`, `label`).

## Proses kerja

1. **Rencana singkat dulu.** Tulis token desain: palet (4–6 warna bernama + hex), tipografi, sketsa layout dengan ASCII, dan satu kalimat prinsip. Tunjukkan ke pengguna sebelum membangun halaman besar.
2. **Uji rencana.** Kalau rencana terasa seperti template umum yang bisa dipakai untuk aplikasi apa saja, ubah bagian itu agar sesuai dunia toko dan kasir.
3. **Bangun** per halaman atau komponen kecil, lalu pastikan `npm run build` sukses.
4. **Kritik hasilnya sendiri:** apakah total dan tombol bayar paling menonjol? Apakah bisa dipakai hanya dengan sentuhan dan scanner? Apakah ada dekorasi yang bisa dibuang? Buang satu aksesori sebelum selesai.

## Checklist akhir

- [ ] Tombol utama terlihat dan berukuran ≥ 44px
- [ ] Uang diformat rupiah dan angka sejajar
- [ ] Ada tampilan memuat, kosong, dan gagal
- [ ] Kontras teks cukup, fokus keyboard terlihat
- [ ] Warna dan ukuran memakai variabel, bukan nilai langsung
- [ ] Teks antarmuka konsisten dan berbahasa Indonesia
- [ ] `npm run build` sukses
