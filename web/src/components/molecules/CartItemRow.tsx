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
    <div className="flex items-center gap-2">
      <div className="min-w-0 flex-1">
        <div className="truncate text-sm font-medium">{product.name}</div>
        <div className="text-xs text-muted-foreground">
          <Money value={product.price} />
        </div>
      </div>
      <Button
        size="icon"
        variant="outline"
        className="size-7"
        onClick={() => onChangeQty(product.id, -1)}
      >
        {qty === 1 ? (
          <Trash2 className="size-3.5" />
        ) : (
          <Minus className="size-3.5" />
        )}
      </Button>
      <span className="w-6 text-center text-sm">{qty}</span>
      <Button
        size="icon"
        variant="outline"
        className="size-7"
        disabled={maxReached}
        onClick={() => onChangeQty(product.id, 1)}
      >
        <Plus className="size-3.5" />
      </Button>
      <div className="w-24 text-right text-sm">
        <Money value={Number(product.price) * qty} />
      </div>
    </div>
  );
}
