import { useEffect, useRef, useState, type FormEvent } from "react";
import { CheckCircle2, Loader2, ShieldCheck } from "lucide-react";

import { PinOtpInput } from "@/components/molecules/PinOtpInput";
import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { Label } from "@/components/ui/label";
import { isWeakPin } from "@/lib/pin";
import { errorText } from "@/lib/pos";

type CreatePinDialogProps = {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  onSubmit: (pin: string) => Promise<void>;
};

export function CreatePinDialog({
  open,
  onOpenChange,
  onSubmit,
}: CreatePinDialogProps) {
  const [pin, setPin] = useState("");
  const [confirmPin, setConfirmPin] = useState("");
  const [saving, setSaving] = useState(false);
  const [serverError, setServerError] = useState<string | null>(null);
  const [formKey, setFormKey] = useState(0);

  const pinInputRef = useRef<HTMLInputElement | null>(null);
  const confirmInputRef = useRef<HTMLInputElement | null>(null);

  const weakPin = pin.length === 6 && isWeakPin(pin);
  const confirmMismatch =
    pin.length === 6 && confirmPin.length === 6 && pin !== confirmPin;
  const pinsMatched =
    pin.length === 6 && confirmPin.length === 6 && !weakPin && pin === confirmPin;
  const canSubmit = !saving && pinsMatched;

  const reset = () => {
    setPin("");
    setConfirmPin("");
    setServerError(null);
    setFormKey((k) => k + 1);
  };

  // Pastikan fokus selalu masuk ke kotak pertama setiap kali dialog dibuka
  // (termasuk saat dibuka dua kali berturut-turut).
  useEffect(() => {
    if (!open) return;
    const timer = window.setTimeout(() => {
      pinInputRef.current?.focus();
    }, 30);
    return () => window.clearTimeout(timer);
  }, [open]);

  const handleSubmit = async (e: FormEvent<HTMLFormElement>) => {
    e.preventDefault();
    if (!canSubmit) return;
    setServerError(null);

    setSaving(true);
    try {
      await onSubmit(pin);
      reset();
      onOpenChange(false);
    } catch (err) {
      setServerError(errorText(err));
    } finally {
      setSaving(false);
    }
  };

  return (
    <Dialog
      open={open}
      onOpenChange={(next) => {
        if (saving) return;
        if (!next) reset();
        onOpenChange(next);
      }}
    >
      <DialogContent
        showCloseButton={!saving}
        className="w-[calc(100%-1rem)] max-w-md gap-5 overflow-x-hidden p-4 min-[400px]:w-[calc(100%-1.5rem)] min-[400px]:gap-6 min-[400px]:p-6"
      >
        <DialogHeader className="min-w-0 items-center gap-3 text-center">
          <div
            aria-hidden="true"
            className="flex size-12 items-center justify-center rounded-full bg-primary/10 text-primary"
          >
            <ShieldCheck className="size-6" />
          </div>
          <div className="min-w-0 space-y-1.5">
            <DialogTitle className="text-center text-lg font-semibold text-foreground">
              Buat PIN Keamanan
            </DialogTitle>
            <DialogDescription className="text-center text-sm leading-relaxed text-muted-foreground">
              Buat PIN 6 angka untuk melindungi akses akun Anda setiap kali
              masuk ke kasir.
            </DialogDescription>
          </div>
        </DialogHeader>

        <form
          key={formKey}
          onSubmit={(e) => void handleSubmit(e)}
          noValidate
          className="flex min-w-0 flex-col gap-6"
        >
          <div className="space-y-2.5 text-center">
            <Label
              htmlFor="create-pin-otp"
              className="block text-center text-sm font-medium text-foreground"
            >
              PIN 6 angka
            </Label>
            <PinOtpInput
              id="create-pin-otp"
              inputRef={pinInputRef}
              value={pin}
              autoFocus
              disabled={saving}
              invalid={weakPin}
              ariaLabel="Masukkan PIN 6 angka"
              onChange={(v) => {
                setPin(v);
                if (serverError) setServerError(null);
              }}
              onComplete={(completed) => {
                if (!isWeakPin(completed)) {
                  window.setTimeout(() => {
                    confirmInputRef.current?.focus();
                  }, 10);
                }
              }}
            />
            {weakPin && (
              <p
                role="alert"
                aria-live="polite"
                className="text-xs font-medium text-destructive"
              >
                PIN terlalu mudah ditebak
              </p>
            )}
          </div>

          <div className="space-y-2.5 border-t border-border/70 pt-6 text-center">
            <Label
              htmlFor="confirm-pin-otp"
              className="block text-center text-sm font-medium text-foreground"
            >
              Konfirmasi PIN
            </Label>
            <PinOtpInput
              id="confirm-pin-otp"
              inputRef={confirmInputRef}
              value={confirmPin}
              disabled={saving}
              invalid={confirmMismatch}
              ariaLabel="Masukkan ulang PIN 6 angka"
              onChange={(v) => {
                setConfirmPin(v);
                if (serverError) setServerError(null);
              }}
            />
            {confirmMismatch && (
              <p
                role="alert"
                aria-live="polite"
                className="text-xs font-medium text-destructive"
              >
                PIN tidak sama
              </p>
            )}
            {pinsMatched && (
              <p
                role="status"
                aria-live="polite"
                className="inline-flex items-center justify-center gap-1.5 text-xs font-medium text-primary"
              >
                <CheckCircle2 className="size-3.5" aria-hidden="true" />
                <span>PIN cocok</span>
              </p>
            )}
          </div>

          {serverError && (
            <div
              role="alert"
              aria-live="polite"
              className="rounded-[var(--radius-md)] border border-danger/30 bg-danger-soft px-3.5 py-2.5 text-center text-sm text-danger-soft-foreground"
            >
              {serverError}
            </div>
          )}

          <DialogFooter className="flex-col-reverse gap-2.5 pt-0 sm:flex-row sm:justify-end">
            <Button
              type="button"
              variant="outline"
              disabled={saving}
              onClick={() => {
                reset();
                onOpenChange(false);
              }}
              className="h-10 w-full sm:w-36"
            >
              Batal
            </Button>
            <Button
              type="submit"
              disabled={!canSubmit}
              className="h-10 w-full sm:w-36"
            >
              {saving ? (
                <>
                  <Loader2
                    className="size-4 animate-spin motion-reduce:animate-none"
                    aria-hidden="true"
                  />
                  <span>Menyimpan...</span>
                </>
              ) : (
                "Simpan PIN"
              )}
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}
