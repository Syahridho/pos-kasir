import { useState } from "react";
import { Check, Copy, Eye, EyeOff, Wand2 } from "lucide-react";

import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import {
  generateStrongPassword,
  validateInitialPasswordInput,
} from "@/lib/auth";
import { cn } from "@/lib/utils";

type EmployeePasswordFieldsProps = {
  idPrefix: string;
  passwordLabel?: string;
  password: string;
  confirmPassword: string;
  disabled?: boolean;
  onPasswordChange: (value: string) => void;
  onConfirmPasswordChange: (value: string) => void;
};

/**
 * Pasangan input Password & Konfirmasi password untuk pembuatan atau reset password
 * karyawan oleh pemilik toko (dilengkapi ikon mata, Buat otomatis, dan Salin).
 */
export function EmployeePasswordFields({
  idPrefix,
  passwordLabel = "Password",
  password,
  confirmPassword,
  disabled = false,
  onPasswordChange,
  onConfirmPasswordChange,
}: EmployeePasswordFieldsProps) {
  const [showPassword, setShowPassword] = useState(false);
  const [showConfirm, setShowConfirm] = useState(false);
  const [pwTouched, setPwTouched] = useState(false);
  const [confirmTouched, setConfirmTouched] = useState(false);
  const [copied, setCopied] = useState(false);

  const pwError =
    pwTouched || password.length > 0
      ? validateInitialPasswordInput(password)
      : null;
  const confirmError =
    (confirmTouched || confirmPassword.length > 0) &&
    confirmPassword !== password
      ? "Konfirmasi password tidak cocok."
      : null;

  const handleGenerate = () => {
    const generated = generateStrongPassword(12);
    onPasswordChange(generated);
    onConfirmPasswordChange(generated);
    setShowPassword(true);
    setShowConfirm(true);
    setPwTouched(true);
    setConfirmTouched(true);
    setCopied(false);
  };

  const handleCopy = async () => {
    if (!password) return;
    try {
      await navigator.clipboard?.writeText(password);
      setCopied(true);
      window.setTimeout(() => setCopied(false), 2000);
    } catch {
      // Clipboard API mungkin tidak tersedia di konteks tertentu.
    }
  };

  return (
    <div className="space-y-4">
      <div className="space-y-1.5">
        <div className="flex flex-wrap items-center justify-between gap-2">
          <Label htmlFor={`${idPrefix}-password`}>{passwordLabel}</Label>
          <div className="flex items-center gap-1.5">
            <Button
              type="button"
              variant="outline"
              size="xs"
              disabled={disabled}
              onClick={handleGenerate}
            >
              <Wand2 className="size-3.5" aria-hidden="true" />
              Buat otomatis
            </Button>
            {password.length > 0 && (
              <Button
                type="button"
                variant="outline"
                size="xs"
                disabled={disabled}
                onClick={() => void handleCopy()}
              >
                {copied ? (
                  <>
                    <Check className="size-3.5 text-primary" aria-hidden="true" />
                    <span>Tersalin</span>
                  </>
                ) : (
                  <>
                    <Copy className="size-3.5" aria-hidden="true" />
                    <span>Salin</span>
                  </>
                )}
              </Button>
            )}
          </div>
        </div>

        <div className="relative">
          <Input
            id={`${idPrefix}-password`}
            type={showPassword ? "text" : "password"}
            autoComplete="new-password"
            disabled={disabled}
            aria-invalid={Boolean(pwError)}
            value={password}
            placeholder="Minimal 8 karakter"
            onBlur={() => setPwTouched(true)}
            onChange={(e) => {
              onPasswordChange(e.target.value);
              setCopied(false);
            }}
            className={cn(
              "pr-10",
              pwError && "border-destructive focus-visible:border-destructive",
            )}
          />
          <button
            type="button"
            disabled={disabled}
            onClick={() => setShowPassword((prev) => !prev)}
            aria-label={
              showPassword ? "Sembunyikan password" : "Tampilkan password"
            }
            className="absolute right-0 top-0 flex size-10 items-center justify-center rounded-r-[var(--radius-md)] text-muted-foreground hover:text-foreground focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring disabled:pointer-events-none disabled:opacity-50"
          >
            {showPassword ? (
              <EyeOff className="size-4" aria-hidden="true" />
            ) : (
              <Eye className="size-4" aria-hidden="true" />
            )}
          </button>
        </div>

        {pwError ? (
          <p role="alert" className="text-xs font-medium text-destructive">
            {pwError}
          </p>
        ) : (
          <p className="text-xs text-muted-foreground">
            Minimal 8 karakter. Bagikan password ini ke karyawan secara langsung.
          </p>
        )}
      </div>

      <div className="space-y-1.5">
        <Label htmlFor={`${idPrefix}-confirm-password`}>
          Konfirmasi password
        </Label>
        <div className="relative">
          <Input
            id={`${idPrefix}-confirm-password`}
            type={showConfirm ? "text" : "password"}
            autoComplete="new-password"
            disabled={disabled}
            aria-invalid={Boolean(confirmError)}
            value={confirmPassword}
            placeholder="Ketik ulang password"
            onBlur={() => setConfirmTouched(true)}
            onChange={(e) => onConfirmPasswordChange(e.target.value)}
            className={cn(
              "pr-10",
              confirmError &&
                "border-destructive focus-visible:border-destructive",
            )}
          />
          <button
            type="button"
            disabled={disabled}
            onClick={() => setShowConfirm((prev) => !prev)}
            aria-label={
              showConfirm
                ? "Sembunyikan konfirmasi password"
                : "Tampilkan konfirmasi password"
            }
            className="absolute right-0 top-0 flex size-10 items-center justify-center rounded-r-[var(--radius-md)] text-muted-foreground hover:text-foreground focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring disabled:pointer-events-none disabled:opacity-50"
          >
            {showConfirm ? (
              <EyeOff className="size-4" aria-hidden="true" />
            ) : (
              <Eye className="size-4" aria-hidden="true" />
            )}
          </button>
        </div>

        {confirmError && (
          <p role="alert" className="text-xs font-medium text-destructive">
            {confirmError}
          </p>
        )}
      </div>
    </div>
  );
}
