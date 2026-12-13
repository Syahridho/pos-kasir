// @vitest-environment jsdom
import "@testing-library/jest-dom/vitest";
import { cleanup, render, screen } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";

import { CartPanel } from "./CartPanel";

describe("CartPanel desktop panel & mobile modal", () => {
  afterEach(() => {
    cleanup();
  });
  const baseProps = {
    items: [],
    subtotal: 0,
    appliedDiscount: null,
    total: 0,
    isCalculating: false,
    availableDiscounts: [],
    autoDiscount: null,
    isLoadingPromos: false,
    promosError: null,
    onRetryPromos: vi.fn(),
    selectedDiscountId: "",
    onTogglePromo: vi.fn(),
    couponCode: "",
    couponError: "",
    couponNotice: "",
    hasOpenShift: true,
    notice: null,
    onApplyCoupon: vi.fn(),
    onRemoveCoupon: vi.fn(),
    onChangeQty: vi.fn(),
    onPay: vi.fn(),
    onClear: vi.fn(),
  };

  it("renders sticky aside panel on desktop with empty state and disabled Bayar", () => {
    render(<CartPanel variant="panel" totalQty={0} {...baseProps} />);

    const aside = screen.getByRole("complementary", {
      name: "Keranjang belanja",
    });
    expect(aside).toBeInTheDocument();
    expect(screen.getByText("Keranjang")).toBeInTheDocument();
    expect(screen.getByText("Klik produk untuk menambah.")).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Bayar" })).toBeDisabled();
  });

  it("renders role=list items, badge count, and polite total in panel mode", () => {
    render(
      <CartPanel
        variant="panel"
        totalQty={2}
        {...baseProps}
        subtotal={30000}
        total={30000}
        items={[
          {
            product: {
              id: "p1",
              name: "Kopi Susu Gula Aren Ukuran Jumbo",
              price: BigInt(15000),
              categoryId: "",
              imageUrl: "",
              isActive: true,
              trackStock: false,
              stockQuantity: 0,
            } as never,
            qty: 2,
          },
        ]}
      />,
    );

    expect(screen.getByRole("list")).toBeInTheDocument();
    expect(screen.getByRole("listitem")).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Bayar" })).toBeEnabled();
    expect(
      screen.getByRole("button", {
        name: "Kurangi Kopi Susu Gula Aren Ukuran Jumbo",
      }),
    ).toHaveClass("size-9");
  });

  it("keeps previous total and enabled Bayar button during refresh without skeleton, and shows Menghitung… when waiting", () => {
    const sampleItem = {
      product: {
        id: "p1",
        name: "Es Kopi",
        price: BigInt(15000),
        categoryId: "",
        imageUrl: "",
        isActive: true,
        trackStock: false,
        stockQuantity: 0,
      } as never,
      qty: 2,
    };

    const { rerender } = render(
      <CartPanel
        variant="panel"
        totalQty={2}
        {...baseProps}
        items={[sampleItem]}
        subtotal={30000}
        total={25000}
        appliedDiscount={{
          id: "d1",
          name: "Promo Siang",
          amount: 5000,
          couponCode: "",
        }}
        isCalculating={false}
        isRefreshingDiscount
        isRefreshingPromos
      />,
    );

    expect(screen.getByText("Rp25.000")).toBeInTheDocument();
    expect(screen.getByText("Diskon (Promo Siang)")).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Bayar" })).toBeEnabled();

    rerender(
      <CartPanel
        variant="panel"
        totalQty={2}
        {...baseProps}
        items={[sampleItem]}
        subtotal={30000}
        total={25000}
        discountError="Diskon belum diperbarui"
        onRetryDiscount={vi.fn()}
        isWaitingPayment
      />,
    );

    expect(screen.getByText("Diskon belum diperbarui")).toBeInTheDocument();
    expect(screen.getByText("Rp25.000")).toBeInTheDocument();
    expect(
      screen.getByRole("button", { name: /Menghitung/i }),
    ).toBeDisabled();
  });
});
