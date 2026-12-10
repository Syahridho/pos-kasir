import { useCallback, useEffect, useRef, useState } from "react";
import { toast } from "sonner";

import { workScheduleClient } from "@/api";
import type {
  WorkEmployeeItem,
  WorkHoliday,
  WorkScheduleEntry,
  WorkShiftTemplate,
} from "@/gen/pos/v1/work_schedule_pb";
import { errorText } from "@/lib/pos";
import {
  addDaysYmd,
  getWeekDates,
  todayWibDateStr,
  weekMondayYmd,
} from "@/lib/workSchedule";

export type ScheduleAssignInput = {
  employeeId: string;
  date: string;
  kind: "shift" | "off" | "clear";
  templateId?: string;
};

export function useWorkSchedule(enabled: boolean, isOffline: boolean) {
  const [weekStart, setWeekStart] = useState<string>(() =>
    weekMondayYmd(todayWibDateStr()),
  );
  const [templates, setTemplates] = useState<WorkShiftTemplate[]>([]);
  const [employees, setEmployees] = useState<WorkEmployeeItem[]>([]);
  const [schedules, setSchedules] = useState<WorkScheduleEntry[]>([]);
  const [holidays, setHolidays] = useState<WorkHoliday[]>([]);
  const [isLoading, setIsLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const cellSeqRef = useRef<Map<string, number>>(new Map());
  const undoStackRef = useRef<ScheduleAssignInput[] | null>(null);
  const weekEnd = addDaysYmd(weekStart, 6);

  const load = useCallback(async () => {
    if (!enabled) return;
    setIsLoading(true);
    setError(null);
    try {
      const [tplRes, schRes] = await Promise.all([
        workScheduleClient.listWorkShiftTemplates({ onlyActive: false }),
        workScheduleClient.listWorkSchedules({
          fromDate: weekStart,
          toDate: weekEnd,
        }),
      ]);
      setTemplates(tplRes.templates);
      setEmployees(schRes.employees);
      setSchedules(schRes.schedules);
      setHolidays(schRes.holidays);
    } catch (e) {
      setError(errorText(e));
    } finally {
      setIsLoading(false);
    }
  }, [enabled, weekStart, weekEnd]);

  useEffect(() => {
    if (!enabled) return;
    let cancelled = false;
    Promise.all([
      workScheduleClient.listWorkShiftTemplates({ onlyActive: false }),
      workScheduleClient.listWorkSchedules({
        fromDate: weekStart,
        toDate: weekEnd,
      }),
    ])
      .then(([tplRes, schRes]) => {
        if (cancelled) return;
        setTemplates(tplRes.templates);
        setEmployees(schRes.employees);
        setSchedules(schRes.schedules);
        setHolidays(schRes.holidays);
        setError(null);
      })
      .catch((e) => {
        if (!cancelled) setError(errorText(e));
      })
      .finally(() => {
        if (!cancelled) setIsLoading(false);
      });
    return () => {
      cancelled = true;
    };
  }, [enabled, weekStart, weekEnd]);

  const applyOptimistic = useCallback(
    (items: ScheduleAssignInput[]) => {
      setSchedules((curr) => {
        const next = [...curr];
        for (const it of items) {
          const idx = next.findIndex(
            (s) => s.employeeId === it.employeeId && s.date === it.date,
          );
          if (it.kind === "clear") {
            if (idx >= 0) next.splice(idx, 1);
            continue;
          }
          const emp = employees.find((e) => e.id === it.employeeId);
          const tpl =
            it.kind === "shift"
              ? templates.find((t) => t.id === it.templateId)
              : undefined;
          const optimisticEntry = {
            ...(idx >= 0 ? next[idx] : {}),
            id: idx >= 0 ? next[idx].id : `opt-${it.employeeId}-${it.date}`,
            employeeId: it.employeeId,
            employeeName: emp?.name ?? (idx >= 0 ? next[idx].employeeName : ""),
            employeeStatus:
              emp?.status ?? (idx >= 0 ? next[idx].employeeStatus : "active"),
            date: it.date,
            templateId: it.kind === "shift" ? (it.templateId ?? "") : "",
            kind: it.kind,
            leaveRequestId: "",
            leaveType: "",
            templateName: tpl?.name ?? "",
            templateColor: tpl?.color ?? "",
            templateStartTime: tpl?.startTime ?? "",
            templateEndTime: tpl?.endTime ?? "",
          } as WorkScheduleEntry;
          if (idx >= 0) {
            next[idx] = optimisticEntry;
          } else {
            next.push(optimisticEntry);
          }
        }
        return next;
      });
    },
    [employees, templates],
  );

  const toRevertItems = useCallback(
    (items: ScheduleAssignInput[], snapshot: WorkScheduleEntry[]): ScheduleAssignInput[] => {
      return items.map((it) => {
        const prev = snapshot.find(
          (s) => s.employeeId === it.employeeId && s.date === it.date,
        );
        if (!prev || prev.kind === "leave") {
          return { employeeId: it.employeeId, date: it.date, kind: "clear" };
        }
        return {
          employeeId: it.employeeId,
          date: it.date,
          kind: prev.kind === "off" ? "off" : "shift",
          templateId: prev.templateId || undefined,
        };
      });
    },
    [],
  );

  const runUndo = useCallback(async () => {
    const revertItems = undoStackRef.current;
    if (!revertItems || revertItems.length === 0 || isOffline) return;
    undoStackRef.current = null;
    const prevSnapshot = schedules;
    applyOptimistic(revertItems);
    try {
      await workScheduleClient.upsertWorkSchedules({
        items: revertItems.map((it) => ({
          employeeId: it.employeeId,
          date: it.date,
          kind: it.kind,
          templateId: it.templateId ?? "",
        })),
      });
      await load();
      toast.success("Perubahan jadwal dibatalkan.");
    } catch (e) {
      setSchedules(prevSnapshot);
      toast.error(errorText(e));
    }
  }, [applyOptimistic, isOffline, load, schedules]);

  const assignSchedule = useCallback(
    async (items: ScheduleAssignInput[]) => {
      if (isOffline) {
        throw new Error("Mode offline: perubahan jadwal dinonaktifkan.");
      }

      const prevSnapshot = schedules;
      const revertItems = toRevertItems(items, prevSnapshot);

      // Catat sequence per sel agar drag cepat berturut-turut tidak saling menimpa
      const seqSnapshot = new Map<string, number>();
      for (const it of items) {
        const key = `${it.employeeId}:${it.date}`;
        const nextSeq = (cellSeqRef.current.get(key) ?? 0) + 1;
        cellSeqRef.current.set(key, nextSeq);
        seqSnapshot.set(key, nextSeq);
      }

      applyOptimistic(items);

      try {
        const res = await workScheduleClient.upsertWorkSchedules({
          items: items.map((it) => ({
            employeeId: it.employeeId,
            date: it.date,
            kind: it.kind,
            templateId: it.templateId ?? "",
          })),
        });

        // Abaikan reload bila sudah ada aksi lebih baru pada sel yang sama
        const isLatest = Array.from(seqSnapshot.entries()).every(
          ([key, seq]) => cellSeqRef.current.get(key) === seq,
        );
        if (isLatest) {
          undoStackRef.current = revertItems;
          await load();
          toast.success("Jadwal diperbarui", {
            duration: 6000,
            action: {
              label: "Urungkan",
              onClick: () => {
                void runUndo();
              },
            },
          });
          for (const w of res.warnings) {
            toast.warning(w);
          }
        }
      } catch (e) {
        setSchedules(prevSnapshot);
        throw e;
      }
    },
    [applyOptimistic, isOffline, load, runUndo, schedules, toRevertItems],
  );

  const copyLastWeek = useCallback(async () => {
    if (isOffline) {
      throw new Error("Mode offline: perubahan jadwal dinonaktifkan.");
    }
    const prevSnapshot = schedules;
    const weekDates = getWeekDates(weekStart);
    const activeEmps = employees.filter((e) => e.status === "active");
    const allCells: ScheduleAssignInput[] = [];
    for (const emp of activeEmps) {
      for (const d of weekDates) {
        const cur = prevSnapshot.find(
          (s) => s.employeeId === emp.id && s.date === d,
        );
        if (cur?.kind === "leave") continue;
        allCells.push({ employeeId: emp.id, date: d, kind: "clear" });
      }
    }
    const revertItems = toRevertItems(allCells, prevSnapshot);

    const res = await workScheduleClient.copyLastWeekSchedules({
      targetFromDate: weekStart,
    });
    undoStackRef.current = revertItems;
    await load();
    toast.success(
      `Disalin ${res.copiedCount} jadwal dari minggu lalu`,
      {
        duration: 6000,
        action: {
          label: "Urungkan",
          onClick: () => {
            void runUndo();
          },
        },
      },
    );
    return res;
  }, [employees, isOffline, load, runUndo, schedules, toRevertItems, weekStart]);

  const createTemplate = useCallback(
    async (input: {
      name: string;
      startTime: string;
      endTime: string;
      color: string;
    }) => {
      await workScheduleClient.createWorkShiftTemplate(input);
      await load();
    },
    [load],
  );

  const updateTemplate = useCallback(
    async (input: {
      id: string;
      name: string;
      startTime: string;
      endTime: string;
      color: string;
      isActive: boolean;
    }) => {
      await workScheduleClient.updateWorkShiftTemplate(input);
      await load();
    },
    [load],
  );

  return {
    weekStart,
    weekEnd,
    setWeekStart,
    prevWeek: () => setWeekStart((w) => addDaysYmd(w, -7)),
    nextWeek: () => setWeekStart((w) => addDaysYmd(w, 7)),
    thisWeek: () => setWeekStart(weekMondayYmd(todayWibDateStr())),
    templates,
    employees,
    schedules,
    holidays,
    isLoading,
    error,
    reload: load,
    assignSchedule,
    copyLastWeek,
    undoLast: runUndo,
    createTemplate,
    updateTemplate,
  };
}
