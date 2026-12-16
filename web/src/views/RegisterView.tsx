import { useState, type FormEvent } from "react";
import { Eye, EyeOff, Loader2 } from "lucide-react";

import { GoogleSignInButton } from "@/components/molecules/GoogleSignInButton";
import { AuthLayout } from "@/components/templates/AuthLayout";
import { Button, buttonVariants } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import type { ConnectionState } from "@/hooks/useConnectionStatus";
import {
  PASSWORD_MIN_LENGTH,
  type PendingRegistrationProfile,
  type RegistrationFieldErrors,
} from "@/lib/auth";
import { cn } from "@/lib/utils";

type RegisterViewProps = {
  registrationOpen?: boolean;
  isCheckingRegistration?: boolean;
  sessionExpired?: boolean;
  profile: PendingRegistrationProfile | null;
  storeName: string;
  ownerName: string;
  phone?: string;
  password?: string;
  confirmPassword?: string;
  emailInput?: string;
  emailSentMessage?: string | null;
  emailBusy?: boolean;
  fieldErrors: RegistrationFieldErrors;
  serverError: string | null;
  busy: boolean;
  connection?: ConnectionState;
  onGoogleCredential?: (credential: string) => void;
  onEmailInputChange?: (value: string) => void;
  onEmailSubmit?: (event: FormEvent<HTMLFormElement>) => void;
  onStoreNameChange: (value: string) => void;
  onOwnerNameChange: (value: string) => void;
  onPhoneChange?: (value: string) => void;
  onPasswordChange?: (value: string) => void;
  onConfirmPasswordChange?: (value: string) => void;
  onSubmit: (event: FormEvent<HTMLFormElement>) => void;
  onSwitchAccount: () => void;
  onResetExpired?: () => void;
};

export function RegisterView({
  registrationOpen = true,
  isCheckingRegistration = false,
  sessionExpired = false,
  profile,
  storeName,
  ownerName,
  phone = "",
  password = "",
  confirmPassword = "",
  emailInput = "",
  emailSentMessage = null,
  emailBusy = false,
  fieldErrors,
  serverError,
  busy,
  connection,
  onGoogleCredential,
  onEmailInputChange,
  onEmailSubmit,
  onStoreNameChange,
  onOwnerNameChange,
  onPhoneChange,
  onPasswordChange,
  onConfirmPasswordChange,
  onSubmit,
  onSwitchAccount,
  onResetExpired,
}: RegisterViewProps) {
  const [showPassword, setShowPassword] = useState(false);
  const isOffline = connection === "offline";
  const needsPassword = profile?.authMethod === "email";

  // Pendaftaran ditutup (dan tidak sedang di langkah 2)
  if (!isCheckingRegistration && !registrationOpen && !profile) {
    return (
      <AuthLayout
        connection={connection}
        title="Pendaftaran Belum Dibuka"
        subtitle="Pendaftaran toko baru saat ini belum dibuka."
      >
        <div className="space-y-4">
          <p className="text-sm leading-relaxed text-muted-foreground">
            Jika Anda pemilik atau karyawan toko yang sudah terdaftar, silakan
            masuk dengan akun Anda di halaman Masuk.
          </p>
          <div className="flex flex-wrap items-center gap-3">
            <a
              href="/masuk"
              className={cn(buttonVariants(), "min-h-11 flex-1")}
            >
              Masuk
            </a>
            <a
              href="/"
              className={cn(
                buttonVariants({ variant: "outline" }),
                "min-h-11 flex-1",
              )}
            >
              Kembali ke beranda
            </a>
          </div>
        </div>
      </AuthLayout>
    );
  }

  // Sesi pendaftaran kedaluwarsa (pos_reg_token habis atau halaman di-refresh)
  if (!profile && sessionExpired) {
    return (
      <AuthLayout
        connection={connection}
        title="Daftar toko"
        subtitle="Sesi pendaftaran Anda telah berakhir."
      >
        <div className="space-y-4">
          <div
            role="alert"
            aria-live="polite"
            className="rounded-[var(--radius-md)] border border-danger/30 bg-danger-soft px-3.5 py-2.5 text-sm text-danger-soft-foreground"
          >
            Sesi pendaftaran berakhir. Masuk dengan Google lagi untuk
            melanjutkan.
          </div>
          <Button
            type="button"
            onClick={onResetExpired ?? onSwitchAccount}
            className="min-h-11 w-full"
          >
            Kembali ke Langkah 1
          </Button>
        </div>
      </AuthLayout>
    );
  }

  // Langkah 1 dari 2: daftar dengan Google langsung atau pakai email (K5)
  if (!profile) {
    return (
      <AuthLayout
        connection={connection}
        title="Daftar toko"
        subtitle="Pilih akun Google atau masukkan email untuk mulai membuat toko."
      >
        <div className="space-y-4">
          <p className="text-xs font-semibold uppercase tracking-wide text-primary">
            Langkah 1 dari 2
          </p>

          {isOffline && (
            <div
              role="alert"
              className="rounded-[var(--radius-md)] border border-warning/30 bg-warning-soft px-3.5 py-2.5 text-sm text-warning-soft-foreground"
            >
              Tidak ada koneksi internet. Sambungkan internet untuk mendaftar.
            </div>
          )}

          {serverError && (
            <div
              role="alert"
              aria-live="polite"
              className="rounded-[var(--radius-md)] border border-danger/30 bg-danger-soft px-3.5 py-2.5 text-sm text-danger-soft-foreground"
            >
              {serverError}
            </div>
          )}

          {emailSentMessage ? (
            <div
              role="status"
              aria-live="polite"
              className="space-y-2 rounded-[var(--radius-md)] border border-primary/30 bg-accent px-3.5 py-3 text-sm text-foreground"
            >
              <p className="font-medium">{emailSentMessage}</p>
              <p className="text-xs text-muted-foreground">
                Periksa kotak masuk atau folder spam Anda. Tautan berlaku 24 jam.
              </p>
            </div>
          ) : (
            <>
              {onGoogleCredential && (
                <GoogleSignInButton
                  onCredential={onGoogleCredential}
                  disabled={busy || emailBusy || isOffline}
                />
              )}

              {onEmailSubmit && onEmailInputChange && (
                <>
                  <div
                    className="relative flex items-center py-1"
                    aria-hidden="true"
                  >
                    <div className="flex-1 border-t border-border" />
                    <span className="px-3 text-xs text-muted-foreground">
                      atau
                    </span>
                    <div className="flex-1 border-t border-border" />
                  </div>

                  <form
                    onSubmit={onEmailSubmit}
                    noValidate
                    className="space-y-3"
                  >
                    <div className="space-y-1.5">
                      <Label htmlFor="register-email">Email</Label>
                      <Input
                        id="register-email"
                        name="email"
                        type="email"
                        inputMode="email"
                        required
                        autoComplete="email"
                        disabled={busy || emailBusy || isOffline}
                        value={emailInput}
                        onChange={(e) => onEmailInputChange(e.target.value)}
                        placeholder="nama@contoh.com"
                        className="min-h-11"
                      />
                    </div>
                    <Button
                      type="submit"
                      variant="outline"
                      disabled={busy || emailBusy || isOffline}
                      className="min-h-11 w-full"
                    >
                      {emailBusy ? (
                        <>
                          <Loader2
                            className="size-4 animate-spin motion-reduce:animate-none"
                            aria-hidden="true"
                          />
                          <span>Mengirim...</span>
                        </>
                      ) : (
                        "Daftar dengan Email"
                      )}
                    </Button>
                  </form>
                </>
              )}
            </>
          )}

          <div className="space-y-2 border-t border-border pt-4 text-xs text-muted-foreground">
            <p>
              Sudah punya akun?{" "}
              <a
                href="/masuk"
                className="font-medium text-foreground underline underline-offset-4 hover:text-primary focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
              >
                Masuk
              </a>
            </p>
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
        </div>
      </AuthLayout>
    );
  }

  // Langkah 2 dari 2: lengkapi nama toko, nama pemilik, (+ password bila jalur email)
  return (
    <AuthLayout
      connection={connection}
      title="Buat Toko"
      subtitle="Lengkapi data berikut untuk mulai memakai kasir."
    >
      <div className="space-y-4">
        <p className="text-xs font-semibold uppercase tracking-wide text-primary">
          Langkah 2 dari 2
        </p>

        <div className="flex items-center justify-between gap-3 rounded-[var(--radius-md)] border border-border bg-surface-muted px-3.5 py-2.5">
          <div className="min-w-0">
            <p className="text-xs text-muted-foreground">
              {needsPassword ? "Email terverifikasi" : "Akun Google"}
            </p>
            {profile.name && (
              <p className="truncate text-sm font-medium text-foreground">
                {profile.name}
              </p>
            )}
            <p className="truncate text-xs text-muted-foreground">
              {profile.email}
            </p>
          </div>
          <button
            type="button"
            disabled={busy}
            onClick={onSwitchAccount}
            className="min-h-11 shrink-0 rounded-[var(--radius-sm)] px-2 text-xs font-medium text-primary underline-offset-4 hover:underline focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2 disabled:opacity-50"
          >
            Pakai akun lain
          </button>
        </div>

        <p className="rounded-[var(--radius-md)] border border-primary/25 bg-accent px-3.5 py-2 text-xs font-medium text-foreground">
          Anda akan menjadi pemilik (owner) toko ini.
        </p>

        <form onSubmit={onSubmit} noValidate className="space-y-4">
          <div className="space-y-1.5">
            <Label htmlFor="register-store-name">Nama toko</Label>
            <Input
              id="register-store-name"
              name="storeName"
              type="text"
              required
              autoComplete="organization"
              autoFocus
              maxLength={60}
              disabled={busy}
              value={storeName}
              onChange={(e) => onStoreNameChange(e.target.value)}
              placeholder="Contoh: Warung Kopi Nusantara"
              aria-invalid={Boolean(fieldErrors.storeName)}
              aria-describedby={
                fieldErrors.storeName ? "register-store-name-error" : undefined
              }
              className="min-h-11"
            />
            {fieldErrors.storeName && (
              <p
                id="register-store-name-error"
                role="alert"
                className="text-xs text-danger"
              >
                {fieldErrors.storeName}
              </p>
            )}
          </div>

          <div className="space-y-1.5">
            <Label htmlFor="register-owner-name">Nama pemilik</Label>
            <Input
              id="register-owner-name"
              name="ownerName"
              type="text"
              required
              autoComplete="name"
              maxLength={80}
              disabled={busy}
              value={ownerName}
              onChange={(e) => onOwnerNameChange(e.target.value)}
              placeholder="Nama lengkap Anda"
              aria-invalid={Boolean(fieldErrors.ownerName)}
              aria-describedby={
                fieldErrors.ownerName ? "register-owner-name-error" : undefined
              }
              className="min-h-11"
            />
            {fieldErrors.ownerName && (
              <p
                id="register-owner-name-error"
                role="alert"
                className="text-xs text-danger"
              >
                {fieldErrors.ownerName}
              </p>
            )}
          </div>

          {onPhoneChange && (
            <div className="space-y-1.5">
              <Label htmlFor="register-phone">Telepon toko (opsional)</Label>
              <Input
                id="register-phone"
                name="phone"
                type="tel"
                inputMode="tel"
                autoComplete="tel"
                maxLength={30}
                disabled={busy}
                value={phone}
                onChange={(e) => onPhoneChange(e.target.value)}
                placeholder="Contoh: 0812-3456-7890"
                aria-invalid={Boolean(fieldErrors.phone)}
                aria-describedby={
                  fieldErrors.phone ? "register-phone-error" : undefined
                }
                className="min-h-11"
              />
              {fieldErrors.phone && (
                <p
                  id="register-phone-error"
                  role="alert"
                  className="text-xs text-danger"
                >
                  {fieldErrors.phone}
                </p>
              )}
            </div>
          )}

          {needsPassword && onPasswordChange && onConfirmPasswordChange && (
            <>
              <div className="space-y-1.5">
                <Label htmlFor="register-password">Password</Label>
                <div className="relative">
                  <Input
                    id="register-password"
                    name="password"
                    type={showPassword ? "text" : "password"}
                    required
                    autoComplete="new-password"
                    disabled={busy}
                    value={password}
                    onChange={(e) => onPasswordChange(e.target.value)}
                    placeholder={`Minimal ${PASSWORD_MIN_LENGTH} karakter`}
                    aria-invalid={Boolean(fieldErrors.password)}
                    aria-describedby="register-password-hint"
                    className="min-h-11 pr-11"
                  />
                  <button
                    type="button"
                    disabled={busy}
                    onClick={() => setShowPassword((prev) => !prev)}
                    aria-label={
                      showPassword
                        ? "Sembunyikan password"
                        : "Tampilkan password"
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
                <p
                  id="register-password-hint"
                  className="text-xs text-muted-foreground"
                >
                  Minimal {PASSWORD_MIN_LENGTH} karakter. Hindari password yang
                  terlalu umum.
                </p>
                {fieldErrors.password && (
                  <p role="alert" className="text-xs text-danger">
                    {fieldErrors.password}
                  </p>
                )}
              </div>

              <div className="space-y-1.5">
                <Label htmlFor="register-confirm-password">
                  Ulangi password
                </Label>
                <Input
                  id="register-confirm-password"
                  name="confirmPassword"
                  type={showPassword ? "text" : "password"}
                  required
                  autoComplete="new-password"
                  disabled={busy}
                  value={confirmPassword}
                  onChange={(e) => onConfirmPasswordChange(e.target.value)}
                  placeholder="Ketik ulang password"
                  aria-invalid={Boolean(fieldErrors.confirmPassword)}
                  className="min-h-11"
                />
                {fieldErrors.confirmPassword && (
                  <p role="alert" className="text-xs text-danger">
                    {fieldErrors.confirmPassword}
                  </p>
                )}
              </div>
            </>
          )}

          {serverError && (
            <div
              role="alert"
              aria-live="polite"
              className="rounded-[var(--radius-md)] border border-danger/30 bg-danger-soft px-3.5 py-2.5 text-sm text-danger-soft-foreground"
            >
              {serverError}
            </div>
          )}

          <p className="text-xs leading-relaxed text-muted-foreground">
            Dengan membuat toko, Anda menyetujui{" "}
            <a
              href="/ketentuan-layanan"
              target="_blank"
              rel="noopener noreferrer"
              className="underline underline-offset-4 hover:text-foreground focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
            >
              Ketentuan Layanan
            </a>{" "}
            dan{" "}
            <a
              href="/kebijakan-privasi"
              target="_blank"
              rel="noopener noreferrer"
              className="underline underline-offset-4 hover:text-foreground focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
            >
              Kebijakan Privasi
            </a>
            .
          </p>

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
                <span>Membuat toko...</span>
              </>
            ) : (
              "Buat toko"
            )}
          </Button>
        </form>
      </div>
    </AuthLayout>
  );
}
