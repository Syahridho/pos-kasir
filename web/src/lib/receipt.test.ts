import { describe, expect, it, vi } from "vitest";

import { PrinterManager } from "@/lib/printer/printerManager";
import { withTimeout, type ReceiptPrinter } from "@/lib/printer/types";
import {
  buildReceiptEscPos,
  ESC_ALIGN_CENTER,
  ESC_BOLD_ON,
  ESC_INIT,
  formatPairLine,
  GS_CUT_PARTIAL,
  RECEIPT_COLUMNS,
  wrapLines,
  type ReceiptData,
} from "@/lib/receiptEscPos";
import { buildReceiptPdf } from "@/lib/receiptPdf";

const sampleReceipt: ReceiptData = {
  transactionId: "11111111-1111-1111-1111-111111111111",
  receiptNo: "KSR1-20261209-0109",
  createdAt: "2026-12-09T12:00:00Z",
  cashierName: "Sari",
  paymentMethod: "cash",
  items: [
    {
      name: "Kopi Susu Gula Aren Spesial Ukuran Besar Sekali",
      price: 18000,
      qty: 2,
      subtotal: 36000,
    },
  ],
  total: 36000,
  cashReceived: 50000,
  change: 14000,
  store: {
    storeName: "Kopi Nusantara",
    address: "Jl. Merdeka 10",
    phone: "08123456789",
    footerText: "Terima kasih!",
  },
};

function hasSequence(bytes: Uint8Array, seq: number[]): boolean {
  for (let i = 0; i <= bytes.length - seq.length; i++) {
    if (seq.every((b, j) => bytes[i + j] === b)) return true;
  }
  return false;
}

describe("receiptEscPos", () => {
  it("wraps long names within 32 columns", () => {
    const lines = wrapLines(sampleReceipt.items[0].name, RECEIPT_COLUMNS);
    expect(lines.length).toBeGreaterThan(1);
    for (const l of lines) {
      expect(l.length).toBeLessThanOrEqual(RECEIPT_COLUMNS);
    }
  });

  it("formats pair lines to exact 32 columns with Rupiah", () => {
    const line = formatPairLine("TOTAL", "Rp36.000", RECEIPT_COLUMNS);
    expect(line.length).toBe(RECEIPT_COLUMNS);
    expect(line.endsWith("Rp36.000")).toBe(true);
  });

  it("builds valid ESC/POS bytes with init, center, bold, and cut", () => {
    const bytes = buildReceiptEscPos(sampleReceipt);
    expect(bytes[0]).toBe(ESC_INIT[0]);
    expect(bytes[1]).toBe(ESC_INIT[1]);
    expect(hasSequence(bytes, ESC_ALIGN_CENTER)).toBe(true);
    expect(hasSequence(bytes, ESC_BOLD_ON)).toBe(true);
    expect(hasSequence(bytes, GS_CUT_PARTIAL)).toBe(true);

    const text = new TextDecoder().decode(bytes);
    expect(text).toContain("Kopi Nusantara");
    expect(text).toContain("KSR1-20261209-0109");
    expect(text).toContain("Rp36.000");
    expect(text).toContain("Rp14.000");
  });
});

describe("receiptPdf", () => {
  it("builds a 58mm PDF document", () => {
    const doc = buildReceiptPdf(sampleReceipt);
    const width = doc.internal.pageSize.getWidth();
    expect(Math.round(width)).toBe(58);
  });
});

describe("PrinterManager", () => {
  it("returns unsupported when no driver is supported", async () => {
    const driver: ReceiptPrinter = {
      kind: "serial",
      isSupported: () => false,
      detectSaved: vi.fn(),
      requestConnect: vi.fn(),
      writeBytes: vi.fn(),
    };
    const mgr = new PrinterManager([driver]);
    const res = await mgr.checkStatus();
    expect(res.status).toBe("unsupported");
  });

  it("retries once on write failure and succeeds", async () => {
    const writeBytes = vi
      .fn()
      .mockRejectedValueOnce(new Error("timeout"))
      .mockResolvedValueOnce(undefined);
    const driver: ReceiptPrinter = {
      kind: "serial",
      isSupported: () => true,
      detectSaved: async () => ({ name: "Mock Printer", driver: "serial" }),
      requestConnect: async () => ({ name: "Mock Printer", driver: "serial" }),
      writeBytes,
    };
    const mgr = new PrinterManager([driver]);
    const status = await mgr.checkStatus();
    expect(status.status).toBe("connected");

    await mgr.printWithRetry(new Uint8Array([1, 2, 3]));
    expect(writeBytes).toHaveBeenCalledTimes(2);
  });

  it("throws when both attempts fail or timeout", async () => {
    const writeBytes = vi.fn().mockRejectedValue(new Error("disconnected"));
    const driver: ReceiptPrinter = {
      kind: "serial",
      isSupported: () => true,
      detectSaved: async () => ({ name: "Mock Printer", driver: "serial" }),
      requestConnect: async () => ({ name: "Mock Printer", driver: "serial" }),
      writeBytes,
    };
    const mgr = new PrinterManager([driver]);
    await mgr.checkStatus();
    await expect(mgr.printWithRetry(new Uint8Array([1]))).rejects.toThrow(
      "disconnected",
    );
    expect(writeBytes).toHaveBeenCalledTimes(2);
  });

  it("rejects timed-out promises", async () => {
    const never = new Promise<void>(() => {});
    await expect(withTimeout(never, 20, "timeout")).rejects.toThrow("timeout");
  });
});
