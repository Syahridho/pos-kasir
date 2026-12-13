import { useCallback, useEffect, useMemo, useRef, useState } from "react";

import { discountClient } from "@/api";
import { cartTotal, type CartItem } from "@/lib/cart";

export type AppliedDiscount = {
  id: string;
  name: string;
  amount: number;
  couponCode: string;
};

function buildPreviewKey(
  cart: CartItem[],
  couponCode: string,
  selectedDiscountId: string,
): string {
  if (cart.length === 0) return "";
  const itemsKey = cart
    .map((it) => `${it.product.id}:${it.qty}`)
    .sort()
    .join("|");
  return `${itemsKey}::${couponCode}::${selectedDiscountId}`;
}

export function useCartPreview(
  cart: CartItem[],
  couponCode: string,
  selectedDiscountId: string,
) {
  const rawSubtotal = cartTotal(cart);
  const [subtotal, setSubtotal] = useState(rawSubtotal);
  const [appliedDiscount, setAppliedDiscount] =
    useState<AppliedDiscount | null>(null);
  const [total, setTotal] = useState(rawSubtotal);
  const [couponError, setCouponError] = useState("");
  const [couponNotice, setCouponNotice] = useState("");
  const [previewError, setPreviewError] = useState<string | null>(null);
  const [hasLoaded, setHasLoaded] = useState(false);
  const [isRefreshing, setIsRefreshing] = useState(false);
  const [tick, setTick] = useState(0);

  const previewKey = useMemo(
    () => buildPreviewKey(cart, couponCode, selectedDiscountId),
    [cart, couponCode, selectedDiscountId],
  );

  const inputRef = useRef({ cart, couponCode, selectedDiscountId });
  useEffect(() => {
    inputRef.current = { cart, couponCode, selectedDiscountId };
  });

  const abortRef = useRef<AbortController | null>(null);
  const requestIdRef = useRef(0);
  const timerRef = useRef<ReturnType<typeof setTimeout> | null>(null);
  const inflightPromiseRef = useRef<Promise<void> | null>(null);

  const recalculate = useCallback(() => {
    setTick((t) => t + 1);
  }, []);

  const executeFetch = useCallback((reqId: number) => {
    abortRef.current?.abort();
    const controller = new AbortController();
    abortRef.current = controller;

    const { cart: snapCart, couponCode: snapCoupon, selectedDiscountId: snapDiscount } =
      inputRef.current;

    const promise = discountClient
      .previewCart(
        {
          items: snapCart.map((it) => ({
            productId: it.product.id,
            qty: BigInt(it.qty),
          })),
          couponCode: snapCoupon,
          selectedDiscountId: snapDiscount,
        },
        { signal: controller.signal },
      )
      .then((res) => {
        if (controller.signal.aborted || reqId !== requestIdRef.current) return;
        setSubtotal(Number(res.subtotal));
        setTotal(Number(res.total));
        setAppliedDiscount(
          res.appliedDiscount
            ? {
                id: res.appliedDiscount.id,
                name: res.appliedDiscount.name,
                amount: Number(res.appliedDiscount.amount),
                couponCode: res.appliedDiscount.couponCode,
              }
            : null,
        );
        setCouponError(res.couponError);
        setCouponNotice(res.couponNotice);
        setPreviewError(null);
        setHasLoaded(true);
      })
      .catch(() => {
        if (controller.signal.aborted || reqId !== requestIdRef.current) return;
        setPreviewError("Diskon belum diperbarui");
      })
      .finally(() => {
        if (!controller.signal.aborted && reqId === requestIdRef.current) {
          setIsRefreshing(false);
          inflightPromiseRef.current = null;
        }
      });

    inflightPromiseRef.current = promise;
    return promise;
  }, []);

  useEffect(() => {
    if (!previewKey) {
      if (timerRef.current) clearTimeout(timerRef.current);
      timerRef.current = null;
      abortRef.current?.abort();
      requestIdRef.current += 1;
      inflightPromiseRef.current = null;
      queueMicrotask(() => {
        setSubtotal(0);
        setAppliedDiscount(null);
        setTotal(0);
        setCouponError("");
        setCouponNotice("");
        setPreviewError(null);
        setHasLoaded(false);
        setIsRefreshing(false);
      });
      return;
    }

    queueMicrotask(() => setIsRefreshing(true));
    const reqId = ++requestIdRef.current;

    timerRef.current = setTimeout(() => {
      timerRef.current = null;
      void executeFetch(reqId);
    }, 280);

    return () => {
      if (timerRef.current) {
        clearTimeout(timerRef.current);
        timerRef.current = null;
      }
      abortRef.current?.abort();
    };
  }, [previewKey, tick, executeFetch]);

  /** Tunggu perhitungan diskon terbaru selesai sebelum membuka pembayaran. */
  const waitForSettled = useCallback(async () => {
    if (!previewKey) return;
    if (timerRef.current) {
      clearTimeout(timerRef.current);
      timerRef.current = null;
      const reqId = ++requestIdRef.current;
      await executeFetch(reqId);
      return;
    }
    if (inflightPromiseRef.current) {
      await inflightPromiseRef.current;
    }
  }, [previewKey, executeFetch]);

  return {
    subtotal,
    appliedDiscount,
    total,
    couponError,
    couponNotice,
    previewError,
    isCalculating: isRefreshing && !hasLoaded,
    isRefreshing,
    hasLoaded,
    recalculate,
    waitForSettled,
  };
}
