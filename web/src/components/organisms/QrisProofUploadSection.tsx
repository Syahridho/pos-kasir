import { useEffect, useRef, useState, type ChangeEvent } from "react";
import { Camera, CheckCircle2, Loader2, RefreshCw } from "lucide-react";

import { PaymentProofCamera } from "@/components/organisms/PaymentProofCamera";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogTitle,
} from "@/components/ui/dialog";
import { canUseInAppCamera, compressProofImage } from "@/lib/proofImage";

export type QrisProofUploadSectionProps = {
  disabled?: boolean;
  isUploading: boolean;
  proofId: string | null;
  error: string | null;
  onCaptureBytes: (bytes: Uint8Array, mimeType: string) => Promise<void>;
  onRetakeBytes: (bytes: Uint8Array, mimeType: string) => Promise<void>;
};

export function QrisProofUploadSection({
  disabled = false,
  isUploading,
  proofId,
  error,
  onCaptureBytes,
  onRetakeBytes,
}: QrisProofUploadSectionProps) {
  const takePhotoBtnRef = useRef<HTMLButtonElement | null>(null);
  const fallbackInputRef = useRef<HTMLInputElement | null>(null);

  const [cameraOpen, setCameraOpen] = useState(false);
  const [zoomOpen, setZoomOpen] = useState(false);
  const [localPreview, setLocalPreview] = useState<string | null>(null);
  const [localError, setLocalError] = useState<string | null>(null);
  const [lastPayload, setLastPayload] = useState<{
    bytes: Uint8Array;
    mimeType: string;
    isRetake: boolean;
  } | null>(null);

  useEffect(() => {
    return () => {
      if (localPreview) {
        URL.revokeObjectURL(localPreview);
      }
    };
  }, [localPreview]);

  const displayError = localError || error;
  const hasPhoto = Boolean(localPreview || proofId);

  const submitCaptured = async (
    bytes: Uint8Array,
    mimeType: string,
    previewUrl: string,
    isRetake: boolean,
  ) => {
    setLocalError(null);
    setLocalPreview((prev) => {
      if (prev) URL.revokeObjectURL(prev);
      return previewUrl;
    });
    setLastPayload({ bytes, mimeType, isRetake });
    if (isRetake) {
      await onRetakeBytes(bytes, mimeType);
    } else {
      await onCaptureBytes(bytes, mimeType);
    }
  };

  const handleOpenCamera = () => {
    if (disabled || isUploading) return;
    if (canUseInAppCamera()) {
      setCameraOpen(true);
    } else {
      fallbackInputRef.current?.click();
    }
  };

  const handleFallbackChange = async (e: ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    e.target.value = "";
    if (!file) return;
    setLocalError(null);
    try {
      const compressed = await compressProofImage(file);
      await submitCaptured(
        compressed.bytes,
        compressed.mimeType,
        compressed.previewUrl,
        Boolean(proofId),
      );
    } catch (err) {
      setLocalError(
        err instanceof Error ? err.message : "Gagal memproses foto bukti.",
      );
    }
  };

  const handleRetry = async () => {
    if (!lastPayload) return;
    setLocalError(null);
    if (lastPayload.isRetake) {
      await onRetakeBytes(lastPayload.bytes, lastPayload.mimeType);
    } else {
      await onCaptureBytes(lastPayload.bytes, lastPayload.mimeType);
    }
  };

  return (
    <div className="w-full min-w-0 max-w-full space-y-3 rounded-lg border bg-muted/20 p-3">
      <div className="flex min-w-0 items-center justify-between gap-2">
        <div className="flex min-w-0 items-center gap-2">
          <Camera className="size-4 shrink-0 text-muted-foreground" />
          <span className="truncate text-sm font-medium text-foreground">
            Foto bukti transfer
          </span>
        </div>
        <Badge variant="secondary" className="shrink-0 text-[11px]">
          Wajib
        </Badge>
      </div>

      {/* Fallback kamera perangkat saja (tanpa opsi pilih galeri) */}
      <input
        ref={fallbackInputRef}
        type="file"
        accept="image/*"
        capture="environment"
        className="sr-only"
        onChange={(e) => {
          void handleFallbackChange(e);
        }}
      />

      {!hasPhoto ? (
        <Button
          ref={takePhotoBtnRef}
          type="button"
          variant="outline"
          disabled={disabled || isUploading}
          onClick={handleOpenCamera}
          className="h-12 w-full justify-center gap-2"
        >
          <Camera className="size-4 shrink-0" />
          <span>Ambil foto bukti</span>
        </Button>
      ) : (
        <div className="flex min-w-0 items-center gap-3">
          {localPreview ? (
            <button
              type="button"
              onClick={() => setZoomOpen(true)}
              aria-label="Perbesar foto bukti transfer"
              className="size-16 shrink-0 overflow-hidden rounded-md border bg-background focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
            >
              <img
                src={localPreview}
                alt="Pratinjau foto bukti transfer"
                className="size-full object-cover"
              />
            </button>
          ) : (
            <div className="flex size-16 shrink-0 items-center justify-center rounded-md border bg-muted text-muted-foreground">
              <Camera className="size-5" />
            </div>
          )}

          <div className="min-w-0 flex-1 space-y-1.5">
            {isUploading ? (
              <p className="flex items-center gap-1.5 text-xs font-medium text-muted-foreground">
                <Loader2 className="size-3.5 shrink-0 animate-spin" />
                <span>Mengunggah…</span>
              </p>
            ) : displayError ? (
              <button
                type="button"
                disabled={!lastPayload}
                onClick={() => {
                  void handleRetry();
                }}
                className="flex min-h-11 items-center gap-1.5 text-left text-xs font-medium text-destructive underline-offset-2 hover:underline disabled:no-underline"
              >
                <RefreshCw className="size-3.5 shrink-0" />
                <span>Gagal – Coba lagi</span>
              </button>
            ) : proofId ? (
              <p className="flex items-center gap-1.5 text-xs font-medium text-emerald-700 dark:text-emerald-400">
                <CheckCircle2 className="size-3.5 shrink-0" />
                <span>Tersimpan</span>
              </p>
            ) : null}

            <Button
              ref={takePhotoBtnRef}
              type="button"
              variant="outline"
              size="sm"
              disabled={disabled || isUploading}
              onClick={handleOpenCamera}
              className="min-h-11 px-3 text-xs"
            >
              <Camera className="size-3.5 shrink-0" />
              <span>Ulangi foto</span>
            </Button>
          </div>
        </div>
      )}

      {displayError && (
        <p className="text-xs text-destructive">{displayError}</p>
      )}

      <PaymentProofCamera
        open={cameraOpen}
        onOpenChange={(next) => {
          setCameraOpen(next);
          if (!next) {
            requestAnimationFrame(() => {
              takePhotoBtnRef.current?.focus();
            });
          }
        }}
        onCapture={(bytes, mimeType, previewUrl) => {
          void submitCaptured(bytes, mimeType, previewUrl, Boolean(proofId));
        }}
        onUseFallbackCapture={() => {
          fallbackInputRef.current?.click();
        }}
      />

      {localPreview && (
        <Dialog open={zoomOpen} onOpenChange={setZoomOpen}>
          <DialogContent className="max-w-[95vw] p-2 sm:max-w-lg">
            <DialogTitle className="sr-only">
              Pratinjau Foto Bukti Transfer
            </DialogTitle>
            <DialogDescription className="sr-only">
              Foto bukti transfer yang diambil dari kamera.
            </DialogDescription>
            <img
              src={localPreview}
              alt="Foto bukti transfer diperbesar"
              className="max-h-[80dvh] w-full rounded-md object-contain"
            />
          </DialogContent>
        </Dialog>
      )}
    </div>
  );
}
