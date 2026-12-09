import { useRef } from "react";
import { ImagePlus } from "lucide-react";

import { Button } from "@/components/ui/button";
import { Label } from "@/components/ui/label";

type ImagePickerProps = {
  preview: string | null;
  error: string | null;
  disabled: boolean;
  onPick: (file: File) => void;
  onClear: () => void;
};

export function ImagePicker({
  preview,
  error,
  disabled,
  onPick,
  onClear,
}: ImagePickerProps) {
  const fileInputRef = useRef<HTMLInputElement>(null);

  return (
    <div className="space-y-2">
      <Label htmlFor="product-image">Gambar (opsional)</Label>
      <input
        ref={fileInputRef}
        id="product-image"
        type="file"
        accept="image/jpeg,image/png,image/webp"
        className="sr-only"
        onChange={(e) => {
          const file = e.target.files?.[0];
          e.target.value = "";
          if (file) onPick(file);
        }}
        disabled={disabled}
      />
      {preview ? (
        <div className="space-y-2">
          <img
            src={preview}
            alt="Pratinjau gambar produk"
            className="h-32 w-full rounded-lg border object-cover"
          />
          <div className="flex gap-2">
            <Button
              type="button"
              variant="outline"
              className="h-11 px-4"
              disabled={disabled}
              onClick={() => fileInputRef.current?.click()}
            >
              Ganti gambar
            </Button>
            <Button
              type="button"
              variant="ghost"
              className="h-11 px-4"
              disabled={disabled}
              onClick={onClear}
            >
              Hapus
            </Button>
          </div>
        </div>
      ) : (
        <Button
          type="button"
          variant="outline"
          className="h-11 w-full justify-start px-4"
          disabled={disabled}
          onClick={() => fileInputRef.current?.click()}
        >
          <ImagePlus />
          Pilih gambar
        </Button>
      )}
      <p className="text-xs text-muted-foreground">
        JPG, PNG, atau WebP, maksimal 2 MB.
      </p>
      {error && <p className="text-sm text-destructive">{error}</p>}
    </div>
  );
}
