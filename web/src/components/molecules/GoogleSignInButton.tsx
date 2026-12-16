import { Loader2 } from "lucide-react";

import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import { useGoogleSignIn } from "@/hooks/useGoogleSignIn";
import { cn } from "@/lib/utils";

const clientId = import.meta.env.VITE_GOOGLE_CLIENT_ID ?? "";

type GoogleSignInButtonProps = {
  onCredential: (credential: string) => void;
  disabled?: boolean;
};

export function GoogleSignInButton({
  onCredential,
  disabled = false,
}: GoogleSignInButtonProps) {
  const { containerRef, ready, error } = useGoogleSignIn(clientId, onCredential);

  return (
    <div className="space-y-2.5">
      <div className="relative min-h-11 w-full">
        <div
          ref={containerRef}
          aria-busy={!ready || disabled}
          className={cn(
            "flex min-h-11 w-full items-center justify-center transition-opacity duration-150",
            (!ready || disabled) && "pointer-events-none opacity-0",
          )}
        />

        {disabled && (
          <Button
            type="button"
            variant="outline"
            disabled
            aria-live="polite"
            className="absolute inset-0 h-11 w-full justify-center gap-2 rounded-[var(--radius-md)] text-sm font-medium"
          >
            <Loader2
              className="size-4 animate-spin motion-reduce:animate-none"
              aria-hidden="true"
            />
            <span>Memeriksa akun…</span>
          </Button>
        )}

        {!disabled && !ready && !error && (
          <Skeleton
            aria-label="Memuat tombol masuk Google"
            className="absolute inset-0 h-11 w-full rounded-[var(--radius-md)] motion-reduce:animate-none"
          />
        )}
      </div>

      {error && (
        <p
          role="alert"
          className="rounded-[var(--radius-md)] border border-danger/30 bg-danger-soft px-3.5 py-2.5 text-sm text-danger-soft-foreground"
        >
          {error}
        </p>
      )}
    </div>
  );
}
