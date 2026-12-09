import { jsPDF } from "jspdf";

import { PaymentMethod } from "@/gen/pos/v1/sale_pb";
import type { GetSalesReportResponse } from "@/gen/pos/v1/report_pb";
import { formatRupiah } from "@/lib/format";

export function downloadSalesReportPdf(params: {
  storeName: string;
  from: string;
  to: string;
  report: GetSalesReportResponse;
}) {
  const { storeName, from, to, report } = params;
  const doc = new jsPDF({ orientation: "portrait", unit: "mm", format: "a4" });
  const pageWidth = doc.internal.pageSize.getWidth();
  const pageHeight = doc.internal.pageSize.getHeight();
  const margin = 14;
  let y = 16;

  const ensureSpace = (needed: number) => {
    if (y + needed > pageHeight - 16) {
      doc.addPage();
      y = 16;
    }
  };

  doc.setFont("helvetica", "bold");
  doc.setFontSize(14);
  doc.text(storeName || "Toko POS", margin, y);
  y += 6;
  doc.setFontSize(11);
  doc.text("Laporan Penjualan", margin, y);
  y += 5;
  doc.setFont("helvetica", "normal");
  doc.setFontSize(9);
  doc.text(`Periode: ${from} s/d ${to} (WIB)`, margin, y);
  y += 8;

  const s = report.summary;
  if (s) {
    doc.setFont("helvetica", "bold");
    doc.setFontSize(10);
    doc.text("Ringkasan", margin, y);
    y += 5;

    const rows = [
      ["Omzet Bruto (Subtotal)", formatRupiah(Number(s.grossSubtotal))],
      ["Total Diskon", `-${formatRupiah(Number(s.totalDiscount))}`],
      ["Omzet Bersih", formatRupiah(Number(s.netRevenue))],
      ["Jumlah Transaksi Berhasil", String(s.paidCount)],
      ["Rata-rata per Transaksi", formatRupiah(Number(s.averageOrderValue))],
      [
        "Transaksi Dibatalkan",
        `${s.voidedCount} transaksi (${formatRupiah(Number(s.voidedAmount))})`,
      ],
    ];
    doc.setFont("helvetica", "normal");
    doc.setFontSize(9);
    for (const [label, val] of rows) {
      ensureSpace(6);
      doc.text(label, margin, y);
      doc.text(val, pageWidth - margin, y, { align: "right" });
      y += 5;
    }
    y += 4;
  }

  const drawSectionTable = (
    title: string,
    headers: string[],
    bodyRows: string[][],
  ) => {
    if (bodyRows.length === 0) return;
    ensureSpace(16);
    doc.setFont("helvetica", "bold");
    doc.setFontSize(10);
    doc.text(title, margin, y);
    y += 5;

    doc.setFontSize(8.5);
    const colW = (pageWidth - margin * 2) / headers.length;
    headers.forEach((h, idx) => {
      doc.text(h, margin + idx * colW, y);
    });
    y += 2;
    doc.line(margin, y, pageWidth - margin, y);
    y += 4;

    doc.setFont("helvetica", "normal");
    for (const r of bodyRows) {
      ensureSpace(6);
      r.forEach((cell, idx) => {
        const txt = cell.length > 28 ? `${cell.slice(0, 27)}…` : cell;
        doc.text(txt, margin + idx * colW, y);
      });
      y += 5;
    }
    y += 4;
  };

  drawSectionTable(
    "Per Metode Pembayaran",
    ["Metode", "Transaksi", "Omzet"],
    report.byPaymentMethod.map((m) => [
      m.paymentMethod === PaymentMethod.QRIS ? "QRIS" : "Cash",
      String(m.transactionCount),
      formatRupiah(Number(m.netRevenue)),
    ]),
  );

  drawSectionTable(
    "Per Kasir",
    ["Kasir", "Transaksi", "Diskon", "Omzet Bersih"],
    report.byCashier.map((c) => [
      c.cashierName,
      String(c.transactionCount),
      formatRupiah(Number(c.totalDiscount)),
      formatRupiah(Number(c.netRevenue)),
    ]),
  );

  drawSectionTable(
    "Top Produk",
    ["Produk", "Qty", "Omzet"],
    report.topProducts.slice(0, 15).map((p) => [
      p.productName,
      String(p.totalQty),
      formatRupiah(Number(p.totalRevenue)),
    ]),
  );

  doc.save(`laporan-penjualan_${from}_sd_${to}.pdf`);
}
