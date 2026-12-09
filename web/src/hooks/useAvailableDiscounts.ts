import { useCallback, useEffect, useRef, useState } from "react";

import { discountClient } from "@/api";
import type { AvailableDiscount } from "@/gen/pos/v1/discount_pb";
import type { AppliedDiscount } from "@/hooks/useCartPreview";
import type { CartItem } from "@/lib/cart";
import { errorText } from "@/lib/pos";

export function useAvailableDiscounts(cart: CartItem[]) {
  const [availableDiscounts, setAvailableDiscounts] = useState<
    AvailableDiscount[]
  >([]);
  const [autoDiscount, setAutoDiscount] = useState<AppliedDiscount | null>(
    null,
  );
  const [isLoading, setIsLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [tick, setTick] = useState(0);

  const abortRef = useRef<AbortController | null>(null);

  const retry = useCallback(() => {
    setTick((t) => t + 1);
  }, []);

  useEffect(() => {
    if (cart.length === 0) {
      abortRef.current?.abort();
      setAvailableDiscounts([]);
      setAutoDiscount(null);
      setIsLoading(false);
      setError(null);
      return;
    }

    setIsLoading(true);
    const timer = setTimeout(() => {
      abortRef.current?.abort();
      const controller = new AbortController();
      abortRef.current = controller;

      discountClient
        .listAvailableDiscounts(
          {
            items: cart.map((it) => ({
              productId: it.product.id,
              qty: BigInt(it.qty),
            })),
          },
          { signal: controller.signal },
        )
        .then((res) => {
          if (controller.signal.aborted) return;
          setAvailableDiscounts(res.discounts);
          setAutoDiscount(
            res.autoDiscount
              ? {
                  id: res.autoDiscount.id,
                  name: res.autoDiscount.name,
                  amount: Number(res.autoDiscount.amount),
                  couponCode: res.autoDiscount.couponCode,
                }
              : null,
          );
          setError(null);
        })
        .catch((e) => {
          if (controller.signal.aborted) return;
          setError(errorText(e));
        })
        .finally(() => {
          if (!controller.signal.aborted) {
            setIsLoading(false);
          }
        });
    }, 200);

    return () => {
      clearTimeout(timer);
      abortRef.current?.abort();
    };
  }, [cart, tick]);

  return {
    availableDiscounts,
    autoDiscount,
    isLoading,
    error,
    retry,
  };
}
