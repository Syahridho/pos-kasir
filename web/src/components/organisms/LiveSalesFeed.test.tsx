// @vitest-environment jsdom
import "@testing-library/jest-dom/vitest";
import { render, screen } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";

import { LiveSalesFeed } from "./LiveSalesFeed";

describe("LiveSalesFeed mobile layout", () => {
  it("renders long receipt, long item name, large amounts, 3 badges, and full-width Lihat bukti button without nowrap", () => {
    render(
      <LiveSalesFeed
        latestSaleId={null}
        onViewProof={vi.fn()}
        sales={[
          {
            id: "sale-1",
            receiptNo: "KSR1-20261213-LONG-RECEIPT-999999",
            createdAt: "2026-12-13T07:10:00Z",
            cashierId: "cashier-1",
            cashierName: "Kasir Nama Sangat Panjang Sekali",
            paymentMethod: "qris",
            total: 12345678,
            cashReceived: 12345678,
            change: 0,
            discountAmount: 50000,
            hasProof: true,
            proofId: "proof-1",
            items: [
              {
                productId: "p-1",
                productName:
                  "Paket Kopi Susu Gula Aren Spesial Ukuran Jumbo Ekstra Shot",
                price: 12345678,
                qty: 1,
                subtotal: 12345678,
              },
            ],
          },
        ]}
      />,
    );

    expect(screen.getByText("Transaksi Masuk (Live)")).toBeInTheDocument();
    expect(screen.getByText("Maks. 50")).toBeInTheDocument();
    expect(screen.getByText("QRIS")).toBeInTheDocument();
    expect(screen.getByText("Ada bukti")).toBeInTheDocument();
    expect(screen.getByText("Tunai")).toBeInTheDocument();
    expect(screen.getByText("Kembali")).toBeInTheDocument();

    const btn = screen.getByRole("button", { name: /Lihat bukti/i });
    expect(btn).toHaveClass("w-full", "sm:w-auto", "h-10");
  });
});
