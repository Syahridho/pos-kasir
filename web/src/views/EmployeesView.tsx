import { AddEmployeeDialog } from "@/components/organisms/AddEmployeeDialog";
import { EmployeeTable } from "@/components/organisms/EmployeeTable";
import { PosLayout } from "@/components/templates/PosLayout";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import type { Employee } from "@/lib/auth";

type EmployeesViewProps = {
  employees: Employee[];
  currentEmployeeId: string;
  isLoading: boolean;
  loadError: string | null;
  dialogOpen: boolean;
  isSubmitting: boolean;
  removingId: string | null;
  onDialogOpenChange: (open: boolean) => void;
  onAddEmployee: (email: string, name?: string) => Promise<void>;
  onRemoveEmployee: (target: Employee) => void;
  onRetryLoad: () => void;
};

export function EmployeesView({
  employees,
  currentEmployeeId,
  isLoading,
  loadError,
  dialogOpen,
  isSubmitting,
  removingId,
  onDialogOpenChange,
  onAddEmployee,
  onRemoveEmployee,
  onRetryLoad,
}: EmployeesViewProps) {
  return (
    <PosLayout>
      <div className="space-y-4">
        <div className="flex flex-wrap items-center justify-between gap-3">
          <div>
            <h1 className="text-lg font-semibold text-foreground">
              Manajemen Karyawan
            </h1>
            <p className="text-sm text-muted-foreground">
              Kelola akun karyawan yang dapat mengakses aplikasi kasir.
            </p>
          </div>
          <AddEmployeeDialog
            open={dialogOpen}
            onOpenChange={onDialogOpenChange}
            isSubmitting={isSubmitting}
            onSubmit={onAddEmployee}
          />
        </div>

        {isLoading ? (
          <div aria-busy="true" className="space-y-2 rounded-lg border bg-background p-4">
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
            onRemove={onRemoveEmployee}
          />
        )}
      </div>
    </PosLayout>
  );
}
