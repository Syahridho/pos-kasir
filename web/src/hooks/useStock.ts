import { useCallback, useState } from "react";

import { productClient } from "@/api";
import type { StockMovement } from "@/gen/pos/v1/product_pb";

export function useStock(reloadProducts: () => Promise<void>) {
  const [isSaving, setIsSaving] = useState(false);

  const addStock = useCallback(
    async (productId: string, quantity: number, note: string) => {
      setIsSaving(true);
      try {
        await productClient.addStock({ productId, quantity, note });
        await reloadProducts();
      } finally {
        setIsSaving(false);
      }
    },
    [reloadProducts],
  );

  const adjustStock = useCallback(
    async (productId: string, newQuantity: number, note: string) => {
      setIsSaving(true);
      try {
        await productClient.adjustStock({ productId, newQuantity, note });
        await reloadProducts();
      } finally {
        setIsSaving(false);
      }
    },
    [reloadProducts],
  );

  const updateStockSettings = useCallback(
    async (
      productId: string,
      trackStock: boolean,
      lowStockThreshold: number,
      initialStock: number,
    ) => {
      setIsSaving(true);
      try {
        await productClient.updateStockSettings({
          productId,
          trackStock,
          lowStockThreshold,
          initialStock,
        });
        await reloadProducts();
      } finally {
        setIsSaving(false);
      }
    },
    [reloadProducts],
  );

  const fetchMovements = useCallback(
    async (
      productId: string,
      cursor?: string,
    ): Promise<{ movements: StockMovement[]; nextCursor: string }> => {
      const res = await productClient.listStockMovements({
        productId,
        limit: 20,
        cursor: cursor ?? "",
      });
      return { movements: res.movements, nextCursor: res.nextCursor };
    },
    [],
  );

  return {
    isSaving,
    addStock,
    adjustStock,
    updateStockSettings,
    fetchMovements,
  };
}
