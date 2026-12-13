import { useCallback, useEffect, useRef, useState } from "react";
import { Camera, RefreshCw, SwitchCamera, X } from "lucide-react";

import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogTitle,
} from "@/components/ui/dialog";
import { captureVideoFrame } from "@/lib/proofImage";

type CapturedPhoto = {
  bytes: Uint8Array;
  mimeType: string;
  previewUrl: string;
};

type PaymentProofCameraProps = {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  onCapture: (bytes: Uint8Array, mimeType: string, previewUrl: string) => void;
  onUseFallbackCapture?: () => void;
};

function mapCameraError(err: unknown): { message: string; canRetry: boolean } {
  if (typeof window !== "undefined" && !window.isSecureContext) {
    return {
      message: "Kamera hanya bisa dipakai lewat HTTPS.",
      canRetry: false,
    };
  }
  const name = err instanceof DOMException ? err.name : "";
  if (name === "NotAllowedError" || name === "SecurityError") {
    return {
      message:
        "Izin kamera ditolak. Aktifkan izin kamera di pengaturan browser, lalu coba lagi.",
      canRetry: true,
    };
  }
  if (name === "NotFoundError" || name === "DevicesNotFoundError") {
    return {
      message: "Kamera tidak ditemukan di perangkat ini.",
      canRetry: false,
    };
  }
  if (name === "NotReadableError" || name === "TrackStartError") {
    return {
      message: "Kamera sedang dipakai aplikasi lain.",
      canRetry: true,
    };
  }
  return {
    message: "Gagal mengakses kamera. Silakan coba lagi.",
    canRetry: true,
  };
}

export function PaymentProofCamera({
  open,
  onOpenChange,
  onCapture,
  onUseFallbackCapture,
}: PaymentProofCameraProps) {
  const videoRef = useRef<HTMLVideoElement | null>(null);
  const streamRef = useRef<MediaStream | null>(null);

  const [facingMode, setFacingMode] = useState<"environment" | "user">(
    "environment",
  );
  const [hasMultipleCameras, setHasMultipleCameras] = useState(false);
  const [cameraError, setCameraError] = useState<{
    message: string;
    canRetry: boolean;
  } | null>(null);
  const [isStarting, setIsStarting] = useState(false);
  const [isCapturing, setIsCapturing] = useState(false);
  const [captured, setCaptured] = useState<CapturedPhoto | null>(null);
  const [retryTick, setRetryTick] = useState(0);

  const stopStream = useCallback(() => {
    if (streamRef.current) {
      streamRef.current.getTracks().forEach((track) => track.stop());
      streamRef.current = null;
    }
    if (videoRef.current) {
      videoRef.current.srcObject = null;
    }
  }, []);

  const clearCaptured = useCallback(() => {
    setCaptured((prev) => {
      if (prev) URL.revokeObjectURL(prev.previewUrl);
      return null;
    });
  }, []);

  useEffect(() => {
    if (!open || captured) {
      stopStream();
      return;
    }

    if (!window.isSecureContext) {
      queueMicrotask(() => {
        setCameraError({
          message: "Kamera hanya bisa dipakai lewat HTTPS.",
          canRetry: false,
        });
      });
      return;
    }

    if (typeof navigator.mediaDevices?.getUserMedia !== "function") {
      queueMicrotask(() => {
        setCameraError({
          message: "Kamera tidak didukung di browser ini.",
          canRetry: false,
        });
      });
      return;
    }

    let cancelled = false;
    queueMicrotask(() => {
      if (!cancelled) {
        setIsStarting(true);
        setCameraError(null);
      }
    });

    const startCamera = async () => {
      try {
        let stream: MediaStream;
        try {
          stream = await navigator.mediaDevices.getUserMedia({
            video: {
              facingMode: { ideal: facingMode },
              width: { ideal: 1920 },
              height: { ideal: 1080 },
            },
            audio: false,
          });
        } catch (err) {
          if (err instanceof DOMException && err.name === "OverconstrainedError") {
            stream = await navigator.mediaDevices.getUserMedia({
              video: true,
              audio: false,
            });
          } else {
            throw err;
          }
        }

        if (cancelled) {
          stream.getTracks().forEach((track) => track.stop());
          return;
        }

        streamRef.current = stream;
        if (videoRef.current) {
          videoRef.current.srcObject = stream;
          await videoRef.current.play().catch(() => {
            // Safari iOS bisa memicu play otomatis via autoPlay
          });
        }

        if (typeof navigator.mediaDevices.enumerateDevices === "function") {
          const devices = await navigator.mediaDevices.enumerateDevices();
          if (!cancelled) {
            const videoInputs = devices.filter((d) => d.kind === "videoinput");
            setHasMultipleCameras(videoInputs.length > 1);
          }
        }
      } catch (err) {
        if (!cancelled) {
          setCameraError(mapCameraError(err));
        }
      } finally {
        if (!cancelled) {
          setIsStarting(false);
        }
      }
    };

    void startCamera();

    const handleVisibilityChange = () => {
      if (document.hidden) {
        stopStream();
        onOpenChange(false);
      }
    };
    document.addEventListener("visibilitychange", handleVisibilityChange);

    return () => {
      cancelled = true;
      document.removeEventListener("visibilitychange", handleVisibilityChange);
      stopStream();
    };
  }, [open, captured, facingMode, retryTick, stopStream, onOpenChange]);

  useEffect(() => {
    if (!open) {
      queueMicrotask(() => {
        clearCaptured();
      });
      stopStream();
    }
  }, [open, clearCaptured, stopStream]);

  const handleClose = () => {
    stopStream();
    clearCaptured();
    onOpenChange(false);
  };

  const handleTakePhoto = async () => {
    const video = videoRef.current;
    if (!video || isCapturing || isStarting) return;
    setIsCapturing(true);
    try {
      const frame = await captureVideoFrame(video);
      stopStream();
      setCaptured(frame);
    } catch {
      setCameraError({
        message: "Gagal mengambil foto. Silakan coba lagi.",
        canRetry: true,
      });
    } finally {
      setIsCapturing(false);
    }
  };

  const handleUsePhoto = () => {
    if (!captured) return;
    const { bytes, mimeType, previewUrl } = captured;
    setCaptured(null);
    stopStream();
    onOpenChange(false);
    onCapture(bytes, mimeType, previewUrl);
  };

  return (
    <Dialog
      open={open}
      onOpenChange={(next) => {
        if (!next) {
          handleClose();
        } else {
          onOpenChange(true);
        }
      }}
    >
      <DialogContent
        showCloseButton={false}
        className="flex h-dvh w-screen max-w-none flex-col gap-0 overflow-hidden rounded-none border-0 bg-black p-0 text-white sm:h-[min(90dvh,720px)] sm:w-[calc(100%-2rem)] sm:max-w-lg sm:rounded-2xl sm:border sm:border-white/15"
      >
        <DialogTitle className="sr-only">
          Kamera Foto Bukti Transfer QRIS
        </DialogTitle>
        <DialogDescription className="sr-only">
          Arahkan kamera ke layar bukti transfer pelanggan lalu tekan tombol rana.
        </DialogDescription>

        {/* Top bar */}
        <div className="absolute inset-x-0 top-0 z-20 flex items-center justify-between gap-2 bg-gradient-to-b from-black/75 to-transparent px-4 pb-6 pt-[calc(0.75rem+env(safe-area-inset-top))]">
          <Button
            type="button"
            variant="ghost"
            size="icon"
            aria-label="Tutup kamera"
            onClick={handleClose}
            className="size-11 rounded-full bg-black/50 text-white hover:bg-black/70 hover:text-white"
          >
            <X className="size-5" />
          </Button>

          <p className="flex-1 text-center text-xs font-medium leading-snug text-white/95 drop-shadow">
            Pastikan nominal, tanggal, dan status BERHASIL terlihat jelas.
          </p>

          {hasMultipleCameras && !captured ? (
            <Button
              type="button"
              variant="ghost"
              size="icon"
              aria-label="Ganti kamera"
              onClick={() =>
                setFacingMode((m) =>
                  m === "environment" ? "user" : "environment",
                )
              }
              className="size-11 rounded-full bg-black/50 text-white hover:bg-black/70 hover:text-white"
            >
              <SwitchCamera className="size-5" />
            </Button>
          ) : (
            <div className="size-11 shrink-0" aria-hidden="true" />
          )}
        </div>

        {/* Camera viewport / captured preview */}
        <div className="relative flex flex-1 items-center justify-center overflow-hidden bg-black">
          {cameraError ? (
            <div className="mx-6 max-w-sm space-y-4 rounded-xl border border-white/15 bg-zinc-900/95 p-5 text-center">
              <p className="text-sm text-white/90">{cameraError.message}</p>
              <div className="flex flex-wrap justify-center gap-2">
                {cameraError.canRetry && (
                  <Button
                    type="button"
                    size="sm"
                    onClick={() => setRetryTick((n) => n + 1)}
                    className="h-11 px-4"
                  >
                    <RefreshCw className="size-4" />
                    Coba lagi
                  </Button>
                )}
                {onUseFallbackCapture && (
                  <Button
                    type="button"
                    size="sm"
                    variant="secondary"
                    onClick={() => {
                      handleClose();
                      onUseFallbackCapture();
                    }}
                    className="h-11 px-4"
                  >
                    <Camera className="size-4" />
                    Buka Kamera Perangkat
                  </Button>
                )}
              </div>
            </div>
          ) : captured ? (
            <img
              src={captured.previewUrl}
              alt="Hasil foto bukti transfer"
              className="h-full w-full object-contain"
            />
          ) : (
            <video
              ref={videoRef}
              autoPlay
              playsInline
              muted
              className="h-full w-full object-cover"
            />
          )}
        </div>

        {/* Bottom controls */}
        {!cameraError && (
          <div className="absolute inset-x-0 bottom-0 z-20 flex items-center justify-center gap-3 bg-gradient-to-t from-black/80 to-transparent px-4 pt-6 pb-[calc(1rem+env(safe-area-inset-bottom))]">
            {captured ? (
              <div className="grid w-full max-w-sm grid-cols-2 gap-3">
                <Button
                  type="button"
                  variant="outline"
                  onClick={() => {
                    clearCaptured();
                    setRetryTick((n) => n + 1);
                  }}
                  className="h-11 border-white/30 bg-black/50 text-white hover:bg-black/70 hover:text-white"
                >
                  Ulangi
                </Button>
                <Button
                  type="button"
                  onClick={handleUsePhoto}
                  className="h-11"
                >
                  Pakai foto ini
                </Button>
              </div>
            ) : (
              <button
                type="button"
                aria-label="Ambil foto"
                disabled={isStarting || isCapturing}
                onClick={() => {
                  void handleTakePhoto();
                }}
                className="flex size-16 items-center justify-center rounded-full border-4 border-white bg-white/20 transition-transform active:scale-95 disabled:opacity-50 motion-reduce:transition-none"
              >
                <span className="size-12 rounded-full bg-white" />
              </button>
            )}
          </div>
        )}
      </DialogContent>
    </Dialog>
  );
}
