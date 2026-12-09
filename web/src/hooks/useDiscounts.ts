import { useCallback, useEffect, useState } from "react";

import { discountClient } from "@/api";
import {
  DiscountScope,
  DiscountTrigger,
  DiscountType,
  type Discount,
  type DiscountUsageAuditItem,
} from "@/gen/pos/v1/discount_pb";
import { errorText } from "@/lib/pos";

export type DiscountInputPayload = {
  name: string;
  description: string;
  isActive: boolean;
  type: DiscountType;
  value: number;
  maxDiscountAmount: number;
  minPurchaseAmount: number;
  scope: DiscountScope;
  trigger: DiscountTrigger;
  couponCode: string;
  showInPos: boolean;
  usageLimit: number;
  startsAt: string;
  endsAt: string;
  daysOfWeek: number;
  timeStart: string;
  timeEnd: string;
  categoryIds: string[];
  productIds: string[];
};

export function useDiscounts() {
  const [discounts, setDiscounts] = useState<Discount[]>([]);
  const [auditItems, setAuditItems] = useState<DiscountUsageAuditItem[]>([]);
  const [isLoading, setIsLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [isSaving, setIsSaving] = useState(false);

  const load = useCallback(async () => {
    const [res, auditRes] = await Promise.all([
      discountClient.listDiscounts({}),
      discountClient.getDiscountUsageAudit({}).catch(() => ({ items: [] })),
    ]);
    setDiscounts(res.discounts);
    setAuditItems(auditRes.items);
    setError(null);
  }, []);

  useEffect(() => {
    let active = true;
    Promise.all([
      discountClient.listDiscounts({}),
      discountClient.getDiscountUsageAudit({}).catch(() => ({ items: [] })),
    ])
      .then(([res, auditRes]) => {
        if (!active) return;
        setDiscounts(res.discounts);
        setAuditItems(auditRes.items);
        setError(null);
      })
      .catch((e) => {
        if (active) setError(errorText(e));
      })
      .finally(() => {
        if (active) setIsLoading(false);
      });
    return () => {
      active = false;
    };
  }, []);

  const retryLoad = useCallback(async () => {
    setIsLoading(true);
    try {
      await load();
    } catch (e) {
      setError(errorText(e));
    } finally {
      setIsLoading(false);
    }
  }, [load]);

  const createDiscount = useCallback(
    async (payload: DiscountInputPayload) => {
      setIsSaving(true);
      try {
        await discountClient.createDiscount({
          ...payload,
          value: BigInt(payload.value),
          maxDiscountAmount: BigInt(payload.maxDiscountAmount),
          minPurchaseAmount: BigInt(payload.minPurchaseAmount),
        });
        await load();
      } finally {
        setIsSaving(false);
      }
    },
    [load],
  );

  const updateDiscount = useCallback(
    async (id: string, payload: DiscountInputPayload) => {
      setIsSaving(true);
      try {
        await discountClient.updateDiscount({
          id,
          ...payload,
          value: BigInt(payload.value),
          maxDiscountAmount: BigInt(payload.maxDiscountAmount),
          minPurchaseAmount: BigInt(payload.minPurchaseAmount),
        });
        await load();
      } finally {
        setIsSaving(false);
      }
    },
    [load],
  );

  const toggleActive = useCallback(
    async (id: string, nextActive: boolean) => {
      const prev = discounts;
      setDiscounts((list) =>
        list.map((d) => (d.id === id ? { ...d, isActive: nextActive } : d)),
      );
      try {
        await discountClient.setDiscountActive({ id, isActive: nextActive });
      } catch (e) {
        setDiscounts(prev);
        throw e;
      }
    },
    [discounts],
  );

  const deleteDiscount = useCallback(
    async (id: string) => {
      setIsSaving(true);
      try {
        await discountClient.deleteDiscount({ id });
        await load();
      } finally {
        setIsSaving(false);
      }
    },
    [load],
  );

  return {
    discounts,
    auditItems,
    isLoading,
    error,
    isSaving,
    retryLoad,
    createDiscount,
    updateDiscount,
    toggleActive,
    deleteDiscount,
  };
}
