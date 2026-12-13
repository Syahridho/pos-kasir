import { useState } from "react";
import { Code, ConnectError } from "@connectrpc/connect";

import { saleClient } from "@/api";
import { PaymentMethod } from "@/gen/pos/v1/sale_pb";
import { canPay, cashChange, type CartItem } from "@/lib/cart";
import { errorText, nextReceiptNo } from "@/lib/pos";

export type SelectedPaymentMethod = "cash" | "qris";

export type DynamicQrisSession = {
  transactionId: string;
  receiptNo: string;
  total: number;
  dynamicPayload: string;
  merchantName: string;
};

type Params = {
  cart: CartItem[];
  total: number;
  couponCode: string;
  selectedDiscountId: string;
  shiftId?: string;
  isOffline?: boolean;
  clearCart: () => void;
  onEnqueueOffline?: (input: {
    clientSaleId: string;
    shiftId?: string;
    items: CartItem[];
    subtotal: number;
    cashReceived: number;
    change: number;
  }) => Promise<{ clientReceiptNo: string }>;
  onOfflineSaved?: (
    clientReceiptNo: string,
    change: number,
    cashReceived: number,
    items: CartItem[],
    total: number,
  ) => void;
  onPaid: (
    saleId: string,
    receiptNo: string,
    change: number,
    method: SelectedPaymentMethod,
    discountAmount: number,
  ) => void;
  onError: (message: string) => void;
};

function isUncertainNetworkError(err: unknown): boolean {
  if (err instanceof ConnectError) {
    return err.code === Code.Unavailable || err.code === Code.DeadlineExceeded;
  }
  return err instanceof TypeError;
}

export function useCheckout({
  cart,
  total,
  couponCode,
  selectedDiscountId,
  shiftId,
  isOffline = false,
  clearCart,
  onEnqueueOffline,
  onOfflineSaved,
  onPaid,
  onError,
}: Params) {
  const [cash, setCash] = useState("");
  const [isSubmitting, setIsSubmitting] = useState(false);

  const change = cashChange(cash, total);
  const isPayable = canPay(cart.length, cash, change);

  function changeCash(value: string) {
    setCash(value.replace(/\D/g, ""));
  }

  function fillCash(value: string) {
    setCash(value);
  }

  function resetCash() {
    setCash("");
  }

  async function saveOffline(clientSaleId: string, cashNum: number) {
    if (!onEnqueueOffline) throw new Error("Penyimpanan offline tidak siap.");
    const itemsSnapshot = [...cart];
    const queued = await onEnqueueOffline({
      clientSaleId,
      shiftId,
      items: itemsSnapshot,
      subtotal: total,
      cashReceived: cashNum,
      change,
    });
    clearCart();
    setCash("");
    onOfflineSaved?.(
      queued.clientReceiptNo,
      change,
      cashNum,
      itemsSnapshot,
      total,
    );
  }

  async function payCash() {
    if (isSubmitting || cart.length === 0) return;
    setIsSubmitting(true);
    const clientSaleId = crypto.randomUUID();
    const cashNum = Number(cash || 0);

    if (isOffline) {
      try {
        await saveOffline(clientSaleId, cashNum);
      } catch (e) {
        onError(errorText(e));
      } finally {
        setIsSubmitting(false);
      }
      return;
    }

    try {
      const res = await saleClient.createSale({
        id: clientSaleId,
        receiptNo: nextReceiptNo(),
        items: cart.map((item) => ({
          productId: item.product.id,
          qty: BigInt(item.qty),
        })),
        cashReceived: BigInt(cash || 0),
        paymentMethod: PaymentMethod.CASH,
        couponCode,
        selectedDiscountId,
      });
      clearCart();
      setCash("");
      onPaid(
        res.id,
        res.receiptNo,
        Number(res.change),
        "cash",
        Number(res.discountAmount || 0),
      );
    } catch (e) {
      if (isUncertainNetworkError(e) && onEnqueueOffline) {
        try {
          await saveOffline(clientSaleId, cashNum);
          return;
        } catch (qErr) {
          onError(errorText(qErr));
          return;
        }
      }
      onError(errorText(e));
    } finally {
      setIsSubmitting(false);
    }
  }

  async function createQris(signal?: AbortSignal): Promise<DynamicQrisSession> {
    const res = await saleClient.createQrisPayment(
      {
        id: crypto.randomUUID(),
        receiptNo: nextReceiptNo(),
        items: cart.map((item) => ({
          productId: item.product.id,
          qty: BigInt(item.qty),
        })),
        couponCode,
        selectedDiscountId,
      },
      { signal },
    );
    return {
      transactionId: res.transactionId,
      receiptNo: res.receiptNo,
      total: Number(res.total),
      dynamicPayload: res.dynamicPayload,
      merchantName: res.merchantName,
    };
  }

  async function confirmQris(transactionId: string, proofId?: string) {
    if (isSubmitting) return;
    setIsSubmitting(true);
    try {
      const res = await saleClient.confirmQrisPayment({
        transactionId,
        proofId: proofId ?? "",
      });
      clearCart();
      onPaid(
        res.id,
        res.receiptNo,
        0,
        "qris",
        Number(res.discountAmount || 0),
      );
    } catch (e) {
      onError(errorText(e));
    } finally {
      setIsSubmitting(false);
    }
  }

  return {
    cash,
    change,
    canPay: isPayable,
    isSubmitting,
    changeCash,
    fillCash,
    resetCash,
    payCash,
    createQris,
    confirmQris,
  };
}
