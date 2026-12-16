import { useState, type FormEvent } from "react";
import { Eye, EyeOff, Loader2 } from "lucide-react";

import { GoogleSignInButton } from "@/components/molecules/GoogleSignInButton";
import { AuthLayout } from "@/components/templates/AuthLayout";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import type { ConnectionState } from "@/hooks/useConnectionStatus";
import type { AuthStatus } from "@/lib/auth";

type LoginViewProps = {
  status: AuthStatus;
  message: string | null;
  busy: boolean;
  connection?: ConnectionState;
  registrationOpen?: boolean;
  email?: string;
  password?: string;
  formError?: string | null;
  onEmailChange?: (value: string) => void;
  onPasswordChange?: (value: string) => void;
  onPasswordSubmit?: (event: FormEvent<HTMLFormElement>) => void;
  onCredential: (credential: string) => void;
};

export function LoginView({
  status,
  message,
  busy,
  connection,
  registrationOpen = false,
  email = "",
  password = "",
  formError = null,
  onEmailChange = () => {},
  onPasswordChange = () => {},
  onPasswordSubmit = (e) => e.preventDefault(),
  onCredential,
}: LoginViewProps) {
  const [showPassword, setShowPassword] = useState(false);
  const isOffline = connection === "offline";
  const displayError = formError ?? message;

  return (
    <AuthLayout
      connection={connection}
      title="Masuk"
      subtitle="Masuk dengan email dan password atau akun Google."
    >
      <div className="space-y-4">
        {isOffline && (
          <div
            role="alert"
            className="rounded-[var(--radius-md)] border border-warning/30 bg-warning-soft px-3.5 py-2.5 text-sm text-warning-soft-foreground"
          >
            Tidak ada koneksi internet. Sambungkan internet untuk masuk.
          </div>
        )}

        <form onSubmit={onPasswordSubmit} noValidate className="space-y-3.5">
          <div className="space-y-1.5">
            <Label htmlFor="login-email">Email</Label>
            <Input
              id="login-email"
              name="email"
              type="email"
              inputMode="email"
              required
              autoComplete="username"
              disabled={busy || isOffline}
              value={email}
              onChange={(e) => onEmailChange(e.target.value)}
              placeholder="nama@contoh.com"
              className="min-h-11"
            />
          </div>

          <div className="space-y-1.5">
            <div className="flex items-center justify-between gap-2">
              <Label htmlFor="login-password">Password</Label>
              <a
                href="/lupa-password"
                className="text-xs font-medium text-primary underline-offset-4 hover:underline focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
              >
                Lupa password?
              </a>
            </div>
            <div className="relative">
              <Input
                id="login-password"
                name="password"
                type={showPassword ? "text" : "password"}
                required
                autoComplete="current-password"
                disabled={busy || isOffline}
                value={password}
                onChange={(e) => onPasswordChange(e.target.value)}
                placeholder="Masukkan password"
                className="min-h-11 pr-11"
              />
              <button
                type="button"
                disabled={busy || isOffline}
                onClick={() => setShowPassword((prev) => !prev)}
                aria-label={
                  showPassword ? "Sembunyikan password" : "Tampilkan password"
                }
                className="absolute right-0 top-0 flex size-11 items-center justify-center rounded-r-[var(--radius-md)] text-muted-foreground hover:text-foreground focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring disabled:opacity-50"
              >
                {showPassword ? (
                  <EyeOff className="size-4" aria-hidden="true" />
                ) : (
                  <Eye className="size-4" aria-hidden="true" />
                )}
              </button>
            </div>
          </div>

          {displayError && (
            <div
              role="alert"
              aria-live="polite"
              className="space-y-1 rounded-[var(--radius-md)] border border-danger/30 bg-danger-soft px-3.5 py-2.5 text-sm text-danger-soft-foreground"
            >
              <p className="font-medium">{displayError}</p>
              {status === "ditolak" && !formError && (
                <p className="text-xs opacity-90">
                  Hubungi pemilik toko atau coba akun lain.
                </p>
              )}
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
                <span>Memeriksa...</span>
              </>
            ) : (
              "Masuk"
            )}
          </Button>
        </form>

        <div className="relative flex items-center py-1" aria-hidden="true">
          <div className="flex-1 border-t border-border" />
          <span className="px-3 text-xs text-muted-foreground">atau</span>
          <div className="flex-1 border-t border-border" />
        </div>

        <GoogleSignInButton
          onCredential={onCredential}
          disabled={busy || isOffline}
        />
      </div>

      <div className="space-y-3 border-t border-border pt-4 text-xs leading-relaxed text-muted-foreground">
        {registrationOpen ? (
          <p>
            Pemilik toko baru?{" "}
            <a
              href="/daftar"
              className="font-medium text-foreground underline underline-offset-4 hover:text-primary focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
            >
              Daftar toko di sini
            </a>
            . Karyawan masuk dengan akun yang didaftarkan pemilik.
          </p>
        ) : (
          <p>
            Pendaftaran toko baru belum dibuka. Pengguna dan karyawan terdaftar
            dapat langsung masuk di atas.
          </p>
        )}

        <div className="flex flex-wrap items-center justify-between gap-2 pt-1">
          <a
            href="/"
            className="font-medium text-foreground underline-offset-4 hover:underline focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
          >
            Kembali ke beranda
          </a>
          <div className="flex flex-wrap items-center gap-x-3 gap-y-1">
            <a
              href="/kebijakan-privasi"
              className="underline-offset-4 hover:text-foreground hover:underline focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
            >
              Kebijakan Privasi
            </a>
            <span aria-hidden="true">·</span>
            <a
              href="/ketentuan-layanan"
              className="underline-offset-4 hover:text-foreground hover:underline focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
            >
              Ketentuan Layanan
            </a>
          </div>
        </div>
      </div>
    </AuthLayout>
  );
}
