import { useState, type FormEvent } from "react";
import { KeyRound, Loader2 } from "lucide-react";

import { EmployeePasswordFields } from "@/components/molecules/EmployeePasswordFields";
import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { type Employee, validateInitialPasswordInput } from "@/lib/auth";
import { errorText } from "@/lib/pos";

type ResetEmployeePasswordDialogProps = {
  target: Employee | null;
  onClose: () => void;
  onConfirm: (employee: Employee, newPassword: string) => Promise<void>;
};

export function ResetEmployeePasswordDialog({
  target,
  onClose,
  onConfirm,
}: ResetEmployeePasswordDialogProps) {
  const [newPassword, setNewPassword] = useState("");
  const [confirmPassword, setConfirmPassword] = useState("");
  const [saving, setSaving] = useState(false);
  const [serverError, setServerError] = useState<string | null>(null);
  const [formKey, setFormKey] = useState(0);

  const canSubmit =
    !saving &&
    target !== null &&
    !validateInitialPasswordInput(newPassword) &&
    confirmPassword === newPassword;

  const reset = () => {
    setNewPassword("");
    setConfirmPassword("");
    setServerError(null);
    setFormKey((k) => k + 1);
  };

  const handleSubmit = async (e: FormEvent<HTMLFormElement>) => {
    e.preventDefault();
    if (!target || !canSubmit) return;
    setServerError(null);
    setSaving(true);
    try {
      await onConfirm(target, newPassword);
      reset();
      onClose();
    } catch (err) {
      setServerError(errorText(err));
    } finally {
      setSaving(false);
    }
  };

  return (
    <Dialog
      open={target !== null}
      onOpenChange={(next) => {
        if (saving) return;
        if (!next) {
          reset();
          onClose();
        }
      }}
    >
      <DialogContent showCloseButton={!saving} className="sm:max-w-md">
        <DialogHeader>
          <DialogTitle className="flex items-center gap-2">
            <KeyRound className="size-5 text-primary" aria-hidden="true" />
            Reset Password Karyawan
          </DialogTitle>
          <DialogDescription>
            Buat password sementara baru untuk{" "}
            <span className="font-medium text-foreground">
              {target?.name || target?.email}
            </span>
            . Sesi aktif karyawan akan dicabut dan ia wajib mengganti password
            saat masuk lagi.
          </DialogDescription>
        </DialogHeader>

        <form
          key={formKey}
          onSubmit={(e) => void handleSubmit(e)}
          noValidate
          className="space-y-4"
        >
          <EmployeePasswordFields
            idPrefix="reset-emp"
            passwordLabel="Password baru"
            password={newPassword}
            confirmPassword={confirmPassword}
            disabled={saving}
            onPasswordChange={(v) => {
              setNewPassword(v);
              if (serverError) setServerError(null);
            }}
            onConfirmPasswordChange={(v) => {
              setConfirmPassword(v);
              if (serverError) setServerError(null);
            }}
          />

          {serverError && (
            <div
              role="alert"
              aria-live="polite"
              className="rounded-[var(--radius-md)] border border-danger/30 bg-danger-soft px-3.5 py-2.5 text-sm text-danger-soft-foreground"
            >
              {serverError}
            </div>
          )}

          <DialogFooter>
            <Button
              type="button"
              variant="outline"
              disabled={saving}
              onClick={() => {
                reset();
                onClose();
              }}
            >
              Batal
            </Button>
            <Button type="submit" disabled={!canSubmit}>
              {saving ? (
                <>
                  <Loader2
                    className="size-4 animate-spin motion-reduce:animate-none"
                    aria-hidden="true"
                  />
                  <span>Menyimpan...</span>
                </>
              ) : (
                "Simpan Password"
              )}
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}
