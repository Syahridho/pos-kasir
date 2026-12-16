import { useEffect, useRef, useState } from "react";
import { Code, ConnectError } from "@connectrpc/connect";

import { saleClient } from "@/api";
import { PaymentMethod } from "@/gen/pos/v1/sale_pb";
import { canPay, cashChange, type CartItem } from "@/lib/cart";
import { errorText } from "@/lib/pos";

export type SelectedPaymentMethod = "cash" | "qris";

export type PaidTransactionSnapshot = {
  items: CartItem[];
  cashReceived: number;
  total: number;
};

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
    snapshot?: PaidTransactionSnapshot,
  ) => void;
  onError: (message: string) => void;
};

function isUncertainNetworkError(err: unknown): boolean {
  if (err instanceof ConnectError) {
    return err.code === Code.Unavailable || err.code === Code.DeadlineExceeded;
  }
  return err instanceof TypeError;
}

function isAlreadyExistsError(err: unknown): boolean {
  return err instanceof ConnectError && err.code === Code.AlreadyExists;
}

export const ALREADY_EXISTS_FRIENDLY_MESSAGE =
  "Transaksi ini sudah tercatat atau nomor struk bentrok. Periksa riwayat transaksi atau coba bayar sekali lagi.";

function cartSignature(
  cart: CartItem[],
  couponCode: string,
  selectedDiscountId: string,
): string {
  return (
    cart.map((it) => `${it.product.id}:${it.qty}`).join("|") +
    `#${couponCode}#${selectedDiscountId}`
  );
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

  // UUID transaksi dibuat sekali per percobaan bayar dan dipakai ulang saat retry
  // agar idempotensi server bekerja; di-reset bila keranjang berubah atau pembayaran selesai.
  const cashAttemptIdRef = useRef<string | null>(null);
  const qrisAttemptIdRef = useRef<string | null>(null);
  const sig = cartSignature(cart, couponCode, selectedDiscountId);
  const lastSigRef = useRef(sig);

  useEffect(() => {
    if (lastSigRef.current !== sig) {
      lastSigRef.current = sig;
      cashAttemptIdRef.current = null;
      qrisAttemptIdRef.current = null;
    }
  }, [sig]);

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

  function resetAttemptIds() {
    cashAttemptIdRef.current = null;
    qrisAttemptIdRef.current = null;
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
    resetAttemptIds();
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
    if (!cashAttemptIdRef.current) {
      cashAttemptIdRef.current = crypto.randomUUID();
    }
    const clientSaleId = cashAttemptIdRef.current;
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
      const itemsSnapshot = [...cart];
      const res = await saleClient.createSale({
        id: clientSaleId,
        // Kosongkan agar server menghasilkan nomor struk atomik per toko.
        receiptNo: "",
        items: itemsSnapshot.map((item) => ({
          productId: item.product.id,
          qty: BigInt(item.qty),
        })),
        cashReceived: BigInt(cash || 0),
        paymentMethod: PaymentMethod.CASH,
        couponCode,
        selectedDiscountId,
      });
      resetAttemptIds();
      clearCart();
      setCash("");
      onPaid(
        res.id,
        res.receiptNo,
        Number(res.change),
        "cash",
        Number(res.discountAmount || 0),
        {
          items: itemsSnapshot,
          cashReceived: cashNum,
          total: Number(res.total || total),
        },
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
      if (isAlreadyExistsError(e)) {
        // Reset UUID agar percobaan ulang berikutnya memakai ID baru yang aman.
        cashAttemptIdRef.current = null;
        onError(ALREADY_EXISTS_FRIENDLY_MESSAGE);
        return;
      }
      onError(errorText(e));
    } finally {
      setIsSubmitting(false);
    }
  }

  async function createQris(signal?: AbortSignal): Promise<DynamicQrisSession> {
    if (!qrisAttemptIdRef.current) {
      qrisAttemptIdRef.current = crypto.randomUUID();
    }
    try {
      const res = await saleClient.createQrisPayment(
        {
          id: qrisAttemptIdRef.current,
          // Kosongkan agar server menghasilkan nomor struk atomik per toko.
          receiptNo: "",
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
    } catch (e) {
      if (isAlreadyExistsError(e)) {
        qrisAttemptIdRef.current = null;
        throw new Error(ALREADY_EXISTS_FRIENDLY_MESSAGE, { cause: e });
      }
      throw e;
    }
  }

  async function confirmQris(transactionId: string, proofId?: string) {
    if (isSubmitting) return;
    setIsSubmitting(true);
    try {
      const itemsSnapshot = [...cart];
      const res = await saleClient.confirmQrisPayment({
        transactionId,
        proofId: proofId ?? "",
      });
      resetAttemptIds();
      clearCart();
      onPaid(
        res.id,
        res.receiptNo,
        0,
        "qris",
        Number(res.discountAmount || 0),
        {
          items: itemsSnapshot,
          cashReceived: Number(res.total || total),
          total: Number(res.total || total),
        },
      );
    } catch (e) {
      if (isAlreadyExistsError(e)) {
        qrisAttemptIdRef.current = null;
        onError(ALREADY_EXISTS_FRIENDLY_MESSAGE);
        return;
      }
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
    resetAttemptIds,
    payCash,
    createQris,
    confirmQris,
  };
}
