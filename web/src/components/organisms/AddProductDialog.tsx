import type { FormEvent, ReactElement } from "react";
import { AlertCircle, Plus } from "lucide-react";

import { FormField } from "@/components/molecules/FormField";
import { ImagePicker } from "@/components/molecules/ImagePicker";
import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogHeader,
  DialogTitle,
  DialogTrigger,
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
import type { ProductCategory } from "@/gen/pos/v1/product_pb";

/** Data & handler form tambah produk, disediakan oleh useProductForm lewat Page. */
export type ProductFormProps = {
  name: string;
  price: string;
  categoryId: string;
  saving: boolean;
  nameError: string | null;
  priceError: string | null;
  formError: string | null;
  imagePreview: string | null;
  imageError: string | null;
  onNameChange: (value: string) => void;
  onPriceChange: (value: string) => void;
  onCategoryChange: (value: string) => void;
  onPickImage: (file: File) => void;
  onClearImage: () => void;
  onSubmit: (e: FormEvent<HTMLFormElement>) => void;
};

type AddProductDialogProps = {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  onCancel: () => void;
  form: ProductFormProps;
  categories?: ProductCategory[];
  /** Tombol pemicu; bawaannya tombol "Tambah produk". */
  trigger?: ReactElement;
};

export function AddProductDialog({
  open,
  onOpenChange,
  onCancel,
  form,
  categories = [],
  trigger,
}: AddProductDialogProps) {
  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogTrigger
        render={
          trigger ?? (
            <Button size="sm" variant="outline" className="h-9 px-3">
              <Plus />
              Tambah produk
            </Button>
          )
        }
      />
      <DialogContent className="sm:max-w-md">
        <DialogHeader>
          <DialogTitle>Tambah produk</DialogTitle>
          <DialogDescription>
            Isi nama dan harga jual produk baru.
          </DialogDescription>
        </DialogHeader>
        <form onSubmit={form.onSubmit} className="space-y-4">
          {form.formError && (
            <p className="flex items-start gap-2 rounded-lg border border-destructive/40 bg-destructive/10 p-3 text-sm text-destructive">
              <AlertCircle className="mt-0.5 size-4 shrink-0" />
              {form.formError}
            </p>
          )}
          <FormField
            id="product-name"
            label="Nama"
            autoFocus
            value={form.name}
            onChange={form.onNameChange}
            placeholder="Kopi Susu"
            error={form.nameError}
            disabled={form.saving}
          />
          <FormField
            id="product-price"
            label="Harga"
            inputMode="numeric"
            value={form.price}
            onChange={form.onPriceChange}
            placeholder="18000"
            error={form.priceError}
            disabled={form.saving}
          />
          <div className="space-y-2">
            <Label htmlFor="product-category">Kategori</Label>
            <Select
              value={form.categoryId || "__none__"}
              onValueChange={(v) =>
                form.onCategoryChange(v === "__none__" || !v ? "" : v)
              }
              disabled={form.saving}
            >
              <SelectTrigger id="product-category" className="w-full">
                <SelectValue placeholder="Pilih kategori" />
              </SelectTrigger>
              <SelectContent>
                <SelectGroup>
                  <SelectLabel>Kategori Produk</SelectLabel>
                  <SelectItem value="__none__">Tanpa kategori</SelectItem>
                  {categories.map((cat) => (
                    <SelectItem key={cat.id} value={cat.id}>
                      {cat.name}
                    </SelectItem>
                  ))}
                </SelectGroup>
              </SelectContent>
            </Select>
          </div>
          <ImagePicker
            preview={form.imagePreview}
            error={form.imageError}
            disabled={form.saving}
            onPick={form.onPickImage}
            onClear={form.onClearImage}
          />
          <div className="flex justify-end gap-2 pt-2">
            <Button
              type="button"
              variant="outline"
              className="h-11 px-4"
              disabled={form.saving}
              onClick={onCancel}
            >
              Batal
            </Button>
            <Button type="submit" className="h-11 px-4" disabled={form.saving}>
              {form.saving ? "Menyimpan…" : "Simpan"}
            </Button>
          </div>
        </form>
      </DialogContent>
    </Dialog>
  );
}
