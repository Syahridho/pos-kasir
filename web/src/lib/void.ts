export const VOID_REASONS = [
  { value: "salah_input", label: "Salah input item / qty" },
  { value: "pelanggan_batal", label: "Pelanggan batal membeli" },
  { value: "salah_harga", label: "Salah harga / diskon" },
  { value: "produk_habis", label: "Produk habis" },
  { value: "lainnya", label: "Lainnya" },
] as const;

export function voidReasonLabel(code: string): string {
  const found = VOID_REASONS.find((r) => r.value === code);
  return found ? found.label : code || "-";
}

export function validateVoidForm(params: {
  reasonCode: string;
  note: string;
  isOwner: boolean;
  ownerPin: string;
}): string | null {
  if (!params.reasonCode) {
    return "Pilih alasan pembatalan terlebih dahulu.";
  }
  if (params.reasonCode === "lainnya" && !params.note.trim()) {
    return "Catatan wajib diisi untuk alasan Lainnya.";
  }
  if (!params.isOwner && !/^\d{6}$/.test(params.ownerPin.trim())) {
    return "Masukkan PIN owner 6 digit.";
  }
  return null;
}
