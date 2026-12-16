import { useState } from "react";
import {
  ChevronDown,
  ChevronUp,
  Loader2,
  Printer,
  ShoppingCart,
  Tag,
  X,
} from "lucide-react";

import { Money } from "@/components/atoms/Money";
import { CartItemRow } from "@/components/molecules/CartItemRow";
import { NoticeAlert } from "@/components/molecules/NoticeAlert";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Separator } from "@/components/ui/separator";
import { Skeleton } from "@/components/ui/skeleton";
import { Switch } from "@/components/ui/switch";
import type { AvailableDiscount } from "@/gen/pos/v1/discount_pb";
import type { AppliedDiscount } from "@/hooks/useCartPreview";
import type { CartItem } from "@/lib/cart";
import { formatRupiah } from "@/lib/format";
import type { Notice } from "@/lib/pos";
import { formatPromoSummary } from "@/lib/promo";
import { cn } from "@/lib/utils";

export type CartContentProps = {
  items: CartItem[];
  subtotal: number;
  appliedDiscount: AppliedDiscount | null;
  total: number;
  isCalculating: boolean;
  isRefreshingDiscount?: boolean;
  discountError?: string | null;
  onRetryDiscount?: () => void;
  isWaitingPayment?: boolean;
  isOffline?: boolean;
  availableDiscounts: AvailableDiscount[];
  autoDiscount: AppliedDiscount | null;
  isLoadingPromos: boolean;
  isRefreshingPromos?: boolean;
  promosError: string | null;
  onRetryPromos: () => void;
  selectedDiscountId: string;
  onTogglePromo: (discountId: string, checked: boolean) => void;
  couponCode: string;
  couponError: string;
  couponNotice: string;
  stockEnabled?: boolean;
  hasOpenShift?: boolean;
  onOpenShift?: () => void;
  notice: Notice | null;
  canReprint?: boolean;
  onReprint?: () => void;
  onApplyCoupon: (code: string) => void;
  onRemoveCoupon: () => void;
  onChangeQty: (productId: string, delta: number) => void;
  onPay: () => void;
  onClear: () => void;
};

export function CartContent({
  items,
  subtotal,
  appliedDiscount,
  total,
  isCalculating,
  isRefreshingDiscount = false,
  discountError = null,
  onRetryDiscount,
  isWaitingPayment = false,
  isOffline = false,
  availableDiscounts,
  autoDiscount,
  isLoadingPromos,
  isRefreshingPromos = false,
  promosError,
  onRetryPromos,
  selectedDiscountId,
  onTogglePromo,
  couponCode,
  couponError,
  couponNotice,
  stockEnabled = false,
  hasOpenShift = true,
  onOpenShift,
  notice,
  canReprint,
  onReprint,
  onApplyCoupon,
  onRemoveCoupon,
  onChangeQty,
  onPay,
  onClear,
}: CartContentProps) {
  const [couponOpen, setCouponOpen] = useState(false);
  const [couponInput, setCouponInput] = useState("");

  const handleApply = () => {
    const clean = couponInput.trim().toUpperCase();
    if (!clean) return;
    onApplyCoupon(clean);
  };

  const showPromoSection =
    isLoadingPromos ||
    promosError !== null ||
    availableDiscounts.length > 0 ||
    autoDiscount !== null;

  return (
    <>
      <div className="min-h-0 flex-1 space-y-3 overflow-y-auto overflow-x-hidden p-4">
        {items.length === 0 ? (
          <div className="flex flex-col items-center justify-center gap-2 py-10 text-center text-muted-foreground">
            <ShoppingCart className="size-8 opacity-40" />
            <p className="text-sm">Klik produk untuk menambah.</p>
          </div>
        ) : (
          <div role="list" className="space-y-2.5">
            {items.map((item) => (
              <CartItemRow
                key={item.product.id}
                item={item}
                stockEnabled={stockEnabled}
                onChangeQty={onChangeQty}
              />
            ))}
          </div>
        )}

        {items.length > 0 && (
          <>
            <Separator />

            {isOffline ? (
              <div className="rounded-md border border-amber-500/40 bg-amber-500/10 px-2.5 py-2 text-xs text-amber-900 dark:text-amber-200">
                Mode offline: hanya pembayaran tunai yang tersedia. Promo tidak
                diterapkan.
              </div>
            ) : (
              <>
                {showPromoSection && (
                  <div className="min-h-[3rem] space-y-2">
                    <p className="flex items-center gap-1.5 text-xs font-medium text-foreground">
                      <Tag className="size-3.5 text-muted-foreground" />
                      <span>Promo tersedia</span>
                      {isRefreshingPromos && (
                        <Loader2 className="size-3.5 animate-spin text-muted-foreground motion-reduce:animate-none" />
                      )}
                    </p>

                    {autoDiscount && (
                      <div
                        className={cn(
                          "rounded-md border border-emerald-500/30 bg-emerald-500/10 px-2.5 py-1.5 text-xs text-emerald-700 transition-opacity duration-150 dark:text-emerald-300",
                          isRefreshingPromos && "opacity-70",
                        )}
                      >
                        Diskon otomatis:{" "}
                        <span className="font-medium">{autoDiscount.name}</span>{" "}
                        (-{formatRupiah(autoDiscount.amount)})
                      </div>
                    )}

                    {isLoadingPromos ? (
                      <div aria-busy="true" className="space-y-2">
                        <span className="sr-only">Memuat promo tersedia</span>
                        <Skeleton className="h-12 w-full rounded-md motion-reduce:animate-none" />
                        <Skeleton className="h-12 w-full rounded-md motion-reduce:animate-none" />
                      </div>
                    ) : promosError && availableDiscounts.length === 0 ? (
                      <div className="flex items-center justify-between gap-2 rounded-md border bg-muted/30 px-2.5 py-2 text-xs">
                        <span className="text-destructive">
                          Promo gagal dimuat
                        </span>
                        <Button
                          type="button"
                          variant="outline"
                          size="xs"
                          onClick={onRetryPromos}
                        >
                          Coba lagi
                        </Button>
                      </div>
                    ) : (
                      <div
                        className={cn(
                          "space-y-2 transition-opacity duration-150",
                          isRefreshingPromos && "opacity-70",
                        )}
                      >
                        {promosError && (
                          <div className="flex items-center justify-between gap-2 rounded-md border border-amber-500/40 bg-amber-500/10 px-2.5 py-1.5 text-[11px] text-amber-800 dark:text-amber-300">
                            <span>Promo belum diperbarui</span>
                            <button
                              type="button"
                              onClick={onRetryPromos}
                              className="font-medium underline"
                            >
                              Coba lagi
                            </button>
                          </div>
                        )}
                        {availableDiscounts.map((promo) => {
                          const active = selectedDiscountId === promo.id;
                          return (
                            <div
                              key={promo.id}
                              className={cn(
                                "flex min-w-0 items-center justify-between gap-2 rounded-md border px-2.5 py-2 text-xs transition-colors",
                                active && "border-primary bg-primary/5",
                                !promo.eligible && "bg-muted/30 opacity-60",
                              )}
                            >
                              <div className="min-w-0 flex-1 space-y-0.5">
                                <div className="flex flex-wrap items-center gap-1.5">
                                  <Tag className="size-3 shrink-0 text-muted-foreground" />
                                  <span className="truncate font-medium text-foreground">
                                    {promo.name}
                                  </span>
                                  {promo.hasQuotaLimit && (
                                    <Badge
                                      variant="outline"
                                      className="h-4 px-1.5 text-[10px]"
                                    >
                                      Sisa {promo.remainingQuota}
                                    </Badge>
                                  )}
                                </div>
                                <p className="text-[11px] text-muted-foreground">
                                  {formatPromoSummary(promo)}
                                  {promo.eligible && promo.estimatedAmount > 0
                                    ? ` · Hemat ${formatRupiah(Number(promo.estimatedAmount))}`
                                    : ""}
                                </p>
                                {!promo.eligible && promo.ineligibleReason && (
                                  <p className="text-[11px] text-amber-600 dark:text-amber-400">
                                    {promo.ineligibleReason}
                                  </p>
                                )}
                              </div>
                              <Switch
                                checked={active}
                                disabled={!promo.eligible}
                                aria-label={`Aktifkan promo ${promo.name}`}
                                onCheckedChange={(checked) =>
                                  onTogglePromo(promo.id, checked)
                                }
                              />
                            </div>
                          );
                        })}
                      </div>
                    )}

                    {selectedDiscountId && couponNotice && (
                      <p className="text-xs text-amber-600 dark:text-amber-400">
                        {couponNotice}
                      </p>
                    )}
                  </div>
                )}

                <div>
                  <button
                    type="button"
                    onClick={() => setCouponOpen((o) => !o)}
                    className="flex w-full items-center justify-between text-xs font-medium text-muted-foreground hover:text-foreground"
                  >
                    <span className="flex items-center gap-1.5">
                      <Tag className="size-3.5" />
                      Punya kode khusus?
                    </span>
                    {couponOpen ? (
                      <ChevronUp className="size-3.5" />
                    ) : (
                      <ChevronDown className="size-3.5" />
                    )}
                  </button>

                  {couponOpen && (
                    <div className="mt-2 space-y-2">
                      <div className="flex gap-2">
                        <Input
                          placeholder="Contoh: HEMAT5K"
                          value={couponInput}
                          onChange={(e) =>
                            setCouponInput(e.target.value.toUpperCase())
                          }
                          onKeyDown={(e) => {
                            if (e.key === "Enter") {
                              e.preventDefault();
                              handleApply();
                            }
                          }}
                          className="h-8 text-xs uppercase"
                        />
                        <Button
                          type="button"
                          size="sm"
                          variant="secondary"
                          onClick={handleApply}
                          disabled={!couponInput.trim()}
                        >
                          Pakai
                        </Button>
                      </div>

                      {couponCode && !couponError && (
                        <div className="flex items-center justify-between rounded-md border bg-muted/40 px-2.5 py-1 text-xs">
                          <span className="font-medium">
                            Kupon: {couponCode}
                          </span>
                          <button
                            type="button"
                            onClick={() => {
                              setCouponInput("");
                              onRemoveCoupon();
                            }}
                            aria-label="Hapus kupon"
                            className="text-muted-foreground hover:text-foreground"
                          >
                            <X className="size-3.5" />
                          </button>
                        </div>
                      )}

                      {couponError && (
                        <p className="text-xs text-destructive">
                          {couponError}
                        </p>
                      )}
                      {couponCode && couponNotice && (
                        <p className="text-xs text-amber-600">{couponNotice}</p>
                      )}
                    </div>
                  )}
                </div>
              </>
            )}
          </>
        )}
      </div>

      <div className="flex shrink-0 flex-col gap-2.5 border-t bg-card p-4">
        <div className="w-full space-y-1.5 text-sm">
          {appliedDiscount && !appliedDiscount.couponCode && (
            <Badge
              variant="secondary"
              className="bg-emerald-500/15 text-emerald-700 dark:text-emerald-300"
            >
              Diskon: {appliedDiscount.name}
            </Badge>
          )}

          <div className="flex min-h-[1.25rem] items-center justify-between text-muted-foreground">
            <span>Subtotal</span>
            <span
              className={cn(
                "tabular-nums transition-opacity duration-150",
                isRefreshingDiscount && "opacity-70",
              )}
            >
              <Money value={subtotal} />
            </span>
          </div>

          {isCalculating ? (
            <div className="flex min-h-[1.25rem] items-center justify-between">
              <span className="text-muted-foreground">Diskon</span>
              <Skeleton className="h-4 w-20 motion-reduce:animate-none" />
            </div>
          ) : (
            (appliedDiscount || isRefreshingDiscount || discountError) && (
              <div className="min-h-[1.25rem] space-y-1">
                {appliedDiscount && (
                  <div className="flex items-center justify-between gap-2 text-emerald-600 dark:text-emerald-400">
                    <span className="flex min-w-0 items-center gap-1.5 truncate pr-2">
                      <span className="truncate">
                        Diskon ({appliedDiscount.name})
                      </span>
                      {isRefreshingDiscount && (
                        <Loader2 className="size-3.5 shrink-0 animate-spin motion-reduce:animate-none" />
                      )}
                    </span>
                    <span
                      className={cn(
                        "shrink-0 tabular-nums transition-opacity duration-150",
                        isRefreshingDiscount && "opacity-70",
                      )}
                    >
                      -{formatRupiah(appliedDiscount.amount)}
                    </span>
                  </div>
                )}
                {!appliedDiscount && isRefreshingDiscount && (
                  <div className="flex items-center gap-1.5 text-xs text-muted-foreground">
                    <span>Diskon</span>
                    <Loader2 className="size-3.5 animate-spin motion-reduce:animate-none" />
                  </div>
                )}
                {discountError && (
                  <div className="flex items-center justify-between gap-2 text-xs text-amber-700 dark:text-amber-400">
                    <span>{discountError}</span>
                    {onRetryDiscount && (
                      <button
                        type="button"
                        onClick={onRetryDiscount}
                        className="font-medium underline"
                      >
                        Coba lagi
                      </button>
                    )}
                  </div>
                )}
              </div>
            )
          )}

          <div
            aria-live="polite"
            className="flex min-h-[1.75rem] items-center justify-between pt-1 text-xl font-bold tabular-nums"
          >
            <span>Total</span>
            {isCalculating ? (
              <Skeleton className="h-6 w-24 motion-reduce:animate-none" />
            ) : (
              <span
                className={cn(
                  "min-w-[5rem] text-right tabular-nums transition-opacity duration-150",
                  isRefreshingDiscount && "opacity-70",
                )}
              >
                <Money value={total} />
              </span>
            )}
          </div>
        </div>

        {!hasOpenShift && (
          <div className="flex w-full items-center justify-between gap-2 rounded-md border border-amber-500/40 bg-amber-500/10 px-3 py-2 text-xs text-amber-900 dark:text-amber-200">
            <span className="min-w-0 flex-1">
              Buka kasir dulu untuk transaksi.
            </span>
            {onOpenShift ? (
              <Button
                type="button"
                size="xs"
                variant="outline"
                onClick={onOpenShift}
                className="shrink-0"
              >
                Buka Kasir
              </Button>
            ) : null}
          </div>
        )}

        <Button
          type="button"
          className="h-12 w-full"
          disabled={items.length === 0 || !hasOpenShift || isWaitingPayment}
          onClick={onPay}
        >
          {isWaitingPayment && (
            <Loader2 className="size-4 animate-spin motion-reduce:animate-none" />
          )}
          {isWaitingPayment ? "Menghitung…" : "Bayar"}
        </Button>

        <Button
          type="button"
          className="w-full"
          variant="ghost"
          disabled={items.length === 0}
          onClick={onClear}
        >
          Kosongkan
        </Button>

        {notice && notice.type === "error" && <NoticeAlert notice={notice} />}
        {canReprint && onReprint && (
          <Button
            type="button"
            variant="outline"
            size="sm"
            className="w-full"
            onClick={onReprint}
          >
            <Printer className="size-3.5" />
            Cetak ulang struk terakhir
          </Button>
        )}
      </div>
    </>
  );
}
