import { useCallback, useEffect, useState } from "react";

import { shiftClient } from "@/api";
import type { Shift, ShiftSummary } from "@/gen/pos/v1/shift_pb";
import { offlineDb } from "@/lib/offlineDb";
import { errorText } from "@/lib/pos";

export type ShiftData = {
  id: string;
  cashierId: string;
  cashierName: string;
  openedAt: string;
  closedAt: string;
  openingCash: number;
  closingCash: number | null;
  expectedCash: number | null;
  difference: number | null;
  status: "open" | "closed";
  noteOpen: string;
  noteClose: string;
};

export type ShiftSummaryData = {
  openingCash: number;
  cashSalesTotal: number;
  nonCashSalesTotal: number;
  cashInTotal: number;
  cashOutTotal: number;
  cashRefundTotal: number;
  expectedCash: number;
  paidSalesCount: number;
};

export function toShiftData(s: Shift): ShiftData {
  return {
    id: s.id,
    cashierId: s.cashierId,
    cashierName: s.cashierName,
    openedAt: s.openedAt,
    closedAt: s.closedAt,
    openingCash: Number(s.openingCash),
    closingCash: s.hasClosingCash ? Number(s.closingCash) : null,
    expectedCash: s.status === "closed" ? Number(s.expectedCash) : null,
    difference: s.status === "closed" ? Number(s.difference) : null,
    status: s.status === "closed" ? "closed" : "open",
    noteOpen: s.noteOpen,
    noteClose: s.noteClose,
  };
}

export function toShiftSummaryData(sm: ShiftSummary): ShiftSummaryData {
  return {
    openingCash: Number(sm.openingCash),
    cashSalesTotal: Number(sm.cashSalesTotal),
    nonCashSalesTotal: Number(sm.nonCashSalesTotal),
    cashInTotal: Number(sm.cashInTotal),
    cashOutTotal: Number(sm.cashOutTotal),
    cashRefundTotal: Number(sm.cashRefundTotal),
    expectedCash: Number(sm.expectedCash),
    paidSalesCount: Number(sm.paidSalesCount),
  };
}

export function useShift(userId: string | null, isOffline: boolean) {
  const [shift, setShift] = useState<ShiftData | null>(null);
  const [summary, setSummary] = useState<ShiftSummaryData | null>(null);
  const [isLoading, setIsLoading] = useState(true);
  const [isMutating, setIsMutating] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const load = useCallback(async () => {
    if (!userId) {
      setShift(null);
      setSummary(null);
      setIsLoading(false);
      return;
    }

    setError(null);
    if (isOffline) {
      try {
        const cached = await offlineDb.currentShift.get("current");
        if (cached && cached.userId === userId) {
          setShift({
            ...cached.shift,
            closedAt: "",
            closingCash: null,
            expectedCash: null,
            difference: null,
            status: "open",
            noteClose: "",
          });
          setSummary(cached.summary);
        } else {
          setShift(null);
          setSummary(null);
        }
      } catch {
        setShift(null);
        setSummary(null);
      } finally {
        setIsLoading(false);
      }
      return;
    }

    try {
      const res = await shiftClient.getCurrentShift({});
      if (res.hasOpenShift && res.shift && res.summary) {
        const sh = toShiftData(res.shift);
        const sm = toShiftSummaryData(res.summary);
        setShift(sh);
        setSummary(sm);
        void offlineDb.currentShift
          .put({
            key: "current",
            userId,
            shift: {
              id: sh.id,
              cashierId: sh.cashierId,
              cashierName: sh.cashierName,
              openedAt: sh.openedAt,
              openingCash: sh.openingCash,
              noteOpen: sh.noteOpen,
            },
            summary: sm,
            updatedAt: Date.now(),
          })
          .catch(() => {});
      } else {
        setShift(null);
        setSummary(null);
        void offlineDb.currentShift.delete("current").catch(() => {});
      }
    } catch (e) {
      setError(errorText(e));
    } finally {
      setIsLoading(false);
    }
  }, [userId, isOffline]);

  useEffect(() => {
    setIsLoading(true);
    void load();
  }, [load]);

  const openShift = useCallback(
    async (openingCash: number, note: string) => {
      if (isOffline) {
        throw new Error("Membuka shift kasir memerlukan koneksi internet.");
      }
      setIsMutating(true);
      try {
        const res = await shiftClient.openShift({
          openingCash: BigInt(openingCash),
          note,
        });
        if (res.shift && res.summary) {
          const sh = toShiftData(res.shift);
          const sm = toShiftSummaryData(res.summary);
          setShift(sh);
          setSummary(sm);
          if (userId) {
            void offlineDb.currentShift
              .put({
                key: "current",
                userId,
                shift: {
                  id: sh.id,
                  cashierId: sh.cashierId,
                  cashierName: sh.cashierName,
                  openedAt: sh.openedAt,
                  openingCash: sh.openingCash,
                  noteOpen: sh.noteOpen,
                },
                summary: sm,
                updatedAt: Date.now(),
              })
              .catch(() => {});
          }
        }
      } finally {
        setIsMutating(false);
      }
    },
    [isOffline, userId],
  );

  const closeShift = useCallback(
    async (closingCash: number, note: string) => {
      if (isOffline) {
        throw new Error("Menutup shift kasir memerlukan koneksi internet.");
      }
      if (!shift) {
        throw new Error("Tidak ada shift aktif.");
      }
      setIsMutating(true);
      try {
        const res = await shiftClient.closeShift({
          shiftId: shift.id,
          closingCash: BigInt(closingCash),
          note,
        });
        setShift(null);
        setSummary(null);
        void offlineDb.currentShift.delete("current").catch(() => {});
        return res.shift ? toShiftData(res.shift) : null;
      } finally {
        setIsMutating(false);
      }
    },
    [isOffline, shift],
  );

  const addCashMovement = useCallback(
    async (type: "in" | "out", amount: number, reason: string) => {
      if (isOffline) {
        throw new Error("Mencatat kas masuk/keluar memerlukan koneksi internet.");
      }
      if (!shift) {
        throw new Error("Tidak ada shift aktif.");
      }
      setIsMutating(true);
      try {
        const res = await shiftClient.createCashMovement({
          shiftId: shift.id,
          type,
          amount: BigInt(amount),
          reason,
        });
        if (res.summary) {
          const sm = toShiftSummaryData(res.summary);
          setSummary(sm);
        }
      } finally {
        setIsMutating(false);
      }
    },
    [isOffline, shift],
  );

  return {
    hasOpenShift: shift !== null && shift.status === "open",
    shift,
    summary,
    isLoading,
    isMutating,
    error,
    reload: load,
    openShift,
    closeShift,
    addCashMovement,
  };
}
