import { ShoppingCart } from "lucide-react";

import { CartBadge } from "@/components/atoms/CartBadge";
import {
  CartContent,
  type CartContentProps,
} from "@/components/organisms/CartContent";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";

type CartPanelProps = CartContentProps & {
  variant?: "modal" | "panel";
  open?: boolean;
  onOpenChange?: (open: boolean) => void;
  getReturnFocus?: () => HTMLElement | null;
  totalQty?: number;
  badgePopKey?: number;
  badgeAnimating?: boolean;
};

export function CartPanel({
  variant = "modal",
  open = false,
  onOpenChange,
  getReturnFocus,
  totalQty = 0,
  badgePopKey = 0,
  badgeAnimating = false,
  ...contentProps
}: CartPanelProps) {
  if (variant === "panel") {
    return (
      <aside
        aria-label="Keranjang belanja"
        className="sticky top-[calc(var(--header-h,4rem)+1rem)] self-start"
      >
        <div className="flex max-h-[calc(100dvh-var(--header-h,4rem)-2rem)] flex-col overflow-hidden rounded-xl border bg-card">
          <div className="flex shrink-0 items-center justify-between gap-2 border-b p-4">
            <div className="flex min-w-0 items-center gap-2">
              <ShoppingCart className="size-5 shrink-0" />
              <h2 className="truncate text-base font-semibold text-foreground">
                Keranjang
              </h2>
            </div>
            <CartBadge
              totalQty={totalQty}
              popKey={badgePopKey}
              animating={badgeAnimating}
            />
          </div>
          <CartContent {...contentProps} />
        </div>
      </aside>
    );
  }

  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogContent
        finalFocus={getReturnFocus}
        className="flex max-h-[85dvh] w-[calc(100%-1rem)] max-w-[calc(100%-1rem)] flex-col gap-0 overflow-hidden p-0 sm:max-w-lg"
      >
        <DialogHeader className="shrink-0 border-b px-4 py-3.5">
          <DialogTitle className="flex items-center gap-2">
            <ShoppingCart className="size-5 shrink-0" />
            <span>Keranjang</span>
            <CartBadge
              totalQty={totalQty}
              popKey={badgePopKey}
              animating={badgeAnimating}
            />
          </DialogTitle>
          <DialogDescription className="sr-only">
            Daftar item di keranjang belanja beserta promo dan total pembayaran.
          </DialogDescription>
        </DialogHeader>
        <CartContent {...contentProps} />
      </DialogContent>
    </Dialog>
  );
}
