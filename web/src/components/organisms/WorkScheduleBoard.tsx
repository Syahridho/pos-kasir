import { useEffect, useMemo, useState } from "react";
import {
  DndContext,
  DragOverlay,
  KeyboardSensor,
  MouseSensor,
  TouchSensor,
  useDraggable,
  useDroppable,
  useSensor,
  useSensors,
  type DragEndEvent,
  type DragStartEvent,
} from "@dnd-kit/core";
import { CSS } from "@dnd-kit/utilities";
import {
  AlertTriangle,
  Calendar,
  ChevronLeft,
  ChevronRight,
  Copy,
  GripVertical,
  Plus,
  Settings2,
} from "lucide-react";
import { toast } from "sonner";

import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import {
  Sheet,
  SheetContent,
  SheetDescription,
  SheetHeader,
  SheetTitle,
} from "@/components/ui/sheet";
import { Skeleton } from "@/components/ui/skeleton";
import type {
  WorkEmployeeItem,
  WorkHoliday,
  WorkScheduleEntry,
  WorkShiftTemplate,
} from "@/gen/pos/v1/work_schedule_pb";
import type { ScheduleAssignInput } from "@/hooks/useWorkSchedule";
import { errorText } from "@/lib/pos";
import {
  formatIndoDayDate,
  formatIndoShortDay,
  getWeekDates,
  todayWibDateStr,
} from "@/lib/workSchedule";
import { cn } from "@/lib/utils";

type DragPayload =
  | { source: "palette"; kind: "shift" | "off" | "clear"; templateId?: string; label: string; color?: string }
  | { source: "cell"; employeeId: string; date: string; kind: string; templateId?: string; label: string; color?: string }
  | { source: "kanban"; employeeId: string; date: string; label: string; color?: string };

type WorkScheduleBoardProps = {
  isOwner: boolean;
  isOffline: boolean;
  currentEmployeeId: string;
  weekStart: string;
  templates: WorkShiftTemplate[];
  employees: WorkEmployeeItem[];
  schedules: WorkScheduleEntry[];
  holidays: WorkHoliday[];
  isLoading: boolean;
  error: string | null;
  onPrevWeek: () => void;
  onNextWeek: () => void;
  onThisWeek: () => void;
  onRetry: () => void;
  onOpenTemplates: () => void;
  onCopyLastWeek: () => Promise<{ copiedCount: number; skippedCount: number }>;
  onUndo: () => Promise<void>;
  onAssign: (items: ScheduleAssignInput[]) => Promise<void>;
};

function DraggablePaletteChip({
  id,
  label,
  sublabel,
  color,
  data,
  disabled,
}: {
  id: string;
  label: string;
  sublabel?: string;
  color?: string;
  data: DragPayload;
  disabled: boolean;
}) {
  const { attributes, listeners, setNodeRef, transform, isDragging } =
    useDraggable({ id, data, disabled });

  return (
    <button
      ref={setNodeRef}
      type="button"
      {...listeners}
      {...attributes}
      style={{
        transform: CSS.Translate.toString(transform),
        borderColor: color || undefined,
      }}
      className={cn(
        "inline-flex min-h-11 touch-manipulation items-center gap-1.5 rounded-lg border bg-background px-3 py-1.5 text-xs font-medium shadow-xs transition",
        disabled ? "cursor-not-allowed opacity-50" : "cursor-grab active:cursor-grabbing",
        isDragging && "opacity-40",
      )}
    >
      {color ? (
        <span
          className="size-2.5 shrink-0 rounded-full"
          style={{ backgroundColor: color }}
        />
      ) : null}
      <span>{label}</span>
      {sublabel ? (
        <span className="text-[11px] text-muted-foreground">{sublabel}</span>
      ) : null}
    </button>
  );
}

function DroppableGridCell({
  id,
  isHoliday,
  isToday,
  isPast,
  disabled,
  onTap,
  children,
}: {
  id: string;
  isHoliday: boolean;
  isToday: boolean;
  isPast: boolean;
  disabled: boolean;
  onTap: () => void;
  children: React.ReactNode;
}) {
  const { isOver, setNodeRef } = useDroppable({ id, disabled });

  return (
    <td
      ref={setNodeRef}
      onClick={onTap}
      className={cn(
        "min-w-32 border-b border-l p-1.5 align-top transition-colors",
        isHoliday && "bg-rose-50/70 dark:bg-rose-950/20",
        isToday && !isHoliday && "bg-primary/5",
        isPast && !isHoliday && "bg-muted/25 opacity-85",
        isOver && "bg-primary/15 ring-2 ring-inset ring-primary",
        !disabled && "cursor-pointer hover:bg-muted/40",
      )}
    >
      <div className="min-h-12">{children}</div>
    </td>
  );
}

function DraggableCellBadge({
  id,
  data,
  disabled,
  label,
  sublabel,
  color,
  variant = "shift",
}: {
  id: string;
  data: DragPayload;
  disabled: boolean;
  label: string;
  sublabel?: string;
  color?: string;
  variant?: "shift" | "off" | "leave";
}) {
  const { attributes, listeners, setNodeRef, transform, isDragging } =
    useDraggable({ id, data, disabled });

  return (
    <div
      ref={setNodeRef}
      {...(disabled ? {} : listeners)}
      {...(disabled ? {} : attributes)}
      style={{
        transform: CSS.Translate.toString(transform),
        backgroundColor: variant === "shift" && color ? `${color}18` : undefined,
        borderColor: variant === "shift" && color ? color : undefined,
      }}
      className={cn(
        "flex min-h-11 items-center justify-between gap-1 rounded-md border px-2 py-1 text-xs",
        variant === "off" && "border-dashed bg-muted/60 text-muted-foreground",
        variant === "leave" &&
          "border-amber-500/60 bg-amber-500/15 text-amber-900 dark:text-amber-200",
        !disabled && "cursor-grab touch-manipulation active:cursor-grabbing",
        isDragging && "opacity-40",
      )}
    >
      <div className="min-w-0">
        <div className="truncate font-semibold">{label}</div>
        {sublabel ? (
          <div className="truncate text-[10px] opacity-80">{sublabel}</div>
        ) : null}
      </div>
      {!disabled && <GripVertical className="size-3.5 shrink-0 opacity-50" />}
    </div>
  );
}

function DroppableKanbanColumn({
  id,
  title,
  color,
  count,
  disabled,
  children,
}: {
  id: string;
  title: string;
  color?: string;
  count: number;
  disabled: boolean;
  children: React.ReactNode;
}) {
  const { isOver, setNodeRef } = useDroppable({ id, disabled });

  return (
    <div
      ref={setNodeRef}
      className={cn(
        "rounded-xl border bg-background p-3 transition-colors",
        isOver && "border-primary bg-primary/5 ring-2 ring-primary/30",
      )}
    >
      <div className="mb-2 flex items-center justify-between">
        <div className="flex items-center gap-2">
          {color ? (
            <span
              className="size-3 rounded-full"
              style={{ backgroundColor: color }}
            />
          ) : null}
          <span className="text-sm font-semibold">{title}</span>
        </div>
        <Badge variant="secondary">{count}</Badge>
      </div>
      <div className="space-y-2">{children}</div>
    </div>
  );
}

function DraggableKanbanCard({
  id,
  data,
  disabled,
  employeeName,
  onTap,
}: {
  id: string;
  data: DragPayload;
  disabled: boolean;
  employeeName: string;
  onTap: () => void;
}) {
  const { attributes, listeners, setNodeRef, transform, isDragging } =
    useDraggable({ id, data, disabled });

  return (
    <button
      ref={setNodeRef}
      type="button"
      onClick={onTap}
      {...(disabled ? {} : listeners)}
      {...(disabled ? {} : attributes)}
      style={{ transform: CSS.Translate.toString(transform) }}
      className={cn(
        "flex min-h-11 w-full items-center justify-between rounded-lg border bg-muted/20 px-3 py-2 text-left text-sm font-medium touch-manipulation",
        !disabled && "cursor-grab active:cursor-grabbing",
        isDragging && "opacity-40",
      )}
    >
      <span className="truncate">{employeeName}</span>
      {!disabled && (
        <GripVertical className="size-4 shrink-0 text-muted-foreground" />
      )}
    </button>
  );
}

export function WorkScheduleBoard({
  isOwner,
  isOffline,
  currentEmployeeId,
  weekStart,
  templates,
  employees,
  schedules,
  holidays,
  isLoading,
  error,
  onPrevWeek,
  onNextWeek,
  onThisWeek,
  onRetry,
  onOpenTemplates,
  onCopyLastWeek,
  onUndo,
  onAssign,
}: WorkScheduleBoardProps) {
  const weekDates = useMemo(() => getWeekDates(weekStart), [weekStart]);
  const today = todayWibDateStr();
  const [selectedDay, setSelectedDay] = useState<string>(() =>
    weekDates.includes(today) ? today : weekDates[0],
  );
  const [activeDrag, setActiveDrag] = useState<DragPayload | null>(null);
  const [sheetTarget, setSheetTarget] = useState<{
    employeeId: string;
    employeeName: string;
    date: string;
  } | null>(null);
  const [isCopying, setIsCopying] = useState(false);

  const activeTemplates = useMemo(
    () => templates.filter((t) => t.isActive),
    [templates],
  );

  const holidayByDate = useMemo(() => {
    const m = new Map<string, WorkHoliday>();
    for (const h of holidays) m.set(h.date, h);
    return m;
  }, [holidays]);

  const scheduleMap = useMemo(() => {
    const m = new Map<string, WorkScheduleEntry>();
    for (const s of schedules) m.set(`${s.employeeId}:${s.date}`, s);
    return m;
  }, [schedules]);

  // Tampilkan karyawan aktif + karyawan nonaktif yang punya riwayat jadwal di minggu ini.
  const visibleEmployees = useMemo(() => {
    const scheduledIds = new Set(schedules.map((s) => s.employeeId));
    return employees.filter(
      (e) => e.status === "active" || scheduledIds.has(e.id),
    );
  }, [employees, schedules]);

  const sensors = useSensors(
    useSensor(MouseSensor, { activationConstraint: { distance: 6 } }),
    useSensor(TouchSensor, {
      activationConstraint: { delay: 220, tolerance: 6 },
    }),
    useSensor(KeyboardSensor),
  );

  const canEdit = isOwner && !isOffline;
  const effectiveSelectedDay = weekDates.includes(selectedDay)
    ? selectedDay
    : weekDates[0];

  // Shortcut Ctrl+Z / Cmd+Z di desktop untuk Urungkan perubahan jadwal terakhir.
  useEffect(() => {
    if (!canEdit) return;
    const onKeyDown = (e: KeyboardEvent) => {
      if ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === "z" && !e.shiftKey) {
        const tag = (e.target as HTMLElement | null)?.tagName;
        if (tag === "INPUT" || tag === "TEXTAREA") return;
        e.preventDefault();
        void onUndo();
      }
    };
    window.addEventListener("keydown", onKeyDown);
    return () => window.removeEventListener("keydown", onKeyDown);
  }, [canEdit, onUndo]);

  const executeAssign = async (items: ScheduleAssignInput[]) => {
    try {
      await onAssign(items);
    } catch (e) {
      toast.error(errorText(e));
    }
  };

  const handleDragStart = (event: DragStartEvent) => {
    const data = event.active.data.current as DragPayload | undefined;
    if (data) setActiveDrag(data);
  };

  const handleDragEnd = (event: DragEndEvent) => {
    setActiveDrag(null);
    if (!canEdit || !event.over) return;
    const payload = event.active.data.current as DragPayload | undefined;
    if (!payload) return;
    const overId = String(event.over.id);

    // Target sel desktop: cell:<empId>:<date>
    if (overId.startsWith("cell:")) {
      const [, empId, date] = overId.split(":");
      if (payload.source === "palette") {
        void executeAssign([
          {
            employeeId: empId,
            date,
            kind: payload.kind,
            templateId: payload.templateId,
          },
        ]);
        return;
      }
      if (payload.source === "cell") {
        if (payload.employeeId === empId && payload.date === date) return;
        const items: ScheduleAssignInput[] = [
          {
            employeeId: empId,
            date,
            kind: payload.kind === "off" ? "off" : "shift",
            templateId: payload.templateId,
          },
          { employeeId: payload.employeeId, date: payload.date, kind: "clear" },
        ];
        void executeAssign(items);
        return;
      }
    }

    // Target kolom kanban HP: kanban:<kind>:<templateId>
    if (overId.startsWith("kanban:") && payload.source === "kanban") {
      const [, kind, tplId] = overId.split(":");
      void executeAssign([
        {
          employeeId: payload.employeeId,
          date: payload.date,
          kind: kind as "shift" | "off" | "clear",
          templateId: tplId || undefined,
        },
      ]);
    }
  };

  const handleCopyLastWeek = async () => {
    setIsCopying(true);
    try {
      await onCopyLastWeek();
    } catch (e) {
      toast.error(errorText(e));
    } finally {
      setIsCopying(false);
    }
  };

  return (
    <div className="space-y-4">
      {isOffline && (
        <div className="rounded-lg border border-amber-500/40 bg-amber-500/10 px-3 py-2 text-xs text-amber-900 dark:text-amber-200">
          Mode offline: Jadwal kerja hanya dapat dilihat (read-only). Perubahan
          jadwal memerlukan koneksi internet.
        </div>
      )}

      {/* Toolbar navigasi minggu & aksi owner */}
      <div className="flex flex-wrap items-center justify-between gap-2 rounded-lg border bg-background p-3">
        <div className="flex items-center gap-1.5">
          <Button
            type="button"
            variant="outline"
            size="icon-sm"
            aria-label="Minggu sebelumnya"
            onClick={onPrevWeek}
          >
            <ChevronLeft className="size-4" />
          </Button>
          <Button type="button" variant="outline" size="sm" onClick={onThisWeek}>
            <Calendar className="size-3.5" />
            Minggu ini
          </Button>
          <Button
            type="button"
            variant="outline"
            size="icon-sm"
            aria-label="Minggu berikutnya"
            onClick={onNextWeek}
          >
            <ChevronRight className="size-4" />
          </Button>
          <span className="ml-1 text-xs font-medium text-muted-foreground sm:text-sm">
            {formatIndoDayDate(weekDates[0])} –{" "}
            {formatIndoDayDate(weekDates[6])}
          </span>
        </div>

        {isOwner && (
          <div className="flex flex-wrap items-center gap-2">
            <Button
              type="button"
              variant="outline"
              size="sm"
              disabled={isOffline}
              onClick={onOpenTemplates}
            >
              <Settings2 className="size-4" />
              Template Shift
            </Button>
            <Button
              type="button"
              variant="outline"
              size="sm"
              disabled={isOffline || isCopying}
              onClick={() => void handleCopyLastWeek()}
            >
              <Copy className="size-4" />
              {isCopying ? "Menyalin..." : "Salin minggu lalu"}
            </Button>
          </div>
        )}
      </div>

      {isLoading ? (
        <div aria-busy="true" className="space-y-2">
          <span className="sr-only">Memuat jadwal kerja</span>
          <Skeleton className="h-12 w-full motion-reduce:animate-none" />
          <Skeleton className="h-48 w-full motion-reduce:animate-none" />
        </div>
      ) : error ? (
        <div className="flex items-center justify-between rounded-lg border bg-background p-4 text-sm">
          <span className="text-destructive">{error}</span>
          <Button variant="outline" size="sm" onClick={onRetry}>
            Coba lagi
          </Button>
        </div>
      ) : visibleEmployees.length === 0 ? (
        <div className="rounded-xl border border-dashed bg-background p-6 text-center">
          <p className="text-sm font-medium">
            Belum ada karyawan aktif. Tambahkan di tab Daftar.
          </p>
        </div>
      ) : activeTemplates.length === 0 ? (
        <div className="rounded-xl border border-dashed bg-background p-6 text-center">
          <p className="text-sm font-medium">Belum ada template shift kerja</p>
          <p className="mt-1 text-xs text-muted-foreground">
            {isOwner
              ? "Buat template shift (mis. Pagi 07:00-15:00, Siang 15:00-23:00) terlebih dahulu."
              : "Pemilik toko belum membuat template shift kerja."}
          </p>
          {isOwner && (
            <Button
              type="button"
              size="sm"
              className="mt-3"
              onClick={onOpenTemplates}
            >
              <Plus className="size-4" />
              Buat Template Shift
            </Button>
          )}
        </div>
      ) : (
        <DndContext
          sensors={sensors}
          autoScroll
          onDragStart={handleDragStart}
          onDragEnd={handleDragEnd}
        >
          {/* Palet chip untuk seret (Desktop/Tablet Owner) */}
          {canEdit && (
            <div className="hidden flex-wrap items-center gap-2 rounded-lg border bg-background p-3 md:flex">
              <span className="text-xs font-medium text-muted-foreground">
                Seret ke jadwal atau tap sel:
              </span>
              {activeTemplates.map((t) => (
                <DraggablePaletteChip
                  key={t.id}
                  id={`pal-tpl-${t.id}`}
                  label={t.name}
                  sublabel={`${t.startTime}-${t.endTime}`}
                  color={t.color}
                  disabled={!canEdit}
                  data={{
                    source: "palette",
                    kind: "shift",
                    templateId: t.id,
                    label: t.name,
                    color: t.color,
                  }}
                />
              ))}
              <DraggablePaletteChip
                id="pal-off"
                label="Libur"
                disabled={!canEdit}
                data={{ source: "palette", kind: "off", label: "Libur" }}
              />
              <DraggablePaletteChip
                id="pal-clear"
                label="Kosongkan"
                disabled={!canEdit}
                data={{ source: "palette", kind: "clear", label: "Kosongkan" }}
              />
            </div>
          )}

          {/* TAMPILAN DESKTOP / TABLET: Grid mingguan */}
          <div className="hidden overflow-x-auto rounded-xl border bg-background md:block">
            <table className="w-full border-collapse text-sm">
              <thead>
                <tr className="border-b bg-muted/40">
                  <th className="sticky left-0 z-10 min-w-40 bg-muted/95 p-3 text-left text-xs font-semibold">
                    Karyawan
                  </th>
                  {weekDates.map((d) => {
                    const hol = holidayByDate.get(d);
                    const { weekday, dayNum } = formatIndoShortDay(d);
                    return (
                      <th
                        key={d}
                        className={cn(
                          "min-w-32 border-l p-2 text-left text-xs font-semibold",
                          hol && "bg-rose-100/70 dark:bg-rose-950/30",
                          d === today && !hol && "bg-primary/10",
                        )}
                      >
                        <div>
                          {weekday}, {dayNum}
                        </div>
                        {hol && (
                          <div className="truncate text-[10px] font-medium text-rose-700 dark:text-rose-300">
                            {hol.name}
                          </div>
                        )}
                      </th>
                    );
                  })}
                </tr>
              </thead>
              <tbody>
                {visibleEmployees.map((emp) => (
                  <tr
                    key={emp.id}
                    className={cn(
                      emp.id === currentEmployeeId && "bg-primary/[0.02]",
                    )}
                  >
                    <td className="sticky left-0 z-10 border-b bg-background p-3 font-medium">
                      <div className="truncate">{emp.name}</div>
                      {emp.status !== "active" && (
                        <Badge variant="secondary" className="mt-0.5 text-[10px]">
                          Nonaktif
                        </Badge>
                      )}
                    </td>
                    {weekDates.map((d) => {
                      const entry = scheduleMap.get(`${emp.id}:${d}`);
                      const hol = holidayByDate.has(d);
                      const cellId = `cell:${emp.id}:${d}`;
                      return (
                        <DroppableGridCell
                          key={d}
                          id={cellId}
                          isHoliday={hol}
                          isToday={d === today}
                          isPast={d < today}
                          disabled={!canEdit}
                          onTap={() => {
                            if (!canEdit) return;
                            setSheetTarget({
                              employeeId: emp.id,
                              employeeName: emp.name,
                              date: d,
                            });
                          }}
                        >
                          {!entry ? (
                            canEdit ? (
                              <div className="flex h-11 items-center justify-center rounded-md border border-dashed border-transparent text-muted-foreground/40 hover:border-muted-foreground/30">
                                <Plus className="size-3.5" />
                              </div>
                            ) : (
                              <div className="h-11" />
                            )
                          ) : entry.kind === "leave" ? (
                            <DraggableCellBadge
                              id={`cell-drag-${emp.id}-${d}`}
                              disabled
                              variant="leave"
                              label={
                                entry.leaveType
                                  ? entry.leaveType.toUpperCase()
                                  : "Cuti / Izin"
                              }
                              data={{
                                source: "cell",
                                employeeId: emp.id,
                                date: d,
                                kind: "leave",
                                label: "Cuti / Izin",
                              }}
                            />
                          ) : entry.kind === "off" ? (
                            <DraggableCellBadge
                              id={`cell-drag-${emp.id}-${d}`}
                              disabled={!canEdit}
                              variant="off"
                              label="Libur"
                              data={{
                                source: "cell",
                                employeeId: emp.id,
                                date: d,
                                kind: "off",
                                label: "Libur",
                              }}
                            />
                          ) : (
                            <DraggableCellBadge
                              id={`cell-drag-${emp.id}-${d}`}
                              disabled={!canEdit}
                              variant="shift"
                              label={entry.templateName || "Shift"}
                              sublabel={`${entry.templateStartTime}-${entry.templateEndTime}`}
                              color={entry.templateColor}
                              data={{
                                source: "cell",
                                employeeId: emp.id,
                                date: d,
                                kind: "shift",
                                templateId: entry.templateId,
                                label: entry.templateName,
                                color: entry.templateColor,
                              }}
                            />
                          )}
                        </DroppableGridCell>
                      );
                    })}
                  </tr>
                ))}

                {/* Baris indikator jumlah karyawan per shift per hari */}
                <tr className="bg-muted/30">
                  <td className="sticky left-0 z-10 bg-muted/95 p-3 text-xs font-semibold text-muted-foreground">
                    Karyawan per Shift
                  </td>
                  {weekDates.map((d) => {
                    const counts = activeTemplates.map((t) => ({
                      t,
                      count: visibleEmployees.filter((emp) => {
                        const sc = scheduleMap.get(`${emp.id}:${d}`);
                        return sc?.kind === "shift" && sc.templateId === t.id;
                      }).length,
                    }));
                    const hasEmptyShift = counts.some((c) => c.count === 0);
                    return (
                      <td key={d} className="border-l p-2 align-top text-[11px]">
                        <div className="space-y-1">
                          {counts.map(({ t, count }) => (
                            <div
                              key={t.id}
                              className="flex items-center justify-between gap-1"
                            >
                              <span className="truncate">{t.name}</span>
                              <span
                                className={cn(
                                  "font-semibold tabular-nums",
                                  count === 0 && "text-amber-600",
                                )}
                              >
                                {count}
                              </span>
                            </div>
                          ))}
                          {hasEmptyShift && !holidayByDate.has(d) && (
                            <div className="flex items-center gap-1 text-[10px] text-amber-600">
                              <AlertTriangle className="size-3 shrink-0" />
                              <span>Shift kosong</span>
                            </div>
                          )}
                        </div>
                      </td>
                    );
                  })}
                </tr>
              </tbody>
            </table>
          </div>

          {/* TAMPILAN HP: Papan Kanban per hari */}
          <div className="space-y-3 md:hidden">
            <div className="flex gap-1.5 overflow-x-auto pb-1">
              {weekDates.map((d) => {
                const { weekday, dayNum } = formatIndoShortDay(d);
                const active = d === effectiveSelectedDay;
                const hol = holidayByDate.get(d);
                return (
                  <Button
                    key={d}
                    type="button"
                    size="sm"
                    variant={active ? "default" : "outline"}
                    onClick={() => setSelectedDay(d)}
                    className={cn(
                      "min-h-11 shrink-0 flex-col gap-0 px-3 py-1",
                      hol && !active && "border-rose-400 text-rose-700",
                    )}
                  >
                    <span className="text-[10px] opacity-80">{weekday}</span>
                    <span className="text-xs font-bold">{dayNum}</span>
                  </Button>
                );
              })}
            </div>

            {holidayByDate.get(effectiveSelectedDay) && (
              <div className="rounded-lg border border-rose-300 bg-rose-50 px-3 py-2 text-xs text-rose-900">
                Hari Libur:{" "}
                <strong>{holidayByDate.get(effectiveSelectedDay)?.name}</strong>
              </div>
            )}

            <div className="space-y-3">
              {activeTemplates.map((tpl) => {
                const empsInShift = visibleEmployees.filter((emp) => {
                  const sc = scheduleMap.get(
                    `${emp.id}:${effectiveSelectedDay}`,
                  );
                  return sc?.kind === "shift" && sc.templateId === tpl.id;
                });
                return (
                  <DroppableKanbanColumn
                    key={tpl.id}
                    id={`kanban:shift:${tpl.id}`}
                    title={`${tpl.name} (${tpl.startTime}-${tpl.endTime})`}
                    color={tpl.color}
                    count={empsInShift.length}
                    disabled={!canEdit}
                  >
                    {empsInShift.length === 0 ? (
                      <p className="text-xs text-amber-600">
                        Belum ada karyawan (shift kosong)
                      </p>
                    ) : (
                      empsInShift.map((emp) => (
                        <DraggableKanbanCard
                          key={emp.id}
                          id={`kb-${emp.id}-${effectiveSelectedDay}`}
                          disabled={!canEdit}
                          employeeName={emp.name}
                          onTap={() => {
                            if (!canEdit) return;
                            setSheetTarget({
                              employeeId: emp.id,
                              employeeName: emp.name,
                              date: effectiveSelectedDay,
                            });
                          }}
                          data={{
                            source: "kanban",
                            employeeId: emp.id,
                            date: effectiveSelectedDay,
                            label: emp.name,
                            color: tpl.color,
                          }}
                        />
                      ))
                    )}
                  </DroppableKanbanColumn>
                );
              })}

              {/* Kolom Libur */}
              {(() => {
                const offEmps = visibleEmployees.filter((emp) => {
                  const sc = scheduleMap.get(
                    `${emp.id}:${effectiveSelectedDay}`,
                  );
                  return sc?.kind === "off";
                });
                return (
                  <DroppableKanbanColumn
                    id="kanban:off:"
                    title="Libur"
                    count={offEmps.length}
                    disabled={!canEdit}
                  >
                    {offEmps.map((emp) => (
                      <DraggableKanbanCard
                        key={emp.id}
                        id={`kb-${emp.id}-${effectiveSelectedDay}`}
                        disabled={!canEdit}
                        employeeName={emp.name}
                        onTap={() => {
                          if (!canEdit) return;
                          setSheetTarget({
                            employeeId: emp.id,
                            employeeName: emp.name,
                            date: effectiveSelectedDay,
                          });
                        }}
                        data={{
                          source: "kanban",
                          employeeId: emp.id,
                          date: effectiveSelectedDay,
                          label: emp.name,
                        }}
                      />
                    ))}
                  </DroppableKanbanColumn>
                );
              })()}

              {/* Kolom Belum Dijadwal */}
              {(() => {
                const unscheduled = visibleEmployees.filter(
                  (emp) =>
                    !scheduleMap.has(`${emp.id}:${effectiveSelectedDay}`),
                );
                return (
                  <DroppableKanbanColumn
                    id="kanban:clear:"
                    title="Belum Dijadwal"
                    count={unscheduled.length}
                    disabled={!canEdit}
                  >
                    {unscheduled.map((emp) => (
                      <DraggableKanbanCard
                        key={emp.id}
                        id={`kb-none-${emp.id}-${effectiveSelectedDay}`}
                        disabled={!canEdit}
                        employeeName={emp.name}
                        onTap={() => {
                          if (!canEdit) return;
                          setSheetTarget({
                            employeeId: emp.id,
                            employeeName: emp.name,
                            date: effectiveSelectedDay,
                          });
                        }}
                        data={{
                          source: "kanban",
                          employeeId: emp.id,
                          date: effectiveSelectedDay,
                          label: emp.name,
                        }}
                      />
                    ))}
                  </DroppableKanbanColumn>
                );
              })()}
            </div>
          </div>

          <DragOverlay>
            {activeDrag ? (
              <div
                className="rounded-lg border bg-background px-3 py-2 text-xs font-semibold shadow-lg"
                style={{ borderColor: activeDrag.color || undefined }}
              >
                {activeDrag.label}
              </div>
            ) : null}
          </DragOverlay>
        </DndContext>
      )}

      {/* Bottom Sheet fallback non-drag (tap sel / kartu) */}
      <Sheet
        open={sheetTarget !== null}
        onOpenChange={(open) => {
          if (!open) setSheetTarget(null);
        }}
      >
        <SheetContent side="bottom" className="mx-auto max-w-lg rounded-t-2xl">
          <SheetHeader>
            <SheetTitle>
              Atur Shift · {sheetTarget?.employeeName}
            </SheetTitle>
            <SheetDescription>
              {sheetTarget ? formatIndoDayDate(sheetTarget.date) : ""}
            </SheetDescription>
          </SheetHeader>
          {sheetTarget && (
            <div className="mt-4 flex flex-wrap gap-2 pb-4">
              {activeTemplates.map((t) => (
                <Button
                  key={t.id}
                  type="button"
                  variant="outline"
                  className="min-h-11 gap-2"
                  style={{ borderColor: t.color }}
                  onClick={() => {
                    const target = sheetTarget;
                    setSheetTarget(null);
                    void executeAssign([
                      {
                        employeeId: target.employeeId,
                        date: target.date,
                        kind: "shift",
                        templateId: t.id,
                      },
                    ]);
                  }}
                >
                  <span
                    className="size-3 rounded-full"
                    style={{ backgroundColor: t.color }}
                  />
                  {t.name} ({t.startTime}-{t.endTime})
                </Button>
              ))}
              <Button
                type="button"
                variant="outline"
                className="min-h-11"
                onClick={() => {
                  const target = sheetTarget;
                  setSheetTarget(null);
                  void executeAssign([
                    {
                      employeeId: target.employeeId,
                      date: target.date,
                      kind: "off",
                    },
                  ]);
                }}
              >
                Libur
              </Button>
              <Button
                type="button"
                variant="ghost"
                className="min-h-11 text-destructive"
                onClick={() => {
                  const target = sheetTarget;
                  setSheetTarget(null);
                  void executeAssign([
                    {
                      employeeId: target.employeeId,
                      date: target.date,
                      kind: "clear",
                    },
                  ]);
                }}
              >
                Kosongkan
              </Button>
            </div>
          )}
        </SheetContent>
      </Sheet>
    </div>
  );
}
