import { useCallback, useEffect, useMemo, useRef, useState } from "react";

import { discountClient } from "@/api";
import type { AvailableDiscount } from "@/gen/pos/v1/discount_pb";
import type { AppliedDiscount } from "@/hooks/useCartPreview";
import type { CartItem } from "@/lib/cart";
import { errorText } from "@/lib/pos";

function buildCartKey(cart: CartItem[]): string {
  if (cart.length === 0) return "";
  return cart
    .map((it) => `${it.product.id}:${it.qty}`)
    .sort()
    .join("|");
}

export function useAvailableDiscounts(cart: CartItem[]) {
  const [availableDiscounts, setAvailableDiscounts] = useState<
    AvailableDiscount[]
  >([]);
  const [autoDiscount, setAutoDiscount] = useState<AppliedDiscount | null>(
    null,
  );
  const [hasLoaded, setHasLoaded] = useState(false);
  const [isRefreshing, setIsRefreshing] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [tick, setTick] = useState(0);

  const cartKey = useMemo(() => buildCartKey(cart), [cart]);
  const itemsRef = useRef(cart);
  useEffect(() => {
    itemsRef.current = cart;
  });

  const abortRef = useRef<AbortController | null>(null);
  const requestIdRef = useRef(0);

  const retry = useCallback(() => {
    setTick((t) => t + 1);
  }, []);

  useEffect(() => {
    if (!cartKey) {
      abortRef.current?.abort();
      requestIdRef.current += 1;
      queueMicrotask(() => {
        setAvailableDiscounts([]);
        setAutoDiscount(null);
        setHasLoaded(false);
        setIsRefreshing(false);
        setError(null);
      });
      return;
    }

    queueMicrotask(() => setIsRefreshing(true));
    const reqId = ++requestIdRef.current;

    const timer = setTimeout(() => {
      abortRef.current?.abort();
      const controller = new AbortController();
      abortRef.current = controller;

      const snapshot = itemsRef.current;
      discountClient
        .listAvailableDiscounts(
          {
            items: snapshot.map((it) => ({
              productId: it.product.id,
              qty: BigInt(it.qty),
            })),
          },
          { signal: controller.signal },
        )
        .then((res) => {
          if (controller.signal.aborted || reqId !== requestIdRef.current) return;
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
          setHasLoaded(true);
          setError(null);
        })
        .catch((e) => {
          if (controller.signal.aborted || reqId !== requestIdRef.current) return;
          setError(errorText(e));
        })
        .finally(() => {
          if (!controller.signal.aborted && reqId === requestIdRef.current) {
            setIsRefreshing(false);
          }
        });
    }, 280);

    return () => {
      clearTimeout(timer);
      abortRef.current?.abort();
    };
  }, [cartKey, tick]);

  return {
    availableDiscounts,
    autoDiscount,
    isLoading: isRefreshing && !hasLoaded,
    isRefreshing,
    hasLoaded,
    error,
    retry,
  };
}
