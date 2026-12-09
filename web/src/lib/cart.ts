import type { Product } from "@/gen/pos/v1/product_pb";

export type CartItem = { product: Product; qty: number };

/** Total keranjang dalam integer rupiah. */
export const cartTotal = (items: readonly CartItem[]) =>
  items.reduce((sum, item) => sum + Number(item.product.price) * item.qty, 0);

/** Kembalian dari uang diterima (string digit) dikurangi total. */
export const cashChange = (cash: string, total: number) =>
  Number(cash || 0) - total;

/** Tombol bayar aktif hanya jika ada item, uang diisi, dan cukup. */
export const canPay = (itemCount: number, cash: string, change: number) =>
  itemCount > 0 && cash !== "" && change >= 0;
