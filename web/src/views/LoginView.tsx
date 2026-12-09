import { GoogleSignInButton } from "@/components/molecules/GoogleSignInButton";
import { AuthLayout } from "@/components/templates/AuthLayout";
import type { AuthStatus } from "@/lib/auth";

type LoginViewProps = {
  status: AuthStatus;
  message: string | null;
  busy: boolean;
  onCredential: (credential: string) => void;
};

export function LoginView({
  status,
  message,
  busy,
  onCredential,
}: LoginViewProps) {
  return (
    <AuthLayout>
      {status === "ditolak" && (
        <div className="space-y-3">
          <p className="rounded-md border border-destructive/30 bg-destructive/10 p-3 text-sm text-destructive">
            {message}
          </p>
          <p className="text-center text-sm text-muted-foreground">
            Coba masuk dengan akun Google lain.
          </p>
        </div>
      )}

      <GoogleSignInButton onCredential={onCredential} disabled={busy} />

      {status !== "ditolak" && message && (
        <p className="text-center text-sm text-destructive">{message}</p>
      )}

      {busy && (
        <p className="text-center text-sm text-muted-foreground">
          Memeriksa akun…
        </p>
      )}

      <p className="text-center text-xs text-muted-foreground">
        Gunakan akun Google yang terdaftar sebagai karyawan toko.
      </p>
    </AuthLayout>
  );
}
