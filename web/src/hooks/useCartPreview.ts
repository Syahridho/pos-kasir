import { useCallback, useEffect, useRef, useState } from "react";

import { discountClient } from "@/api";
import { cartTotal, type CartItem } from "@/lib/cart";

export type AppliedDiscount = {
  id: string;
  name: string;
  amount: number;
  couponCode: string;
};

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
  const [isCalculating, setIsCalculating] = useState(false);
  const [tick, setTick] = useState(0);

  const abortRef = useRef<AbortController | null>(null);

  const recalculate = useCallback(() => {
    setTick((t) => t + 1);
  }, []);

  useEffect(() => {
    if (cart.length === 0) {
      abortRef.current?.abort();
      setSubtotal(0);
      setAppliedDiscount(null);
      setTotal(0);
      setCouponError("");
      setCouponNotice("");
      setIsCalculating(false);
      return;
    }

    setIsCalculating(true);
    const timer = setTimeout(() => {
      abortRef.current?.abort();
      const controller = new AbortController();
      abortRef.current = controller;

      discountClient
        .previewCart(
          {
            items: cart.map((it) => ({
              productId: it.product.id,
              qty: BigInt(it.qty),
            })),
            couponCode,
            selectedDiscountId,
          },
          { signal: controller.signal },
        )
        .then((res) => {
          if (controller.signal.aborted) return;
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
        })
        .catch(() => {
          if (controller.signal.aborted) return;
          // Fallback aman jika preview gagal: keranjang tetap jalan tanpa diskon.
          setSubtotal(rawSubtotal);
          setTotal(rawSubtotal);
          setAppliedDiscount(null);
          setCouponError("");
          setCouponNotice("");
        })
        .finally(() => {
          if (!controller.signal.aborted) {
            setIsCalculating(false);
          }
        });
    }, 200);

    return () => {
      clearTimeout(timer);
      abortRef.current?.abort();
    };
  }, [cart, couponCode, selectedDiscountId, rawSubtotal, tick]);

  return {
    subtotal,
    appliedDiscount,
    total,
    couponError,
    couponNotice,
    isCalculating,
    recalculate,
  };
}
