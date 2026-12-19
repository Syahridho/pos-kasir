// @vitest-environment jsdom
import "@testing-library/jest-dom/vitest";
import {
  act,
  cleanup,
  fireEvent,
  render,
  screen,
  waitFor,
} from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";

import { TransactionSuccessDialog } from "@/components/organisms/TransactionSuccessDialog";
import {
  formatTransactionWibDateTime,
  type TransactionSuccessData,
} from "@/lib/transactionSuccess";

afterEach(cleanup);

const cashData: TransactionSuccessData = {
  receiptNo: "KSR1-20261216-0001",
  createdAt: "2026-12-16T06:24:00.000Z", // 13:24 WIB
  cashierName: "Rina Sari",
  cashierRole: "cashier",
  cashierInitials: "RS",
  paymentMethod: "cash",
  transactionType: "Penjualan Kasir",
  items: [
    { name: "Kopi Susu", price: 18000, qty: 2, subtotal: 36000 },
    { name: "Roti Bakar", price: 14000, qty: 1, subtotal: 14000 },
  ],
  subtotal: 50000,
  discountAmount: 5000,
  discountName: "Promo Pagi",
  total: 45000,
  cashReceived: 50000,
  change: 5000,
};

describe("TransactionSuccessDialog", () => {
  it("formats WIB Indonesian date time properly", () => {
    expect(formatTransactionWibDateTime("2026-12-16T06:24:00.000Z")).toBe(
      "16 Desember 2026, 13:24 WIB",
    );
  });

  it("renders store-style Cash confirmation, copies receiptNo, expands accordion items, and focuses Transaksi Baru", async () => {
    const onPrint = vi.fn();
    const onClose = vi.fn();
    const writeText = vi.fn().mockResolvedValue(undefined);
    Object.defineProperty(navigator, "clipboard", {
      value: { writeText },
      configurable: true,
    });

    render(
      <TransactionSuccessDialog
        open
        data={cashData}
        canPrint
        onPrint={onPrint}
        onClose={onClose}
      />,
    );

    expect(screen.getByRole("dialog")).toBeInTheDocument();
    expect(screen.getByText("Transaksi berhasil")).toHaveClass("sr-only");
    expect(screen.getByRole("status")).toHaveTextContent(
      "Transaksi berhasil, total Rp45.000",
    );

    expect(screen.getByText("Lunas")).toBeInTheDocument();
    expect(screen.getByText("16 Desember 2026, 13:24 WIB")).toBeInTheDocument();
    expect(screen.getByText("Total dibayar")).toBeInTheDocument();
    expect(screen.getByText("Rp45.000")).toBeInTheDocument();
    expect(screen.getByText("Uang diterima")).toBeInTheDocument();
    expect(screen.getByText("Rp50.000")).toBeInTheDocument();
    expect(screen.getByText("Kembalian")).toBeInTheDocument();
    expect(screen.getByText("Rp5.000")).toBeInTheDocument();

    expect(screen.getByText("KSR1-20261216-0001")).toBeInTheDocument();
    expect(screen.getByText("Rina Sari")).toBeInTheDocument();
    expect(screen.getAllByText("Kasir")).toHaveLength(2);
    expect(screen.getByText("Tunai (Cash)")).toBeInTheDocument();
    expect(screen.getByText("Penjualan Kasir")).toBeInTheDocument();

    // Fokus awal pada "Transaksi Baru"
    const newTxBtn = screen.getByRole("button", { name: "Transaksi Baru" });
    await waitFor(() => {
      expect(newTxBtn).toHaveFocus();
    });

    // Salin nomor transaksi
    const copyBtn = screen.getByRole("button", {
      name: "Salin nomor transaksi",
    });
    await act(async () => {
      fireEvent.click(copyBtn);
    });
    expect(writeText).toHaveBeenCalledWith("KSR1-20261216-0001");
    expect(screen.getByText("Tersalin")).toBeInTheDocument();

    // Accordion Rincian item awalnya tertutup
    expect(screen.queryByText("Kopi Susu")).toBeNull();

    // Buka accordion Rincian item (2)
    fireEvent.click(
      screen.getByRole("button", { name: /Rincian item \(2\)/i }),
    );
    expect(screen.getByText("Kopi Susu")).toBeInTheDocument();
    expect(screen.getByText("2 x Rp18.000")).toBeInTheDocument();
    expect(screen.getByText("Diskon (Promo Pagi)")).toBeInTheDocument();
    expect(screen.getByText("-Rp5.000")).toBeInTheDocument();

    // Tombol Cetak Struk & Transaksi Baru
    fireEvent.click(screen.getByRole("button", { name: /Cetak Struk/i }));
    expect(onPrint).toHaveBeenCalledTimes(1);

    fireEvent.click(newTxBtn);
    expect(onClose).toHaveBeenCalledTimes(1);
  });

  it("renders non-cash QRIS transaction without cashReceived/change rows and supports close button X", () => {
    const onClose = vi.fn();
    const qrisData: TransactionSuccessData = {
      ...cashData,
      paymentMethod: "qris",
      discountAmount: 0,
      discountName: undefined,
      subtotal: 19980,
      total: 19980,
      cashReceived: undefined,
      change: undefined,
    };

    render(
      <TransactionSuccessDialog
        open
        data={qrisData}
        canPrint
        onPrint={vi.fn()}
        onClose={onClose}
      />,
    );

    expect(screen.getByText("QRIS")).toBeInTheDocument();
    expect(screen.getByText("Rp19.980")).toBeInTheDocument();
    expect(screen.queryByText("Uang diterima")).toBeNull();
    expect(screen.queryByText("Kembalian")).toBeNull();

    fireEvent.click(
      screen.getByRole("button", { name: /Rincian item \(2\)/i }),
    );
    expect(screen.queryByText(/Diskon/)).toBeNull();

    fireEvent.click(screen.getByRole("button", { name: "Tutup" }));
    expect(onClose).toHaveBeenCalledTimes(1);
  });
});
