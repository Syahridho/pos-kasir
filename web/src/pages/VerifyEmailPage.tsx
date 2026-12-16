import { useEffect, useRef, useState } from "react";
import { Loader2 } from "lucide-react";
import { useNavigate } from "react-router-dom";

import { verifyEmailToken } from "@/api";
import { AuthLayout } from "@/components/templates/AuthLayout";
import { buttonVariants } from "@/components/ui/button";
import { useAuth } from "@/hooks/useAuth";
import { useConnectionStatus } from "@/hooks/useConnectionStatus";
import { useDocumentMeta } from "@/hooks/useDocumentMeta";
import { useNoReferrerMeta } from "@/hooks/useNoReferrerMeta";
import { extractAndClearHashToken } from "@/lib/auth";
import { cn } from "@/lib/utils";

export function VerifyEmailPage() {
  useDocumentMeta(
    "Verifikasi Email — POS Kasir",
    "Memverifikasi tautan email untuk pendaftaran toko POS Kasir.",
  );
  useNoReferrerMeta();

  const connection = useConnectionStatus();
  const { setEmailPendingRegistration } = useAuth();
  const navigate = useNavigate();

  const [token] = useState<string | null>(() => extractAndClearHashToken());
  const [error, setError] = useState<string | null>(() =>
    token ? null : "Tautan verifikasi tidak valid atau sudah kedaluwarsa.",
  );
  const startedRef = useRef(false);

  useEffect(() => {
    if (!token || startedRef.current) return;
    startedRef.current = true;

    verifyEmailToken(token)
      .then((profile) => {
        setEmailPendingRegistration(profile);
        navigate("/daftar", { replace: true });
      })
      .catch((e: unknown) => {
        setError(
          e instanceof Error
            ? e.message
            : "Tautan verifikasi tidak valid atau sudah kedaluwarsa.",
        );
      });
  }, [navigate, setEmailPendingRegistration, token]);

  return (
    <AuthLayout
      connection={connection}
      title="Verifikasi Email"
      subtitle={
        error
          ? "Tautan tidak dapat digunakan."
          : "Sedang memeriksa tautan verifikasi Anda..."
      }
    >
      {error ? (
        <div className="space-y-4">
          <div
            role="alert"
            aria-live="polite"
            className="rounded-[var(--radius-md)] border border-danger/30 bg-danger-soft px-3.5 py-2.5 text-sm text-danger-soft-foreground"
          >
            {error}
          </div>
          <div className="flex flex-wrap gap-3">
            <a
              href="/daftar"
              className={cn(buttonVariants(), "min-h-11 flex-1")}
            >
              Ulangi daftar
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
        <div
          aria-busy="true"
          className="flex items-center justify-center gap-2 py-6 text-sm text-muted-foreground"
        >
          <Loader2
            className="size-4 animate-spin motion-reduce:animate-none"
            aria-hidden="true"
          />
          <span>Memverifikasi email...</span>
        </div>
      )}
    </AuthLayout>
  );
}
