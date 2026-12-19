import { useEffect, useState } from "react";
import { toast } from "sonner";

import { resetOwnPin, verifyPin } from "@/api";
import { useAuth } from "@/hooks/useAuth";
import { useConnectionStatus } from "@/hooks/useConnectionStatus";
import { useDocumentMeta } from "@/hooks/useDocumentMeta";
import { parsePinLockoutSeconds } from "@/lib/pin";
import { errorText } from "@/lib/pos";
import { PinVerifyView } from "@/views/PinVerifyView";

export function PinVerifyPage() {
  useDocumentMeta(
    "Verifikasi PIN — POS Kasir",
    "Masukkan PIN 6 angka untuk melanjutkan ke aplikasi POS Kasir.",
  );
  const { employee, signOut, markPinVerified, markPinCreated } = useAuth();
  const connection = useConnectionStatus();

  const [pin, setPin] = useState("");
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [lockoutSecondsLeft, setLockoutSecondsLeft] = useState(0);
  const [resetOpen, setResetOpen] = useState(false);
  const [resetBusy, setResetBusy] = useState(false);
  const [resetError, setResetError] = useState<string | null>(null);

  useEffect(() => {
    if (lockoutSecondsLeft <= 0) return;
    const timer = window.setInterval(() => {
      setLockoutSecondsLeft((prev) => {
        if (prev <= 1) {
          setError(null);
          return 0;
        }
        return prev - 1;
      });
    }, 1000);
    return () => window.clearInterval(timer);
  }, [lockoutSecondsLeft]);

  if (!employee) return null;

  async function handleSubmitPin(pinValue: string) {
    if (busy || lockoutSecondsLeft > 0) return;
    setBusy(true);
    setError(null);
    try {
      await verifyPin(pinValue);
      markPinVerified();
    } catch (err) {
      const msg = errorText(err);
      setError(msg);
      setPin("");
      const lockSec = parsePinLockoutSeconds(msg);
      if (lockSec !== null) {
        setLockoutSecondsLeft(lockSec);
      }
    } finally {
      setBusy(false);
    }
  }

  async function handleOwnerReset(input: {
    currentPassword?: string;
    googleCredential?: string;
    newPin: string;
  }) {
    if (resetBusy) return;
    setResetBusy(true);
    setResetError(null);
    try {
      await resetOwnPin(input);
      toast.success("PIN baru berhasil disimpan.");
      markPinCreated();
    } catch (err) {
      setResetError(errorText(err));
    } finally {
      setResetBusy(false);
    }
  }

  return (
    <PinVerifyView
      employee={employee}
      pin={pin}
      busy={busy}
      error={error}
      lockoutSecondsLeft={lockoutSecondsLeft}
      connection={connection}
      resetOpen={resetOpen}
      resetBusy={resetBusy}
      resetError={resetError}
      onPinChange={(val) => {
        setPin(val);
        if (error && lockoutSecondsLeft === 0) setError(null);
      }}
      onSubmitPin={(val) => {
        void handleSubmitPin(val);
      }}
      onToggleReset={(open) => {
        setResetOpen(open);
        setResetError(null);
      }}
      onSubmitOwnerReset={(input) => {
        void handleOwnerReset(input);
      }}
      onSignOut={() => {
        void signOut();
      }}
    />
  );
}
