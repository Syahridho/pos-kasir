import { useNavigate } from "react-router-dom";

import { useManageProducts } from "@/hooks/useManageProducts";
import { useStockFeature } from "@/hooks/useStockFeature";
import { ProductsView } from "@/views/ProductsView";

export function ProductsPage() {
  const navigate = useNavigate();
  const { stockFeatureEnabled } = useStockFeature();
  const mgr = useManageProducts();

  return (
    <ProductsView
      products={mgr.products}
      categories={mgr.categories}
      uncategorizedCount={mgr.uncategorizedCount}
      isLoading={mgr.isLoading}
      loadError={mgr.error}
      stockFeatureEnabled={stockFeatureEnabled}
      onRetryLoad={() => {
        void mgr.retryLoad();
      }}
      onCreateProduct={mgr.createProduct}
      onUpdateProduct={mgr.updateProduct}
      onArchiveProduct={mgr.archiveProduct}
      onRestoreProduct={mgr.restoreProduct}
      onCreateCategory={mgr.createCategory}
      onUpdateCategory={mgr.updateCategory}
      onPreviewDeleteCategory={mgr.previewDeleteCategory}
      onDeleteCategory={mgr.deleteCategory}
      onReorderCategories={mgr.reorderCategories}
      onOpenStock={stockFeatureEnabled ? () => navigate("/stok") : undefined}
    />
  );
}
