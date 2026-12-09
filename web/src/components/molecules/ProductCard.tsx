import { Money } from "@/components/atoms/Money";
import { ProductImage } from "@/components/atoms/ProductImage";
import { Badge } from "@/components/ui/badge";
import type { Product } from "@/gen/pos/v1/product_pb";
import { stockStatusOf } from "@/lib/stock";
import { cn } from "@/lib/utils";

type ProductCardProps = {
  product: Product;
  /** Alamat gambar absolut, atau null untuk placeholder. */
  imageSrc: string | null;
  stockEnabled?: boolean;
  onSelect: (product: Product) => void;
};

export function ProductCard({
  product,
  imageSrc,
  stockEnabled = true,
  onSelect,
}: ProductCardProps) {
  const status = stockEnabled ? stockStatusOf(product) : "untracked";
  const disabled = status === "out";

  return (
    <button
      type="button"
      disabled={disabled}
      onClick={() => onSelect(product)}
      className={cn(
        "rounded-lg border bg-card p-3 text-left shadow-sm transition",
        disabled
          ? "cursor-not-allowed opacity-55"
          : "hover:border-primary hover:shadow-md active:scale-95",
      )}
    >
      <ProductImage src={imageSrc} alt={product.name} />
      <div className="font-medium leading-tight">{product.name}</div>
      <div className="mt-1 flex items-center justify-between gap-1 text-sm text-muted-foreground">
        <Money value={product.price} />
        {status === "out" && (
          <Badge variant="destructive" className="text-[10px]">
            Habis
          </Badge>
        )}
        {status === "low" && (
          <Badge
            variant="secondary"
            className="bg-amber-500/15 text-[10px] text-amber-700 dark:text-amber-300"
          >
            Menipis ({product.stockQuantity})
          </Badge>
        )}
        {status === "ok" && (
          <Badge variant="outline" className="text-[10px]">
            Stok: {product.stockQuantity}
          </Badge>
        )}
      </div>
    </button>
  );
}
