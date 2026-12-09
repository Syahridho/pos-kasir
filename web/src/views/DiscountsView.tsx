import { useState } from "react";
import { Pencil, Plus, Trash2 } from "lucide-react";

import { DiscountDialog } from "@/components/organisms/DiscountDialog";
import { PosLayout } from "@/components/templates/PosLayout";
import {
  AlertDialog,
  AlertDialogAction,
  AlertDialogCancel,
  AlertDialogContent,
  AlertDialogDescription,
  AlertDialogFooter,
  AlertDialogHeader,
  AlertDialogTitle,
} from "@/components/ui/alert-dialog";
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
import { Switch } from "@/components/ui/switch";
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from "@/components/ui/table";
import {
  DiscountScope,
  DiscountTrigger,
  DiscountType,
  type Discount,
  type DiscountUsageAuditItem,
} from "@/gen/pos/v1/discount_pb";
import type { Product, ProductCategory } from "@/gen/pos/v1/product_pb";
import type { DiscountInputPayload } from "@/hooks/useDiscounts";
import { formatRupiah } from "@/lib/format";

type DiscountRuntimeStatus = "active" | "inactive" | "scheduled" | "expired";

function getDiscountStatus(d: Discount): DiscountRuntimeStatus {
  if (!d.isActive) return "inactive";
  const now = Date.now();
  const start = d.startsAt ? new Date(d.startsAt).getTime() : 0;
  const end = d.endsAt ? new Date(d.endsAt).getTime() : 0;
  if (start && now < start) return "scheduled";
  if (end && now > end) return "expired";
  return "active";
}

const statusMeta: Record<
  DiscountRuntimeStatus,
  { label: string; variant: "default" | "secondary" | "destructive" | "outline" }
> = {
  active: { label: "Aktif", variant: "default" },
  inactive: { label: "Nonaktif", variant: "outline" },
  scheduled: { label: "Terjadwal", variant: "secondary" },
  expired: { label: "Berakhir", variant: "destructive" },
};

type DiscountsViewProps = {
  discounts: Discount[];
  auditItems: DiscountUsageAuditItem[];
  categories: ProductCategory[];
  products: Product[];
  isLoadingProducts: boolean;
  productsError: string | null;
  isLoading: boolean;
  loadError: string | null;
  isSaving: boolean;
  onRetryProducts: () => void;
  onSave: (payload: DiscountInputPayload, editingId?: string) => Promise<void>;
  onToggleActive: (id: string, active: boolean) => void;
  onDelete: (id: string) => void;
  onRetryLoad: () => void;
};

export function DiscountsView({
  discounts,
  auditItems,
  categories,
  products,
  isLoadingProducts,
  productsError,
  isLoading,
  loadError,
  isSaving,
  onRetryProducts,
  onSave,
  onToggleActive,
  onDelete,
  onRetryLoad,
}: DiscountsViewProps) {
  const [search, setSearch] = useState("");
  const [statusFilter, setStatusFilter] = useState("all");
  const [dialogOpen, setDialogOpen] = useState(false);
  const [editing, setEditing] = useState<Discount | null>(null);
  const [deleteTarget, setDeleteTarget] = useState<Discount | null>(null);

  const filtered = discounts.filter((d) => {
    if (search.trim() && !d.name.toLowerCase().includes(search.trim().toLowerCase())) {
      return false;
    }
    if (statusFilter !== "all" && getDiscountStatus(d) !== statusFilter) {
      return false;
    }
    return true;
  });

  return (
    <PosLayout>
      <div className="space-y-4">
        <div className="flex flex-wrap items-center justify-between gap-3">
          <div>
            <h1 className="text-lg font-semibold text-foreground">
              Diskon & Promo
            </h1>
            <p className="text-sm text-muted-foreground">
              Kelola promo otomatis dan kode kupon toko.
            </p>
          </div>
          <Button
            size="sm"
            onClick={() => {
              setEditing(null);
              setDialogOpen(true);
            }}
          >
            <Plus className="size-4" />
            Tambah diskon
          </Button>
        </div>

        <div className="flex flex-wrap items-center gap-3">
          <Input
            placeholder="Cari nama diskon..."
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            className="max-w-xs bg-background"
          />
          <Select
            value={statusFilter}
            onValueChange={(v) => setStatusFilter(v || "all")}
          >
            <SelectTrigger className="w-44 bg-background">
              <SelectValue placeholder="Status" />
            </SelectTrigger>
            <SelectContent>
              <SelectGroup>
                <SelectLabel>Status Diskon</SelectLabel>
                <SelectItem value="all">Semua status</SelectItem>
                <SelectItem value="active">Aktif</SelectItem>
                <SelectItem value="inactive">Nonaktif</SelectItem>
                <SelectItem value="scheduled">Terjadwal</SelectItem>
                <SelectItem value="expired">Berakhir</SelectItem>
              </SelectGroup>
            </SelectContent>
          </Select>
        </div>

        {isLoading ? (
          <div aria-busy="true" className="space-y-2 rounded-lg border bg-background p-4">
            <span className="sr-only">Memuat daftar diskon</span>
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
                  <TableHead>Nama</TableHead>
                  <TableHead>Potongan</TableHead>
                  <TableHead>Cakupan</TableHead>
                  <TableHead>Pemicu</TableHead>
                  <TableHead>Pemakaian</TableHead>
                  <TableHead>Status</TableHead>
                  <TableHead>Aktif</TableHead>
                  <TableHead className="text-right">Aksi</TableHead>
                </TableRow>
              </TableHeader>
              <TableBody>
                {filtered.length === 0 ? (
                  <TableRow>
                    <TableCell
                      colSpan={8}
                      className="py-8 text-center text-sm text-muted-foreground"
                    >
                      Belum ada diskon. Klik Tambah diskon untuk membuat promo.
                    </TableCell>
                  </TableRow>
                ) : (
                  filtered.map((d) => {
                    const st = getDiscountStatus(d);
                    const badge = statusMeta[st];
                    return (
                      <TableRow key={d.id}>
                        <TableCell className="font-medium">{d.name}</TableCell>
                        <TableCell className="tabular-nums">
                          {d.type === DiscountType.PERCENT
                            ? `${d.value}%`
                            : formatRupiah(Number(d.value))}
                        </TableCell>
                        <TableCell className="text-muted-foreground">
                          {d.scope === DiscountScope.CATEGORIES
                            ? `${d.categoryIds.length} kategori`
                            : d.scope === DiscountScope.PRODUCTS
                              ? `${d.productIds.length} produk`
                              : "Semua produk"}
                        </TableCell>
                        <TableCell>
                          {d.trigger === DiscountTrigger.COUPON ? (
                            <div className="flex flex-wrap items-center gap-1.5">
                              <Badge
                                variant={d.showInPos ? "secondary" : "outline"}
                              >
                                {d.showInPos ? "Di kasir" : "Kode rahasia"}
                              </Badge>
                              {d.couponCode && (
                                <Badge variant="outline">
                                  {d.couponCode}
                                </Badge>
                              )}
                            </div>
                          ) : (
                            <span className="text-xs text-muted-foreground">
                              Otomatis
                            </span>
                          )}
                        </TableCell>
                        <TableCell className="tabular-nums text-muted-foreground">
                          {d.trigger === DiscountTrigger.COUPON
                            ? `${d.usedCount}${d.usageLimit > 0 ? `/${d.usageLimit}` : ""}`
                            : "-"}
                        </TableCell>
                        <TableCell>
                          <Badge variant={badge.variant}>{badge.label}</Badge>
                        </TableCell>
                        <TableCell>
                          <Switch
                            checked={d.isActive}
                            onCheckedChange={(v) => onToggleActive(d.id, v)}
                          />
                        </TableCell>
                        <TableCell className="text-right">
                          <div className="flex justify-end gap-1">
                            <Button
                              size="xs"
                              variant="ghost"
                              onClick={() => {
                                setEditing(d);
                                setDialogOpen(true);
                              }}
                            >
                              <Pencil className="size-3.5" />
                            </Button>
                            <Button
                              size="xs"
                              variant="ghost"
                              className="text-destructive"
                              onClick={() => setDeleteTarget(d)}
                            >
                              <Trash2 className="size-3.5" />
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

        {!isLoading && !loadError && auditItems.length > 0 && (
          <div className="space-y-2 pt-2">
            <div>
              <h2 className="text-sm font-semibold text-foreground">
                Jejak Pemakaian Diskon per Kasir
              </h2>
              <p className="text-xs text-muted-foreground">
                Ringkasan jumlah pemakaian dan total potongan dari transaksi selesai.
              </p>
            </div>
            <div className="rounded-lg border bg-background">
              <Table>
                <TableHeader>
                  <TableRow>
                    <TableHead>Diskon</TableHead>
                    <TableHead>Kasir</TableHead>
                    <TableHead className="text-right">Dipakai</TableHead>
                    <TableHead className="text-right">Total Potongan</TableHead>
                  </TableRow>
                </TableHeader>
                <TableBody>
                  {auditItems.map((it, idx) => (
                    <TableRow key={`${it.discountId}-${it.cashierId}-${idx}`}>
                      <TableCell className="font-medium">
                        {it.discountName || "-"}
                      </TableCell>
                      <TableCell className="text-muted-foreground">
                        {it.cashierName}
                      </TableCell>
                      <TableCell className="text-right tabular-nums">
                        {it.usageCount.toString()}x
                      </TableCell>
                      <TableCell className="text-right tabular-nums">
                        {formatRupiah(Number(it.totalDiscountAmount))}
                      </TableCell>
                    </TableRow>
                  ))}
                </TableBody>
              </Table>
            </div>
          </div>
        )}
      </div>

      <DiscountDialog
        open={dialogOpen}
        editing={editing}
        categories={categories}
        products={products}
        isLoadingProducts={isLoadingProducts}
        productsError={productsError}
        saving={isSaving}
        onRetryProducts={onRetryProducts}
        onOpenChange={setDialogOpen}
        onSave={onSave}
      />

      <AlertDialog
        open={deleteTarget !== null}
        onOpenChange={(o) => !o && setDeleteTarget(null)}
      >
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>Hapus diskon?</AlertDialogTitle>
            <AlertDialogDescription>
              Diskon{" "}
              <span className="font-medium text-foreground">
                {deleteTarget?.name}
              </span>{" "}
              akan dihapus. Riwayat transaksi lama tetap tersimpan.
            </AlertDialogDescription>
          </AlertDialogHeader>
          <AlertDialogFooter>
            <AlertDialogCancel>Batal</AlertDialogCancel>
            <AlertDialogAction
              variant="destructive"
              onClick={() => {
                if (deleteTarget) onDelete(deleteTarget.id);
                setDeleteTarget(null);
              }}
            >
              Ya, hapus
            </AlertDialogAction>
          </AlertDialogFooter>
        </AlertDialogContent>
      </AlertDialog>
    </PosLayout>
  );
}
