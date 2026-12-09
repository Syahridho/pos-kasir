import type { ReactNode } from "react";

import {
  Card,
  CardAction,
  CardContent,
  CardHeader,
  CardTitle,
} from "@/components/ui/card";
import type { Product } from "@/gen/pos/v1/product_pb";

export type ProductCardItem = {
  product: Product;
  /** Alamat gambar absolut, atau null untuk placeholder. */
  imageSrc: string | null;
};

type ProductCatalogProps = {
  /** Aksi di header, misalnya tombol tambah produk. */
  action?: ReactNode;
  /** Filter kategori di bawah judul, di atas daftar produk. */
  filter?: ReactNode;
  /** Daftar sedang dimuat. */
  busy?: boolean;
  children: ReactNode;
};

export function ProductCatalog({
  action,
  filter,
  busy,
  children,
}: ProductCatalogProps) {
  return (
    <Card>
      <CardHeader>
        <CardTitle>Produk</CardTitle>
        {action && <CardAction>{action}</CardAction>}
      </CardHeader>
      <CardContent aria-busy={busy ? true : undefined} className="space-y-4">
        {filter}
        {children}
      </CardContent>
    </Card>
  );
}
