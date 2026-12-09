import { toast } from "sonner";

import { useProducts } from "@/hooks/useProducts";
import { useStock } from "@/hooks/useStock";
import { StockView } from "@/views/StockView";

export function StockPage() {
  const { products, categories, isLoading, error, reload, retryLoad } =
    useProducts();
  const stock = useStock(reload);

  return (
    <StockView
      products={products}
      categories={categories}
      isLoading={isLoading}
      loadError={error ? "Gagal memuat stok. Periksa koneksi lalu coba lagi." : null}
      isSaving={stock.isSaving}
      onAddStock={async (id, qty, note) => {
        await stock.addStock(id, qty, note);
        toast.success("Stok berhasil ditambahkan.");
      }}
      onAdjustStock={async (id, newQty, note) => {
        await stock.adjustStock(id, newQty, note);
        toast.success("Koreksi stok berhasil disimpan.");
      }}
      onUpdateSettings={async (id, track, threshold, init) => {
        await stock.updateStockSettings(id, track, threshold, init);
        toast.success("Pengaturan stok disimpan.");
      }}
      fetchMovements={stock.fetchMovements}
      onRetryLoad={() => {
        void retryLoad();
      }}
    />
  );
}
