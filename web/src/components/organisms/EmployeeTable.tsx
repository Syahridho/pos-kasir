import { useState } from "react";
import { Mail, Trash2 } from "lucide-react";

import {
  AlertDialog,
  AlertDialogAction,
  AlertDialogCancel,
  AlertDialogContent,
  AlertDialogDescription,
  AlertDialogFooter,
  AlertDialogHeader,
  AlertDialogTitle,
} from "@/components/ui/alert-dialog";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from "@/components/ui/table";
import type { Employee, EmployeeStatus } from "@/lib/auth";

const statusConfig: Record<
  EmployeeStatus,
  { label: string; variant: "default" | "secondary" | "destructive" | "outline" }
> = {
  active: { label: "Aktif", variant: "default" },
  pending: { label: "Pending", variant: "secondary" },
  inactive: { label: "Nonaktif", variant: "destructive" },
};

const roleLabel = { owner: "Owner", cashier: "Karyawan" } as const;

function formatDate(iso?: string): string {
  if (!iso) return "-";
  const d = new Date(iso);
  if (Number.isNaN(d.getTime())) return "-";
  return new Intl.DateTimeFormat("id-ID", {
    day: "2-digit",
    month: "short",
    year: "numeric",
  }).format(d);
}

type EmployeeTableProps = {
  employees: Employee[];
  currentEmployeeId: string;
  removingId: string | null;
  resendingId?: string | null;
  onRemove: (employee: Employee) => void;
  onResendInvite?: (employee: Employee) => void;
};

export function EmployeeTable({
  employees,
  currentEmployeeId,
  removingId,
  resendingId = null,
  onRemove,
  onResendInvite,
}: EmployeeTableProps) {
  const [target, setTarget] = useState<Employee | null>(null);

  return (
    <>
      <div className="rounded-lg border bg-background">
        <Table>
          <TableHeader>
            <TableRow>
              <TableHead>Nama</TableHead>
              <TableHead>Email</TableHead>
              <TableHead>Peran</TableHead>
              <TableHead>Status</TableHead>
              <TableHead>Ditambahkan</TableHead>
              <TableHead className="text-right">Aksi</TableHead>
            </TableRow>
          </TableHeader>
          <TableBody>
            {employees.length === 0 ? (
              <TableRow>
                <TableCell
                  colSpan={6}
                  className="py-8 text-center text-sm text-muted-foreground"
                >
                  Belum ada karyawan terdaftar.
                </TableCell>
              </TableRow>
            ) : (
              employees.map((emp) => {
                const st = statusConfig[emp.status] ?? statusConfig.active;
                const isSelf = emp.id === currentEmployeeId;
                const isRemoving = removingId === emp.id;

                return (
                  <TableRow key={emp.id}>
                    <TableCell className="font-medium">
                      <div className="flex items-center gap-2.5">
                        {emp.avatarUrl ? (
                          <img
                            src={emp.avatarUrl}
                            alt={emp.name || emp.email}
                            referrerPolicy="no-referrer"
                            className="size-7 rounded-full object-cover"
                          />
                        ) : (
                          <span className="flex size-7 items-center justify-center rounded-full bg-muted text-xs font-medium text-muted-foreground">
                            {(emp.name || emp.email)[0]?.toUpperCase() ?? "?"}
                          </span>
                        )}
                        <span>{emp.name || "(Menunggu login)"}</span>
                      </div>
                    </TableCell>
                    <TableCell className="text-muted-foreground">
                      {emp.email}
                    </TableCell>
                    <TableCell>{roleLabel[emp.role]}</TableCell>
                    <TableCell>
                      <Badge variant={st.variant}>{st.label}</Badge>
                    </TableCell>
                    <TableCell className="text-muted-foreground">
                      {formatDate(emp.createdAt)}
                    </TableCell>
                    <TableCell className="text-right">
                      {!isSelf && emp.status !== "inactive" ? (
                        <div className="inline-flex items-center justify-end gap-1">
                          {emp.status === "pending" && onResendInvite && (
                            <Button
                              variant="ghost"
                              size="sm"
                              disabled={resendingId === emp.id || isRemoving}
                              onClick={() => onResendInvite(emp)}
                            >
                              <Mail className="size-4" />
                              {resendingId === emp.id
                                ? "Mengirim..."
                                : "Kirim ulang"}
                            </Button>
                          )}
                          <Button
                            variant="ghost"
                            size="sm"
                            disabled={isRemoving}
                            onClick={() => setTarget(emp)}
                            className="text-destructive hover:text-destructive"
                          >
                            <Trash2 className="size-4" />
                            Hapus
                          </Button>
                        </div>
                      ) : (
                        <span className="text-xs text-muted-foreground">-</span>
                      )}
                    </TableCell>
                  </TableRow>
                );
              })
            )}
          </TableBody>
        </Table>
      </div>

      <AlertDialog
        open={target !== null}
        onOpenChange={(open) => {
          if (!open) setTarget(null);
        }}
      >
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>Hapus akses karyawan?</AlertDialogTitle>
            <AlertDialogDescription>
              Karyawan{" "}
              <span className="font-medium text-foreground">
                {target?.name || target?.email}
              </span>{" "}
              akan dinonaktifkan dan sesi loginnya langsung dicabut.
            </AlertDialogDescription>
          </AlertDialogHeader>
          <AlertDialogFooter>
            <AlertDialogCancel>Batal</AlertDialogCancel>
            <AlertDialogAction
              variant="destructive"
              onClick={() => {
                if (target) onRemove(target);
                setTarget(null);
              }}
            >
              Ya, hapus
            </AlertDialogAction>
          </AlertDialogFooter>
        </AlertDialogContent>
      </AlertDialog>
    </>
  );
}
