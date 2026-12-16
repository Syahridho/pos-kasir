// @vitest-environment jsdom
import { act, renderHook } from "@testing-library/react";
import { Code, ConnectError } from "@connectrpc/connect";
import { beforeEach, describe, expect, it, vi } from "vitest";

const createSaleMock = vi.fn();
const createQrisPaymentMock = vi.fn();
const confirmQrisPaymentMock = vi.fn();

vi.mock("@/api", () => ({
  saleClient: {
    createSale: (...args: unknown[]) => createSaleMock(...args),
    createQrisPayment: (...args: unknown[]) => createQrisPaymentMock(...args),
    confirmQrisPayment: (...args: unknown[]) => confirmQrisPaymentMock(...args),
  },
}));

import {
  ALREADY_EXISTS_FRIENDLY_MESSAGE,
  useCheckout,
} from "@/hooks/useCheckout";
import type { CartItem } from "@/lib/cart";

const cart: CartItem[] = [
  {
    product: {
      $typeName: "pos.v1.Product",
      id: "prod-1",
      name: "Kopi Susu",
      price: 15000n,
      isActive: true,
      imageUrl: "",
      categoryId: "",
      trackStock: false,
      stockQuantity: 0,
      lowStockThreshold: 5,
      archivedAt: "",
      updatedAt: "",
    },
    qty: 1,
  },
];

describe("useCheckout server receiptNo and UUID idempotency", () => {
  beforeEach(() => {
    createSaleMock.mockReset();
    createQrisPaymentMock.mockReset();
    confirmQrisPaymentMock.mockReset();
  });

  it("sends empty receiptNo and reuses same UUID on retry until success", async () => {
    const onPaid = vi.fn();
    const onError = vi.fn();
    const clearCart = vi.fn();

    createSaleMock
      .mockRejectedValueOnce(new ConnectError("sementara gagal", Code.Internal))
      .mockResolvedValueOnce({
        id: "server-sale-id",
        receiptNo: "KSR1-20261215-0007",
        change: 5000n,
        discountAmount: 0n,
      });

    const { result } = renderHook(() =>
      useCheckout({
        cart,
        total: 15000,
        couponCode: "",
        selectedDiscountId: "",
        clearCart,
        onPaid,
        onError,
      }),
    );

    act(() => {
      result.current.fillCash("20000");
    });

    // Percobaan 1 gagal (Internal)
    await act(async () => {
      await result.current.payCash();
    });
    expect(onError).toHaveBeenCalledTimes(1);

    // Percobaan 2 (retry) memakai UUID yang sama dan receiptNo kosong
    await act(async () => {
      await result.current.payCash();
    });

    expect(createSaleMock).toHaveBeenCalledTimes(2);
    const firstCall = createSaleMock.mock.calls[0][0] as {
      id: string;
      receiptNo: string;
    };
    const secondCall = createSaleMock.mock.calls[1][0] as {
      id: string;
      receiptNo: string;
    };
    expect(firstCall.receiptNo).toBe("");
    expect(secondCall.receiptNo).toBe("");
    expect(secondCall.id).toBe(firstCall.id);
    expect(onPaid).toHaveBeenCalledWith(
      "server-sale-id",
      "KSR1-20261215-0007",
      5000,
      "cash",
      0,
      expect.objectContaining({
        cashReceived: 20000,
        total: 15000,
      }),
    );
  });

  it("handles AlreadyExists with friendly message and generates fresh UUID on next retry", async () => {
    const onPaid = vi.fn();
    const onError = vi.fn();

    createSaleMock
      .mockRejectedValueOnce(
        new ConnectError("duplicate key", Code.AlreadyExists),
      )
      .mockResolvedValueOnce({
        id: "sale-2",
        receiptNo: "KSR1-20261215-0008",
        change: 0n,
        discountAmount: 0n,
      });

    const { result } = renderHook(() =>
      useCheckout({
        cart,
        total: 15000,
        couponCode: "",
        selectedDiscountId: "",
        clearCart: vi.fn(),
        onPaid,
        onError,
      }),
    );

    act(() => {
      result.current.fillCash("15000");
    });

    await act(async () => {
      await result.current.payCash();
    });
    expect(onError).toHaveBeenCalledWith(ALREADY_EXISTS_FRIENDLY_MESSAGE);

    await act(async () => {
      await result.current.payCash();
    });

    const firstId = (createSaleMock.mock.calls[0][0] as { id: string }).id;
    const secondId = (createSaleMock.mock.calls[1][0] as { id: string }).id;
    expect(secondId).not.toBe(firstId);
  });

  it("sends empty receiptNo for createQrisPayment", async () => {
    createQrisPaymentMock.mockResolvedValueOnce({
      transactionId: "tx-qris-1",
      receiptNo: "KSR1-20261215-0009",
      total: 15000n,
      dynamicPayload: "000201...",
      merchantName: "Toko Uji",
    });

    const { result } = renderHook(() =>
      useCheckout({
        cart,
        total: 15000,
        couponCode: "",
        selectedDiscountId: "",
        clearCart: vi.fn(),
        onPaid: vi.fn(),
        onError: vi.fn(),
      }),
    );

    const session = await result.current.createQris();
    expect(session.receiptNo).toBe("KSR1-20261215-0009");
    const sentReceiptNo = (
      createQrisPaymentMock.mock.calls[0][0] as { receiptNo: string }
    ).receiptNo;
    expect(sentReceiptNo).toBe("");
    expect(sentReceiptNo.startsWith("OFF-")).toBe(false);
  });
});
