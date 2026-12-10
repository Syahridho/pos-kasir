import type { ReactNode } from "react";

type PosLayoutProps = {
  /** Kolom kiri: katalog produk. */
  products?: ReactNode;
  /** Kolom kanan: keranjang. */
  cart?: ReactNode;
  /** Konten satu kolom untuk halaman non-kasir (mis. manajemen karyawan). */
  children?: ReactNode;
};

export function PosLayout({ products, cart, children }: PosLayoutProps) {
  return (
    <div className="px-4 py-6 sm:px-6 lg:px-8">
      {children ? (
        <div className="mx-auto max-w-[1200px] space-y-6">{children}</div>
      ) : (
        <div className="mx-auto flex max-w-[1200px] flex-col gap-6 portrait:flex-col landscape:lg:grid landscape:lg:grid-cols-[1fr_380px]">
          <div className="space-y-6">{products}</div>
          {cart}
        </div>
      )}
    </div>
  );
}
