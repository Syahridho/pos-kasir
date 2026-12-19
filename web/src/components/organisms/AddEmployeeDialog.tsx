import { useState, type FormEvent } from "react";
import { Loader2, Mail, UserPlus } from "lucide-react";

import { GoogleLogo } from "@/components/atoms/GoogleLogo";
import { EmployeePasswordFields } from "@/components/molecules/EmployeePasswordFields";
import { FormField } from "@/components/molecules/FormField";
import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
  DialogTrigger,
} from "@/components/ui/dialog";
import { Label } from "@/components/ui/label";
import { RadioGroup, RadioGroupItem } from "@/components/ui/radio-group";
import {
  type LoginMethod,
  validateEmailInput,
  validateInitialPasswordInput,
} from "@/lib/auth";
import { cn } from "@/lib/utils";

type AddEmployeeDialogProps = {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  isSubmitting: boolean;
  onSubmit: (
    email: string,
    name?: string,
    loginMethod?: LoginMethod,
    password?: string,
  ) => Promise<void>;
};

export function AddEmployeeDialog({
  open,
  onOpenChange,
  isSubmitting,
  onSubmit,
}: AddEmployeeDialogProps) {
  const [loginMethod, setLoginMethod] = useState<LoginMethod>("google");
  const [email, setEmail] = useState("");
  const [emailTouched, setEmailTouched] = useState(false);
  const [password, setPassword] = useState("");
  const [confirmPassword, setConfirmPassword] = useState("");
  const [name, setName] = useState("");
  const [serverError, setServerError] = useState<string | null>(null);
  const [formKey, setFormKey] = useState(0);

  const isEmailMethod = loginMethod === "email";
  const cleanEmail = email.trim().toLowerCase();
  const emailValidationErr = validateEmailInput(cleanEmail);
  const visibleEmailError =
    emailTouched && emailValidationErr ? emailValidationErr : null;

  const passwordErr = isEmailMethod
    ? validateInitialPasswordInput(password)
    : null;
  const confirmErr =
    isEmailMethod && confirmPassword !== password
      ? "Konfirmasi password tidak cocok."
      : null;

  const canSubmit =
    !isSubmitting &&
    !emailValidationErr &&
    (!isEmailMethod || (!passwordErr && !confirmErr));

  const resetAll = () => {
    setLoginMethod("google");
    setEmail("");
    setEmailTouched(false);
    setPassword("");
    setConfirmPassword("");
    setName("");
    setServerError(null);
    setFormKey((k) => k + 1);
  };

  const handleOpenChange = (next: boolean) => {
    if (isSubmitting) return;
    if (!next) resetAll();
    onOpenChange(next);
  };

  const handleSubmit = async (e: FormEvent) => {
    e.preventDefault();
    setEmailTouched(true);
    if (!canSubmit) return;
    setServerError(null);
    try {
      await onSubmit(
        cleanEmail,
        name.trim() || undefined,
        loginMethod,
        isEmailMethod ? password : undefined,
      );
      resetAll();
    } catch (err) {
      setServerError(
        err instanceof Error ? err.message : "Gagal menambahkan karyawan.",
      );
    }
  };

  return (
    <Dialog open={open} onOpenChange={handleOpenChange}>
      <DialogTrigger
        render={
          <Button size="sm">
            <UserPlus />
            Tambah karyawan
          </Button>
        }
      />
      <DialogContent showCloseButton={!isSubmitting} className="sm:max-w-md">
        <form key={formKey} onSubmit={(e) => void handleSubmit(e)} noValidate>
          <DialogHeader>
            <DialogTitle>Tambah karyawan</DialogTitle>
            <DialogDescription>
              {isEmailMethod
                ? "Karyawan akan login dengan email dan password yang Anda buat di sini."
                : "Masukkan email Google karyawan. Status akan menjadi aktif saat karyawan login pertama kali."}
            </DialogDescription>
          </DialogHeader>
          <div className="space-y-4 py-4">
            <div className="space-y-2">
              <Label>Metode login</Label>
              <RadioGroup
                value={loginMethod}
                disabled={isSubmitting}
                onValueChange={(value) => {
                  const next = value === "email" ? "email" : "google";
                  setLoginMethod(next);
                  setServerError(null);
                  if (next === "google") {
                    setPassword("");
                    setConfirmPassword("");
                  }
                }}
                className="grid-cols-2 gap-3"
              >
                <label
                  htmlFor="add-emp-method-google"
                  className={cn(
                    "flex min-h-11 cursor-pointer items-center gap-2.5 rounded-[var(--radius-md)] border-2 px-3 py-2.5 text-sm font-medium transition-colors",
                    loginMethod === "google"
                      ? "border-primary bg-accent/60 text-foreground"
                      : "border-border bg-surface text-foreground hover:bg-surface-muted",
                    isSubmitting && "cursor-not-allowed opacity-60",
                  )}
                >
                  <RadioGroupItem id="add-emp-method-google" value="google" />
                  <GoogleLogo className="size-4" />
                  <span>Google</span>
                </label>

                <label
                  htmlFor="add-emp-method-email"
                  className={cn(
                    "flex min-h-11 cursor-pointer items-center gap-2.5 rounded-[var(--radius-md)] border-2 px-3 py-2.5 text-sm font-medium transition-colors",
                    loginMethod === "email"
                      ? "border-primary bg-accent/60 text-foreground"
                      : "border-border bg-surface text-foreground hover:bg-surface-muted",
                    isSubmitting && "cursor-not-allowed opacity-60",
                  )}
                >
                  <RadioGroupItem id="add-emp-method-email" value="email" />
                  <Mail
                    className="size-4 shrink-0 text-foreground"
                    aria-hidden="true"
                  />
                  <span>Email</span>
                </label>
              </RadioGroup>
            </div>

            <FormField
              id="employee-email"
              label={isEmailMethod ? "Alamat email" : "Email Google"}
              value={email}
              placeholder={isEmailMethod ? "kasir@toko.id" : "kasir@gmail.com"}
              error={visibleEmailError}
              disabled={isSubmitting}
              autoFocus
              onChange={(v) => {
                setEmail(v);
                setEmailTouched(true);
                if (serverError) setServerError(null);
              }}
            />

            {isEmailMethod && (
              <EmployeePasswordFields
                idPrefix="add-emp"
                password={password}
                confirmPassword={confirmPassword}
                disabled={isSubmitting}
                onPasswordChange={(v) => {
                  setPassword(v);
                  if (serverError) setServerError(null);
                }}
                onConfirmPasswordChange={(v) => {
                  setConfirmPassword(v);
                  if (serverError) setServerError(null);
                }}
              />
            )}

            <FormField
              id="employee-name"
              label="Nama (opsional)"
              value={name}
              placeholder="Nama karyawan"
              error={null}
              disabled={isSubmitting}
              onChange={setName}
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
          </div>
          <DialogFooter>
            <Button
              type="button"
              variant="outline"
              onClick={() => handleOpenChange(false)}
              disabled={isSubmitting}
            >
              Batal
            </Button>
            <Button type="submit" disabled={!canSubmit}>
              {isSubmitting ? (
                <>
                  <Loader2
                    className="size-4 animate-spin motion-reduce:animate-none"
                    aria-hidden="true"
                  />
                  <span>Menyimpan...</span>
                </>
              ) : (
                "Simpan"
              )}
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}
