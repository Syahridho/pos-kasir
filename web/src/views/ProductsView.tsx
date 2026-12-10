import { useEffect, useMemo, useState } from "react";
import {
  Archive,
  ArchiveRestore,
  FolderCog,
  MoreHorizontal,
  Pencil,
  Plus,
  Search,
} from "lucide-react";
import { toast } from "sonner";

import { imageSrc } from "@/api";
import { ProductImage } from "@/components/atoms/ProductImage";
import { CategoryManageDialog } from "@/components/organisms/CategoryManageDialog";
import { ProductFormDialog } from "@/components/organisms/ProductFormDialog";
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
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuGroup,
  DropdownMenuItem,
  DropdownMenuLabel,
  DropdownMenuTrigger,
} from "@/components/ui/dropdown-menu";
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
import { Tabs, TabsList, TabsTrigger } from "@/components/ui/tabs";
import type { Product, ProductCategory } from "@/gen/pos/v1/product_pb";
import { formatRupiah } from "@/lib/format";
import { errorText } from "@/lib/pos";
import { cn } from "@/lib/utils";

type StatusTab = "active" | "archived" | "all";

type ProductsViewProps = {
  products: Product[];
  categories: ProductCategory[];
  uncategorizedCount: number;
  isLoading: boolean;
  loadError: string | null;
  stockFeatureEnabled: boolean;
  onRetryLoad: () => void;
  onCreateProduct: (input: {
    name: string;
    price: number;
    categoryId: string;
    imageFile: File | null;
  }) => Promise<void>;
  onUpdateProduct: (input: {
    id: string;
    name: string;
    price: number;
    categoryId: string;
    imageFile: File | null;
    clearImage: boolean;
    updatedAt: string;
  }) => Promise<void>;
  onArchiveProduct: (id: string) => Promise<void>;
  onRestoreProduct: (id: string) => Promise<void>;
  onCreateCategory: (name: string) => Promise<void>;
  onUpdateCategory: (id: string, name: string) => Promise<void>;
  onPreviewDeleteCategory: (id: string) => Promise<{
    affectedProducts: number;
    affectedDiscounts: number;
  }>;
  onDeleteCategory: (id: string) => Promise<{
    affectedProducts: number;
    deactivatedDiscounts: number;
  }>;
  onReorderCategories: (ids: string[]) => Promise<void>;
  onOpenStock?: () => void;
};

export function ProductsView({
  products,
  categories,
  uncategorizedCount,
  isLoading,
  loadError,
  stockFeatureEnabled,
  onRetryLoad,
  onCreateProduct,
  onUpdateProduct,
  onArchiveProduct,
  onRestoreProduct,
  onCreateCategory,
  onUpdateCategory,
  onPreviewDeleteCategory,
  onDeleteCategory,
  onReorderCategories,
  onOpenStock,
}: ProductsViewProps) {
  const [searchInput, setSearchInput] = useState("");
  const [search, setSearch] = useState("");
  const [categoryFilter, setCategoryFilter] = useState("all");
  const [statusTab, setStatusTab] = useState<StatusTab>("active");

  const [formOpen, setFormOpen] = useState(false);
  const [editing, setEditing] = useState<Product | null>(null);
  const [catDialogOpen, setCatDialogOpen] = useState(false);
  const [archiveTarget, setArchiveTarget] = useState<Product | null>(null);
  const [restoreTarget, setRestoreTarget] = useState<Product | null>(null);
  const [restoreConflict, setRestoreConflict] = useState<string | null>(null);
  const [busyAction, setBusyAction] = useState(false);

  useEffect(() => {
    const t = setTimeout(() => setSearch(searchInput.trim().toLowerCase()), 200);
    return () => clearTimeout(t);
  }, [searchInput]);

  const categoryOptions = useMemo(
    () => [
      { value: "all", label: "Semua kategori" },
      { value: "none", label: "Tanpa kategori" },
      ...categories.map((c) => ({ value: c.id, label: c.name })),
    ],
    [categories],
  );

  const isCategoryFilterValid =
    categoryFilter === "all" ||
    categoryFilter === "none" ||
    categories.some((c) => c.id === categoryFilter);
  const activeCategoryFilter = isCategoryFilterValid ? categoryFilter : "all";
  const selectedCategoryLabel =
    categoryOptions.find((opt) => opt.value === activeCategoryFilter)?.label ??
    "Semua kategori";

  useEffect(() => {
    if (!isLoading && !isCategoryFilterValid) {
      const id = requestAnimationFrame(() => setCategoryFilter("all"));
      return () => cancelAnimationFrame(id);
    }
  }, [isLoading, isCategoryFilterValid]);

  const catMap = new Map(categories.map((c) => [c.id, c.name]));

  const activeCount = products.filter((p) => !p.archivedAt && p.isActive).length;
  const archivedCount = products.filter((p) => Boolean(p.archivedAt) || !p.isActive).length;

  const filtered = products.filter((p) => {
    const isArchived = Boolean(p.archivedAt) || !p.isActive;
    if (statusTab === "active" && isArchived) return false;
    if (statusTab === "archived" && !isArchived) return false;
    if (search && !p.name.toLowerCase().includes(search)) return false;
    if (activeCategoryFilter === "none") return !p.categoryId;
    if (activeCategoryFilter !== "all" && p.categoryId !== activeCategoryFilter) {
      return false;
    }
    return true;
  });

  const handleConfirmArchive = async () => {
    if (!archiveTarget || busyAction) return;
    setBusyAction(true);
    try {
      await onArchiveProduct(archiveTarget.id);
      toast.success(`Produk "${archiveTarget.name}" diarsipkan.`);
      setArchiveTarget(null);
    } catch (e) {
      toast.error(errorText(e));
    } finally {
      setBusyAction(false);
    }
  };

  const handleConfirmRestore = async () => {
    if (!restoreTarget || busyAction) return;
    setBusyAction(true);
    setRestoreConflict(null);
    try {
      await onRestoreProduct(restoreTarget.id);
      toast.success(`Produk "${restoreTarget.name}" dipulihkan.`);
      setRestoreTarget(null);
    } catch (e) {
      const msg = errorText(e);
      if (msg.toLowerCase().includes("bentrok") || msg.toLowerCase().includes("dipakai")) {
        setRestoreConflict(msg);
      } else {
        toast.error(msg);
        setRestoreTarget(null);
      }
    } finally {
      setBusyAction(false);
    }
  };

  return (
    <PosLayout>
      <div className="space-y-4">
        <div className="flex flex-wrap items-center justify-between gap-3">
          <div>
            <h1 className="text-lg font-semibold text-foreground">
              Manajemen Produk & Kategori
            </h1>
            <p className="text-sm text-muted-foreground">
              Tambah, ubah harga, arsipkan produk, dan kelola kategori toko.
            </p>
          </div>
          <div className="flex flex-wrap items-center gap-2">
            <Button
              type="button"
              variant="outline"
              size="sm"
              onClick={() => setCatDialogOpen(true)}
            >
              <FolderCog className="size-4" />
              Kelola Kategori
            </Button>
            <Button
              type="button"
              size="sm"
              onClick={() => {
                setEditing(null);
                setFormOpen(true);
              }}
            >
              <Plus className="size-4" />
              Tambah Produk
            </Button>
          </div>
        </div>

        <div className="flex flex-wrap items-center justify-between gap-3">
          <div className="flex flex-wrap items-center gap-2">
            <div className="relative w-64 max-w-full">
              <Search className="pointer-events-none absolute top-2.5 left-2.5 size-4 text-muted-foreground" />
              <Input
                placeholder="Cari nama produk..."
                value={searchInput}
                onChange={(e) => setSearchInput(e.target.value)}
                className="h-9 bg-background pl-8"
              />
            </div>

            <Select
              value={activeCategoryFilter}
              items={categoryOptions}
              onValueChange={(v) => setCategoryFilter(v || "all")}
            >
              <SelectTrigger
                aria-label="Filter kategori produk"
                className="w-48 bg-background"
              >
                <SelectValue placeholder="Kategori">
                  {selectedCategoryLabel}
                </SelectValue>
              </SelectTrigger>
              <SelectContent align="start" alignItemWithTrigger={false}>
                <SelectGroup>
                  <SelectLabel>Filter Kategori</SelectLabel>
                  {categoryOptions.map((opt) => (
                    <SelectItem key={opt.value} value={opt.value}>
                      {opt.label}
                    </SelectItem>
                  ))}
                </SelectGroup>
              </SelectContent>
            </Select>
          </div>

          <Tabs
            value={statusTab}
            onValueChange={(v) => setStatusTab((v as StatusTab) || "active")}
          >
            <TabsList>
              <TabsTrigger value="active">Aktif ({activeCount})</TabsTrigger>
              <TabsTrigger value="archived">
                Diarsipkan ({archivedCount})
              </TabsTrigger>
              <TabsTrigger value="all">Semua ({products.length})</TabsTrigger>
            </TabsList>
          </Tabs>
        </div>

        {isLoading ? (
          <div aria-busy="true" className="space-y-2 rounded-lg border bg-background p-4">
            <span className="sr-only">Memuat daftar produk</span>
            <Skeleton className="h-12 w-full motion-reduce:animate-none" />
            <Skeleton className="h-12 w-full motion-reduce:animate-none" />
            <Skeleton className="h-12 w-full motion-reduce:animate-none" />
          </div>
        ) : loadError ? (
          <div className="flex items-center justify-between rounded-lg border bg-background p-4 text-sm">
            <span className="text-destructive">{loadError}</span>
            <Button variant="outline" size="sm" onClick={onRetryLoad}>
              Coba lagi
            </Button>
          </div>
        ) : filtered.length === 0 ? (
          <div className="flex flex-col items-center justify-center gap-3 rounded-lg border bg-background py-12 text-center">
            <p className="text-sm text-muted-foreground">
              {products.length === 0
                ? "Belum ada produk di toko."
                : "Tidak ada hasil yang cocok."}
            </p>
            {products.length === 0 && (
              <Button
                size="sm"
                onClick={() => {
                  setEditing(null);
                  setFormOpen(true);
                }}
              >
                <Plus className="size-4" />
                Tambah Produk
              </Button>
            )}
          </div>
        ) : (
          <>
            <div className="hidden overflow-x-auto rounded-lg border bg-background md:block">
              <Table>
                <TableHeader>
                  <TableRow>
                    <TableHead>Produk</TableHead>
                    <TableHead>Kategori</TableHead>
                    <TableHead className="text-right">Harga</TableHead>
                    <TableHead>Stok</TableHead>
                    <TableHead>Status</TableHead>
                    <TableHead className="text-right">Aksi</TableHead>
                  </TableRow>
                </TableHeader>
                <TableBody>
                  {filtered.map((p) => {
                    const isArchived = Boolean(p.archivedAt) || !p.isActive;
                    const catName = p.categoryId
                      ? catMap.get(p.categoryId) || "-"
                      : "Tanpa kategori";
                    return (
                      <TableRow
                        key={p.id}
                        className={cn(isArchived && "opacity-65")}
                      >
                        <TableCell>
                          <div className="flex items-center gap-3">
                            <ProductImage
                              src={p.imageUrl ? imageSrc(p.imageUrl) : null}
                              alt={p.name}
                              className="mb-0 size-10 shrink-0 rounded-md aspect-square"
                            />
                            <span className="font-medium">{p.name}</span>
                          </div>
                        </TableCell>
                        <TableCell>
                          <Badge variant="outline">{catName}</Badge>
                        </TableCell>
                        <TableCell className="text-right tabular-nums font-medium">
                          {formatRupiah(Number(p.price))}
                        </TableCell>
                        <TableCell className="text-xs text-muted-foreground">
                          {p.trackStock ? (
                            <span>Stok: {p.stockQuantity}</span>
                          ) : (
                            <span>Tidak dilacak</span>
                          )}
                          {stockFeatureEnabled && onOpenStock && (
                            <Button
                              type="button"
                              variant="link"
                              size="xs"
                              className="ml-1.5 h-auto p-0 text-xs"
                              onClick={onOpenStock}
                            >
                              Atur stok
                            </Button>
                          )}
                        </TableCell>
                        <TableCell>
                          <Badge
                            variant={isArchived ? "secondary" : "default"}
                          >
                            {isArchived ? "Diarsipkan" : "Aktif"}
                          </Badge>
                        </TableCell>
                        <TableCell className="text-right">
                          <DropdownMenu>
                            <DropdownMenuTrigger
                              render={
                                <Button size="xs" variant="ghost">
                                  <MoreHorizontal className="size-4" />
                                </Button>
                              }
                            />
                            <DropdownMenuContent align="end">
                              <DropdownMenuGroup>
                                <DropdownMenuLabel>Aksi Produk</DropdownMenuLabel>
                                <DropdownMenuItem
                                  onClick={() => {
                                    setEditing(p);
                                    setFormOpen(true);
                                  }}
                                >
                                  <Pencil />
                                  Ubah
                                </DropdownMenuItem>
                                {isArchived ? (
                                  <DropdownMenuItem
                                    onClick={() => {
                                      setRestoreConflict(null);
                                      setRestoreTarget(p);
                                    }}
                                  >
                                    <ArchiveRestore />
                                    Pulihkan
                                  </DropdownMenuItem>
                                ) : (
                                  <DropdownMenuItem
                                    variant="destructive"
                                    onClick={() => setArchiveTarget(p)}
                                  >
                                    <Archive />
                                    Arsipkan
                                  </DropdownMenuItem>
                                )}
                              </DropdownMenuGroup>
                            </DropdownMenuContent>
                          </DropdownMenu>
                        </TableCell>
                      </TableRow>
                    );
                  })}
                </TableBody>
              </Table>
            </div>

            <div className="space-y-2 md:hidden">
              {filtered.map((p) => {
                const isArchived = Boolean(p.archivedAt) || !p.isActive;
                const catName = p.categoryId
                  ? catMap.get(p.categoryId) || "-"
                  : "Tanpa kategori";
                return (
                  <div
                    key={p.id}
                    className={cn(
                      "flex items-center justify-between gap-3 rounded-lg border bg-background p-3",
                      isArchived && "opacity-65",
                    )}
                  >
                    <div className="flex min-w-0 items-center gap-3">
                      <ProductImage
                        src={p.imageUrl ? imageSrc(p.imageUrl) : null}
                        alt={p.name}
                        className="mb-0 size-12 shrink-0 rounded-md aspect-square"
                      />
                      <div className="min-w-0 space-y-0.5">
                        <p className="truncate text-sm font-medium">{p.name}</p>
                        <p className="text-xs text-muted-foreground tabular-nums">
                          {formatRupiah(Number(p.price))} · {catName}
                        </p>
                      </div>
                    </div>
                    <div className="flex shrink-0 items-center gap-1">
                      <Button
                        size="xs"
                        variant="outline"
                        onClick={() => {
                          setEditing(p);
                          setFormOpen(true);
                        }}
                      >
                        Ubah
                      </Button>
                      {isArchived ? (
                        <Button
                          size="xs"
                          variant="secondary"
                          onClick={() => {
                            setRestoreConflict(null);
                            setRestoreTarget(p);
                          }}
                        >
                          Pulihkan
                        </Button>
                      ) : (
                        <Button
                          size="xs"
                          variant="ghost"
                          className="text-destructive"
                          onClick={() => setArchiveTarget(p)}
                        >
                          Arsipkan
                        </Button>
                      )}
                    </div>
                  </div>
                );
              })}
            </div>
          </>
        )}
      </div>

      <ProductFormDialog
        open={formOpen}
        editing={editing}
        categories={categories}
        onOpenChange={setFormOpen}
        onCreate={async (input) => {
          await onCreateProduct(input);
          toast.success(`Produk "${input.name}" berhasil ditambahkan.`);
        }}
        onUpdate={async (input) => {
          await onUpdateProduct(input);
          toast.success(`Produk "${input.name}" berhasil diperbarui.`);
        }}
        onReloadConflict={async () => {
          onRetryLoad();
        }}
        onOpenStock={stockFeatureEnabled ? onOpenStock : undefined}
      />

      <CategoryManageDialog
        open={catDialogOpen}
        categories={categories}
        uncategorizedCount={uncategorizedCount}
        loading={isLoading}
        onOpenChange={setCatDialogOpen}
        onCreateCategory={onCreateCategory}
        onUpdateCategory={onUpdateCategory}
        onPreviewDelete={onPreviewDeleteCategory}
        onDeleteCategory={onDeleteCategory}
        onReorderCategories={onReorderCategories}
      />

      <AlertDialog
        open={archiveTarget !== null}
        onOpenChange={(o) => !busyAction && !o && setArchiveTarget(null)}
      >
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>
              Arsipkan {archiveTarget?.name}?
            </AlertDialogTitle>
            <AlertDialogDescription>
              Produk tidak akan muncul di Kasir dan tidak bisa dijual, tetapi
              riwayat transaksi dan data stok tetap aman serta dapat dipulihkan
              kapan saja.
              {archiveTarget?.trackStock &&
              archiveTarget.stockQuantity > 0
                ? ` Sisa stok ${archiveTarget.stockQuantity} tidak akan terjual sampai dipulihkan.`
                : ""}
            </AlertDialogDescription>
          </AlertDialogHeader>
          <AlertDialogFooter>
            <AlertDialogCancel disabled={busyAction}>Batal</AlertDialogCancel>
            <AlertDialogAction
              variant="destructive"
              disabled={busyAction}
              onClick={() => {
                void handleConfirmArchive();
              }}
            >
              Arsipkan
            </AlertDialogAction>
          </AlertDialogFooter>
        </AlertDialogContent>
      </AlertDialog>

      <AlertDialog
        open={restoreTarget !== null}
        onOpenChange={(o) => !busyAction && !o && setRestoreTarget(null)}
      >
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>
              Pulihkan {restoreTarget?.name}?
            </AlertDialogTitle>
            <AlertDialogDescription>
              {restoreConflict
                ? restoreConflict
                : "Produk akan kembali aktif dan tampil di halaman Kasir."}
            </AlertDialogDescription>
          </AlertDialogHeader>
          <AlertDialogFooter>
            <AlertDialogCancel disabled={busyAction}>Batal</AlertDialogCancel>
            {restoreConflict && restoreTarget ? (
              <AlertDialogAction
                onClick={() => {
                  const target = restoreTarget;
                  setRestoreTarget(null);
                  setRestoreConflict(null);
                  setEditing(target);
                  setFormOpen(true);
                }}
              >
                Ubah nama dulu
              </AlertDialogAction>
            ) : (
              <AlertDialogAction
                disabled={busyAction}
                onClick={() => {
                  void handleConfirmRestore();
                }}
              >
                Pulihkan
              </AlertDialogAction>
            )}
          </AlertDialogFooter>
        </AlertDialogContent>
      </AlertDialog>
    </PosLayout>
  );
}
