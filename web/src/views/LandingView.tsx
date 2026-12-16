import { Link } from "react-router-dom";

import { PosPreviewSnippet } from "@/components/organisms/PosPreviewSnippet";
import { PublicLayout } from "@/components/templates/PublicLayout";
import { buttonVariants } from "@/components/ui/button";
import { cn } from "@/lib/utils";

type LandingViewProps = {
  registrationOpen: boolean;
  isCheckingRegistration?: boolean;
};

const CAPABILITIES = [
  {
    title: "Kasir tunai dan QRIS dinamis",
    detail:
      "Hitung kembalian tunai dengan tombol nominal cepat, atau buat QRIS sesuai nominal belanja dari QRIS statis toko Anda.",
  },
  {
    title: "Tetap jalan saat internet putus",
    detail:
      "Transaksi tunai tersimpan di perangkat saat offline dengan struk sementara, lalu otomatis tersinkron saat internet kembali.",
  },
  {
    title: "Produk, stok, dan diskon",
    detail:
      "Kelola kategori produk, potongan stok otomatis per transaksi, serta promo otomatis atau kode kupon.",
  },
  {
    title: "Shift kasir dan rekonsiliasi laci",
    detail:
      "Catat modal awal, kas masuk dan keluar, lalu hitung selisih uang fisik saat kasir tutup.",
  },
  {
    title: "Pantau penjualan langsung",
    detail:
      "Pemilik melihat transaksi yang baru masuk secara langsung beserta ringkasan omzet hari ini.",
  },
  {
    title: "Riwayat, pembatalan, dan laporan",
    detail:
      "Cetak ulang struk thermal 58mm atau PDF, batalkan transaksi dengan catatan alasan, dan ekspor laporan ke Excel atau PDF.",
  },
  {
    title: "Banyak toko, data terpisah",
    detail:
      "Setiap toko punya produk, stok, dan laporan sendiri. Karyawan cukup masuk dengan akun Google yang didaftarkan pemilik.",
  },
];

const STEPS = [
  {
    num: "1",
    title: "Masuk dengan akun Google",
    detail: "Tidak perlu membuat kata sandi baru.",
  },
  {
    num: "2",
    title: "Isi nama toko dan nama pemilik",
    detail: "Toko baru disiapkan langsung dengan 3 kategori awal.",
  },
  {
    num: "3",
    title: "Tambah produk dan mulai jualan",
    detail: "Tambahkan produk di menu Produk, lalu buka kasir.",
  },
];

const FAQS = [
  {
    q: "Apakah kasir tetap bisa dipakai saat internet mati?",
    a: "Bisa untuk pembayaran tunai. Transaksi disimpan di perangkat dan otomatis dikirim ke server begitu koneksi kembali. Pembayaran QRIS dan sinkronisasi laporan tetap membutuhkan internet.",
  },
  {
    q: "Apakah data toko saya bisa dilihat toko lain?",
    a: "Tidak. Semua data produk, transaksi, stok, karyawan, dan laporan dipisahkan per toko di sisi server berdasarkan sesi akun yang masuk.",
  },
  {
    q: "Bagaimana cara karyawan masuk ke kasir?",
    a: "Pemilik mendaftarkan email Google karyawan di menu Karyawan. Setelah itu karyawan tinggal masuk di halaman Masuk dengan akun Google tersebut tanpa mendaftar toko baru.",
  },
  {
    q: "Bagaimana cara kerja pembayaran QRIS?",
    a: "Pemilik mengunggah gambar QRIS statis milik toko sekali di Pengaturan. Saat transaksi, sistem mengubahnya menjadi QRIS dinamis sesuai total belanja dan kasir menandai lunas setelah dana masuk.",
  },
  {
    q: "Siapa saja yang bisa melihat laporan dan pengaturan toko?",
    a: "Hanya akun dengan peran Pemilik. Akun karyawan hanya dapat mengakses kasir dan riwayat transaksi sesuai izin yang ditetapkan.",
  },
];

export function LandingView({
  registrationOpen,
  isCheckingRegistration = false,
}: LandingViewProps) {
  return (
    <PublicLayout
      registrationOpen={registrationOpen}
      isCheckingRegistration={isCheckingRegistration}
    >
      {/* Hero asimetris */}
      <section className="border-b border-border bg-surface">
        <div className="mx-auto grid max-w-5xl gap-8 px-4 py-12 sm:px-6 lg:grid-cols-[1.15fr_0.85fr] lg:items-center lg:gap-12 lg:py-16">
          <div className="space-y-5">
            <h1 className="text-3xl font-semibold tracking-tight text-foreground sm:text-4xl">
              Kasir tunai dan QRIS yang tetap jalan saat internet putus.
            </h1>
            <p className="max-w-xl text-base leading-relaxed text-muted-foreground">
              Catat penjualan harian, kelola stok dan shift kasir, pantau
              transaksi secara langsung, lalu ekspor laporan toko ke Excel atau
              PDF.
            </p>

            <div className="flex flex-wrap items-center gap-3 pt-1">
              {!isCheckingRegistration && registrationOpen ? (
                <>
                  <Link
                    to="/daftar"
                    className={cn(buttonVariants(), "min-h-11 px-5")}
                  >
                    Daftar toko
                  </Link>
                  <Link
                    to="/masuk"
                    className={cn(
                      buttonVariants({ variant: "outline" }),
                      "min-h-11 px-5",
                    )}
                  >
                    Masuk
                  </Link>
                </>
              ) : (
                <>
                  <Link
                    to="/masuk"
                    className={cn(buttonVariants(), "min-h-11 px-5")}
                  >
                    Masuk
                  </Link>
                  {!isCheckingRegistration && (
                    <p className="text-sm text-muted-foreground">
                      Pendaftaran toko baru belum dibuka.
                    </p>
                  )}
                </>
              )}
            </div>
          </div>

          <PosPreviewSnippet />
        </div>
      </section>

      {/* Yang bisa dilakukan — daftar baris teks biasa, bukan kartu */}
      <section className="mx-auto max-w-5xl px-4 py-12 sm:px-6">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">
          Yang bisa dilakukan
        </h2>
        <ul className="mt-6 divide-y divide-border border-y border-border">
          {CAPABILITIES.map((item) => (
            <li
              key={item.title}
              className="grid gap-1 py-4 sm:grid-cols-[240px_1fr] sm:gap-6"
            >
              <span className="text-sm font-semibold text-foreground">
                {item.title}
              </span>
              <span className="text-sm leading-relaxed text-muted-foreground">
                {item.detail}
              </span>
            </li>
          ))}
        </ul>
      </section>

      {/* Cara mulai */}
      <section className="border-y border-border bg-surface">
        <div className="mx-auto max-w-5xl px-4 py-12 sm:px-6">
          <h2 className="text-xl font-semibold tracking-tight text-foreground">
            Cara mulai
          </h2>
          <ol className="mt-6 grid gap-6 sm:grid-cols-3">
            {STEPS.map((step) => (
              <li key={step.num} className="space-y-1.5">
                <p className="text-xs font-semibold uppercase tracking-wide text-primary">
                  Langkah {step.num}
                </p>
                <p className="text-base font-semibold text-foreground">
                  {step.title}
                </p>
                <p className="text-sm leading-relaxed text-muted-foreground">
                  {step.detail}
                </p>
              </li>
            ))}
          </ol>
          <p className="mt-6 border-t border-border pt-4 text-sm text-muted-foreground">
            Karyawan tidak perlu mendaftar toko. Pemilik memasukkan email Google
            karyawan di menu Karyawan, lalu karyawan langsung masuk melalui
            halaman{" "}
            <Link
              to="/masuk"
              className="font-medium text-foreground underline underline-offset-4 hover:text-primary focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
            >
              Masuk
            </Link>
            .
          </p>
        </div>
      </section>

      {/* Pertanyaan umum */}
      <section className="mx-auto max-w-5xl px-4 py-12 sm:px-6">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">
          Pertanyaan umum
        </h2>
        <dl className="mt-6 divide-y divide-border border-y border-border">
          {FAQS.map((item) => (
            <div key={item.q} className="space-y-1.5 py-4">
              <dt className="text-sm font-semibold text-foreground">
                {item.q}
              </dt>
              <dd className="max-w-3xl text-sm leading-relaxed text-muted-foreground">
                {item.a}
              </dd>
            </div>
          ))}
        </dl>
      </section>
    </PublicLayout>
  );
}
