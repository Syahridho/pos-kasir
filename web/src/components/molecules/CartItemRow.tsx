import { Minus, Plus, Trash2 } from "lucide-react";

import { Money } from "@/components/atoms/Money";
import { Button } from "@/components/ui/button";
import type { CartItem } from "@/lib/cart";

type CartItemRowProps = {
  item: CartItem;
  stockEnabled?: boolean;
  onChangeQty: (productId: string, delta: number) => void;
};

export function CartItemRow({
  item,
  stockEnabled = false,
  onChangeQty,
}: CartItemRowProps) {
  const { product, qty } = item;
  const maxReached =
    stockEnabled && product.trackStock && qty >= product.stockQuantity;

  return (
    <div role="listitem" className="flex min-w-0 items-center gap-1.5">
      <div className="min-w-0 flex-1">
        <div className="truncate text-sm font-medium">{product.name}</div>
        <div className="text-xs text-muted-foreground tabular-nums">
          <Money value={product.price} />
        </div>
      </div>
      <Button
        type="button"
        size="icon"
        variant="outline"
        aria-label={`Kurangi ${product.name}`}
        className="size-9 shrink-0"
        onClick={() => onChangeQty(product.id, -1)}
      >
        {qty === 1 ? (
          <Trash2 className="size-3.5" />
        ) : (
          <Minus className="size-3.5" />
        )}
      </Button>
      <span className="w-6 shrink-0 text-center text-sm tabular-nums">
        {qty}
      </span>
      <Button
        type="button"
        size="icon"
        variant="outline"
        aria-label={`Tambah ${product.name}`}
        className="size-9 shrink-0"
        disabled={maxReached}
        onClick={() => onChangeQty(product.id, 1)}
      >
        <Plus className="size-3.5" />
      </Button>
      <div className="min-w-[4.75rem] shrink-0 text-right text-sm tabular-nums">
        <Money value={Number(product.price) * qty} />
      </div>
    </div>
  );
}
