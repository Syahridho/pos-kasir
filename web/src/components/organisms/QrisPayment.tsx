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
  hideFooter?: boolean;
  printSection?: ReactNode;
  proofSection?: ReactNode;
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
  hideFooter = false,
  printSection,
  proofSection,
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
    <div className="w-full min-w-0 max-w-full space-y-4">
      <div className="min-w-0 space-y-4 [@media(orientation:landscape)_and_(max-height:500px)]:grid [@media(orientation:landscape)_and_(max-height:500px)]:grid-cols-2 [@media(orientation:landscape)_and_(max-height:500px)]:items-start [@media(orientation:landscape)_and_(max-height:500px)]:gap-4 [@media(orientation:landscape)_and_(max-height:500px)]:space-y-0">
        <div
          aria-busy={status === "loading"}
          aria-live="polite"
          className="flex min-w-0 flex-col items-center justify-center gap-3 rounded-lg border bg-muted/20 p-3 text-center sm:p-4"
        >
          {status === "loading" && (
            <div className="flex w-full min-w-0 flex-col items-center gap-3">
              <span className="sr-only">Membuat kode QRIS dinamis</span>
              <Skeleton className="h-4 w-32 motion-reduce:animate-none" />
              <Skeleton className="aspect-square w-full max-w-[320px] rounded-xl sm:max-w-[360px] motion-reduce:animate-none" />
              <Skeleton className="h-7 w-28 motion-reduce:animate-none" />
            </div>
          )}

          {status === "error" && (
            <div className="flex flex-col items-center gap-2.5 py-6">
              <AlertTriangle
                className="size-8 text-destructive"
                aria-hidden="true"
              />
              <p className="text-sm font-semibold text-foreground">
                QR gagal dibuat
              </p>
              <p className="max-w-xs text-xs text-muted-foreground">
                {errorMessage || "Gagal terhubung ke server."}
              </p>
              <Button
                type="button"
                variant="outline"
                size="sm"
                onClick={onRetry}
              >
                Coba lagi
              </Button>
            </div>
          )}

          {isReady && (
            <div className="flex w-full min-w-0 flex-col items-center gap-3 animate-in fade-in duration-300 motion-reduce:animate-none">
              {merchantName ? (
                <p className="w-full truncate text-center text-sm font-medium text-foreground">
                  {merchantName}
                </p>
              ) : null}

              <div className="mx-auto aspect-square w-full max-w-[320px] rounded-xl border border-neutral-200 bg-white p-3 sm:max-w-[360px] sm:p-4">
                <QRCodeSVG
                  value={dynamicPayload}
                  size={512}
                  className="h-full w-full object-contain [image-rendering:pixelated]"
                />
              </div>

              <p className="text-2xl font-bold tabular-nums">
                <Money value={amount} />
              </p>

              <Button
                type="button"
                variant="outline"
                size="sm"
                aria-label="Layar penuh"
                onClick={() => setFullscreen(true)}
                className="h-9"
              >
                <Maximize2 className="size-3.5 shrink-0" aria-hidden="true" />
                Layar penuh
              </Button>
            </div>
          )}
        </div>

        <div className="min-w-0 space-y-3">
          <Alert className="flex items-start gap-2 border-amber-500/40 bg-amber-500/10 text-sm text-amber-900 dark:text-amber-200">
            <AlertTriangle className="mt-0.5 size-4 shrink-0" />
            <AlertDescription className="min-w-0 whitespace-normal text-sm leading-snug">
              Pastikan dana sudah masuk sebelum konfirmasi.
            </AlertDescription>
          </Alert>

          {proofSection}
          {printSection}
        </div>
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

      {!hideFooter && (
        <div className="flex flex-col-reverse gap-2 pt-2 min-[360px]:grid min-[360px]:grid-cols-[auto_1fr]">
          <Button
            type="button"
            variant="outline"
            onClick={onCancel}
            disabled={isSubmitting}
            className="h-11 w-full min-[360px]:w-auto"
          >
            <ArrowLeft className="size-4 shrink-0" />
            <span className="truncate">Kembali</span>
          </Button>
          <Button
            type="button"
            onClick={onConfirm}
            disabled={isSubmitting || !isReady}
            className="h-11 w-full min-w-0"
          >
            <span className="truncate">
              {isSubmitting ? "Memproses..." : "Tandai Sudah Dibayar"}
            </span>
          </Button>
        </div>
      )}
    </div>
  );
}
