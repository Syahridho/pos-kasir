import { useState, type FormEvent } from "react";
import { Eye, EyeOff, Loader2 } from "lucide-react";

import { setPasswordWithToken } from "@/api";
import { AuthLayout } from "@/components/templates/AuthLayout";
import { Button, buttonVariants } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { useConnectionStatus } from "@/hooks/useConnectionStatus";
import { useDocumentMeta } from "@/hooks/useDocumentMeta";
import { useNoReferrerMeta } from "@/hooks/useNoReferrerMeta";
import {
  extractAndClearHashToken,
  PASSWORD_MIN_LENGTH,
  validatePasswordInput,
} from "@/lib/auth";
import { cn } from "@/lib/utils";

export function SetPasswordPage() {
  useDocumentMeta(
    "Atur Password — POS Kasir",
    "Buat atau atur ulang password akun POS Kasir Anda.",
  );
  useNoReferrerMeta();

  const connection = useConnectionStatus();
  const isOffline = connection === "offline";

  // K3: Baca token sekali dari location.hash dan langsung bersihkan dari URL history.
  const [token] = useState<string | null>(() => extractAndClearHashToken());
  const [password, setPassword] = useState("");
  const [confirmPassword, setConfirmPassword] = useState("");
  const [showPassword, setShowPassword] = useState(false);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [successMessage, setSuccessMessage] = useState<string | null>(null);

  async function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setError(null);

    if (isOffline) {
      setError("Tidak ada koneksi internet.");
      return;
    }
    if (!token) {
      setError("Tautan tidak valid atau sudah kedaluwarsa.");
      return;
    }
    const pwErr = validatePasswordInput(password);
    if (pwErr) {
      setError(pwErr);
      return;
    }
    if (password !== confirmPassword) {
      setError("Konfirmasi password tidak cocok.");
      return;
    }

    setBusy(true);
    try {
      const res = await setPasswordWithToken(token, password);
      setSuccessMessage(res.message);
      setPassword("");
      setConfirmPassword("");
    } catch (e) {
      setError(
        e instanceof Error
          ? e.message
          : "Tautan tidak valid atau sudah kedaluwarsa.",
      );
    } finally {
      setBusy(false);
    }
  }

  return (
    <AuthLayout
      connection={connection}
      title="Atur Password"
      subtitle="Buat password baru untuk masuk ke akun POS Kasir Anda."
    >
      <div className="space-y-4">
        {isOffline && (
          <div
            role="alert"
            className="rounded-[var(--radius-md)] border border-warning/30 bg-warning-soft px-3.5 py-2.5 text-sm text-warning-soft-foreground"
          >
            Tidak ada koneksi internet. Sambungkan internet untuk melanjutkan.
          </div>
        )}

        {successMessage ? (
          <div className="space-y-4">
            <div
              role="status"
              aria-live="polite"
              className="rounded-[var(--radius-md)] border border-primary/30 bg-accent px-3.5 py-3 text-sm font-medium text-foreground"
            >
              {successMessage}
            </div>
            <a href="/masuk" className={cn(buttonVariants(), "min-h-11 w-full")}>
              Masuk sekarang
            </a>
          </div>
        ) : !token ? (
          <div className="space-y-4">
            <div
              role="alert"
              className="rounded-[var(--radius-md)] border border-danger/30 bg-danger-soft px-3.5 py-2.5 text-sm text-danger-soft-foreground"
            >
              Tautan tidak valid atau sudah kedaluwarsa. Minta tautan baru untuk
              melanjutkan.
            </div>
            <div className="flex flex-wrap gap-3">
              <a
                href="/lupa-password"
                className={cn(buttonVariants(), "min-h-11 flex-1")}
              >
                Minta tautan baru
              </a>
              <a
                href="/masuk"
                className={cn(
                  buttonVariants({ variant: "outline" }),
                  "min-h-11 flex-1",
                )}
              >
                Masuk
              </a>
            </div>
          </div>
        ) : (
          <form onSubmit={(e) => void handleSubmit(e)} noValidate className="space-y-4">
            <div className="space-y-1.5">
              <Label htmlFor="set-password-new">Password baru</Label>
              <div className="relative">
                <Input
                  id="set-password-new"
                  name="newPassword"
                  type={showPassword ? "text" : "password"}
                  required
                  autoComplete="new-password"
                  disabled={busy || isOffline}
                  value={password}
                  onChange={(e) => {
                    setPassword(e.target.value);
                    if (error) setError(null);
                  }}
                  placeholder={`Minimal ${PASSWORD_MIN_LENGTH} karakter`}
                  className="min-h-11 pr-11"
                />
                <button
                  type="button"
                  disabled={busy || isOffline}
                  onClick={() => setShowPassword((prev) => !prev)}
                  aria-label={
                    showPassword ? "Sembunyikan password" : "Tampilkan password"
                  }
                  className="absolute right-0 top-0 flex size-11 items-center justify-center rounded-r-[var(--radius-md)] text-muted-foreground hover:text-foreground focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
                >
                  {showPassword ? (
                    <EyeOff className="size-4" aria-hidden="true" />
                  ) : (
                    <Eye className="size-4" aria-hidden="true" />
                  )}
                </button>
              </div>
              <p className="text-xs text-muted-foreground">
                Minimal {PASSWORD_MIN_LENGTH} karakter. Hindari password yang
                terlalu umum.
              </p>
            </div>

            <div className="space-y-1.5">
              <Label htmlFor="set-password-confirm">Ulangi password baru</Label>
              <Input
                id="set-password-confirm"
                name="confirmPassword"
                type={showPassword ? "text" : "password"}
                required
                autoComplete="new-password"
                disabled={busy || isOffline}
                value={confirmPassword}
                onChange={(e) => {
                  setConfirmPassword(e.target.value);
                  if (error) setError(null);
                }}
                placeholder="Ketik ulang password baru"
                className="min-h-11"
              />
            </div>

            {error && (
              <div
                role="alert"
                aria-live="polite"
                className="rounded-[var(--radius-md)] border border-danger/30 bg-danger-soft px-3.5 py-2.5 text-sm text-danger-soft-foreground"
              >
                {error}
              </div>
            )}

            <Button
              type="submit"
              disabled={busy || isOffline}
              className="min-h-11 w-full"
            >
              {busy ? (
                <>
                  <Loader2
                    className="size-4 animate-spin motion-reduce:animate-none"
                    aria-hidden="true"
                  />
                  <span>Menyimpan...</span>
                </>
              ) : (
                "Simpan password"
              )}
            </Button>
          </form>
        )}
      </div>
    </AuthLayout>
  );
}
