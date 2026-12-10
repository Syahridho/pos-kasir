import { useCallback, useEffect, useState } from "react";

import { shiftClient } from "@/api";
import type { GetShiftDetailResponse } from "@/gen/pos/v1/shift_pb";
import { toShiftData, type ShiftData } from "@/hooks/useShift";
import { errorText } from "@/lib/pos";

export function useShiftHistory(params: {
  from: string;
  to: string;
  cashierId: string;
  enabled: boolean;
}) {
  const { from, to, cashierId, enabled } = params;
  const [shifts, setShifts] = useState<ShiftData[]>([]);
  const [isLoading, setIsLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const load = useCallback(async () => {
    if (!enabled) return;
    setIsLoading(true);
    setError(null);
    try {
      const res = await shiftClient.listShifts({
        from,
        to,
        cashierId,
        status: "",
        limit: 100,
      });
      setShifts(res.shifts.map(toShiftData));
    } catch (e) {
      setError(errorText(e));
    } finally {
      setIsLoading(false);
    }
  }, [from, to, cashierId, enabled]);

  useEffect(() => {
    void load();
  }, [load]);

  const fetchDetail = useCallback(
    async (shiftId: string): Promise<GetShiftDetailResponse> => {
      return await shiftClient.getShiftDetail({ shiftId });
    },
    [],
  );

  return {
    shifts,
    isLoading,
    error,
    reload: load,
    fetchDetail,
  };
}
