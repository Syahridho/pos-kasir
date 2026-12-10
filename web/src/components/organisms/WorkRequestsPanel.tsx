import { useCallback, useEffect, useState } from "react";
import { ArrowLeftRight, CalendarPlus, Check, X } from "lucide-react";
import { toast } from "sonner";

import { API_URL, uploadWorkAttachment, workScheduleClient } from "@/api";
import { DatePicker } from "@/components/molecules/DatePicker";
import { DateRangePicker } from "@/components/molecules/DateRangePicker";
import { ImagePreviewModal } from "@/components/molecules/ImagePreviewModal";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { FileInput } from "@/components/ui/file-input";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Modal } from "@/components/ui/modal";
import { Skeleton } from "@/components/ui/skeleton";
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from "@/components/ui/table";
import type {
  LeaveRequestItem,
  LeaveSummaryRow,
  ShiftSwapRequestItem,
  WorkEmployeeItem,
  WorkScheduleEntry,
} from "@/gen/pos/v1/work_schedule_pb";
import { errorText } from "@/lib/pos";
import {
  addDaysYmd,
  countInclusiveDays,
  formatIndoDayDate,
  parseDateKey,
  todayWibDateStr,
} from "@/lib/workSchedule";
import { cn } from "@/lib/utils";

type WorkRequestsPanelProps = {
  isOwner: boolean;
  isOffline: boolean;
  currentEmployeeId: string;
  leaveEnabled: boolean;
  swapEnabled: boolean;
  employees: WorkEmployeeItem[];
  holidayDates?: string[];
  onChanged: () => void;
};

function leaveStatusBadge(status: string) {
  switch (status) {
    case "disetujui":
      return <Badge variant="success">Disetujui</Badge>;
    case "ditolak":
      return <Badge variant="danger">Ditolak</Badge>;
    case "dibatalkan":
      return <Badge variant="neutral">Dibatalkan</Badge>;
    default:
      return <Badge variant="warning">Menunggu</Badge>;
  }
}

function swapStatusBadge(status: string) {
  switch (status) {
    case "disetujui":
      return <Badge variant="success">Disetujui</Badge>;
    case "ditolak":
      return <Badge variant="danger">Ditolak</Badge>;
    case "dibatalkan":
      return <Badge variant="neutral">Dibatalkan</Badge>;
    case "menunggu_owner":
      return <Badge variant="info">Menunggu Owner</Badge>;
    default:
      return <Badge variant="warning">Menunggu Rekan</Badge>;
  }
}

export function WorkRequestsPanel({
  isOwner,
  isOffline,
  currentEmployeeId,
  leaveEnabled,
  swapEnabled,
  employees,
  holidayDates = [],
  onChanged,
}: WorkRequestsPanelProps) {
  const [leaves, setLeaves] = useState<LeaveRequestItem[]>([]);
  const [swaps, setSwaps] = useState<ShiftSwapRequestItem[]>([]);
  const [summary, setSummary] = useState<LeaveSummaryRow[]>([]);
  const [isLoading, setIsLoading] = useState(true);
  const [previewUrl, setPreviewUrl] = useState<string | null>(null);

  // Dialog Cuti/Izin/Sakit
  const [leaveDialogOpen, setLeaveDialogOpen] = useState(false);
  const [leaveEmpId, setLeaveEmpId] = useState(currentEmployeeId);
  const [leaveType, setLeaveType] = useState<"cuti" | "izin" | "sakit">("cuti");
  const [startDate, setStartDate] = useState(() => todayWibDateStr());
  const [endDate, setEndDate] = useState(() => todayWibDateStr());
  const [leaveReason, setLeaveReason] = useState("");
  const [attachmentUrl, setAttachmentUrl] = useState("");
  const [isUploading, setIsUploading] = useState(false);
  const [isSavingLeave, setIsSavingLeave] = useState(false);

  // Dialog Tukar Shift
  const [swapDialogOpen, setSwapDialogOpen] = useState(false);
  const [swapDate, setSwapDate] = useState(() => todayWibDateStr());
  const [daySchedules, setDaySchedules] = useState<WorkScheduleEntry[]>([]);
  const [loadingDaySched, setLoadingDaySched] = useState(false);
  const [swapTargetId, setSwapTargetId] = useState("");
  const [swapReason, setSwapReason] = useState("");
  const [isSavingSwap, setIsSavingSwap] = useState(false);

  const loadAll = useCallback(async () => {
    setIsLoading(true);
    try {
      const tasks: Promise<void>[] = [];
      if (leaveEnabled) {
        tasks.push(
          workScheduleClient
            .listLeaveRequests({ status: "" })
            .then((r) => setLeaves(r.items)),
        );
        if (isOwner) {
          const yr = Number(todayWibDateStr().slice(0, 4));
          tasks.push(
            workScheduleClient
              .getLeaveSummary({ year: yr, month: 0 })
              .then((r) => setSummary(r.rows)),
          );
        }
      }
      if (swapEnabled) {
        tasks.push(
          workScheduleClient
            .listShiftSwapRequests({})
            .then((r) => setSwaps(r.items)),
        );
      }
      await Promise.all(tasks);
    } catch (e) {
      toast.error(errorText(e));
    } finally {
      setIsLoading(false);
    }
  }, [isOwner, leaveEnabled, swapEnabled]);

  useEffect(() => {
    let cancelled = false;
    const tasks: Promise<void>[] = [];
    if (leaveEnabled) {
      tasks.push(
        workScheduleClient.listLeaveRequests({ status: "" }).then((r) => {
          if (!cancelled) setLeaves(r.items);
        }),
      );
      if (isOwner) {
        const yr = Number(todayWibDateStr().slice(0, 4));
        tasks.push(
          workScheduleClient
            .getLeaveSummary({ year: yr, month: 0 })
            .then((r) => {
              if (!cancelled) setSummary(r.rows);
            }),
        );
      }
    }
    if (swapEnabled) {
      tasks.push(
        workScheduleClient.listShiftSwapRequests({}).then((r) => {
          if (!cancelled) setSwaps(r.items);
        }),
      );
    }
    Promise.all(tasks)
      .catch((e) => {
        if (!cancelled) toast.error(errorText(e));
      })
      .finally(() => {
        if (!cancelled) setIsLoading(false);
      });
    return () => {
      cancelled = true;
    };
  }, [isOwner, leaveEnabled, swapEnabled]);

  useEffect(() => {
    if (!swapDialogOpen || !swapEnabled) return;
    let cancelled = false;
    workScheduleClient
      .listWorkSchedules({ fromDate: swapDate, toDate: swapDate })
      .then((r) => {
        if (!cancelled) setDaySchedules(r.schedules);
      })
      .catch(() => {
        if (!cancelled) setDaySchedules([]);
      })
      .finally(() => {
        if (!cancelled) setLoadingDaySched(false);
      });
    return () => {
      cancelled = true;
    };
  }, [swapDialogOpen, swapDate, swapEnabled]);

  const handleUploadFile = async (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (!file) return;
    setIsUploading(true);
    try {
      const url = await uploadWorkAttachment(file);
      setAttachmentUrl(url);
      toast.success("Lampiran berhasil diunggah.");
    } catch (err) {
      toast.error(errorText(err));
    } finally {
      setIsUploading(false);
    }
  };

  const handleCreateLeave = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!leaveReason.trim()) {
      toast.error("Alasan wajib diisi.");
      return;
    }
    setIsSavingLeave(true);
    try {
      await workScheduleClient.createLeaveRequest({
        employeeId: isOwner ? leaveEmpId : "",
        type: leaveType,
        startDate,
        endDate,
        reason: leaveReason.trim(),
        attachmentUrl,
      });
      toast.success(
        isOwner
          ? "Cuti/izin dicatat & disetujui."
          : "Pengajuan berhasil dikirim.",
      );
      setLeaveDialogOpen(false);
      setLeaveReason("");
      setAttachmentUrl("");
      await loadAll();
      onChanged();
    } catch (err) {
      toast.error(errorText(err));
    } finally {
      setIsSavingLeave(false);
    }
  };

  const handleLeaveAction = async (
    action: "approve" | "reject" | "cancel",
    id: string,
  ) => {
    try {
      if (action === "approve") {
        await workScheduleClient.approveLeaveRequest({ id, note: "" });
        toast.success("Pengajuan disetujui dan jadwal diperbarui.");
      } else if (action === "reject") {
        await workScheduleClient.rejectLeaveRequest({ id, note: "" });
        toast.success("Pengajuan ditolak.");
      } else {
        await workScheduleClient.cancelLeaveRequest({ id });
        toast.success("Pengajuan dibatalkan.");
      }
      await loadAll();
      onChanged();
    } catch (err) {
      toast.error(errorText(err));
    }
  };

  const handleCreateSwap = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!swapTargetId) {
      toast.error("Pilih shift rekan yang ingin ditukar.");
      return;
    }
    if (!swapReason.trim()) {
      toast.error("Alasan tukar shift wajib diisi.");
      return;
    }
    setIsSavingSwap(true);
    try {
      await workScheduleClient.createShiftSwapRequest({
        targetId: swapTargetId,
        date: swapDate,
        reason: swapReason.trim(),
      });
      toast.success("Permintaan tukar shift dikirim ke rekan Anda.");
      setSwapDialogOpen(false);
      setSwapReason("");
      await loadAll();
      onChanged();
    } catch (err) {
      toast.error(errorText(err));
    } finally {
      setIsSavingSwap(false);
    }
  };

  const handleSwapAction = async (
    action: "accept" | "decline" | "approve" | "reject" | "cancel",
    id: string,
  ) => {
    try {
      if (action === "accept") {
        await workScheduleClient.acceptShiftSwapRequest({ id, note: "" });
        toast.success("Permintaan diterima, menunggu persetujuan Owner.");
      } else if (action === "decline") {
        await workScheduleClient.declineShiftSwapRequest({ id, note: "" });
        toast.success("Permintaan tukar shift ditolak.");
      } else if (action === "approve") {
        await workScheduleClient.approveShiftSwapRequest({ id, note: "" });
        toast.success("Tukar shift disetujui dan jadwal diperbarui.");
      } else if (action === "reject") {
        await workScheduleClient.rejectShiftSwapRequest({ id, note: "" });
        toast.success("Tukar shift ditolak.");
      } else {
        await workScheduleClient.cancelShiftSwapRequest({ id, note: "" });
        toast.success("Permintaan tukar shift dibatalkan.");
      }
      await loadAll();
      onChanged();
    } catch (err) {
      toast.error(errorText(err));
    }
  };

  const activeEmployees = employees.filter((e) => e.status === "active");
  const eligibleSwapTargets = daySchedules.filter(
    (s) => s.kind === "shift" && s.employeeId !== currentEmployeeId,
  );
  const todayStr = todayWibDateStr();
  const todayLocal = parseDateKey(todayStr);
  const leaveDisabledBefore =
    !isOwner && leaveType !== "sakit" && todayLocal
      ? { before: todayLocal }
      : undefined;

  const targetEmpForOverlap = isOwner ? leaveEmpId : currentEmployeeId;
  const overlapDates: string[] = [];
  for (const lv of leaves) {
    if (
      lv.employeeId === targetEmpForOverlap &&
      (lv.status === "menunggu" || lv.status === "disetujui")
    ) {
      let cur = lv.startDate;
      while (cur && cur <= lv.endDate && overlapDates.length < 180) {
        overlapDates.push(cur);
        cur = addDaysYmd(cur, 1);
      }
    }
  }

  const leaveDays = countInclusiveDays(startDate, endDate);
  const isLeaveValid =
    Boolean(startDate) &&
    Boolean(endDate) &&
    leaveDays > 0 &&
    leaveReason.trim().length > 0 &&
    (!isOwner || Boolean(leaveEmpId));

  if (isLoading) {
    return (
      <div className="space-y-3">
        <Skeleton className="h-32 w-full motion-reduce:animate-none" />
        <Skeleton className="h-32 w-full motion-reduce:animate-none" />
      </div>
    );
  }

  return (
    <div className="space-y-6">
      {leaveEnabled && (
        <Card>
          <CardHeader className="flex flex-row flex-wrap items-center justify-between gap-2 pb-2">
            <CardTitle className="flex items-center gap-2 text-base">
              <CalendarPlus className="size-4 text-primary" />
              Pengajuan Cuti / Izin / Sakit
            </CardTitle>
            <Button
              type="button"
              size="sm"
              disabled={isOffline}
              onClick={() => {
                setLeaveEmpId(
                  isOwner
                    ? (activeEmployees[0]?.id ?? currentEmployeeId)
                    : currentEmployeeId,
                );
                setLeaveDialogOpen(true);
              }}
            >
              {isOwner ? "Catat Cuti/Izin" : "Ajukan Cuti/Izin/Sakit"}
            </Button>
          </CardHeader>
          <CardContent className="space-y-4">
            {leaves.length === 0 ? (
              <p className="py-4 text-center text-xs text-muted-foreground">
                Belum ada pengajuan cuti, izin, atau sakit.
              </p>
            ) : (
              <div className="space-y-2">
                {leaves.map((lv) => (
                  <div
                    key={lv.id}
                    className="flex flex-wrap items-center justify-between gap-3 rounded-lg border p-3 text-sm"
                  >
                    <div className="space-y-0.5">
                      <div className="flex flex-wrap items-center gap-2">
                        <span className="font-semibold">{lv.employeeName}</span>
                        <Badge variant="outline" className="uppercase">
                          {lv.type}
                        </Badge>
                        {leaveStatusBadge(lv.status)}
                      </div>
                      <p className="text-xs text-muted-foreground">
                        {formatIndoDayDate(lv.startDate)}
                        {lv.endDate !== lv.startDate
                          ? ` – ${formatIndoDayDate(lv.endDate)}`
                          : ""}{" "}
                        · {lv.reason}
                      </p>
                      {lv.attachmentUrl ? (
                        <button
                          type="button"
                          onClick={() =>
                            setPreviewUrl(`${API_URL}${lv.attachmentUrl}`)
                          }
                          className="inline-block cursor-pointer text-xs text-primary underline hover:text-primary/80"
                        >
                          Lihat lampiran
                        </button>
                      ) : null}
                    </div>

                    <div className="flex items-center gap-1.5">
                      {isOwner && lv.status === "menunggu" && (
                        <>
                          <Button
                            type="button"
                            size="xs"
                            disabled={isOffline}
                            onClick={() =>
                              void handleLeaveAction("approve", lv.id)
                            }
                          >
                            <Check className="size-3.5" />
                            Setujui
                          </Button>
                          <Button
                            type="button"
                            size="xs"
                            variant="outline"
                            disabled={isOffline}
                            onClick={() =>
                              void handleLeaveAction("reject", lv.id)
                            }
                          >
                            <X className="size-3.5" />
                            Tolak
                          </Button>
                        </>
                      )}
                      {lv.employeeId === currentEmployeeId &&
                        lv.status === "menunggu" && (
                          <Button
                            type="button"
                            size="xs"
                            variant="ghost"
                            disabled={isOffline}
                            onClick={() =>
                              void handleLeaveAction("cancel", lv.id)
                            }
                          >
                            Batalkan
                          </Button>
                        )}
                    </div>
                  </div>
                ))}
              </div>
            )}

            {isOwner && summary.length > 0 && (
              <div className="pt-2">
                <h3 className="mb-2 text-xs font-semibold uppercase tracking-wide text-muted-foreground">
                  Rekap Hari Cuti/Izin/Sakit Tahun Ini
                </h3>
                <div className="overflow-x-auto rounded-md border">
                  <Table>
                    <TableHeader>
                      <TableRow>
                        <TableHead>Karyawan</TableHead>
                        <TableHead className="text-right">Cuti</TableHead>
                        <TableHead className="text-right">Izin</TableHead>
                        <TableHead className="text-right">Sakit</TableHead>
                        <TableHead className="text-right">Total</TableHead>
                      </TableRow>
                    </TableHeader>
                    <TableBody>
                      {summary.map((row) => (
                        <TableRow key={row.employeeId}>
                          <TableCell className="font-medium">
                            {row.employeeName}
                          </TableCell>
                          <TableCell className="text-right tabular-nums">
                            {row.cutiDays} hr
                          </TableCell>
                          <TableCell className="text-right tabular-nums">
                            {row.izinDays} hr
                          </TableCell>
                          <TableCell className="text-right tabular-nums">
                            {row.sakitDays} hr
                          </TableCell>
                          <TableCell className="text-right font-semibold tabular-nums">
                            {row.totalDays} hr
                          </TableCell>
                        </TableRow>
                      ))}
                    </TableBody>
                  </Table>
                </div>
              </div>
            )}
          </CardContent>
        </Card>
      )}

      {swapEnabled && (
        <Card>
          <CardHeader className="flex flex-row flex-wrap items-center justify-between gap-2 pb-2">
            <CardTitle className="flex items-center gap-2 text-base">
              <ArrowLeftRight className="size-4 text-primary" />
              Tukar Shift
            </CardTitle>
            <Button
              type="button"
              size="sm"
              disabled={isOffline}
              onClick={() => setSwapDialogOpen(true)}
            >
              Ajukan Tukar Shift
            </Button>
          </CardHeader>
          <CardContent>
            {swaps.length === 0 ? (
              <p className="py-4 text-center text-xs text-muted-foreground">
                Belum ada permintaan tukar shift.
              </p>
            ) : (
              <div className="space-y-2">
                {swaps.map((sw) => (
                  <div
                    key={sw.id}
                    className="flex flex-wrap items-center justify-between gap-3 rounded-lg border p-3 text-sm"
                  >
                    <div className="space-y-0.5">
                      <div className="flex flex-wrap items-center gap-2">
                        <span className="font-semibold">
                          {sw.requesterName} ({sw.requesterShiftName || "-"})
                        </span>
                        <span className="text-muted-foreground">⇄</span>
                        <span className="font-semibold">
                          {sw.targetName} ({sw.targetShiftName || "-"})
                        </span>
                        {swapStatusBadge(sw.status)}
                      </div>
                      <p className="text-xs text-muted-foreground">
                        {formatIndoDayDate(sw.date)} · {sw.reason}
                      </p>
                    </div>

                    <div className="flex items-center gap-1.5">
                      {sw.targetId === currentEmployeeId &&
                        sw.status === "menunggu_karyawan" && (
                          <>
                            <Button
                              type="button"
                              size="xs"
                              disabled={isOffline}
                              onClick={() =>
                                void handleSwapAction("accept", sw.id)
                              }
                            >
                              Terima
                            </Button>
                            <Button
                              type="button"
                              size="xs"
                              variant="outline"
                              disabled={isOffline}
                              onClick={() =>
                                void handleSwapAction("decline", sw.id)
                              }
                            >
                              Tolak
                            </Button>
                          </>
                        )}
                      {isOwner && sw.status === "menunggu_owner" && (
                        <>
                          <Button
                            type="button"
                            size="xs"
                            disabled={isOffline}
                            onClick={() =>
                              void handleSwapAction("approve", sw.id)
                            }
                          >
                            Setujui
                          </Button>
                          <Button
                            type="button"
                            size="xs"
                            variant="outline"
                            disabled={isOffline}
                            onClick={() =>
                              void handleSwapAction("reject", sw.id)
                            }
                          >
                            Tolak
                          </Button>
                        </>
                      )}
                      {sw.requesterId === currentEmployeeId &&
                        (sw.status === "menunggu_karyawan" ||
                          sw.status === "menunggu_owner") && (
                          <Button
                            type="button"
                            size="xs"
                            variant="ghost"
                            disabled={isOffline}
                            onClick={() =>
                              void handleSwapAction("cancel", sw.id)
                            }
                          >
                            Batalkan
                          </Button>
                        )}
                    </div>
                  </div>
                ))}
              </div>
            )}
          </CardContent>
        </Card>
      )}

      {/* Modal Pengajuan Cuti / Izin / Sakit */}
      <Modal
        open={leaveDialogOpen}
        onOpenChange={setLeaveDialogOpen}
        title={
          isOwner
            ? "Catat Cuti / Izin Karyawan"
            : "Ajukan Cuti / Izin / Sakit"
        }
        description={
          isOwner
            ? "Pencatatan oleh Owner langsung disetujui dan mengisi jadwal."
            : "Pengajuan akan dikirim ke Owner untuk persetujuan."
        }
      >
        <form onSubmit={handleCreateLeave} className="space-y-4">
          {isOwner && (
            <div className="space-y-2">
              <Label>Karyawan</Label>
              <div className="flex flex-wrap gap-2">
                {activeEmployees.map((emp) => (
                  <Button
                    key={emp.id}
                    type="button"
                    size="sm"
                    variant={leaveEmpId === emp.id ? "default" : "outline"}
                    onClick={() => setLeaveEmpId(emp.id)}
                  >
                    {emp.name}
                  </Button>
                ))}
              </div>
            </div>
          )}

          <div className="space-y-2">
            <Label>Jenis</Label>
            <div className="grid grid-cols-3 gap-2 rounded-[var(--radius-md)] border-2 border-border bg-surface-muted p-1">
              {(["cuti", "izin", "sakit"] as const).map((t) => {
                const active = leaveType === t;
                return (
                  <button
                    key={t}
                    type="button"
                    onClick={() => setLeaveType(t)}
                    className={cn(
                      "min-h-10 rounded-[var(--radius-sm)] border-2 text-sm font-semibold capitalize transition",
                      active
                        ? "border-border bg-card text-foreground shadow-xs"
                        : "border-transparent text-muted-foreground hover:text-foreground",
                    )}
                  >
                    {t}
                  </button>
                );
              })}
            </div>
          </div>

          <div className="space-y-2">
            <Label htmlFor="lv-range">Tanggal Mulai & Selesai</Label>
            <DateRangePicker
              id="lv-range"
              startDate={startDate}
              endDate={endDate}
              onChange={({ startDate: s, endDate: e }) => {
                setStartDate(s);
                setEndDate(e);
              }}
              disabledDays={leaveDisabledBefore}
              holidayDates={holidayDates}
              overlapDates={overlapDates}
              title="Pilih Tanggal Cuti / Izin"
            />
            {!isOwner && leaveType !== "sakit" && (
              <p className="text-xs text-muted-foreground">
                Cuti dan izin hanya dapat diajukan mulai hari ini ke depan.
              </p>
            )}
          </div>

          <div className="space-y-2">
            <Label htmlFor="lv-reason">Alasan</Label>
            <Input
              id="lv-reason"
              value={leaveReason}
              onChange={(e) => setLeaveReason(e.target.value)}
              placeholder="Tulis alasan singkat"
            />
          </div>

          <FileInput
            id="lv-attach"
            label="Lampiran Foto (opsional)"
            helperText="Format JPG, PNG, atau WebP (maksimal 2 MB)."
            accept="image/jpeg,image/png,image/webp"
            onChange={(e) => void handleUploadFile(e)}
            disabled={isUploading}
          />
          {attachmentUrl ? (
            <p className="text-xs font-medium text-success">
              Lampiran siap dikirim.
            </p>
          ) : null}

          <DialogFooter>
            <Button
              type="button"
              variant="outline"
              onClick={() => setLeaveDialogOpen(false)}
            >
              Batal
            </Button>
            <Button
              type="submit"
              loading={isSavingLeave}
              disabled={isUploading || !isLeaveValid}
            >
              Kirim
            </Button>
          </DialogFooter>
        </form>
      </Modal>

      {/* Dialog Tukar Shift (pilih lewat daftar kartu, bukan dropdown) */}
      <Dialog open={swapDialogOpen} onOpenChange={setSwapDialogOpen}>
        <DialogContent className="sm:max-w-md">
          <DialogHeader>
            <DialogTitle>Ajukan Tukar Shift</DialogTitle>
            <DialogDescription>
              Pilih tanggal dan shift rekan yang ingin Anda ajak bertukar.
            </DialogDescription>
          </DialogHeader>
          <form onSubmit={handleCreateSwap} className="space-y-3">
            <div className="space-y-1.5">
              <Label htmlFor="sw-date">Tanggal Tukar</Label>
              <DatePicker
                id="sw-date"
                value={swapDate}
                onChange={setSwapDate}
                disabledDays={todayLocal ? { before: todayLocal } : undefined}
                holidayDates={holidayDates}
                title="Pilih Tanggal Tukar Shift"
              />
            </div>

            <div className="space-y-1.5">
              <Label>Pilih Shift Rekan</Label>
              {loadingDaySched ? (
                <Skeleton className="h-16 w-full" />
              ) : eligibleSwapTargets.length === 0 ? (
                <p className="rounded-md border border-dashed p-3 text-xs text-muted-foreground">
                  Tidak ada rekan dengan shift kerja pada tanggal ini.
                </p>
              ) : (
                <div className="max-h-44 space-y-1.5 overflow-y-auto">
                  {eligibleSwapTargets.map((sc) => {
                    const selected = swapTargetId === sc.employeeId;
                    return (
                      <button
                        key={sc.id}
                        type="button"
                        onClick={() => setSwapTargetId(sc.employeeId)}
                        className={cn(
                          "flex min-h-11 w-full items-center justify-between rounded-lg border px-3 py-2 text-left text-xs transition",
                          selected
                            ? "border-primary bg-primary/10 ring-1 ring-primary"
                            : "hover:bg-muted/40",
                        )}
                      >
                        <span className="font-semibold">{sc.employeeName}</span>
                        <Badge
                          variant="outline"
                          style={{ borderColor: sc.templateColor || undefined }}
                        >
                          {sc.templateName} ({sc.templateStartTime}-
                          {sc.templateEndTime})
                        </Badge>
                      </button>
                    );
                  })}
                </div>
              )}
            </div>

            <div className="space-y-1.5">
              <Label htmlFor="sw-reason">Alasan</Label>
              <Input
                id="sw-reason"
                value={swapReason}
                onChange={(e) => setSwapReason(e.target.value)}
                placeholder="Contoh: Ada keperluan keluarga"
              />
            </div>

            <DialogFooter>
              <Button
                type="button"
                variant="outline"
                onClick={() => setSwapDialogOpen(false)}
              >
                Batal
              </Button>
              <Button
                type="submit"
                disabled={
                  isSavingSwap || !swapDate || !swapTargetId || !swapReason.trim()
                }
              >
                {isSavingSwap ? "Mengirim..." : "Kirim Permintaan"}
              </Button>
            </DialogFooter>
          </form>
        </DialogContent>
      </Dialog>

      <ImagePreviewModal
        src={previewUrl}
        onClose={() => setPreviewUrl(null)}
      />
    </div>
  );
}
