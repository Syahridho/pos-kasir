import { useEffect, useState, type FormEvent } from "react";
import { AlertTriangle, Loader2, RefreshCw } from "lucide-react";

import { imageSrc } from "@/api";
import { CurrencyInput } from "@/components/atoms/CurrencyInput";
import { FormField } from "@/components/molecules/FormField";
import { ImagePicker } from "@/components/molecules/ImagePicker";
import { Alert, AlertDescription } from "@/components/ui/alert";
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
import { Button } from "@/components/ui/button";
import { Checkbox } from "@/components/ui/checkbox";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { Label } from "@/components/ui/label";
import {
  Select,
  SelectContent,
  SelectGroup,
  SelectItem,
  SelectLabel,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import type { Product, ProductCategory } from "@/gen/pos/v1/product_pb";
import { validateImageFile } from "@/lib/image";
import { errorText } from "@/lib/pos";

type ProductFormDialogProps = {
  open: boolean;
  editing: Product | null;
  categories: ProductCategory[];
  onOpenChange: (open: boolean) => void;
  onCreate: (input: {
    name: string;
    price: number;
    categoryId: string;
    imageFile: File | null;
  }) => Promise<void>;
  onUpdate: (input: {
    id: string;
    name: string;
    price: number;
    categoryId: string;
    imageFile: File | null;
    clearImage: boolean;
    updatedAt: string;
  }) => Promise<void>;
  onReloadConflict: () => Promise<void>;
  onOpenStock?: () => void;
};

export function ProductFormDialog({
  open,
  editing,
  categories,
  onOpenChange,
  onCreate,
  onUpdate,
  onReloadConflict,
  onOpenStock,
}: ProductFormDialogProps) {
  const isEdit = editing !== null;

  const [name, setName] = useState("");
  const [price, setPrice] = useState(0);
  const [hasPriceInput, setHasPriceInput] = useState(false);
  const [categoryId, setCategoryId] = useState("");
  const [imageFile, setImageFile] = useState<File | null>(null);
  const [imagePreview, setImagePreview] = useState<string | null>(null);
  const [clearImage, setClearImage] = useState(false);
  const [addMore, setAddMore] = useState(false);

  const [submitted, setSubmitted] = useState(false);
  const [touched, setTouched] = useState<{ name?: boolean; price?: boolean }>({});
  const [imageError, setImageError] = useState<string | null>(null);
  const [submitError, setSubmitError] = useState<string | null>(null);
  const [isConflict, setIsConflict] = useState(false);
  const [saving, setSaving] = useState(false);
  const [confirmDiscard, setConfirmDiscard] = useState(false);

  const resetForm = (target: Product | null) => {
    setSubmitted(false);
    setTouched({});
    setImageError(null);
    setSubmitError(null);
    setIsConflict(false);
    setImageFile(null);
    setClearImage(false);
    if (target) {
      setName(target.name);
      setPrice(Number(target.price));
      setHasPriceInput(true);
      setCategoryId(target.categoryId || "");
      setImagePreview(target.imageUrl ? imageSrc(target.imageUrl) : null);
    } else {
      setName("");
      setPrice(0);
      setHasPriceInput(false);
      setCategoryId("");
      setImagePreview(null);
    }
  };

  useEffect(() => {
    if (!open) return;
    resetForm(editing);
    setAddMore(false);
  }, [open, editing]);

  const numericPrice = price;
  const nameErr =
    !name.trim()
      ? "Nama produk wajib diisi."
      : name.trim().length > 100
        ? "Nama maksimal 100 karakter."
        : null;
  const priceErr =
    !hasPriceInput && price === 0
      ? "Harga wajib diisi."
      : Number.isNaN(numericPrice) || numericPrice < 0 || numericPrice > 100_000_000
        ? "Harga tidak valid (0 s/d Rp100.000.000)."
        : null;

  const isDirty = isEdit
    ? name.trim() !== editing.name ||
      price !== Number(editing.price) ||
      categoryId !== (editing.categoryId || "") ||
      imageFile !== null ||
      clearImage
    : Boolean(name.trim() || price > 0 || categoryId || imageFile);

  const priceChanged = isEdit && price !== Number(editing.price);

  const handleClose = (next: boolean) => {
    if (!next && !saving) {
      if (isDirty) {
        setConfirmDiscard(true);
        return;
      }
      onOpenChange(false);
    }
  };

  const handlePickImage = (file: File) => {
    const err = validateImageFile(file);
    if (err) {
      setImageError(err);
      return;
    }
    setImageError(null);
    setImageFile(file);
    setClearImage(false);
    const reader = new FileReader();
    reader.onload = () => setImagePreview(String(reader.result ?? ""));
    reader.readAsDataURL(file);
  };

  const handleClearImage = () => {
    setImageFile(null);
    setImagePreview(null);
    setImageError(null);
    if (isEdit && editing.imageUrl) {
      setClearImage(true);
    }
  };

  const handleSubmit = async (e: FormEvent) => {
    e.preventDefault();
    if (saving) return;
    setSubmitted(true);
    setSubmitError(null);
    setIsConflict(false);
    if (nameErr || priceErr || imageError) return;

    setSaving(true);
    try {
      if (isEdit) {
        await onUpdate({
          id: editing.id,
          name: name.trim(),
          price: numericPrice,
          categoryId,
          imageFile,
          clearImage,
          updatedAt: editing.updatedAt,
        });
        onOpenChange(false);
      } else {
        await onCreate({
          name: name.trim(),
          price: numericPrice,
          categoryId,
          imageFile,
        });
        if (addMore) {
          resetForm(null);
        } else {
          onOpenChange(false);
        }
      }
    } catch (err) {
      const msg = errorText(err);
      setSubmitError(msg);
      if (msg.toLowerCase().includes("diubah pengguna lain")) {
        setIsConflict(true);
      }
    } finally {
      setSaving(false);
    }
  };

  return (
    <>
      <Dialog open={open} onOpenChange={handleClose}>
        <DialogContent className="flex max-h-[90vh] flex-col gap-0 p-0 sm:max-w-lg">
          <DialogHeader className="px-6 pt-6 pb-3">
            <DialogTitle>{isEdit ? "Ubah Produk" : "Tambah Produk"}</DialogTitle>
            <DialogDescription>
              {isEdit
                ? "Perbarui detail produk. Perubahan harga berlaku untuk transaksi berikutnya."
                : "Isi informasi produk baru untuk ditampilkan di kasir."}
            </DialogDescription>
          </DialogHeader>

          <form
            onSubmit={handleSubmit}
            noValidate
            className="flex min-h-0 flex-1 flex-col"
          >
            <div className="flex-1 space-y-4 overflow-y-auto px-6 py-2">
              <FormField
                id="prod-name"
                label="Nama produk"
                autoFocus
                value={name}
                placeholder="Kopi Susu"
                error={submitted || touched.name ? nameErr : null}
                disabled={saving}
                onChange={(v) => {
                  setTouched((t) => ({ ...t, name: true }));
                  setName(v);
                }}
              />

              <div className="space-y-1.5">
                <Label htmlFor="prod-price">Harga</Label>
                <CurrencyInput
                  id="prod-price"
                  value={price}
                  placeholder="15.000"
                  disabled={saving}
                  aria-invalid={Boolean((submitted || touched.price) && priceErr)}
                  onChange={(v) => {
                    setTouched((t) => ({ ...t, price: true }));
                    setHasPriceInput(true);
                    setPrice(v);
                  }}
                />
                {(submitted || touched.price) && priceErr && (
                  <p role="alert" className="text-xs text-destructive">
                    {priceErr}
                  </p>
                )}
              </div>

              {priceChanged && (
                <Alert className="border-amber-500/40 bg-amber-500/10 text-amber-900 dark:text-amber-200">
                  <AlertTriangle className="size-4" />
                  <AlertDescription className="text-xs">
                    Harga baru hanya berlaku untuk transaksi berikutnya.
                  </AlertDescription>
                </Alert>
              )}

              <div className="space-y-2">
                <Label htmlFor="prod-category">Kategori</Label>
                <Select
                  value={categoryId || "none"}
                  onValueChange={(v) =>
                    setCategoryId(!v || v === "none" ? "" : v)
                  }
                  disabled={saving}
                >
                  <SelectTrigger id="prod-category" className="w-full">
                    <SelectValue placeholder="Pilih kategori">
                      {categoryId
                        ? (categories.find((c) => c.id === categoryId)?.name ??
                          "Tanpa kategori")
                        : "Tanpa kategori"}
                    </SelectValue>
                  </SelectTrigger>
                  <SelectContent>
                    <SelectGroup>
                      <SelectLabel>Kategori Produk</SelectLabel>
                      <SelectItem value="none">Tanpa kategori</SelectItem>
                      {categories.map((c) => (
                        <SelectItem key={c.id} value={c.id}>
                          {c.name}
                        </SelectItem>
                      ))}
                    </SelectGroup>
                  </SelectContent>
                </Select>
              </div>

              <div className="space-y-2">
                <Label>Gambar produk (opsional)</Label>
                <ImagePicker
                  preview={imagePreview}
                  error={imageError}
                  disabled={saving}
                  onPick={handlePickImage}
                  onClear={handleClearImage}
                />
              </div>

              {isEdit && (
                <div className="flex items-center justify-between rounded-md border bg-muted/30 px-3 py-2 text-xs">
                  <span className="text-muted-foreground">
                    Stok:{" "}
                    <span className="font-medium text-foreground">
                      {editing.trackStock
                        ? `${editing.stockQuantity} unit`
                        : "Tidak dilacak"}
                    </span>
                  </span>
                  {onOpenStock && (
                    <Button
                      type="button"
                      variant="link"
                      size="xs"
                      className="h-auto p-0 text-xs"
                      onClick={onOpenStock}
                    >
                      Atur stok
                    </Button>
                  )}
                </div>
              )}

              {!isEdit && (
                <label className="flex cursor-pointer items-center gap-2 text-xs text-muted-foreground">
                  <Checkbox
                    checked={addMore}
                    onCheckedChange={(v) => setAddMore(v === true)}
                  />
                  <span>Tambah lagi setelah disimpan</span>
                </label>
              )}

              {submitError && (
                <Alert variant="destructive">
                  <AlertDescription className="flex items-center justify-between gap-2 text-xs">
                    <span>{submitError}</span>
                    {isConflict && (
                      <Button
                        type="button"
                        size="xs"
                        variant="outline"
                        onClick={() => {
                          void onReloadConflict().then(() => onOpenChange(false));
                        }}
                      >
                        <RefreshCw className="size-3" />
                        Muat ulang data
                      </Button>
                    )}
                  </AlertDescription>
                </Alert>
              )}
            </div>

            <DialogFooter className="shrink-0 border-t bg-background px-6 py-4">
              <Button
                type="button"
                variant="outline"
                disabled={saving}
                onClick={() => handleClose(false)}
              >
                Batal
              </Button>
              <Button
                type="submit"
                disabled={saving || (isEdit && !isDirty)}
              >
                {saving && <Loader2 className="size-4 animate-spin" />}
                {saving ? "Menyimpan..." : "Simpan"}
              </Button>
            </DialogFooter>
          </form>
        </DialogContent>
      </Dialog>

      <AlertDialog open={confirmDiscard} onOpenChange={setConfirmDiscard}>
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>Batalkan perubahan?</AlertDialogTitle>
            <AlertDialogDescription>
              Perubahan pada form produk belum disimpan dan akan hilang.
            </AlertDialogDescription>
          </AlertDialogHeader>
          <AlertDialogFooter>
            <AlertDialogCancel>Lanjut ubah</AlertDialogCancel>
            <AlertDialogAction
              variant="destructive"
              onClick={() => {
                setConfirmDiscard(false);
                onOpenChange(false);
              }}
            >
              Buang perubahan
            </AlertDialogAction>
          </AlertDialogFooter>
        </AlertDialogContent>
      </AlertDialog>
    </>
  );
}
