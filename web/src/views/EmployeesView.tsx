import { useState } from "react";
import { CalendarCog } from "lucide-react";
import { toast } from "sonner";

import { AddEmployeeDialog } from "@/components/organisms/AddEmployeeDialog";
import { EmployeeTable } from "@/components/organisms/EmployeeTable";
import { WorkHolidaysPanel } from "@/components/organisms/WorkHolidaysPanel";
import { WorkRequestsPanel } from "@/components/organisms/WorkRequestsPanel";
import { WorkScheduleBoard } from "@/components/organisms/WorkScheduleBoard";
import { WorkScheduleSettingsDialog } from "@/components/organisms/WorkScheduleSettingsDialog";
import { WorkTemplateDialog } from "@/components/organisms/WorkTemplateDialog";
import { PosLayout } from "@/components/templates/PosLayout";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { PageHeader } from "@/components/ui/page-header";
import { Skeleton } from "@/components/ui/skeleton";
import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs";
import type {
  WorkEmployeeItem,
  WorkHoliday,
  WorkScheduleEntry,
  WorkShiftTemplate,
} from "@/gen/pos/v1/work_schedule_pb";
import type { ScheduleAssignInput } from "@/hooks/useWorkSchedule";
import type { WorkScheduleSettingsState } from "@/hooks/useWorkScheduleSettings";
import type { Employee, LoginMethod } from "@/lib/auth";

type EmployeesViewProps = {
  isOwner: boolean;
  isOffline: boolean;
  employees: Employee[];
  currentEmployeeId: string;
  isLoading: boolean;
  loadError: string | null;
  dialogOpen: boolean;
  isSubmitting: boolean;
  removingId: string | null;
  resendingId?: string | null;
  resettingPinId?: string | null;
  onDialogOpenChange: (open: boolean) => void;
  onAddEmployee: (
    email: string,
    name?: string,
    loginMethod?: LoginMethod,
    password?: string,
  ) => Promise<void>;
  onRemoveEmployee: (target: Employee) => void;
  onResendInvite?: (target: Employee) => void;
  onResetPin?: (target: Employee) => void;
  onResetPassword?: (target: Employee, newPassword: string) => Promise<void>;
  onRetryLoad: () => void;

  workSettings: WorkScheduleSettingsState;
  pendingRequestsCount: number;
  weekStart: string;
  templates: WorkShiftTemplate[];
  workEmployees: WorkEmployeeItem[];
  schedules: WorkScheduleEntry[];
  holidays: WorkHoliday[];
  isScheduleLoading: boolean;
  scheduleError: string | null;
  onPrevWeek: () => void;
  onNextWeek: () => void;
  onThisWeek: () => void;
  onRetrySchedule: () => void;
  onCopyLastWeek: () => Promise<{ copiedCount: number; skippedCount: number }>;
  onUndoSchedule: () => Promise<void>;
  onAssignSchedule: (items: ScheduleAssignInput[]) => Promise<void>;
  onCreateTemplate: (input: {
    name: string;
    startTime: string;
    endTime: string;
    color: string;
  }) => Promise<void>;
  onUpdateTemplate: (input: {
    id: string;
    name: string;
    startTime: string;
    endTime: string;
    color: string;
    isActive: boolean;
  }) => Promise<void>;
  onRefreshWorkAll: () => void;
};

export function EmployeesView({
  isOwner,
  isOffline,
  employees,
  currentEmployeeId,
  isLoading,
  loadError,
  dialogOpen,
  isSubmitting,
  removingId,
  resendingId = null,
  resettingPinId = null,
  onDialogOpenChange,
  onAddEmployee,
  onRemoveEmployee,
  onResendInvite,
  onResetPin,
  onResetPassword,
  onRetryLoad,
  workSettings,
  pendingRequestsCount,
  weekStart,
  templates,
  workEmployees,
  schedules,
  holidays,
  isScheduleLoading,
  scheduleError,
  onPrevWeek,
  onNextWeek,
  onThisWeek,
  onRetrySchedule,
  onCopyLastWeek,
  onUndoSchedule,
  onAssignSchedule,
  onCreateTemplate,
  onUpdateTemplate,
  onRefreshWorkAll,
}: EmployeesViewProps) {
  const [settingsOpen, setSettingsOpen] = useState(false);
  const [templatesOpen, setTemplatesOpen] = useState(false);
  const defaultTab = isOwner
    ? workSettings.scheduleEnabled
      ? "daftar"
      : "daftar"
    : "jadwal";
  const [activeTab, setActiveTab] = useState<string>(defaultTab);

  const showRequestsTab =
    workSettings.scheduleEnabled &&
    (workSettings.leaveEnabled || workSettings.swapEnabled);
  const showHolidayTab =
    workSettings.scheduleEnabled && workSettings.holidayEnabled;

  const effectiveTab = (() => {
    if (!workSettings.scheduleEnabled) return "daftar";
    if (!isOwner && activeTab === "daftar") return "jadwal";
    if (activeTab === "libur" && !showHolidayTab) return "jadwal";
    if (activeTab === "pengajuan" && !showRequestsTab) return "jadwal";
    return activeTab;
  })();

  const employeeListBlock = isLoading ? (
    <div aria-busy="true" className="space-y-2">
      <span className="sr-only">Memuat daftar karyawan</span>
      <Skeleton className="h-10 w-full motion-reduce:animate-none" />
      <Skeleton className="h-10 w-full motion-reduce:animate-none" />
      <Skeleton className="h-10 w-full motion-reduce:animate-none" />
    </div>
  ) : loadError ? (
    <div className="flex items-center justify-between rounded-lg border bg-background p-4 text-sm">
      <span className="text-destructive">{loadError}</span>
      <Button variant="outline" size="sm" onClick={onRetryLoad}>
        Coba lagi
      </Button>
    </div>
  ) : (
    <EmployeeTable
      employees={employees}
      currentEmployeeId={currentEmployeeId}
      removingId={removingId}
      resendingId={resendingId}
      resettingPinId={resettingPinId}
      onRemove={onRemoveEmployee}
      onResendInvite={onResendInvite}
      onResetPin={onResetPin}
      onResetPassword={onResetPassword}
    />
  );

  return (
    <PosLayout>
      <div className="space-y-6">
        <PageHeader
          title={isOwner ? "Karyawan" : "Jadwal Kerja"}
          description={
            isOwner
              ? "Kelola akses kasir, jadwal kerja, dan pengajuan karyawan."
              : "Lihat jadwal kerja tim, hari libur, dan ajukan tukar shift atau cuti."
          }
          action={
            <>
              {isOwner && (
                <Button
                  type="button"
                  variant="outline"
                  size="sm"
                  onClick={() => setSettingsOpen(true)}
                >
                  <CalendarCog className="size-4" />
                  Pengaturan Jadwal
                </Button>
              )}
              {isOwner && effectiveTab === "daftar" && (
                <AddEmployeeDialog
                  open={dialogOpen}
                  onOpenChange={onDialogOpenChange}
                  isSubmitting={isSubmitting}
                  onSubmit={onAddEmployee}
                />
              )}
            </>
          }
        />

        {!workSettings.scheduleEnabled ? (
          employeeListBlock
        ) : (
          <Tabs value={effectiveTab} onValueChange={setActiveTab}>
            <TabsList className="flex-wrap">
              {isOwner && <TabsTrigger value="daftar">Daftar</TabsTrigger>}
              <TabsTrigger value="jadwal">Jadwal</TabsTrigger>
              {showHolidayTab && (
                <TabsTrigger value="libur">Libur</TabsTrigger>
              )}
              {showRequestsTab && (
                <TabsTrigger value="pengajuan" className="gap-1.5">
                  <span>Pengajuan</span>
                  {pendingRequestsCount > 0 && (
                    <Badge variant="destructive" className="px-1.5 py-0 text-[10px]">
                      {pendingRequestsCount}
                    </Badge>
                  )}
                </TabsTrigger>
              )}
            </TabsList>

            {isOwner && (
              <TabsContent value="daftar" className="pt-2">
                {employeeListBlock}
              </TabsContent>
            )}

            <TabsContent value="jadwal" className="pt-2">
              <WorkScheduleBoard
                isOwner={isOwner}
                isOffline={isOffline}
                currentEmployeeId={currentEmployeeId}
                weekStart={weekStart}
                templates={templates}
                employees={workEmployees}
                schedules={schedules}
                holidays={holidays}
                isLoading={isScheduleLoading}
                error={scheduleError}
                onPrevWeek={onPrevWeek}
                onNextWeek={onNextWeek}
                onThisWeek={onThisWeek}
                onRetry={onRetrySchedule}
                onOpenTemplates={() => setTemplatesOpen(true)}
                onCopyLastWeek={onCopyLastWeek}
                onUndo={onUndoSchedule}
                onAssign={onAssignSchedule}
              />
            </TabsContent>

            {showHolidayTab && (
              <TabsContent value="libur" className="pt-2">
                <WorkHolidaysPanel isOwner={isOwner} isOffline={isOffline} />
              </TabsContent>
            )}

            {showRequestsTab && (
              <TabsContent value="pengajuan" className="pt-2">
                <WorkRequestsPanel
                  isOwner={isOwner}
                  isOffline={isOffline}
                  currentEmployeeId={currentEmployeeId}
                  leaveEnabled={workSettings.leaveEnabled}
                  swapEnabled={workSettings.swapEnabled}
                  employees={workEmployees}
                  holidayDates={holidays.map((h) => h.date)}
                  onChanged={() => {
                    onRefreshWorkAll();
                    toast.dismiss();
                  }}
                />
              </TabsContent>
            )}
          </Tabs>
        )}
      </div>

      {isOwner && (
        <>
          <WorkScheduleSettingsDialog
            open={settingsOpen}
            onOpenChange={setSettingsOpen}
          />
          <WorkTemplateDialog
            open={templatesOpen}
            templates={templates}
            onOpenChange={setTemplatesOpen}
            onCreate={onCreateTemplate}
            onUpdate={onUpdateTemplate}
          />
        </>
      )}
    </PosLayout>
  );
}
