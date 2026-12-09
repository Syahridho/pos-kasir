import { toast } from "sonner";

import { useDiscounts } from "@/hooks/useDiscounts";
import { useProducts } from "@/hooks/useProducts";
import { errorText } from "@/lib/pos";
import { DiscountsView } from "@/views/DiscountsView";

export function DiscountsPage() {
  const {
    products,
    categories,
    isLoading: isLoadingProducts,
    error: productsError,
    retryLoad: retryProducts,
  } = useProducts();
  const disc = useDiscounts();

  return (
    <DiscountsView
      discounts={disc.discounts}
      auditItems={disc.auditItems}
      categories={categories}
      products={products}
      isLoadingProducts={isLoadingProducts}
      productsError={productsError}
      isLoading={disc.isLoading}
      loadError={disc.error}
      isSaving={disc.isSaving}
      onRetryProducts={() => {
        void retryProducts();
      }}
      onSave={async (payload, editingId) => {
        if (editingId) {
          await disc.updateDiscount(editingId, payload);
          toast.success("Diskon berhasil diperbarui.");
        } else {
          await disc.createDiscount(payload);
          toast.success("Diskon berhasil dibuat.");
        }
      }}
      onToggleActive={(id, next) => {
        disc
          .toggleActive(id, next)
          .then(() =>
            toast.success(
              next ? "Diskon diaktifkan." : "Diskon dinonaktifkan.",
            ),
          )
          .catch((e) => toast.error(errorText(e)));
      }}
      onDelete={(id) => {
        disc
          .deleteDiscount(id)
          .then(() => toast.success("Diskon dihapus."))
          .catch((e) => toast.error(errorText(e)));
      }}
      onRetryLoad={() => {
        void disc.retryLoad();
      }}
    />
  );
}
