import { useState, type ReactNode } from "react";
import { AlertTriangle, ArrowLeft, Maximize2 } from "lucide-react";
import { QRCodeSVG } from "qrcode.react";

import { Money } from "@/components/atoms/Money";
import { QrisFullscreen } from "@/components/organisms/QrisFullscreen";
import { Alert, AlertDescription } from "@/components/ui/alert";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";

export type QrisLoadStatus = "loading" | "ready" | "error";

type QrisPaymentProps = {
  amount: number;
  status: QrisLoadStatus;
  dynamicPayload: string | null;
  merchantName: string;
  errorMessage: string | null;
  isSubmitting?: boolean;
  printSection?: ReactNode;
  onFullscreenChange?: (open: boolean) => void;
  onRetry: () => void;
  onConfirm: () => void;
  onCancel: () => void;
};

export function QrisPayment({
  amount,
  status,
  dynamicPayload,
  merchantName,
  errorMessage,
  isSubmitting = false,
  printSection,
  onFullscreenChange,
  onRetry,
  onConfirm,
  onCancel,
}: QrisPaymentProps) {
  // TODO: ganti dengan payment gateway untuk verifikasi otomatis
  const [fullscreenOpen, setFullscreenOpen] = useState(false);
  const validPayload =
    typeof dynamicPayload === "string" && dynamicPayload.trim().length > 0;
  const isReady = status === "ready" && validPayload;

  const setFullscreen = (next: boolean) => {
    setFullscreenOpen(next);
    onFullscreenChange?.(next);
  };

  return (
    <div className="space-y-4">
      <div
        aria-busy={status === "loading"}
        aria-live="polite"
        className="flex min-h-[280px] flex-col items-center justify-center gap-3 rounded-lg border bg-muted/20 p-5 text-center"
      >
        {status === "loading" && (
          <div className="flex flex-col items-center gap-3">
            <span className="sr-only">Membuat kode QRIS dinamis</span>
            <Skeleton className="h-4 w-32 motion-reduce:animate-none" />
            <Skeleton className="size-[202px] rounded-xl motion-reduce:animate-none" />
            <Skeleton className="h-7 w-28 motion-reduce:animate-none" />
          </div>
        )}

        {status === "error" && (
          <div className="flex flex-col items-center gap-2.5 py-4">
            <AlertTriangle className="size-8 text-destructive" aria-hidden="true" />
            <p className="text-sm font-semibold text-foreground">
              QR gagal dibuat
            </p>
            <p className="max-w-xs text-xs text-muted-foreground">
              {errorMessage || "Gagal terhubung ke server."}
            </p>
            <Button type="button" variant="outline" size="sm" onClick={onRetry}>
              Coba lagi
            </Button>
          </div>
        )}

        {isReady && (
          <div className="flex flex-col items-center gap-3 animate-in fade-in duration-300 motion-reduce:animate-none">
            {merchantName ? (
              <p className="text-sm font-semibold text-foreground">
                {merchantName}
              </p>
            ) : null}
            <div className="rounded-xl border bg-white p-3 shadow-sm">
              <QRCodeSVG value={dynamicPayload} size={176} />
            </div>
            <Button
              type="button"
              variant="outline"
              size="sm"
              aria-label="Layar penuh"
              onClick={() => setFullscreen(true)}
            >
              <Maximize2 className="size-3.5" aria-hidden="true" />
              Layar penuh
            </Button>
            <p className="text-xl font-bold tabular-nums">
              <Money value={amount} />
            </p>
          </div>
        )}
      </div>

      {isReady && (
        <QrisFullscreen
          open={fullscreenOpen}
          payload={dynamicPayload}
          merchantName={merchantName}
          amount={amount}
          onClose={() => setFullscreen(false)}
        />
      )}

      <Alert className="border-amber-500/40 bg-amber-500/10 text-amber-900 dark:text-amber-200">
        <AlertTriangle className="size-4" />
        <AlertDescription className="text-xs">
          Pastikan dana sudah masuk sebelum konfirmasi.
        </AlertDescription>
      </Alert>

      {printSection}

      <div className="flex items-center justify-between gap-2 pt-2">
        <Button
          type="button"
          variant="outline"
          onClick={onCancel}
          disabled={isSubmitting}
        >
          <ArrowLeft className="size-4" />
          Kembali
        </Button>
        <Button
          type="button"
          onClick={onConfirm}
          disabled={isSubmitting || !isReady}
        >
          {isSubmitting ? "Memproses..." : "Tandai Sudah Dibayar"}
        </Button>
      </div>
    </div>
  );
}
