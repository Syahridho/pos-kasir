import { useState, type FormEvent } from "react";
import { Eye, EyeOff, Loader2 } from "lucide-react";

import { GoogleSignInButton } from "@/components/molecules/GoogleSignInButton";
import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { useAccountPassword } from "@/hooks/useAccountPassword";
import { PASSWORD_MIN_LENGTH, validatePasswordInput } from "@/lib/auth";

type AccountPasswordDialogProps = {
  open: boolean;
  hasPassword: boolean;
  onOpenChange: (open: boolean) => void;
  onSuccess: () => void;
};

export function AccountPasswordDialog({
  open,
  hasPassword,
  onOpenChange,
  onSuccess,
}: AccountPasswordDialogProps) {
  const { busy, submitPasswordChange } = useAccountPassword();
  const [currentPassword, setCurrentPassword] = useState("");
  const [googleCredential, setGoogleCredential] = useState<string | null>(null);
  const [newPassword, setNewPassword] = useState("");
  const [confirmPassword, setConfirmPassword] = useState("");
  const [showPassword, setShowPassword] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [successMsg, setSuccessMsg] = useState<string | null>(null);

  function resetState() {
    setCurrentPassword("");
    setGoogleCredential(null);
    setNewPassword("");
    setConfirmPassword("");
    setError(null);
    setSuccessMsg(null);
  }

  async function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setError(null);
    setSuccessMsg(null);

    if (hasPassword && !currentPassword) {
      setError("Password saat ini wajib diisi.");
      return;
    }
    if (!hasPassword && !googleCredential) {
      setError("Verifikasi ulang dengan Google terlebih dahulu.");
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
      ...(hasPassword ? { currentPassword } : {}),
      ...(!hasPassword && googleCredential ? { googleCredential } : {}),
      newPassword,
    });
    if (!res.ok) {
      setError(res.error);
      return;
    }
    setSuccessMsg(res.message);
    setCurrentPassword("");
    setGoogleCredential(null);
    setNewPassword("");
    setConfirmPassword("");
    onSuccess();
  }

  return (
    <Dialog
      open={open}
      onOpenChange={(next) => {
        if (!next) resetState();
        onOpenChange(next);
      }}
    >
      <DialogContent className="sm:max-w-md">
        <DialogHeader>
          <DialogTitle>
            {hasPassword ? "Ubah Password" : "Buat Password"}
          </DialogTitle>
          <DialogDescription>
            {hasPassword
              ? "Setelah diubah, sesi di perangkat lain akan otomatis keluar."
              : "Verifikasi ulang akun Google Anda, lalu buat password agar bisa masuk tanpa Google."}
          </DialogDescription>
        </DialogHeader>

        <form onSubmit={(e) => void handleSubmit(e)} noValidate className="space-y-4">
          {hasPassword ? (
            <div className="space-y-1.5">
              <Label htmlFor="acct-current-password">Password saat ini</Label>
              <Input
                id="acct-current-password"
                type={showPassword ? "text" : "password"}
                autoComplete="current-password"
                disabled={busy}
                value={currentPassword}
                onChange={(e) => {
                  setCurrentPassword(e.target.value);
                  if (error) setError(null);
                }}
                className="min-h-11"
              />
            </div>
          ) : (
            <div className="space-y-2">
              <Label>Verifikasi Google</Label>
              {googleCredential ? (
                <div
                  role="status"
                  className="rounded-[var(--radius-md)] border border-primary/30 bg-accent px-3 py-2 text-xs font-medium text-foreground"
                >
                  Akun Google terverifikasi. Lanjutkan mengisi password baru di
                  bawah.
                </div>
              ) : (
                <GoogleSignInButton
                  onCredential={(cred) => {
                    setGoogleCredential(cred);
                    setError(null);
                  }}
                  disabled={busy}
                />
              )}
            </div>
          )}

          <div className="space-y-1.5">
            <Label htmlFor="acct-new-password">Password baru</Label>
            <div className="relative">
              <Input
                id="acct-new-password"
                type={showPassword ? "text" : "password"}
                autoComplete="new-password"
                disabled={busy}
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
                className="absolute right-0 top-0 flex size-11 items-center justify-center rounded-r-[var(--radius-md)] text-muted-foreground hover:text-foreground focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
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
            <Label htmlFor="acct-confirm-password">Ulangi password baru</Label>
            <Input
              id="acct-confirm-password"
              type={showPassword ? "text" : "password"}
              autoComplete="new-password"
              disabled={busy}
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

          {successMsg && (
            <div
              role="status"
              aria-live="polite"
              className="rounded-[var(--radius-md)] border border-primary/30 bg-accent px-3.5 py-2.5 text-sm font-medium text-foreground"
            >
              {successMsg}
            </div>
          )}

          <DialogFooter className="gap-2">
            <Button
              type="button"
              variant="outline"
              disabled={busy}
              onClick={() => onOpenChange(false)}
              className="min-h-11"
            >
              Tutup
            </Button>
            <Button type="submit" disabled={busy} className="min-h-11">
              {busy ? (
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
