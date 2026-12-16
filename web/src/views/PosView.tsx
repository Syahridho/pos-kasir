import { useEffect, useRef, useState } from "react";
import { Printer, ShoppingCart } from "lucide-react";

import { CartBadge } from "@/components/atoms/CartBadge";
import { NoticeAlert } from "@/components/molecules/NoticeAlert";
import { CartPanel } from "@/components/organisms/CartPanel";
import { PaymentMethodDialog } from "@/components/organisms/PaymentMethodDialog";
import type { PrintReceiptProps } from "@/components/organisms/PrintReceiptSection";
import {
  ProductCatalog,
  type ProductCardItem,
} from "@/components/organisms/ProductCatalog";
import {
  CashMovementDialog,
  CloseShiftDialog,
  OpenShiftDialog,
} from "@/components/organisms/ShiftDialogs";
import { ProductCategoryFilter } from "@/components/molecules/ProductCategoryFilter";
import { ProductGrid } from "@/components/organisms/ProductGrid";
import { ProductGridSkeleton } from "@/components/organisms/ProductGridSkeleton";
import { PosLayout } from "@/components/templates/PosLayout";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import type { AvailableDiscount } from "@/gen/pos/v1/discount_pb";
import type { Product, ProductCategory } from "@/gen/pos/v1/product_pb";
import type { AppliedDiscount } from "@/hooks/useCartPreview";
import type { DynamicQrisSession } from "@/hooks/useCheckout";
import { useMediaQuery } from "@/hooks/useMediaQuery";
import type { ShiftData, ShiftSummaryData } from "@/hooks/useShift";
import type { CartItem } from "@/lib/cart";
import { formatRupiah } from "@/lib/format";
import type { Notice } from "@/lib/pos";
import type { ReceiptData } from "@/lib/receiptEscPos";
import { cn } from "@/lib/utils";

type PosViewProps = {
  isOffline: boolean;
  staleProductsWarning: string | null;
  onOpenProducts?: () => void;
  showOnboarding?: boolean;
  onDismissOnboarding?: () => void;
  onOpenStoreSettings?: () => void;
  onOpenEmployees?: () => void;
  stockFeatureEnabled: boolean;
  canManageProducts: boolean;
  shift: ShiftData | null;
  shiftSummary: ShiftSummaryData | null;
  hasOpenShift: boolean;
  isShiftLoading: boolean;
  isShiftMutating: boolean;
  openShiftDialogOpen: boolean;
  cashMovementDialogOpen: boolean;
  closeShiftDialogOpen: boolean;
  onOpenShiftDialogChange: (open: boolean) => void;
  onCashMovementDialogChange: (open: boolean) => void;
  onCloseShiftDialogChange: (open: boolean) => void;
  onOpenShiftSubmit: (openingCash: number, note: string) => Promise<void>;
  onCashMovementSubmit: (
    type: "in" | "out",
    amount: number,
    reason: string,
  ) => Promise<void>;
  onCloseShiftConfirm: (closingCash: number, note: string) => Promise<void>;
  products: ProductCardItem[];
  categories: ProductCategory[];
  activeCategory: string;
  totalProductsCount: number;
  countsByCategory: Map<string, number>;
  onSelectCategory: (categoryId: string) => void;
  isLoading: boolean;
  loadError: string | null;
  onRetryLoad: () => void;
  onSelectProduct: (product: Product) => void;

  cart: CartItem[];
  subtotal: number;
  appliedDiscount: AppliedDiscount | null;
  total: number;
  isCalculatingDiscount: boolean;
  isRefreshingDiscount?: boolean;
  discountError?: string | null;
  onRetryDiscount?: () => void;
  isWaitingPayment?: boolean;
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
  onApplyCoupon: (code: string) => void;
  onRemoveCoupon: () => void;
  cash: string;
  change: number;
  canPayCash: boolean;
  isPaying: boolean;
  paymentDialogOpen: boolean;
  paymentSessionKey: number;
  onPaymentDialogOpenChange: (open: boolean) => void;
  printProps: Omit<PrintReceiptProps, "disabled" | "onPreview">;
  qrisProofEnabled?: boolean;
  onUploadProof?: (params: {
    clientRef: string;
    bytes: Uint8Array;
    mimeType: string;
  }) => Promise<{ proofId: string }>;
  onDeleteProof?: (proofId: string) => Promise<void>;
  buildPreviewReceipt: (method: "cash" | "qris") => ReceiptData;
  canReprint: boolean;
  onReprint: () => void;
  notice: Notice | null;
  onChangeQty: (productId: string, delta: number) => void;
  onCashChange: (value: string) => void;
  onSetCash: (value: string) => void;
  onResetCash: () => void;
  onOpenPayment: () => void;
  onConfirmCash: () => void;
  onCreateQris: () => Promise<DynamicQrisSession>;
  onConfirmQris: (transactionId: string, proofId?: string) => void;
  onClearCart: () => void;
};

export function PosView({
  isOffline,
  staleProductsWarning,
  onOpenProducts,
  showOnboarding = false,
  onDismissOnboarding,
  stockFeatureEnabled,
  canManageProducts,
  shift,
  shiftSummary,
  hasOpenShift,
  isShiftLoading,
  isShiftMutating,
  openShiftDialogOpen,
  cashMovementDialogOpen,
  closeShiftDialogOpen,
  onOpenShiftDialogChange,
  onCashMovementDialogChange,
  onCloseShiftDialogChange,
  onOpenShiftSubmit,
  onCashMovementSubmit,
  onCloseShiftConfirm,
  products,
  categories,
  activeCategory,
  totalProductsCount,
  countsByCategory,
  onSelectCategory,
  isLoading,
  loadError,
  onRetryLoad,
  onSelectProduct,
  cart,
  subtotal,
  appliedDiscount,
  total,
  isCalculatingDiscount,
  isRefreshingDiscount = false,
  discountError = null,
  onRetryDiscount,
  isWaitingPayment = false,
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
  onApplyCoupon,
  onRemoveCoupon,
  cash,
  change,
  canPayCash,
  isPaying,
  paymentDialogOpen,
  paymentSessionKey,
  onPaymentDialogOpenChange,
  printProps,
  qrisProofEnabled,
  onUploadProof,
  onDeleteProof,
  buildPreviewReceipt,
  canReprint,
  onReprint,
  notice,
  onChangeQty,
  onCashChange,
  onSetCash,
  onResetCash,
  onOpenPayment,
  onConfirmCash,
  onCreateQris,
  onConfirmQris,
  onClearCart,
}: PosViewProps) {
  const isDesktop = useMediaQuery("(min-width: 768px)");
  const [cartOpen, setCartOpen] = useState(false);
  const lastTriggerRef = useRef<HTMLButtonElement | null>(null);

  useEffect(() => {
    if (isDesktop && cartOpen) {
      queueMicrotask(() => setCartOpen(false));
    }
  }, [isDesktop, cartOpen]);

  const totalQty = cart.reduce((sum, item) => sum + item.qty, 0);
  const prevQtyRef = useRef(totalQty);
  const [badgeAnimating, setBadgeAnimating] = useState(false);
  const [badgePopKey, setBadgePopKey] = useState(0);

  useEffect(() => {
    const prev = prevQtyRef.current;
    prevQtyRef.current = totalQty;
    if (totalQty > prev) {
      const frame = requestAnimationFrame(() => {
        setBadgeAnimating(true);
        setBadgePopKey((k) => k + 1);
      });
      const timer = window.setTimeout(() => {
        setBadgeAnimating(false);
      }, 300);
      return () => {
        cancelAnimationFrame(frame);
        window.clearTimeout(timer);
      };
    }
  }, [totalQty]);

  const badgeNode = (
    <CartBadge
      totalQty={totalQty}
      popKey={badgePopKey}
      animating={badgeAnimating}
      className="absolute -top-1 -right-1"
    />
  );

  const sharedCartProps = {
    items: cart,
    subtotal,
    appliedDiscount,
    total,
    isCalculating: isCalculatingDiscount,
    isRefreshingDiscount,
    discountError,
    onRetryDiscount,
    isWaitingPayment,
    isOffline,
    availableDiscounts,
    autoDiscount,
    isLoadingPromos,
    isRefreshingPromos,
    promosError,
    onRetryPromos,
    selectedDiscountId,
    onTogglePromo,
    couponCode,
    couponError,
    couponNotice,
    stockEnabled: stockFeatureEnabled,
    hasOpenShift,
    onOpenShift: () => {
      setCartOpen(false);
      onOpenShiftDialogChange(true);
    },
    notice,
    canReprint,
    onReprint,
    onApplyCoupon,
    onRemoveCoupon,
    onChangeQty,
    onPay: () => {
      setCartOpen(false);
      onOpenPayment();
    },
    onClear: onClearCart,
  };

  const cartButton = (
    <Button
      type="button"
      variant="outline"
      size="xs"
      onClick={(e) => {
        lastTriggerRef.current = e.currentTarget;
        setCartOpen(true);
      }}
      aria-label={`Buka keranjang, ${totalQty} item`}
      className="relative hidden sm:inline-flex md:hidden"
    >
      <ShoppingCart className="size-3.5" />
      Keranjang
      {badgeNode}
    </Button>
  );

  return (
    <>
      <PosLayout
        products={
          <div className="min-w-0 space-y-3">
            {showOnboarding && onDismissOnboarding && (
              <div
                role="status"
                aria-live="polite"
                className="flex items-center justify-between gap-3 rounded-[var(--radius-md)] border border-primary/30 bg-accent px-4 py-2.5 text-sm text-foreground"
              >
                <span>Toko Anda sudah dibuat. Anda masuk sebagai pemilik.</span>
                <button
                  type="button"
                  onClick={onDismissOnboarding}
                  className="min-h-11 shrink-0 px-2 text-xs font-medium text-primary underline-offset-4 hover:underline focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
                >
                  Tutup
                </button>
              </div>
            )}
            {!isShiftLoading && (
              <div className="flex min-w-0 flex-wrap items-center justify-between gap-2 rounded-lg border bg-background px-3 py-2 text-xs">
                {hasOpenShift && shift ? (
                  <>
                    <div className="flex flex-wrap items-center gap-2">
                      <Badge className="bg-emerald-600 text-white hover:bg-emerald-600">
                        Shift Aktif
                      </Badge>
                      <span className="text-muted-foreground">
                        Modal awal:{" "}
                        <strong className="text-foreground">
                          {formatRupiah(shift.openingCash)}
                        </strong>
                      </span>
                    </div>
                    <div className="flex flex-wrap items-center gap-2">
                      <Button
                        type="button"
                        variant="outline"
                        size="xs"
                        disabled={isOffline}
                        title={isOffline ? "Butuh internet" : undefined}
                        onClick={() => onCashMovementDialogChange(true)}
                      >
                        Kas Masuk/Keluar
                      </Button>
                      <Button
                        type="button"
                        variant="outline"
                        size="xs"
                        disabled={isOffline}
                        title={isOffline ? "Butuh internet" : undefined}
                        onClick={() => onCloseShiftDialogChange(true)}
                      >
                        Tutup Kasir
                      </Button>
                      {cartButton}
                    </div>
                  </>
                ) : (
                  <>
                    <div className="flex flex-wrap items-center gap-2">
                      <Badge variant="destructive">Kasir Belum Dibuka</Badge>
                      <span className="text-muted-foreground">
                        Buka kasir dengan modal awal sebelum transaksi.
                      </span>
                    </div>
                    <div className="flex flex-wrap items-center gap-2">
                      <Button
                        type="button"
                        size="xs"
                        disabled={isOffline}
                        title={isOffline ? "Butuh internet" : undefined}
                        onClick={() => onOpenShiftDialogChange(true)}
                      >
                        Buka Kasir
                      </Button>
                      {cartButton}
                    </div>
                  </>
                )}
              </div>
            )}
            {isShiftLoading && (
              <div className="flex justify-end">{cartButton}</div>
            )}
            {notice && (
              <div className="flex flex-wrap items-center justify-between gap-2 rounded-lg border bg-background px-3 py-2">
                <div className="min-w-0 flex-1">
                  <NoticeAlert notice={notice} />
                </div>
                {canReprint && (
                  <Button
                    type="button"
                    variant="outline"
                    size="xs"
                    onClick={onReprint}
                  >
                    <Printer className="size-3.5" />
                    Cetak ulang struk
                  </Button>
                )}
              </div>
            )}
          {staleProductsWarning && (
            <div className="rounded-md border border-amber-500/40 bg-amber-500/10 px-3 py-2 text-xs text-amber-900 dark:text-amber-200">
              {staleProductsWarning}
            </div>
          )}
          <ProductCatalog
          busy={isLoading}
          action={
            canManageProducts && onOpenProducts ? (
              <Button
                type="button"
                variant="outline"
                size="sm"
                onClick={onOpenProducts}
              >
                Kelola produk
              </Button>
            ) : undefined
          }
          filter={
            !isLoading && !loadError ? (
              <ProductCategoryFilter
                categories={categories}
                activeCategory={activeCategory}
                totalCount={totalProductsCount}
                countsByCategory={countsByCategory}
                onSelectCategory={onSelectCategory}
              />
            ) : undefined
          }
        >
          {loadError ? (
            <div className="space-y-3">
              <p className="text-sm text-destructive">{loadError}</p>
              <Button
                size="sm"
                variant="outline"
                className="h-9 px-3"
                onClick={onRetryLoad}
              >
                Coba lagi
              </Button>
            </div>
          ) : isLoading ? (
            <ProductGridSkeleton />
          ) : products.length === 0 ? (
            <p className="py-8 text-center text-sm text-muted-foreground">
              Tidak ada produk di kategori ini.
            </p>
          ) : (
            <ProductGrid
              items={products}
              stockEnabled={stockFeatureEnabled}
              onSelect={onSelectProduct}
            />
          )}
        </ProductCatalog>
          </div>
        }
        cart={
          isDesktop ? (
            <CartPanel
              variant="panel"
              totalQty={totalQty}
              badgePopKey={badgePopKey}
              badgeAnimating={badgeAnimating}
              {...sharedCartProps}
            />
          ) : undefined
        }
      />

      {!isDesktop && (
        <>
          <Button
            type="button"
            onClick={(e) => {
              lastTriggerRef.current = e.currentTarget;
              setCartOpen(true);
            }}
            aria-label={`Buka keranjang, ${totalQty} item`}
            className={cn(
              "fixed right-[calc(1rem+env(safe-area-inset-right))] bottom-[calc(1rem+env(safe-area-inset-bottom))] z-40 size-14 rounded-full bg-primary p-0 text-primary-foreground shadow-lg transition-transform duration-200 active:scale-95 motion-reduce:transition-none motion-reduce:active:scale-100 sm:hidden",
              badgeAnimating && "scale-110 motion-reduce:scale-100",
              cartOpen && "hidden",
            )}
          >
            <ShoppingCart className="size-6 shrink-0" />
            {badgeNode}
          </Button>

          <CartPanel
            variant="modal"
            open={cartOpen}
            onOpenChange={setCartOpen}
            getReturnFocus={() => lastTriggerRef.current}
            totalQty={totalQty}
            badgePopKey={badgePopKey}
            badgeAnimating={badgeAnimating}
            {...sharedCartProps}
          />
        </>
      )}
      <PaymentMethodDialog
        key={paymentSessionKey}
        open={paymentDialogOpen}
        isOwner={canManageProducts}
        isOffline={isOffline}
        total={total}
        cash={cash}
        change={change}
        canPayCash={canPayCash}
        isSubmitting={isPaying}
        printProps={printProps}
        qrisProofEnabled={qrisProofEnabled}
        onUploadProof={onUploadProof}
        onDeleteProof={onDeleteProof}
        buildPreviewReceipt={buildPreviewReceipt}
        onOpenChange={onPaymentDialogOpenChange}
        onCashChange={onCashChange}
        onSetCash={onSetCash}
        onConfirmCash={onConfirmCash}
        onCreateQris={onCreateQris}
        onConfirmQris={onConfirmQris}
        onResetCash={onResetCash}
      />
      <OpenShiftDialog
        open={openShiftDialogOpen}
        isSubmitting={isShiftMutating}
        isOffline={isOffline}
        onOpenChange={onOpenShiftDialogChange}
        onSubmit={onOpenShiftSubmit}
      />
      <CashMovementDialog
        open={cashMovementDialogOpen}
        isSubmitting={isShiftMutating}
        isOffline={isOffline}
        onOpenChange={onCashMovementDialogChange}
        onSubmit={onCashMovementSubmit}
      />
      <CloseShiftDialog
        open={closeShiftDialogOpen}
        shift={shift}
        summary={shiftSummary}
        isSubmitting={isShiftMutating}
        isOffline={isOffline}
        onOpenChange={onCloseShiftDialogChange}
        onConfirm={onCloseShiftConfirm}
      />
    </>
  );
}
