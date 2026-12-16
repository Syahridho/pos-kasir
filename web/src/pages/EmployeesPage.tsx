import { useState } from "react";
import { toast } from "sonner";

import { resendEmployeeInvite } from "@/api";
import { useAppShell } from "@/hooks/useAppShell";
import { useAuth } from "@/hooks/useAuth";
import { useEmployees } from "@/hooks/useEmployees";
import { useWorkSchedule } from "@/hooks/useWorkSchedule";
import { useWorkScheduleSettings } from "@/hooks/useWorkScheduleSettings";
import type { Employee } from "@/lib/auth";
import { errorText } from "@/lib/pos";
import { EmployeesView } from "@/views/EmployeesView";

export function EmployeesPage() {
  const { employee } = useAuth();
  const { isOffline } = useAppShell();
  const isOwner = employee?.role === "owner";
  const [dialogOpen, setDialogOpen] = useState(false);
  const [resendingId, setResendingId] = useState<string | null>(null);

  const empState = useEmployees();
  const {
    settings: workSettings,
    pendingLeaveCount,
    pendingSwapCount,
    refresh: refreshSettings,
  } = useWorkScheduleSettings();
  const sched = useWorkSchedule(workSettings.scheduleEnabled, isOffline);

  const handleAddEmployee = async (email: string, name?: string) => {
    try {
      await empState.addEmployee(email, name);
      setDialogOpen(false);
      toast.success(`Karyawan ${email} berhasil ditambahkan.`);
    } catch (e) {
      const msg = errorText(e);
      toast.error(msg);
      throw new Error(msg, { cause: e });
    }
  };

  const handleRemoveEmployee = async (target: Employee) => {
    try {
      await empState.deleteEmployee(target.id);
      toast.success(`Akses ${target.name || target.email} telah dicabut.`);
    } catch (e) {
      toast.error(errorText(e));
    }
  };

  const handleResendInvite = async (target: Employee) => {
    setResendingId(target.id);
    try {
      const res = await resendEmployeeInvite(target.id);
      toast.success(res.message);
    } catch (e) {
      toast.error(errorText(e));
    } finally {
      setResendingId(null);
    }
  };

  return (
    <EmployeesView
      isOwner={isOwner}
      isOffline={isOffline}
      employees={isOwner ? empState.employees : []}
      currentEmployeeId={employee?.id ?? ""}
      isLoading={isOwner ? empState.isLoading : false}
      loadError={isOwner ? empState.error : null}
      dialogOpen={dialogOpen}
      isSubmitting={empState.isSubmitting}
      removingId={empState.removingId}
      resendingId={resendingId}
      onDialogOpenChange={setDialogOpen}
      onAddEmployee={handleAddEmployee}
      onRemoveEmployee={(target) => {
        void handleRemoveEmployee(target);
      }}
      onResendInvite={(target) => {
        void handleResendInvite(target);
      }}
      onRetryLoad={() => {
        void empState.retryLoad();
      }}
      workSettings={workSettings}
      pendingRequestsCount={pendingLeaveCount + pendingSwapCount}
      weekStart={sched.weekStart}
      templates={sched.templates}
      workEmployees={sched.employees}
      schedules={sched.schedules}
      holidays={sched.holidays}
      isScheduleLoading={sched.isLoading}
      scheduleError={sched.error}
      onPrevWeek={sched.prevWeek}
      onNextWeek={sched.nextWeek}
      onThisWeek={sched.thisWeek}
      onRetrySchedule={() => {
        void sched.reload();
      }}
      onCopyLastWeek={sched.copyLastWeek}
      onUndoSchedule={sched.undoLast}
      onAssignSchedule={sched.assignSchedule}
      onCreateTemplate={sched.createTemplate}
      onUpdateTemplate={sched.updateTemplate}
      onRefreshWorkAll={() => {
        void sched.reload();
        void refreshSettings();
      }}
    />
  );
}
