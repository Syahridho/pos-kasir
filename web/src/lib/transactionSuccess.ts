export type TransactionSuccessItem = {
  name: string;
  price: number;
  qty: number;
  subtotal: number;
};

export type TransactionSuccessData = {
  receiptNo: string;
  createdAt: string;
  cashierName: string;
  cashierRole: "owner" | "cashier";
  cashierInitials: string;
  paymentMethod: "cash" | "qris";
  transactionType: string;
  items: TransactionSuccessItem[];
  subtotal: number;
  discountAmount: number;
  discountName?: string;
  total: number;
  cashReceived?: number;
  change?: number;
};

/**
 * Memformat ISO timestamp ke format bahasa Indonesia lengkap dalam WIB,
 * contoh: "16 Desember 2026, 13:24 WIB".
 */
export function formatTransactionWibDateTime(iso: string): string {
  const date = new Date(iso);
  if (Number.isNaN(date.getTime())) return "-";
  const datePart = new Intl.DateTimeFormat("id-ID", {
    timeZone: "Asia/Jakarta",
    day: "numeric",
    month: "long",
    year: "numeric",
  }).format(date);
  const timePart = new Intl.DateTimeFormat("id-ID", {
    timeZone: "Asia/Jakarta",
    hour: "2-digit",
    minute: "2-digit",
    hour12: false,
  })
    .format(date)
    .replace(".", ":");
  return `${datePart}, ${timePart} WIB`;
}
