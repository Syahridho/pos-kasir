import { useRef, useState, type FormEvent } from "react";
import { useNavigate } from "react-router-dom";

import { registerWithEmail } from "@/api";
import { useAuth } from "@/hooks/useAuth";
import { useConnectionStatus } from "@/hooks/useConnectionStatus";
import { useDocumentMeta } from "@/hooks/useDocumentMeta";
import { useRegistrationStatus } from "@/hooks/useRegistrationStatus";
import {
  validateEmailInput,
  validatePasswordInput,
  validateRegistrationInput,
  type RegistrationFieldErrors,
} from "@/lib/auth";
import { RegisterView } from "@/views/RegisterView";

export function RegisterPage() {
  useDocumentMeta(
    "Daftar toko — POS Kasir",
    "Buat toko baru di POS Kasir dengan akun Google atau email Anda.",
  );
  const {
    pendingRegistration,
    message,
    busy,
    signIn,
    completeRegistration,
    cancelRegistration,
  } = useAuth();
  const connection = useConnectionStatus();
  const { registrationOpen, isCheckingRegistration } = useRegistrationStatus();
  const navigate = useNavigate();

  const [storeName, setStoreName] = useState("");
  const [ownerNameDraft, setOwnerNameDraft] = useState<string | null>(null);
  const [phone, setPhone] = useState("");
  const [password, setPassword] = useState("");
  const [confirmPassword, setConfirmPassword] = useState("");
  const [emailInput, setEmailInput] = useState("");
  const [emailBusy, setEmailBusy] = useState(false);
  const [emailSentMessage, setEmailSentMessage] = useState<string | null>(null);
  const [sessionExpired, setSessionExpired] = useState(false);
  const [fieldErrors, setFieldErrors] = useState<RegistrationFieldErrors>({});
  const [serverError, setServerError] = useState<string | null>(null);
  const submittingRef = useRef(false);

  const ownerName = ownerNameDraft ?? pendingRegistration?.name ?? "";

  async function handleEmailSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setServerError(null);
    if (connection === "offline") {
      setServerError("Tidak ada koneksi internet.");
      return;
    }
    const emailErr = validateEmailInput(emailInput);
    if (emailErr) {
      setServerError(emailErr);
      return;
    }
    setEmailBusy(true);
    try {
      const res = await registerWithEmail(emailInput.trim());
      setEmailSentMessage(res.message);
    } catch (e) {
      setServerError(
        e instanceof Error
          ? e.message
          : "Gagal memproses pendaftaran. Coba lagi.",
      );
    } finally {
      setEmailBusy(false);
    }
  }

  async function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (submittingRef.current || busy) return;
    setServerError(null);

    if (connection === "offline") {
      setServerError("Tidak ada koneksi internet.");
      return;
    }

    const errors = validateRegistrationInput(storeName, ownerName, phone);
    if (pendingRegistration?.authMethod === "email") {
      const pwErr = validatePasswordInput(password);
      if (pwErr) errors.password = pwErr;
      if (password !== confirmPassword) {
        errors.confirmPassword = "Konfirmasi password tidak cocok.";
      }
    }
    setFieldErrors(errors);
    if (
      errors.storeName ||
      errors.ownerName ||
      errors.phone ||
      errors.password ||
      errors.confirmPassword
    ) {
      return;
    }

    submittingRef.current = true;
    try {
      const result = await completeRegistration({
        storeName: storeName.trim(),
        ownerName: ownerName.trim(),
        ...(phone.trim() ? { phone: phone.trim() } : {}),
        ...(pendingRegistration?.authMethod === "email" ? { password } : {}),
      });
      if (result.ok) {
        navigate("/", { replace: true });
        return;
      }
      if (result.expired) {
        setSessionExpired(true);
        setServerError(
          "Sesi pendaftaran berakhir. Masuk dengan Google lagi untuk melanjutkan.",
        );
        return;
      }
      if (result.error) {
        setServerError(result.error);
      }
    } finally {
      submittingRef.current = false;
    }
  }

  function handleSwitchAccount() {
    cancelRegistration();
    setOwnerNameDraft(null);
    setPhone("");
    setPassword("");
    setConfirmPassword("");
    setEmailSentMessage(null);
    setSessionExpired(false);
    setServerError(null);
    setFieldErrors({});
  }

  const effectiveError = serverError ?? message;

  return (
    <RegisterView
      registrationOpen={registrationOpen}
      isCheckingRegistration={isCheckingRegistration}
      sessionExpired={sessionExpired}
      profile={pendingRegistration}
      storeName={storeName}
      ownerName={ownerName}
      phone={phone}
      password={password}
      confirmPassword={confirmPassword}
      emailInput={emailInput}
      emailSentMessage={emailSentMessage}
      emailBusy={emailBusy}
      fieldErrors={fieldErrors}
      serverError={effectiveError}
      busy={busy}
      connection={connection}
      onGoogleCredential={(credential) => {
        setSessionExpired(false);
        setServerError(null);
        void signIn(credential, { intent: "register" });
      }}
      onEmailInputChange={(value) => {
        setEmailInput(value);
        if (serverError) setServerError(null);
      }}
      onEmailSubmit={(e) => {
        void handleEmailSubmit(e);
      }}
      onStoreNameChange={(value) => {
        setStoreName(value);
        if (fieldErrors.storeName) {
          setFieldErrors((prev) => ({ ...prev, storeName: undefined }));
        }
      }}
      onOwnerNameChange={(value) => {
        setOwnerNameDraft(value);
        if (fieldErrors.ownerName) {
          setFieldErrors((prev) => ({ ...prev, ownerName: undefined }));
        }
      }}
      onPhoneChange={(value) => {
        setPhone(value);
        if (fieldErrors.phone) {
          setFieldErrors((prev) => ({ ...prev, phone: undefined }));
        }
      }}
      onPasswordChange={(value) => {
        setPassword(value);
        if (fieldErrors.password) {
          setFieldErrors((prev) => ({ ...prev, password: undefined }));
        }
      }}
      onConfirmPasswordChange={(value) => {
        setConfirmPassword(value);
        if (fieldErrors.confirmPassword) {
          setFieldErrors((prev) => ({ ...prev, confirmPassword: undefined }));
        }
      }}
      onSubmit={(e) => {
        void handleSubmit(e);
      }}
      onSwitchAccount={handleSwitchAccount}
      onResetExpired={handleSwitchAccount}
    />
  );
}
