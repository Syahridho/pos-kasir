import { ProductCard } from "@/components/molecules/ProductCard";
import type { ProductCardItem } from "@/components/organisms/ProductCatalog";
import type { Product } from "@/gen/pos/v1/product_pb";

type ProductGridProps = {
  items: ProductCardItem[];
  stockEnabled?: boolean;
  onSelect: (product: Product) => void;
};

export function ProductGrid({
  items,
  stockEnabled = true,
  onSelect,
}: ProductGridProps) {
  if (items.length === 0) {
    return (
      <p className="text-sm text-muted-foreground">
        Belum ada produk. Klik Tambah produk untuk memulai.
      </p>
    );
  }

  return (
    <div className="grid grid-cols-2 gap-3 sm:grid-cols-3 lg:grid-cols-3 xl:grid-cols-4">
      {items.map(({ product, imageSrc }) => (
        <ProductCard
          key={product.id}
          product={product}
          imageSrc={imageSrc}
          stockEnabled={stockEnabled}
          onSelect={onSelect}
        />
      ))}
    </div>
  );
}
