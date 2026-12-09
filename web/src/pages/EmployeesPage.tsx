import { useState } from "react";
import { toast } from "sonner";

import { useAuth } from "@/hooks/useAuth";
import { useEmployees } from "@/hooks/useEmployees";
import type { Employee } from "@/lib/auth";
import { errorText } from "@/lib/pos";
import { EmployeesView } from "@/views/EmployeesView";

export function EmployeesPage() {
  const { employee } = useAuth();
  const [dialogOpen, setDialogOpen] = useState(false);

  const {
    employees,
    isLoading,
    error,
    isSubmitting,
    removingId,
    addEmployee,
    deleteEmployee,
    retryLoad,
  } = useEmployees();

  const handleAddEmployee = async (email: string, name?: string) => {
    try {
      await addEmployee(email, name);
      setDialogOpen(false);
      toast.success(`Karyawan ${email} berhasil ditambahkan.`);
    } catch (e) {
      const msg = errorText(e);
      toast.error(msg);
      throw new Error(msg);
    }
  };

  const handleRemoveEmployee = async (target: Employee) => {
    try {
      await deleteEmployee(target.id);
      toast.success(`Akses ${target.name || target.email} telah dicabut.`);
    } catch (e) {
      toast.error(errorText(e));
    }
  };

  return (
    <EmployeesView
      employees={employees}
      currentEmployeeId={employee?.id ?? ""}
      isLoading={isLoading}
      loadError={error}
      dialogOpen={dialogOpen}
      isSubmitting={isSubmitting}
      removingId={removingId}
      onDialogOpenChange={setDialogOpen}
      onAddEmployee={handleAddEmployee}
      onRemoveEmployee={(target) => {
        void handleRemoveEmployee(target);
      }}
      onRetryLoad={() => {
        void retryLoad();
      }}
    />
  );
}
