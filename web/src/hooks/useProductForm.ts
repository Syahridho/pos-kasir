import { useState, type FormEvent } from "react";

import { productClient, uploadImage } from "@/api";
import type { ProductFormProps } from "@/components/organisms/AddProductDialog";
import { validateImageFile } from "@/lib/image";
import { errorText } from "@/lib/pos";

type Params = {
  reload: () => Promise<void>;
  /** Tutup dialog setelah produk tersimpan (sebelum reload daftar). */
  onClose: () => void;
  onSaved: (name: string) => void;
};

export function useProductForm({ reload, onClose, onSaved }: Params) {
  const [name, setName] = useState("");
  const [price, setPrice] = useState("");
  const [categoryId, setCategoryId] = useState("");
  const [saving, setSaving] = useState(false);
  const [nameError, setNameError] = useState<string | null>(null);
  const [priceError, setPriceError] = useState<string | null>(null);
  const [formError, setFormError] = useState<string | null>(null);
  const [imageFile, setImageFile] = useState<File | null>(null);
  const [imagePreview, setImagePreview] = useState<string | null>(null);
  const [imageError, setImageError] = useState<string | null>(null);

  function changeName(value: string) {
    setName(value);
    if (nameError) setNameError(null);
  }

  function changePrice(value: string) {
    setPrice(value.replace(/\D/g, ""));
    if (priceError) setPriceError(null);
  }

  function pickImage(file: File) {
    const error = validateImageFile(file);
    if (error) {
      setImageError(error);
      return;
    }

    setImageError(null);
    setImageFile(file);
    setImagePreview((old) => {
      if (old) URL.revokeObjectURL(old);
      return URL.createObjectURL(file);
    });
  }

  function clearImage() {
    setImageFile(null);
    setImageError(null);
    setImagePreview((old) => {
      if (old) URL.revokeObjectURL(old);
      return null;
    });
  }

  function clearErrors() {
    setNameError(null);
    setPriceError(null);
    setFormError(null);
  }

  async function submit(e: FormEvent<HTMLFormElement>) {
    e.preventDefault();
    const cleanName = name.trim();
    const priceValue = Number(price);
    const nextNameError =
      cleanName === "" ? "Nama produk wajib diisi." : null;
    const nextPriceError =
      price.trim() === "" || !Number.isFinite(priceValue) || priceValue <= 0
        ? "Harga harus berupa angka lebih dari 0."
        : null;

    setNameError(nextNameError);
    setPriceError(nextPriceError);
    setFormError(null);
    if (nextNameError || nextPriceError) return;

    setSaving(true);
    try {
      let imageUrl = "";
      if (imageFile) {
        try {
          imageUrl = await uploadImage(imageFile);
        } catch (uploadErr) {
          setFormError(
            `Gambar gagal diunggah. ${uploadErr instanceof Error ? uploadErr.message : String(uploadErr)}`,
          );
          return;
        }
      }

      await productClient.createProduct({
        name: cleanName,
        price: BigInt(price),
        imageUrl,
        categoryId,
      });
      setName("");
      setPrice("");
      setCategoryId("");
      clearImage();
      onClose();
      await reload();
      onSaved(cleanName);
    } catch (err) {
      setFormError(`Produk gagal disimpan. ${errorText(err)}`);
    } finally {
      setSaving(false);
    }
  }

  const form: ProductFormProps = {
    name,
    price,
    categoryId,
    saving,
    nameError,
    priceError,
    formError,
    imagePreview,
    imageError,
    onNameChange: changeName,
    onPriceChange: changePrice,
    onCategoryChange: setCategoryId,
    onPickImage: pickImage,
    onClearImage: clearImage,
    onSubmit: submit,
  };

  return { form, clearErrors };
}
