import type { ReactNode } from "react";

type PosLayoutProps = {
  /** Kolom utama: katalog produk (atau konten satu kolom lainnya). */
  products?: ReactNode;
  /** Panel kanan: keranjang belanja (hanya tampil pada layar >= md). */
  cart?: ReactNode;
  /** Konten satu kolom untuk halaman non-kasir (mis. manajemen karyawan). */
  children?: ReactNode;
};

export function PosLayout({ products, cart, children }: PosLayoutProps) {
  return (
    <div className="px-3 py-4 sm:px-6 sm:py-6 lg:px-8">
      {cart ? (
        <div className="mx-auto grid min-w-0 max-w-[1200px] grid-cols-1 items-start gap-4 md:grid-cols-[minmax(0,1fr)_320px] lg:grid-cols-[minmax(0,1fr)_380px] lg:gap-6">
          <div className="min-w-0">{products}</div>
          <div className="min-w-0">{cart}</div>
        </div>
      ) : (
        <div className="mx-auto min-w-0 max-w-[1200px] space-y-6">
          {children ?? products}
        </div>
      )}
    </div>
  );
}
