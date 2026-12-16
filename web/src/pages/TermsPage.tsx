import { PublicLayout } from "@/components/templates/PublicLayout";
import { useDocumentMeta } from "@/hooks/useDocumentMeta";
import { useRegistrationStatus } from "@/hooks/useRegistrationStatus";

export function TermsPage() {
  useDocumentMeta(
    "Ketentuan Layanan — POS Kasir",
    "Ketentuan layanan penggunaan aplikasi POS Kasir.",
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
              Ketentuan Layanan
            </h1>
            <p className="text-xs text-muted-foreground">
              Terakhir diperbarui: Draf — lengkapi sebelum peluncuran publik
            </p>
          </div>

          <div className="mt-6 space-y-5 text-sm leading-relaxed text-muted-foreground">
            <section className="space-y-1.5">
              <h2 className="text-base font-semibold text-foreground">
                1. Penggunaan Layanan
              </h2>
              <p>
                Dengan mendaftar atau masuk ke POS Kasir, Anda setuju
                menggunakan aplikasi untuk pencatatan penjualan dan operasional
                toko yang sah.
              </p>
            </section>

            <section className="space-y-1.5">
              <h2 className="text-base font-semibold text-foreground">
                2. Tanggung Jawab Pemilik Toko
              </h2>
              <p>
                Pemilik toko bertanggung jawab atas akun karyawan yang
                didaftarkan, keakuratan harga produk, pengaturan QRIS, dan
                pencatatan kas toko.
              </p>
            </section>

            <section className="space-y-1.5">
              <h2 className="text-base font-semibold text-foreground">
                3. Penangguhan dan Penghentian
              </h2>
              <p>
                Pengelola layanan berhak menangguhkan akses toko apabila
                ditemukan penyalahgunaan layanan atau pelanggaran ketentuan.
              </p>
            </section>

            <section className="space-y-1.5">
              <h2 className="text-base font-semibold text-foreground">
                4. Ketentuan Tambahan dan Kontak
              </h2>
              <p>
                [Lengkapi dengan hukum yang berlaku, batasan tanggung jawab, dan
                kontak resmi Anda sebelum publikasi.]
              </p>
            </section>
          </div>
        </div>
      </article>
    </PublicLayout>
  );
}
