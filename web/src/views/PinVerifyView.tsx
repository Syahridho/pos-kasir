import { useRef, useState, type FormEvent } from "react";
import { CheckCircle2, Clock, Eye, EyeOff, Loader2, LogOut } from "lucide-react";

import { GoogleSignInButton } from "@/components/molecules/GoogleSignInButton";
import { PinOtpInput } from "@/components/molecules/PinOtpInput";
import { AuthLayout } from "@/components/templates/AuthLayout";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import type { ConnectionState } from "@/hooks/useConnectionStatus";
import type { Employee } from "@/lib/auth";
import { formatPinCountdown, isWeakPin } from "@/lib/pin";

type PinVerifyViewProps = {
  employee: Employee;
  pin: string;
  busy: boolean;
  error: string | null;
  lockoutSecondsLeft?: number;
  connection?: ConnectionState;
  resetOpen: boolean;
  resetBusy: boolean;
  resetError: string | null;
  onPinChange: (value: string) => void;
  onSubmitPin: (pinValue: string) => void;
  onToggleReset: (open: boolean) => void;
  onSubmitOwnerReset: (input: {
    currentPassword?: string;
    googleCredential?: string;
    newPin: string;
  }) => void;
  onSignOut: () => void;
};

export function PinVerifyView({
  employee,
  pin,
  busy,
  error,
  lockoutSecondsLeft = 0,
  connection,
  resetOpen,
  resetBusy,
  resetError,
  onPinChange,
  onSubmitPin,
  onToggleReset,
  onSubmitOwnerReset,
  onSignOut,
}: PinVerifyViewProps) {
  const isOffline = connection === "offline";
  const isOwner = employee.role === "owner";
  const isLocked = lockoutSecondsLeft > 0;

  const [currentPassword, setCurrentPassword] = useState("");
  const [googleCredential, setGoogleCredential] = useState<string | null>(null);
  const [showPassword, setShowPassword] = useState(false);
  const [newPin, setNewPin] = useState("");
  const [confirmNewPin, setConfirmNewPin] = useState("");
  const [localResetErr, setLocalResetErr] = useState<string | null>(null);
  const confirmResetRef = useRef<HTMLInputElement | null>(null);

  const weakNewPin = newPin.length === 6 && isWeakPin(newPin);
  const confirmNewMismatch =
    newPin.length === 6 && confirmNewPin.length === 6 && newPin !== confirmNewPin;
  const newPinsMatched =
    newPin.length === 6 &&
    confirmNewPin.length === 6 &&
    !weakNewPin &&
    newPin === confirmNewPin;
  const hasReauth = Boolean(currentPassword || googleCredential);

  const handleVerifySubmit = (e: FormEvent<HTMLFormElement>) => {
    e.preventDefault();
    if (busy || isOffline || isLocked || pin.length !== 6) return;
    onSubmitPin(pin);
  };

  const handleOwnerResetSubmit = (e: FormEvent<HTMLFormElement>) => {
    e.preventDefault();
    setLocalResetErr(null);
    if (!hasReauth) {
      setLocalResetErr(
        "Masukkan password akun atau verifikasi ulang dengan Google terlebih dahulu.",
      );
      return;
    }
    if (!newPinsMatched) return;
    onSubmitOwnerReset({
      ...(currentPassword ? { currentPassword } : {}),
      ...(googleCredential ? { googleCredential } : {}),
      newPin,
    });
  };

  if (resetOpen && isOwner) {
    const displayResetErr = localResetErr ?? resetError;
    return (
      <AuthLayout
        connection={connection}
        title="Atur Ulang PIN"
        subtitle="Login ulang dengan password atau Google, lalu buat PIN baru."
      >
        <form
          onSubmit={handleOwnerResetSubmit}
          noValidate
          className="space-y-5"
        >
          {employee.hasPassword && (
            <div className="space-y-1.5">
              <Label htmlFor="owner-reset-pw">Password saat ini</Label>
              <div className="relative">
                <Input
                  id="owner-reset-pw"
                  type={showPassword ? "text" : "password"}
                  autoComplete="current-password"
                  disabled={resetBusy || isOffline}
                  value={currentPassword}
                  onChange={(e) => {
                    setCurrentPassword(e.target.value);
                    setGoogleCredential(null);
                    if (localResetErr) setLocalResetErr(null);
                  }}
                  placeholder="Masukkan password akun Anda"
                  className="min-h-11 pr-11"
                />
                <button
                  type="button"
                  disabled={resetBusy}
                  onClick={() => setShowPassword((prev) => !prev)}
                  aria-label={
                    showPassword ? "Sembunyikan password" : "Tampilkan password"
                  }
                  className="absolute right-0 top-0 flex size-11 items-center justify-center text-muted-foreground hover:text-foreground"
                >
                  {showPassword ? (
                    <EyeOff className="size-4" aria-hidden="true" />
                  ) : (
                    <Eye className="size-4" aria-hidden="true" />
                  )}
                </button>
              </div>
            </div>
          )}

          {employee.hasPassword && (
            <div className="relative flex items-center py-0.5" aria-hidden="true">
              <div className="flex-1 border-t border-border" />
              <span className="px-3 text-xs text-muted-foreground">atau</span>
              <div className="flex-1 border-t border-border" />
            </div>
          )}

          <div className="space-y-1.5">
            <Label>Verifikasi ulang dengan Google</Label>
            {googleCredential ? (
              <div
                role="status"
                className="rounded-[var(--radius-md)] border border-primary/30 bg-accent px-3 py-2 text-xs font-medium text-foreground"
              >
                Akun Google terverifikasi. Lanjutkan mengisi PIN baru.
              </div>
            ) : (
              <GoogleSignInButton
                onCredential={(cred) => {
                  setGoogleCredential(cred);
                  setCurrentPassword("");
                  setLocalResetErr(null);
                }}
                disabled={resetBusy || isOffline}
              />
            )}
          </div>

          <div className="space-y-2.5 border-t border-border pt-4 text-center">
            <Label htmlFor="owner-new-pin" className="block text-center">
              PIN baru (6 angka)
            </Label>
            <PinOtpInput
              id="owner-new-pin"
              value={newPin}
              disabled={resetBusy || isOffline}
              invalid={weakNewPin}
              ariaLabel="PIN baru 6 angka"
              onChange={(v) => {
                setNewPin(v);
                if (localResetErr) setLocalResetErr(null);
              }}
              onComplete={(completed) => {
                if (!isWeakPin(completed)) {
                  window.setTimeout(() => {
                    confirmResetRef.current?.focus();
                  }, 10);
                }
              }}
            />
            {weakNewPin && (
              <p
                role="alert"
                aria-live="polite"
                className="text-xs font-medium text-destructive"
              >
                PIN terlalu mudah ditebak
              </p>
            )}
          </div>

          <div className="space-y-2.5 border-t border-border/70 pt-4 text-center">
            <Label htmlFor="owner-confirm-pin" className="block text-center">
              Konfirmasi PIN baru
            </Label>
            <PinOtpInput
              id="owner-confirm-pin"
              inputRef={confirmResetRef}
              value={confirmNewPin}
              disabled={resetBusy || isOffline}
              invalid={confirmNewMismatch}
              ariaLabel="Konfirmasi PIN baru 6 angka"
              onChange={(v) => {
                setConfirmNewPin(v);
                if (localResetErr) setLocalResetErr(null);
              }}
            />
            {confirmNewMismatch && (
              <p
                role="alert"
                aria-live="polite"
                className="text-xs font-medium text-destructive"
              >
                PIN tidak sama
              </p>
            )}
            {newPinsMatched && (
              <p
                role="status"
                aria-live="polite"
                className="inline-flex items-center justify-center gap-1.5 text-xs font-medium text-primary"
              >
                <CheckCircle2 className="size-3.5" aria-hidden="true" />
                <span>PIN cocok</span>
              </p>
            )}
          </div>

          {displayResetErr && (
            <div
              role="alert"
              aria-live="polite"
              className="rounded-[var(--radius-md)] border border-danger/30 bg-danger-soft px-3.5 py-2.5 text-center text-sm text-danger-soft-foreground"
            >
              {displayResetErr}
            </div>
          )}

          <div className="flex flex-col gap-2 pt-1">
            <Button
              type="submit"
              disabled={resetBusy || isOffline || !hasReauth || !newPinsMatched}
              className="h-10 w-full"
            >
              {resetBusy ? (
                <>
                  <Loader2
                    className="size-4 animate-spin motion-reduce:animate-none"
                    aria-hidden="true"
                  />
                  <span>Menyimpan...</span>
                </>
              ) : (
                "Simpan PIN Baru"
              )}
            </Button>
            <Button
              type="button"
              variant="outline"
              disabled={resetBusy}
              onClick={() => onToggleReset(false)}
              className="h-10 w-full"
            >
              Kembali ke Verifikasi PIN
            </Button>
          </div>
        </form>
      </AuthLayout>
    );
  }

  return (
    <AuthLayout
      connection={connection}
      title="Masukkan PIN"
      subtitle={`Masuk sebagai ${employee.name || employee.email}.`}
    >
      <form onSubmit={handleVerifySubmit} noValidate className="space-y-6">
        {isOffline && (
          <div
            role="alert"
            className="rounded-[var(--radius-md)] border border-warning/30 bg-warning-soft px-3.5 py-2.5 text-sm text-warning-soft-foreground"
          >
            Tidak ada koneksi internet. Sambungkan internet untuk verifikasi PIN.
          </div>
        )}

        <div className="space-y-2.5 text-center">
          <Label htmlFor="verify-pin-otp" className="block text-center">
            PIN 6 angka
          </Label>
          <PinOtpInput
            id="verify-pin-otp"
            value={pin}
            autoFocus={!isLocked}
            disabled={busy || isOffline || isLocked}
            invalid={Boolean(error) && !isLocked}
            ariaLabel="Masukkan PIN 6 angka"
            onChange={onPinChange}
            onComplete={(val) => {
              if (!busy && !isOffline && !isLocked) onSubmitPin(val);
            }}
          />

          {isLocked ? (
            <div
              role="alert"
              aria-live="polite"
              className="mt-2 flex items-center justify-center gap-2 rounded-[var(--radius-md)] border border-danger/30 bg-danger-soft px-3.5 py-2.5 text-sm text-danger-soft-foreground"
            >
              <Clock className="size-4 shrink-0" aria-hidden="true" />
              <span>
                Terlalu banyak percobaan salah. Coba lagi dalam{" "}
                <strong className="font-mono tabular-nums">
                  {formatPinCountdown(lockoutSecondsLeft)}
                </strong>
              </span>
            </div>
          ) : (
            error && (
              <p
                role="alert"
                aria-live="polite"
                className="pt-1 text-center text-xs font-medium text-destructive"
              >
                {error}
              </p>
            )
          )}
        </div>

        <Button
          type="submit"
          disabled={busy || isOffline || isLocked || pin.length !== 6}
          className="h-10 w-full"
        >
          {busy ? (
            <>
              <Loader2
                className="size-4 animate-spin motion-reduce:animate-none"
                aria-hidden="true"
              />
              <span>Memeriksa PIN...</span>
            </>
          ) : isLocked ? (
            `Terkunci (${formatPinCountdown(lockoutSecondsLeft)})`
          ) : (
            "Verifikasi PIN"
          )}
        </Button>

        <div className="space-y-3 border-t border-border pt-4 text-center">
          {isOwner ? (
            <button
              type="button"
              disabled={busy}
              onClick={() => onToggleReset(true)}
              className="text-xs font-medium text-primary underline-offset-4 hover:underline focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
            >
              Lupa PIN? Login ulang untuk atur PIN baru
            </button>
          ) : (
            <p className="text-xs text-muted-foreground">
              Lupa PIN? Hubungi pemilik toko untuk mereset PIN Anda.
            </p>
          )}

          <Button
            type="button"
            variant="outline"
            disabled={busy}
            onClick={onSignOut}
            className="h-10 w-full"
          >
            <LogOut className="size-4" aria-hidden="true" />
            Keluar
          </Button>
        </div>
      </form>
    </AuthLayout>
  );
}
