import { useState, type FormEvent } from "react";
import { ArrowDown, ArrowUp, Loader2, Pencil, Plus, Trash2 } from "lucide-react";
import { toast } from "sonner";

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
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Skeleton } from "@/components/ui/skeleton";
import type { ProductCategory } from "@/gen/pos/v1/product_pb";
import { errorText } from "@/lib/pos";

type CategoryManageDialogProps = {
  open: boolean;
  categories: ProductCategory[];
  uncategorizedCount: number;
  loading: boolean;
  onOpenChange: (open: boolean) => void;
  onCreateCategory: (name: string) => Promise<void>;
  onUpdateCategory: (id: string, name: string) => Promise<void>;
  onPreviewDelete: (id: string) => Promise<{
    affectedProducts: number;
    affectedDiscounts: number;
  }>;
  onDeleteCategory: (id: string) => Promise<{
    affectedProducts: number;
    deactivatedDiscounts: number;
  }>;
  onReorderCategories: (ids: string[]) => Promise<void>;
};

export function CategoryManageDialog({
  open,
  categories,
  uncategorizedCount,
  loading,
  onOpenChange,
  onCreateCategory,
  onUpdateCategory,
  onPreviewDelete,
  onDeleteCategory,
  onReorderCategories,
}: CategoryManageDialogProps) {
  const [formOpen, setFormOpen] = useState(false);
  const [editingCat, setEditingCat] = useState<ProductCategory | null>(null);
  const [catName, setCatName] = useState("");
  const [catError, setCatError] = useState<string | null>(null);
  const [saving, setSaving] = useState(false);

  const [deleteTarget, setDeleteTarget] = useState<{
    cat: ProductCategory;
    affectedProducts: number;
    affectedDiscounts: number;
  } | null>(null);
  const [deleting, setDeleting] = useState(false);

  const openAdd = () => {
    setEditingCat(null);
    setCatName("");
    setCatError(null);
    setFormOpen(true);
  };

  const openEdit = (cat: ProductCategory) => {
    setEditingCat(cat);
    setCatName(cat.name);
    setCatError(null);
    setFormOpen(true);
  };

  const handleSaveCat = async (e: FormEvent) => {
    e.preventDefault();
    if (saving) return;
    const clean = catName.trim();
    if (!clean || clean.length > 30) {
      setCatError("Nama kategori harus 1-30 karakter.");
      return;
    }
    setSaving(true);
    setCatError(null);
    try {
      if (editingCat) {
        await onUpdateCategory(editingCat.id, clean);
        toast.success("Kategori diperbarui.");
      } else {
        await onCreateCategory(clean);
        toast.success("Kategori ditambahkan.");
      }
      setFormOpen(false);
    } catch (err) {
      setCatError(errorText(err));
    } finally {
      setSaving(false);
    }
  };

  const handleMove = async (idx: number, dir: -1 | 1) => {
    const nextIdx = idx + dir;
    if (nextIdx < 0 || nextIdx >= categories.length) return;
    const ordered = [...categories];
    const [moved] = ordered.splice(idx, 1);
    ordered.splice(nextIdx, 0, moved);
    try {
      await onReorderCategories(ordered.map((c) => c.id));
    } catch (err) {
      toast.error(errorText(err));
    }
  };

  const handleRequestDelete = async (cat: ProductCategory) => {
    try {
      const impact = await onPreviewDelete(cat.id);
      setDeleteTarget({ cat, ...impact });
    } catch (err) {
      toast.error(errorText(err));
    }
  };

  const handleConfirmDelete = async () => {
    if (!deleteTarget || deleting) return;
    setDeleting(true);
    try {
      const res = await onDeleteCategory(deleteTarget.cat.id);
      toast.success(
        res.deactivatedDiscounts > 0
          ? `Kategori dihapus. ${res.deactivatedDiscounts} diskon dinonaktifkan karena kehabisan kategori.`
          : "Kategori dihapus.",
      );
      setDeleteTarget(null);
    } catch (err) {
      toast.error(errorText(err));
    } finally {
      setDeleting(false);
    }
  };

  return (
    <>
      <Dialog open={open} onOpenChange={onOpenChange}>
        <DialogContent className="flex max-h-[85vh] flex-col gap-0 p-0 sm:max-w-2xl">
          <DialogHeader className="px-6 pt-6 pb-3">
            <div className="flex items-center justify-between gap-2 pr-6">
              <div>
                <DialogTitle>Kelola Kategori</DialogTitle>
                <DialogDescription>
                  Tambah, ubah nama, urutkan, atau hapus kategori produk.
                </DialogDescription>
              </div>
              <Button type="button" size="sm" onClick={openAdd}>
                <Plus className="size-4" />
                Tambah Kategori
              </Button>
            </div>
          </DialogHeader>

          <div className="flex-1 space-y-2 overflow-y-auto px-6 py-3">
            {loading ? (
              <div aria-busy="true" className="space-y-2">
                <span className="sr-only">Memuat kategori</span>
                <Skeleton className="h-11 w-full motion-reduce:animate-none" />
                <Skeleton className="h-11 w-full motion-reduce:animate-none" />
              </div>
            ) : (
              <>
                {categories.map((cat, idx) => (
                  <div
                    key={cat.id}
                    className="flex items-center justify-between gap-2 rounded-lg border bg-card px-3 py-2 text-sm"
                  >
                    <div className="flex items-center gap-2">
                      <span className="font-medium">{cat.name}</span>
                      <Badge variant="secondary" className="tabular-nums">
                        {cat.productCount} produk
                      </Badge>
                    </div>
                    <div className="flex items-center gap-1">
                      <Button
                        type="button"
                        size="xs"
                        variant="ghost"
                        disabled={idx === 0}
                        aria-label={`Naikkan ${cat.name}`}
                        onClick={() => {
                          void handleMove(idx, -1);
                        }}
                      >
                        <ArrowUp className="size-3.5" />
                      </Button>
                      <Button
                        type="button"
                        size="xs"
                        variant="ghost"
                        disabled={idx === categories.length - 1}
                        aria-label={`Turunkan ${cat.name}`}
                        onClick={() => {
                          void handleMove(idx, 1);
                        }}
                      >
                        <ArrowDown className="size-3.5" />
                      </Button>
                      <Button
                        type="button"
                        size="xs"
                        variant="ghost"
                        aria-label={`Ubah ${cat.name}`}
                        onClick={() => openEdit(cat)}
                      >
                        <Pencil className="size-3.5" />
                      </Button>
                      <Button
                        type="button"
                        size="xs"
                        variant="ghost"
                        className="text-destructive"
                        aria-label={`Hapus ${cat.name}`}
                        onClick={() => {
                          void handleRequestDelete(cat);
                        }}
                      >
                        <Trash2 className="size-3.5" />
                      </Button>
                    </div>
                  </div>
                ))}

                <div className="flex items-center justify-between rounded-lg border border-dashed bg-muted/30 px-3 py-2 text-sm text-muted-foreground">
                  <div className="flex items-center gap-2">
                    <span>Tanpa kategori</span>
                    <Badge variant="outline" className="tabular-nums">
                      {uncategorizedCount} produk
                    </Badge>
                  </div>
                  <span className="text-xs">Bawaan sistem</span>
                </div>
              </>
            )}
          </div>

          <DialogFooter className="shrink-0 border-t bg-background px-6 py-3">
            <Button
              type="button"
              variant="outline"
              onClick={() => onOpenChange(false)}
            >
              Tutup
            </Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>

      <Dialog open={formOpen} onOpenChange={(o) => !saving && setFormOpen(o)}>
        <DialogContent className="sm:max-w-sm">
          <DialogHeader>
            <DialogTitle>
              {editingCat ? "Ubah Kategori" : "Tambah Kategori"}
            </DialogTitle>
            <DialogDescription>
              Masukkan nama kategori produk (maksimal 30 karakter).
            </DialogDescription>
          </DialogHeader>
          <form onSubmit={handleSaveCat} className="space-y-4">
            <div className="space-y-2">
              <Label htmlFor="cat-name-input">Nama kategori</Label>
              <Input
                id="cat-name-input"
                autoFocus
                maxLength={30}
                value={catName}
                placeholder="Contoh: Paket"
                disabled={saving}
                onChange={(e) => {
                  setCatError(null);
                  setCatName(e.target.value);
                }}
              />
              {catError && (
                <p className="text-xs text-destructive">{catError}</p>
              )}
            </div>
            <DialogFooter>
              <Button
                type="button"
                variant="outline"
                disabled={saving}
                onClick={() => setFormOpen(false)}
              >
                Batal
              </Button>
              <Button type="submit" disabled={saving}>
                {saving && <Loader2 className="size-4 animate-spin" />}
                Simpan
              </Button>
            </DialogFooter>
          </form>
        </DialogContent>
      </Dialog>

      <AlertDialog
        open={deleteTarget !== null}
        onOpenChange={(o) => !deleting && !o && setDeleteTarget(null)}
      >
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>
              Hapus kategori {deleteTarget?.cat.name}?
            </AlertDialogTitle>
            <AlertDialogDescription>
              {deleteTarget &&
                `${deleteTarget.affectedProducts} produk akan menjadi "Tanpa kategori" dan ${deleteTarget.affectedDiscounts} diskon terkait akan terdampak (dinonaktifkan bila tidak punya kategori lain).`}
            </AlertDialogDescription>
          </AlertDialogHeader>
          <AlertDialogFooter>
            <AlertDialogCancel disabled={deleting}>Batal</AlertDialogCancel>
            <AlertDialogAction
              variant="destructive"
              disabled={deleting}
              onClick={() => {
                void handleConfirmDelete();
              }}
            >
              {deleting && <Loader2 className="size-4 animate-spin" />}
              Hapus Kategori
            </AlertDialogAction>
          </AlertDialogFooter>
        </AlertDialogContent>
      </AlertDialog>
    </>
  );
}
