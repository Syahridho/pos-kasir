import { useEffect, useRef } from "react";
import { createPortal } from "react-dom";
import { X } from "lucide-react";
import { QRCodeSVG } from "qrcode.react";

import { Money } from "@/components/atoms/Money";
import { Button } from "@/components/ui/button";

type QrisFullscreenProps = {
  open: boolean;
  payload: string;
  merchantName: string;
  amount: number;
  onClose: () => void;
};

type WakeLockSentinelLike = {
  release: () => Promise<void>;
};

type NavigatorWithWakeLock = Navigator & {
  wakeLock?: {
    request: (type: "screen") => Promise<WakeLockSentinelLike>;
  };
};

export function QrisFullscreen({
  open,
  payload,
  merchantName,
  amount,
  onClose,
}: QrisFullscreenProps) {
  const closeButtonRef = useRef<HTMLButtonElement | null>(null);
  const onCloseRef = useRef(onClose);

  useEffect(() => {
    onCloseRef.current = onClose;
  });

  // Fokus ke tombol tutup, tangani Esc + focus trap, dan kembalikan fokus saat tutup.
  useEffect(() => {
    if (!open) return;

    const previousFocus =
      document.activeElement instanceof HTMLElement
        ? document.activeElement
        : null;
    closeButtonRef.current?.focus();

    const handleKeyDown = (e: KeyboardEvent) => {
      if (e.key === "Escape") {
        e.preventDefault();
        e.stopPropagation();
        onCloseRef.current();
        return;
      }
      if (e.key === "Tab") {
        e.preventDefault();
        closeButtonRef.current?.focus();
      }
    };

    window.addEventListener("keydown", handleKeyDown, { capture: true });
    return () => {
      window.removeEventListener("keydown", handleKeyDown, { capture: true });
      previousFocus?.focus();
    };
  }, [open]);

  // Cegah layar mati saat pelanggan memindai QR melalui Screen Wake Lock API.
  useEffect(() => {
    if (!open) return;

    let cancelled = false;
    let sentinel: WakeLockSentinelLike | null = null;

    try {
      const nav = navigator as NavigatorWithWakeLock;
      if (nav.wakeLock?.request) {
        nav.wakeLock
          .request("screen")
          .then((s) => {
            if (cancelled) {
              void s.release().catch(() => {});
            } else {
              sentinel = s;
            }
          })
          .catch(() => {});
      }
    } catch {
      // Abaikan bila browser tidak mendukung Wake Lock API.
    }

    return () => {
      cancelled = true;
      if (sentinel) {
        void sentinel.release().catch(() => {});
      }
    };
  }, [open]);

  if (!open || !payload.trim()) {
    return null;
  }

  return createPortal(
    <div
      role="dialog"
      aria-modal="true"
      aria-label="Tampilan penuh QRIS"
      onPointerDown={(e) => e.stopPropagation()}
      onClick={(e) => {
        e.stopPropagation();
        onClose();
      }}
      className="fixed inset-0 z-[100] flex items-center justify-center bg-black/60 p-4 backdrop-blur-sm"
    >
      <div
        onClick={(e) => e.stopPropagation()}
        className="relative flex w-full max-w-[min(90vw,560px)] flex-col items-center justify-center gap-4 rounded-2xl border border-neutral-200 bg-white p-6 text-center text-neutral-950 shadow-xl"
      >
        <Button
          ref={closeButtonRef}
          type="button"
          variant="outline"
          size="icon"
          aria-label="Tutup layar penuh"
          onClick={(e) => {
            e.stopPropagation();
            onClose();
          }}
          className="absolute right-3 top-3 size-9 rounded-full border-neutral-200 bg-white text-neutral-700 hover:bg-neutral-100 hover:text-neutral-950"
        >
          <X className="size-4" aria-hidden="true" />
        </Button>

        {merchantName ? (
          <p className="max-w-full px-8 text-center text-sm font-medium text-neutral-600">
            {merchantName}
          </p>
        ) : null}

        <div
          className="flex aspect-square items-center justify-center rounded-xl border border-neutral-200 bg-white p-4"
          style={{
            width: "min(80vw, 65dvh, 480px)",
          }}
        >
          <QRCodeSVG
            value={payload}
            size={512}
            className="aspect-square h-full w-full object-contain [image-rendering:pixelated]"
          />
        </div>

        <p className="text-center text-3xl font-bold tabular-nums tracking-tight text-neutral-950">
          <Money value={amount} />
        </p>
      </div>
    </div>,
    document.body,
  );
}
