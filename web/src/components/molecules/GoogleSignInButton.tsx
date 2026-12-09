import { cn } from "cn";

import { Skeleton } from "@/components/ui/skeleton";
import { useGoogleSignIn } from "@/hooks/useGoogleSignIn";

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
    <div className="space-y-2">
      <div
        ref={containerRef}
        aria-busy={!ready}
        className={cn(
          "flex min-h-10 justify-center",
          disabled && "pointer-events-none opacity-60",
        )}
      />
      {!ready && !error && (
        <Skeleton className="mx-auto h-10 w-full max-w-[320px] rounded-full motion-reduce:animate-none" />
      )}
      {error && <p className="text-center text-sm text-destructive">{error}</p>}
    </div>
  );
}
