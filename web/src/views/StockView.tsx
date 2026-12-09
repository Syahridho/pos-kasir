import { useState } from "react";
import { History, Image as ImageIcon, Plus, Settings2, SlidersHorizontal } from "lucide-react";

import { imageSrc } from "@/api";
import {
  AddStockDialog,
  AdjustStockDialog,
  StockHistoryDialog,
  StockSettingsDialog,
} from "@/components/organisms/StockDialogs";
import { PosLayout } from "@/components/templates/PosLayout";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import {
  Select,
  SelectContent,
  SelectGroup,
  SelectItem,
  SelectLabel,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import { Skeleton } from "@/components/ui/skeleton";
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from "@/components/ui/table";
import type { Product, ProductCategory, StockMovement } from "@/gen/pos/v1/product_pb";
import { stockStatusOf, type StockStatus } from "@/lib/stock";

type StockViewProps = {
  products: Product[];
  categories: ProductCategory[];
  isLoading: boolean;
  loadError: string | null;
  isSaving: boolean;
  onAddStock: (productId: string, qty: number, note: string) => Promise<void>;
  onAdjustStock: (productId: string, newQty: number, note: string) => Promise<void>;
  onUpdateSettings: (
    productId: string,
    trackStock: boolean,
    threshold: number,
    initialStock: number,
  ) => Promise<void>;
  fetchMovements: (
    productId: string,
    cursor?: string,
  ) => Promise<{ movements: StockMovement[]; nextCursor: string }>;
  onRetryLoad: () => void;
};

const statusBadge: Record<
  StockStatus,
  { label: string; variant: "default" | "secondary" | "destructive" | "outline" }
> = {
  ok: { label: "Aman", variant: "default" },
  low: { label: "Menipis", variant: "secondary" },
  out: { label: "Habis", variant: "destructive" },
  untracked: { label: "Tidak dilacak", variant: "outline" },
};

export function StockView({
  products,
  categories,
  isLoading,
  loadError,
  isSaving,
  onAddStock,
  onAdjustStock,
  onUpdateSettings,
  fetchMovements,
  onRetryLoad,
}: StockViewProps) {
  const [search, setSearch] = useState("");
  const [statusFilter, setStatusFilter] = useState<string>("all");
  const [categoryFilter, setCategoryFilter] = useState<string>("all");

  const [addTarget, setAddTarget] = useState<Product | null>(null);
  const [adjustTarget, setAdjustTarget] = useState<Product | null>(null);
  const [settingsTarget, setSettingsTarget] = useState<Product | null>(null);
  const [historyTarget, setHistoryTarget] = useState<Product | null>(null);

  const categoryMap = new Map(categories.map((c) => [c.id, c.name]));

  const filtered = products.filter((p) => {
    if (search.trim() && !p.name.toLowerCase().includes(search.trim().toLowerCase())) {
      return false;
    }
    if (statusFilter !== "all" && stockStatusOf(p) !== statusFilter) {
      return false;
    }
    if (categoryFilter !== "all" && p.categoryId !== categoryFilter) {
      return false;
    }
    return true;
  });

  return (
    <PosLayout>
      <div className="space-y-4">
        <div>
          <h1 className="text-lg font-semibold text-foreground">
            Manajemen Stok
          </h1>
          <p className="text-sm text-muted-foreground">
            Kelola jumlah stok, ambang peringatan, dan riwayat perubahan stok produk.
          </p>
        </div>

        <div className="flex flex-wrap items-center gap-3">
          <Input
            placeholder="Cari nama produk..."
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            className="max-w-xs bg-background"
          />
          <Select
            value={statusFilter}
            onValueChange={(v) => setStatusFilter(v || "all")}
          >
            <SelectTrigger className="w-44 bg-background">
              <SelectValue placeholder="Status stok" />
            </SelectTrigger>
            <SelectContent>
              <SelectGroup>
                <SelectLabel>Status Stok</SelectLabel>
                <SelectItem value="all">Semua status</SelectItem>
                <SelectItem value="ok">Aman</SelectItem>
                <SelectItem value="low">Menipis</SelectItem>
                <SelectItem value="out">Habis</SelectItem>
                <SelectItem value="untracked">Tidak dilacak</SelectItem>
              </SelectGroup>
            </SelectContent>
          </Select>
          <Select
            value={categoryFilter}
            onValueChange={(v) => setCategoryFilter(v || "all")}
          >
            <SelectTrigger className="w-44 bg-background">
              <SelectValue placeholder="Kategori" />
            </SelectTrigger>
            <SelectContent>
              <SelectGroup>
                <SelectLabel>Kategori</SelectLabel>
                <SelectItem value="all">Semua kategori</SelectItem>
                {categories.map((c) => (
                  <SelectItem key={c.id} value={c.id}>
                    {c.name}
                  </SelectItem>
                ))}
              </SelectGroup>
            </SelectContent>
          </Select>
        </div>

        {isLoading ? (
          <div aria-busy="true" className="space-y-2 rounded-lg border bg-background p-4">
            <span className="sr-only">Memuat data stok</span>
            <Skeleton className="h-10 w-full motion-reduce:animate-none" />
            <Skeleton className="h-10 w-full motion-reduce:animate-none" />
            <Skeleton className="h-10 w-full motion-reduce:animate-none" />
          </div>
        ) : loadError ? (
          <div className="flex items-center justify-between rounded-lg border bg-background p-4 text-sm">
            <span className="text-destructive">{loadError}</span>
            <Button variant="outline" size="sm" onClick={onRetryLoad}>
              Coba lagi
            </Button>
          </div>
        ) : (
          <div className="rounded-lg border bg-background">
            <Table>
              <TableHeader>
                <TableRow>
                  <TableHead>Produk</TableHead>
                  <TableHead>Kategori</TableHead>
                  <TableHead className="text-right">Stok</TableHead>
                  <TableHead className="text-right">Ambang</TableHead>
                  <TableHead>Status</TableHead>
                  <TableHead className="text-right">Aksi</TableHead>
                </TableRow>
              </TableHeader>
              <TableBody>
                {filtered.length === 0 ? (
                  <TableRow>
                    <TableCell
                      colSpan={6}
                      className="py-8 text-center text-sm text-muted-foreground"
                    >
                      Tidak ada produk yang cocok.
                    </TableCell>
                  </TableRow>
                ) : (
                  filtered.map((p) => {
                    const st = stockStatusOf(p);
                    const badge = statusBadge[st];
                    return (
                      <TableRow key={p.id}>
                        <TableCell className="font-medium">
                          <div className="flex items-center gap-2.5">
                            {p.imageUrl ? (
                              <img
                                src={imageSrc(p.imageUrl)}
                                alt={p.name}
                                className="size-9 rounded object-cover"
                              />
                            ) : (
                              <span className="flex size-9 items-center justify-center rounded bg-muted text-muted-foreground">
                                <ImageIcon className="size-4" />
                              </span>
                            )}
                            <span>{p.name}</span>
                          </div>
                        </TableCell>
                        <TableCell className="text-muted-foreground">
                          {p.categoryId
                            ? (categoryMap.get(p.categoryId) ?? "-")
                            : "Tanpa kategori"}
                        </TableCell>
                        <TableCell className="text-right tabular-nums">
                          {p.trackStock ? p.stockQuantity : "-"}
                        </TableCell>
                        <TableCell className="text-right tabular-nums text-muted-foreground">
                          {p.trackStock ? p.lowStockThreshold : "-"}
                        </TableCell>
                        <TableCell>
                          <Badge variant={badge.variant}>{badge.label}</Badge>
                        </TableCell>
                        <TableCell className="text-right">
                          <div className="flex justify-end gap-1">
                            {p.trackStock && (
                              <>
                                <Button
                                  size="xs"
                                  variant="outline"
                                  onClick={() => setAddTarget(p)}
                                >
                                  <Plus className="size-3.5" />
                                  Stok
                                </Button>
                                <Button
                                  size="xs"
                                  variant="ghost"
                                  onClick={() => setAdjustTarget(p)}
                                  title="Koreksi stok"
                                >
                                  <SlidersHorizontal className="size-3.5" />
                                  Koreksi
                                </Button>
                                <Button
                                  size="xs"
                                  variant="ghost"
                                  onClick={() => setHistoryTarget(p)}
                                  title="Riwayat stok"
                                >
                                  <History className="size-3.5" />
                                  Riwayat
                                </Button>
                              </>
                            )}
                            <Button
                              size="xs"
                              variant="ghost"
                              onClick={() => setSettingsTarget(p)}
                              title="Pengaturan stok"
                            >
                              <Settings2 className="size-3.5" />
                              Atur
                            </Button>
                          </div>
                        </TableCell>
                      </TableRow>
                    );
                  })
                )}
              </TableBody>
            </Table>
          </div>
        )}
      </div>

      <AddStockDialog
        product={addTarget}
        saving={isSaving}
        onClose={() => setAddTarget(null)}
        onSubmit={async (id, qty, note) => {
          await onAddStock(id, qty, note);
          setAddTarget(null);
        }}
      />
      <AdjustStockDialog
        product={adjustTarget}
        saving={isSaving}
        onClose={() => setAdjustTarget(null)}
        onSubmit={async (id, newQty, note) => {
          await onAdjustStock(id, newQty, note);
          setAdjustTarget(null);
        }}
      />
      <StockSettingsDialog
        product={settingsTarget}
        saving={isSaving}
        onClose={() => setSettingsTarget(null)}
        onSubmit={async (id, track, threshold, init) => {
          await onUpdateSettings(id, track, threshold, init);
          setSettingsTarget(null);
        }}
      />
      <StockHistoryDialog
        product={historyTarget}
        onClose={() => setHistoryTarget(null)}
        fetchMovements={fetchMovements}
      />
    </PosLayout>
  );
}
