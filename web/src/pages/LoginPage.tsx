import { useState, type FormEvent } from "react";
import { useLocation } from "react-router-dom";

import { useAuth } from "@/hooks/useAuth";
import { useConnectionStatus } from "@/hooks/useConnectionStatus";
import { useDocumentMeta } from "@/hooks/useDocumentMeta";
import { useRegistrationStatus } from "@/hooks/useRegistrationStatus";
import { validateEmailInput } from "@/lib/auth";
import { LoginView } from "@/views/LoginView";

type LoginLocationState = {
  authNotice?: string;
} | null;

function formatLoginError(
  raw: string | null,
  registrationOpen: boolean,
): string | null {
  if (!raw) return null;
  const lower = raw.toLowerCase();
  if (lower.includes("belum terdaftar")) {
    return registrationOpen
      ? "Akun Google ini belum terdaftar. Karyawan perlu didaftarkan pemilik toko. Pemilik baru bisa mendaftar toko di halaman Daftar."
      : "Akun Google ini belum terdaftar. Karyawan perlu didaftarkan pemilik toko. Pendaftaran toko baru belum dibuka.";
  }
  return raw;
}

export function LoginPage() {
  useDocumentMeta(
    "Masuk — POS Kasir",
    "Masuk ke aplikasi POS Kasir menggunakan email dan password atau akun Google.",
  );
  const { status, message, busy, signIn, signInWithPassword } = useAuth();
  const connection = useConnectionStatus();
  const { registrationOpen } = useRegistrationStatus();
  const location = useLocation();
  const routeNotice =
    (location.state as LoginLocationState)?.authNotice ?? null;

  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [formError, setFormError] = useState<string | null>(null);

  const displayMessage = formatLoginError(
    message ?? routeNotice,
    registrationOpen,
  );

  async function handlePasswordSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setFormError(null);

    if (connection === "offline") {
      setFormError("Tidak ada koneksi internet.");
      return;
    }
    const emailErr = validateEmailInput(email);
    if (emailErr) {
      setFormError(emailErr);
      return;
    }
    if (!password) {
      setFormError("Password wajib diisi.");
      return;
    }
    await signInWithPassword(email.trim(), password);
  }

  return (
    <LoginView
      status={status}
      message={displayMessage}
      busy={busy}
      connection={connection}
      registrationOpen={registrationOpen}
      email={email}
      password={password}
      formError={formError}
      onEmailChange={(v) => {
        setEmail(v);
        if (formError) setFormError(null);
      }}
      onPasswordChange={(v) => {
        setPassword(v);
        if (formError) setFormError(null);
      }}
      onPasswordSubmit={(e) => {
        void handlePasswordSubmit(e);
      }}
      onCredential={(credential) => {
        setFormError(null);
        void signIn(credential);
      }}
    />
  );
}
