import { CartPanel } from "@/components/organisms/CartPanel";
import { PaymentMethodDialog } from "@/components/organisms/PaymentMethodDialog";
import type { PrintReceiptProps } from "@/components/organisms/PrintReceiptSection";
import {
  ProductCatalog,
  type ProductCardItem,
} from "@/components/organisms/ProductCatalog";
import { ProductCategoryFilter } from "@/components/molecules/ProductCategoryFilter";
import { ProductGrid } from "@/components/organisms/ProductGrid";
import { ProductGridSkeleton } from "@/components/organisms/ProductGridSkeleton";
import { PosLayout } from "@/components/templates/PosLayout";
import { Button } from "@/components/ui/button";
import type { AvailableDiscount } from "@/gen/pos/v1/discount_pb";
import type { Product, ProductCategory } from "@/gen/pos/v1/product_pb";
import type { AppliedDiscount } from "@/hooks/useCartPreview";
import type { DynamicQrisSession } from "@/hooks/useCheckout";
import type { CartItem } from "@/lib/cart";
import type { Notice } from "@/lib/pos";
import type { ReceiptData } from "@/lib/receiptEscPos";

type PosViewProps = {
  isOffline: boolean;
  staleProductsWarning: string | null;
  onOpenProducts?: () => void;
  stockFeatureEnabled: boolean;
  canManageProducts: boolean;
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
  availableDiscounts: AvailableDiscount[];
  autoDiscount: AppliedDiscount | null;
  isLoadingPromos: boolean;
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
  onPaymentDialogOpenChange: (open: boolean) => void;
  printProps: Omit<PrintReceiptProps, "disabled" | "onPreview">;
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
  onConfirmQris: (transactionId: string) => void;
  onClearCart: () => void;
};

export function PosView({
  isOffline,
  staleProductsWarning,
  onOpenProducts,
  stockFeatureEnabled,
  canManageProducts,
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
  availableDiscounts,
  autoDiscount,
  isLoadingPromos,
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
  onPaymentDialogOpenChange,
  printProps,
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
  return (
    <PosLayout
      products={
        <div className="space-y-3">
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
        <>
          <CartPanel
            items={cart}
            subtotal={subtotal}
            appliedDiscount={appliedDiscount}
            total={total}
            isCalculating={isCalculatingDiscount}
            isOffline={isOffline}
            availableDiscounts={availableDiscounts}
            autoDiscount={autoDiscount}
            isLoadingPromos={isLoadingPromos}
            promosError={promosError}
            onRetryPromos={onRetryPromos}
            selectedDiscountId={selectedDiscountId}
            onTogglePromo={onTogglePromo}
            couponCode={couponCode}
            couponError={couponError}
            couponNotice={couponNotice}
            stockEnabled={stockFeatureEnabled}
            notice={notice}
            canReprint={canReprint}
            onReprint={onReprint}
            onApplyCoupon={onApplyCoupon}
            onRemoveCoupon={onRemoveCoupon}
            onChangeQty={onChangeQty}
            onPay={onOpenPayment}
            onClear={onClearCart}
          />
          <PaymentMethodDialog
            open={paymentDialogOpen}
            isOwner={canManageProducts}
            isOffline={isOffline}
            total={total}
            cash={cash}
            change={change}
            canPayCash={canPayCash}
            isSubmitting={isPaying}
            printProps={printProps}
            buildPreviewReceipt={buildPreviewReceipt}
            onOpenChange={onPaymentDialogOpenChange}
            onCashChange={onCashChange}
            onSetCash={onSetCash}
            onConfirmCash={onConfirmCash}
            onCreateQris={onCreateQris}
            onConfirmQris={onConfirmQris}
            onResetCash={onResetCash}
          />
        </>
      }
    />
  );
}
