import { useState, type FormEvent } from "react";
import { Loader2 } from "lucide-react";

import { requestPasswordReset } from "@/api";
import { AuthLayout } from "@/components/templates/AuthLayout";
import { Button, buttonVariants } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { useConnectionStatus } from "@/hooks/useConnectionStatus";
import { useDocumentMeta } from "@/hooks/useDocumentMeta";
import { validateEmailInput } from "@/lib/auth";
import { cn } from "@/lib/utils";

export function ForgotPasswordPage() {
  useDocumentMeta(
    "Lupa Password — POS Kasir",
    "Atur ulang password akun POS Kasir Anda.",
  );
  const connection = useConnectionStatus();
  const isOffline = connection === "offline";

  const [email, setEmail] = useState("");
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [sentMessage, setSentMessage] = useState<string | null>(null);

  async function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setError(null);

    if (isOffline) {
      setError("Tidak ada koneksi internet.");
      return;
    }
    const emailErr = validateEmailInput(email);
    if (emailErr) {
      setError(emailErr);
      return;
    }

    setBusy(true);
    try {
      const res = await requestPasswordReset(email.trim());
      setSentMessage(res.message);
    } catch (e) {
      setError(
        e instanceof Error
          ? e.message
          : "Gagal memproses permintaan. Coba lagi.",
      );
    } finally {
      setBusy(false);
    }
  }

  return (
    <AuthLayout
      connection={connection}
      title="Lupa Password"
      subtitle="Masukkan email akun Anda untuk menerima tautan atur ulang password."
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

        {sentMessage ? (
          <div className="space-y-4">
            <div
              role="status"
              aria-live="polite"
              className="space-y-2 rounded-[var(--radius-md)] border border-primary/30 bg-accent px-3.5 py-3 text-sm text-foreground"
            >
              <p className="font-medium">{sentMessage}</p>
              <p className="text-xs text-muted-foreground">
                Periksa kotak masuk atau folder spam Anda. Tautan berlaku selama
                30 menit.
              </p>
            </div>
            <a
              href="/masuk"
              className={cn(buttonVariants({ variant: "outline" }), "min-h-11 w-full")}
            >
              Kembali ke halaman Masuk
            </a>
          </div>
        ) : (
          <form onSubmit={(e) => void handleSubmit(e)} noValidate className="space-y-4">
            <div className="space-y-1.5">
              <Label htmlFor="forgot-email">Email</Label>
              <Input
                id="forgot-email"
                name="email"
                type="email"
                inputMode="email"
                required
                autoComplete="email"
                disabled={busy || isOffline}
                value={email}
                onChange={(e) => {
                  setEmail(e.target.value);
                  if (error) setError(null);
                }}
                placeholder="nama@contoh.com"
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
                  <span>Mengirim...</span>
                </>
              ) : (
                "Kirim tautan reset"
              )}
            </Button>
          </form>
        )}

        <div className="border-t border-border pt-4 text-xs text-muted-foreground">
          <a
            href="/masuk"
            className="font-medium text-foreground underline-offset-4 hover:underline focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
          >
            Kembali ke halaman Masuk
          </a>
        </div>
      </div>
    </AuthLayout>
  );
}
