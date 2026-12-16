import { useEffect, useRef, useState } from "react";
import { toast } from "sonner";

import type { Product } from "@/gen/pos/v1/product_pb";
import { cartTotal, type CartItem } from "@/lib/cart";
import { loadCartCache, saveCartCache } from "@/lib/offlineDb";
import { canAddToCart } from "@/lib/stock";

export function useCart(
  stockFeatureEnabled = false,
  storeId: number | null = null,
  userId: string | null = null,
) {
  const [cart, setCart] = useState<CartItem[]>([]);
  const hydratedRef = useRef(false);

  useEffect(() => {
    hydratedRef.current = false;
    if (!storeId || !userId) {
      setCart([]);
      return;
    }
    let active = true;
    loadCartCache(storeId, userId)
      .then((saved) => {
        if (!active) return;
        setCart(saved);
        hydratedRef.current = true;
      })
      .catch(() => {
        hydratedRef.current = true;
      });
    return () => {
      active = false;
    };
  }, [storeId, userId]);

  useEffect(() => {
    if (!storeId || !userId || !hydratedRef.current) return;
    void saveCartCache(storeId, userId, cart).catch(() => {});
  }, [storeId, userId, cart]);

  function addToCart(product: Product) {
    const existing = cart.find((item) => item.product.id === product.id);
    const currentQty = existing?.qty ?? 0;
    if (stockFeatureEnabled && !canAddToCart(product, currentQty)) {
      toast.warning(`Stok hanya tersisa ${product.stockQuantity}`);
      return;
    }

    setCart((prev) => {
      const found = prev.find((item) => item.product.id === product.id);
      if (found) {
        if (stockFeatureEnabled && !canAddToCart(product, found.qty)) return prev;
        return prev.map((item) =>
          item.product.id === product.id
            ? { ...item, qty: item.qty + 1 }
            : item,
        );
      }
      return [...prev, { product, qty: 1 }];
    });
  }

  function changeQty(productId: string, delta: number) {
    const existing = cart.find((item) => item.product.id === productId);
    if (
      stockFeatureEnabled &&
      existing &&
      delta > 0 &&
      !canAddToCart(existing.product, existing.qty)
    ) {
      toast.warning(`Stok hanya tersisa ${existing.product.stockQuantity}`);
      return;
    }

    setCart((prev) =>
      prev
        .map((item) =>
          item.product.id === productId
            ? { ...item, qty: item.qty + delta }
            : item,
        )
        .filter((item) => item.qty > 0),
    );
  }

  function clearCart() {
    setCart([]);
  }

  return {
    cart,
    addToCart,
    changeQty,
    clearCart,
    total: cartTotal(cart),
  };
}
