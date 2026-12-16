import { jsPDF } from "jspdf";

import { formatRupiah } from "@/lib/format";
import {
  formatPairLine,
  formatReceiptDateTime,
  wrapLines,
  type ReceiptData,
} from "@/lib/receiptEscPos";

const PAPER_WIDTH_MM = 58;
const MARGIN_MM = 3;
const LINE_HEIGHT_MM = 4.2;

export function buildReceiptPdf(receipt: ReceiptData): jsPDF {
  const lines: { text: string; bold?: boolean; center?: boolean }[] = [];
  const divider = "-".repeat(32);

  for (const l of wrapLines(receipt.store.storeName || "Toko POS")) {
    lines.push({ text: l, bold: true, center: true });
  }
  if (receipt.store.address) {
    for (const l of wrapLines(receipt.store.address)) {
      lines.push({ text: l, center: true });
    }
  }
  if (receipt.store.phone) {
    lines.push({ text: `Telp: ${receipt.store.phone}`, center: true });
  }
  if (receipt.status === "voided") {
    lines.push({ text: "*** DIBATALKAN ***", bold: true, center: true });
  } else if (receipt.status === "offline_pending") {
    lines.push({
      text: "** STRUK SEMENTARA (OFFLINE) **",
      bold: true,
      center: true,
    });
    lines.push({
      text: "Nomor resmi muncul saat sinkron",
      center: true,
    });
  }
  lines.push({ text: divider });

  lines.push({ text: formatPairLine("No", receipt.receiptNo) });
  lines.push({
    text: formatPairLine("Tgl", `${formatReceiptDateTime(receipt.createdAt)} WIB`),
  });
  lines.push({ text: formatPairLine("Kasir", receipt.cashierName || "Kasir") });
  lines.push({ text: divider });

  for (const item of receipt.items) {
    for (const l of wrapLines(item.name)) {
      lines.push({ text: l });
    }
    lines.push({
      text: formatPairLine(
        `  ${item.qty} x ${formatRupiah(item.price)}`,
        formatRupiah(item.subtotal),
      ),
    });
  }
  lines.push({ text: divider });

  if ((receipt.discountAmount ?? 0) > 0) {
    const sub = receipt.subtotal ?? receipt.total + (receipt.discountAmount ?? 0);
    lines.push({ text: formatPairLine("Subtotal", formatRupiah(sub)) });
    const discLabel = receipt.couponCode
      ? `Diskon (${receipt.couponCode})`
      : receipt.discountName || "Diskon";
    lines.push({
      text: formatPairLine(discLabel, `-${formatRupiah(receipt.discountAmount ?? 0)}`),
    });
  }
  lines.push({
    text: formatPairLine("TOTAL", formatRupiah(receipt.total)),
    bold: true,
  });
  lines.push({
    text: formatPairLine(
      "Metode",
      receipt.paymentMethod === "qris" ? "QRIS" : "Cash",
    ),
  });
  if (receipt.paymentMethod === "cash") {
    lines.push({
      text: formatPairLine("Tunai", formatRupiah(receipt.cashReceived)),
    });
    lines.push({
      text: formatPairLine("Kembalian", formatRupiah(receipt.change)),
    });
  }
  lines.push({ text: divider });

  for (const l of wrapLines(receipt.store.footerText || "Terima kasih")) {
    lines.push({ text: l, center: true });
  }

  const pageHeight = Math.max(60, lines.length * LINE_HEIGHT_MM + 12);
  const doc = new jsPDF({
    orientation: "portrait",
    unit: "mm",
    format: [PAPER_WIDTH_MM, pageHeight],
  });

  doc.setFont("courier", "normal");
  doc.setFontSize(8);

  let y = 6;
  for (const line of lines) {
    doc.setFont("courier", line.bold ? "bold" : "normal");
    if (line.center) {
      doc.text(line.text, PAPER_WIDTH_MM / 2, y, { align: "center" });
    } else {
      doc.text(line.text, MARGIN_MM, y);
    }
    y += LINE_HEIGHT_MM;
  }

  return doc;
}

export function downloadReceiptPdf(receipt: ReceiptData): void {
  const doc = buildReceiptPdf(receipt);
  const safeNo = receipt.receiptNo.replace(/[^a-zA-Z0-9_-]/g, "_");
  doc.save(`struk-${safeNo}.pdf`);
}
