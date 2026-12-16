import { formatRupiah } from "@/lib/format";

export type ReceiptItemData = {
  name: string;
  price: number;
  qty: number;
  subtotal: number;
};

export type StoreReceiptSettingsData = {
  storeName: string;
  address: string;
  phone: string;
  footerText: string;
};

export type ReceiptData = {
  transactionId: string;
  receiptNo: string;
  createdAt: string;
  cashierName: string;
  paymentMethod: "cash" | "qris";
  items: ReceiptItemData[];
  total: number;
  cashReceived: number;
  change: number;
  subtotal?: number;
  discountAmount?: number;
  discountName?: string;
  couponCode?: string;
  status?: string;
  voidedAt?: string;
  voidedByName?: string;
  voidReasonCode?: string;
  voidNote?: string;
  refundAmount?: number;
  refundMethod?: string;
  source?: string;
  needsReview?: boolean;
  reviewReason?: string;
  clientReceiptNo?: string;
  hasProof?: boolean;
  proofId?: string;
  store: StoreReceiptSettingsData;
};

export const RECEIPT_COLUMNS = 32;

const ESC = 0x1b;
const GS = 0x1d;

export const ESC_INIT = [ESC, 0x40];
export const ESC_ALIGN_LEFT = [ESC, 0x61, 0x00];
export const ESC_ALIGN_CENTER = [ESC, 0x61, 0x01];
export const ESC_BOLD_ON = [ESC, 0x45, 0x01];
export const ESC_BOLD_OFF = [ESC, 0x45, 0x00];
export const GS_CUT_PARTIAL = [GS, 0x56, 0x42, 0x00];

export function normalizeAscii(input: string): string {
  return input
    .normalize("NFKD")
    .replace(/[\u0300-\u036f]/g, "")
    .replace(/[^\x20-\x7E]/g, " ")
    .replace(/\s+/g, " ")
    .trim();
}

export function wrapLines(text: string, width = RECEIPT_COLUMNS): string[] {
  const clean = normalizeAscii(text);
  if (!clean) return [""];
  const words = clean.split(" ");
  const lines: string[] = [];
  let current = "";

  for (const word of words) {
    if (word.length > width) {
      if (current) {
        lines.push(current);
        current = "";
      }
      for (let i = 0; i < word.length; i += width) {
        lines.push(word.slice(i, i + width));
      }
      continue;
    }
    const candidate = current ? `${current} ${word}` : word;
    if (candidate.length <= width) {
      current = candidate;
    } else {
      lines.push(current);
      current = word;
    }
  }
  if (current) lines.push(current);
  return lines;
}

export function formatPairLine(
  left: string,
  right: string,
  width = RECEIPT_COLUMNS,
): string {
  const l = normalizeAscii(left);
  const r = normalizeAscii(right);
  const minGap = 1;
  const maxLeft = Math.max(1, width - r.length - minGap);
  const clippedLeft = l.length > maxLeft ? l.slice(0, maxLeft) : l;
  const spaces = Math.max(minGap, width - clippedLeft.length - r.length);
  return `${clippedLeft}${" ".repeat(spaces)}${r}`;
}

export function formatReceiptDateTime(iso: string): string {
  const d = new Date(iso);
  if (Number.isNaN(d.getTime())) return "-";
  return new Intl.DateTimeFormat("id-ID", {
    timeZone: "Asia/Jakarta",
    day: "2-digit",
    month: "2-digit",
    year: "numeric",
    hour: "2-digit",
    minute: "2-digit",
    hour12: false,
  }).format(d);
}

export function buildReceiptEscPos(receipt: ReceiptData): Uint8Array {
  const bytes: number[] = [];
  const pushBytes = (arr: number[]) => {
    for (const b of arr) bytes.push(b);
  };
  const pushLine = (text: string) => {
    const clean = normalizeAscii(text);
    for (let i = 0; i < clean.length; i++) {
      bytes.push(clean.charCodeAt(i));
    }
    bytes.push(0x0a);
  };
  const divider = "-".repeat(RECEIPT_COLUMNS);

  pushBytes(ESC_INIT);

  // Header toko (center)
  pushBytes(ESC_ALIGN_CENTER);
  pushBytes(ESC_BOLD_ON);
  for (const line of wrapLines(receipt.store.storeName || "Toko POS")) {
    pushLine(line);
  }
  pushBytes(ESC_BOLD_OFF);
  if (receipt.status === "voided") {
    pushBytes(ESC_BOLD_ON);
    pushLine("*** DIBATALKAN ***");
    pushBytes(ESC_BOLD_OFF);
  } else if (receipt.status === "offline_pending") {
    pushBytes(ESC_BOLD_ON);
    pushLine("** STRUK SEMENTARA (OFFLINE) **");
    pushBytes(ESC_BOLD_OFF);
    pushLine("Nomor resmi muncul saat sinkron");
  }
  if (receipt.store.address) {
    for (const line of wrapLines(receipt.store.address)) {
      pushLine(line);
    }
  }
  if (receipt.store.phone) {
    pushLine(`Telp: ${receipt.store.phone}`);
  }
  pushLine(divider);

  // Info transaksi (left)
  pushBytes(ESC_ALIGN_LEFT);
  pushLine(formatPairLine("No", receipt.receiptNo));
  pushLine(formatPairLine("Tgl", `${formatReceiptDateTime(receipt.createdAt)} WIB`));
  pushLine(formatPairLine("Kasir", receipt.cashierName || "Kasir"));
  pushLine(divider);

  // Daftar item
  for (const item of receipt.items) {
    for (const line of wrapLines(item.name)) {
      pushLine(line);
    }
    const qtyPrice = `${item.qty} x ${formatRupiah(item.price)}`;
    pushLine(formatPairLine(`  ${qtyPrice}`, formatRupiah(item.subtotal)));
  }
  pushLine(divider);

  // Total & pembayaran
  if ((receipt.discountAmount ?? 0) > 0) {
    const sub = receipt.subtotal ?? receipt.total + (receipt.discountAmount ?? 0);
    pushLine(formatPairLine("Subtotal", formatRupiah(sub)));
    const discLabel = receipt.couponCode
      ? `Diskon (${receipt.couponCode})`
      : receipt.discountName || "Diskon";
    pushLine(formatPairLine(discLabel, `-${formatRupiah(receipt.discountAmount ?? 0)}`));
  }
  pushBytes(ESC_BOLD_ON);
  pushLine(formatPairLine("TOTAL", formatRupiah(receipt.total)));
  pushBytes(ESC_BOLD_OFF);
  if (receipt.status === "voided") {
    pushBytes(ESC_BOLD_ON);
    pushLine("*** DIBATALKAN ***");
    pushBytes(ESC_BOLD_OFF);
  } else if (receipt.status === "offline_pending") {
    pushBytes(ESC_BOLD_ON);
    pushLine("** STRUK SEMENTARA (OFFLINE) **");
    pushBytes(ESC_BOLD_OFF);
    pushLine("Nomor resmi muncul saat sinkron");
  }

  pushLine(
    formatPairLine(
      "Metode",
      receipt.paymentMethod === "qris" ? "QRIS" : "Cash",
    ),
  );
  if (receipt.paymentMethod === "cash") {
    pushLine(formatPairLine("Tunai", formatRupiah(receipt.cashReceived)));
    pushLine(formatPairLine("Kembalian", formatRupiah(receipt.change)));
  }
  pushLine(divider);

  // Footer
  pushBytes(ESC_ALIGN_CENTER);
  for (const line of wrapLines(
    receipt.store.footerText || "Terima kasih",
  )) {
    pushLine(line);
  }

  // Feed & potong kertas
  bytes.push(0x0a, 0x0a, 0x0a, 0x0a);
  pushBytes(GS_CUT_PARTIAL);

  return new Uint8Array(bytes);
}
