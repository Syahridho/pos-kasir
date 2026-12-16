import { PublicLayout } from "@/components/templates/PublicLayout";
import { useDocumentMeta } from "@/hooks/useDocumentMeta";
import { useRegistrationStatus } from "@/hooks/useRegistrationStatus";

export function PrivacyPage() {
  useDocumentMeta(
    "Kebijakan Privasi — POS Kasir",
    "Kebijakan privasi penggunaan aplikasi POS Kasir.",
  );
  const { registrationOpen, isCheckingRegistration } = useRegistrationStatus();

  return (
    <PublicLayout
      registrationOpen={registrationOpen}
      isCheckingRegistration={isCheckingRegistration}
    >
      <article className="mx-auto max-w-3xl px-4 py-10 sm:px-6 sm:py-12">
        <div className="rounded-[var(--radius-lg)] border border-border bg-surface p-6 sm:p-8">
          <div className="space-y-1 border-b border-border pb-4">
            <h1 className="text-2xl font-semibold tracking-tight text-foreground">
              Kebijakan Privasi
            </h1>
            <p className="text-xs text-muted-foreground">
              Terakhir diperbarui: Draf — lengkapi sebelum peluncuran publik
            </p>
          </div>

          <div className="mt-6 space-y-5 text-sm leading-relaxed text-muted-foreground">
            <section className="space-y-1.5">
              <h2 className="text-base font-semibold text-foreground">
                1. Data yang Dikumpulkan
              </h2>
              <p>
                Aplikasi POS Kasir menggunakan informasi akun Google Anda (nama,
                alamat email, dan foto profil) untuk autentikasi, serta
                menyimpan data operasional toko seperti produk, transaksi, shift
                kasir, dan daftar karyawan.
              </p>
            </section>

            <section className="space-y-1.5">
              <h2 className="text-base font-semibold text-foreground">
                2. Penggunaan dan Isolasi Data
              </h2>
              <p>
                Data digunakan untuk mengoperasikan kasir, memisahkan data antar
                toko, dan menyajikan laporan bagi pemilik toko yang berwenang.
              </p>
            </section>

            <section className="space-y-1.5">
              <h2 className="text-base font-semibold text-foreground">
                3. Penyimpanan, Retensi, dan Penghapusan Data
              </h2>
              <p>
                [Lengkapi lama retensi data dan prosedur permintaan penghapusan
                data toko Anda sebelum publikasi.]
              </p>
            </section>

            <section className="space-y-1.5">
              <h2 className="text-base font-semibold text-foreground">
                4. Kontak Dukungan
              </h2>
              <p>
                [Lengkapi dengan nama pengelola, alamat, dan email dukungan
                resmi Anda.]
              </p>
            </section>
          </div>
        </div>
      </article>
    </PublicLayout>
  );
}
