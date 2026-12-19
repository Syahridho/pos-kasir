import { useState, type FormEvent } from "react";
import { Eye, EyeOff, Loader2, LogOut } from "lucide-react";
import { toast } from "sonner";

import { AuthLayout } from "@/components/templates/AuthLayout";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { useAccountPassword } from "@/hooks/useAccountPassword";
import { useAuth } from "@/hooks/useAuth";
import { useConnectionStatus } from "@/hooks/useConnectionStatus";
import { useDocumentMeta } from "@/hooks/useDocumentMeta";
import { PASSWORD_MIN_LENGTH, validatePasswordInput } from "@/lib/auth";

export function ForceChangePasswordPage() {
  useDocumentMeta(
    "Ganti Password Awal — POS Kasir",
    "Buat password baru milik Anda sebelum menggunakan POS Kasir.",
  );
  const { employee, signOut, markPasswordConfigured } = useAuth();
  const connection = useConnectionStatus();
  const { busy, submitPasswordChange } = useAccountPassword();
  const isOffline = connection === "offline";

  const [currentPassword, setCurrentPassword] = useState("");
  const [newPassword, setNewPassword] = useState("");
  const [confirmPassword, setConfirmPassword] = useState("");
  const [showPassword, setShowPassword] = useState(false);
  const [error, setError] = useState<string | null>(null);

  if (!employee) return null;

  async function handleSubmit(e: FormEvent<HTMLFormElement>) {
    e.preventDefault();
    setError(null);
    if (!currentPassword) {
      setError("Password sementara saat ini wajib diisi.");
      return;
    }
    const pwErr = validatePasswordInput(newPassword);
    if (pwErr) {
      setError(pwErr);
      return;
    }
    if (newPassword !== confirmPassword) {
      setError("Konfirmasi password tidak cocok.");
      return;
    }
    const res = await submitPasswordChange({
      currentPassword,
      newPassword,
    });
    if (!res.ok) {
      setError(res.error);
      return;
    }
    setCurrentPassword("");
    setNewPassword("");
    setConfirmPassword("");
    toast.success("Password baru berhasil disimpan.");
    markPasswordConfigured();
  }

  return (
    <AuthLayout
      connection={connection}
      title="Ganti Password"
      subtitle={`Halo ${employee.name || employee.email}, buat password pribadi Anda sebelum mulai bekerja.`}
    >
      <form onSubmit={(e) => void handleSubmit(e)} noValidate className="space-y-4">
        {isOffline && (
          <div
            role="alert"
            className="rounded-[var(--radius-md)] border border-warning/30 bg-warning-soft px-3.5 py-2.5 text-sm text-warning-soft-foreground"
          >
            Tidak ada koneksi internet. Sambungkan internet untuk mengganti
            password.
          </div>
        )}

        <div className="space-y-1.5">
          <Label htmlFor="force-current-pw">Password sementara</Label>
          <Input
            id="force-current-pw"
            type={showPassword ? "text" : "password"}
            autoComplete="current-password"
            disabled={busy || isOffline}
            value={currentPassword}
            onChange={(e) => {
              setCurrentPassword(e.target.value);
              if (error) setError(null);
            }}
            placeholder="Password dari pemilik toko"
            className="min-h-11"
          />
        </div>

        <div className="space-y-1.5">
          <Label htmlFor="force-new-pw">Password baru</Label>
          <div className="relative">
            <Input
              id="force-new-pw"
              type={showPassword ? "text" : "password"}
              autoComplete="new-password"
              disabled={busy || isOffline}
              value={newPassword}
              onChange={(e) => {
                setNewPassword(e.target.value);
                if (error) setError(null);
              }}
              placeholder={`Minimal ${PASSWORD_MIN_LENGTH} karakter`}
              className="min-h-11 pr-11"
            />
            <button
              type="button"
              disabled={busy}
              onClick={() => setShowPassword((prev) => !prev)}
              aria-label={
                showPassword ? "Sembunyikan password" : "Tampilkan password"
              }
              className="absolute right-0 top-0 flex size-11 items-center justify-center rounded-r-[var(--radius-md)] text-muted-foreground hover:text-foreground"
            >
              {showPassword ? (
                <EyeOff className="size-4" aria-hidden="true" />
              ) : (
                <Eye className="size-4" aria-hidden="true" />
              )}
            </button>
          </div>
        </div>

        <div className="space-y-1.5">
          <Label htmlFor="force-confirm-pw">Konfirmasi password baru</Label>
          <Input
            id="force-confirm-pw"
            type={showPassword ? "text" : "password"}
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

        <div className="space-y-2.5 pt-1">
          <Button
            type="submit"
            disabled={busy || isOffline}
            className="h-10 w-full"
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
              "Simpan Password Baru"
            )}
          </Button>
          <Button
            type="button"
            variant="outline"
            disabled={busy}
            onClick={() => void signOut()}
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
