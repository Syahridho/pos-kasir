import { useAuth } from "@/hooks/useAuth";
import { LoginView } from "@/views/LoginView";

export function LoginPage() {
  const { status, message, busy, signIn } = useAuth();

  return (
    <LoginView
      status={status}
      message={message}
      busy={busy}
      onCredential={(credential) => {
        void signIn(credential);
      }}
    />
  );
}
