import { useEffect, useRef, useState } from "react";
import { AlertTriangle, CheckCircle2 } from "lucide-react";

import { Money } from "@/components/atoms/Money";
import { Alert, AlertDescription } from "@/components/ui/alert";
import { Button } from "@/components/ui/button";
import { Checkbox } from "@/components/ui/checkbox";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { Label } from "@/components/ui/label";

/** Flag untuk mengaktifkan/mematikan checkbox konfirmasi dana masuk pada QRIS. */
export const REQUIRE_QRIS_CHECKBOX = true;

export type PaymentFinalConfirmModalProps = {
  open: boolean;
  method: "cash" | "qris";
  total: number;
  received?: number;
  change?: number;
  printReceipt: boolean;
  qrisAutoPaid?: boolean;
  loading: boolean;
  onBack: () => void;
  onConfirm: () => void;
};

export function PaymentFinalConfirmModal({
  open,
  method,
  total,
  received = 0,
  change = 0,
  printReceipt,
  qrisAutoPaid = false,
  loading,
  onBack,
  onConfirm,
}: PaymentFinalConfirmModalProps) {
  const [qrisChecked, setQrisChecked] = useState(false);
  const backButtonRef = useRef<HTMLButtonElement | null>(null);

  useEffect(() => {
    if (!open) return;

    const resetFrame = requestAnimationFrame(() => {
      setQrisChecked(false);
      backButtonRef.current?.focus();
    });

    return () => {
      cancelAnimationFrame(resetFrame);
    };
  }, [open]);

  const needsQrisCheckbox =
    method === "qris" && REQUIRE_QRIS_CHECKBOX && !qrisAutoPaid;
  const confirmDisabled = loading || (needsQrisCheckbox && !qrisChecked);

  const title =
    method === "cash"
      ? "Selesaikan Pembayaran?"
      : qrisAutoPaid
        ? "Pembayaran terdeteksi masuk"
        : "Pembayaran QRIS Sudah Masuk?";

  return (
    <Dialog
      open={open}
      onOpenChange={(next, details) => {
        // Klik overlay luar tidak boleh menutup modal kedua; hanya Esc yang kembali.
        if (!next && !loading && details.reason === "escape-key") {
          onBack();
        }
      }}
    >
      <DialogContent
        showCloseButton={false}
        initialFocus={backButtonRef}
        onKeyDown={(e) => {
          // Enter tidak boleh memicu konfirmasi final secara tidak sengaja.
          if (e.key === "Enter") {
            e.preventDefault();
            e.stopPropagation();
          }
        }}
        className="z-[60] sm:max-w-sm"
      >
        <DialogHeader>
          <DialogTitle className="flex items-center gap-2">
            {method === "qris" && qrisAutoPaid ? (
              <CheckCircle2 className="size-5 text-primary" aria-hidden="true" />
            ) : null}
            <span>{title}</span>
          </DialogTitle>
          <DialogDescription className="sr-only">
            Konfirmasi akhir sebelum transaksi disimpan.
          </DialogDescription>
        </DialogHeader>

        {method === "qris" && !qrisAutoPaid && (
          <Alert className="border-amber-500/40 bg-amber-500/10 text-amber-900 dark:text-amber-200">
            <AlertTriangle className="size-4" aria-hidden="true" />
            <AlertDescription className="text-xs">
              Pastikan dana sudah masuk di aplikasi/mutasi sebelum melanjutkan.
              Transaksi tidak bisa dibatalkan setelah diselesaikan.
            </AlertDescription>
          </Alert>
        )}

        <div className="space-y-3 rounded-lg border bg-muted/40 p-4">
          {method === "cash" ? (
            <>
              <div className="flex items-center justify-between text-sm">
                <span className="text-muted-foreground">Total Belanja</span>
                <span className="font-semibold tabular-nums">
                  <Money value={total} />
                </span>
              </div>
              <div className="flex items-center justify-between text-sm">
                <span className="text-muted-foreground">Uang diterima</span>
                <span className="font-semibold tabular-nums">
                  <Money value={received} />
                </span>
              </div>
              <div className="flex items-center justify-between border-t pt-2.5">
                <span className="text-sm font-medium">Kembalian</span>
                <span className="text-2xl font-bold text-primary tabular-nums">
                  <Money value={change} />
                </span>
              </div>
            </>
          ) : (
            <>
              <div className="flex items-center justify-between text-sm">
                <span className="text-muted-foreground">Metode</span>
                <span className="font-semibold">QRIS</span>
              </div>
              <div className="flex items-center justify-between border-t pt-2.5">
                <span className="text-sm font-medium">Total Belanja</span>
                <span className="text-2xl font-bold text-primary tabular-nums">
                  <Money value={total} />
                </span>
              </div>
            </>
          )}

          <div className="flex items-center justify-between border-t pt-2.5 text-sm">
            <span className="text-muted-foreground">Cetak struk</span>
            <span className="font-semibold">
              {printReceipt ? "Ya" : "Tidak"}
            </span>
          </div>
        </div>

        {needsQrisCheckbox && (
          <div className="flex items-start gap-2.5 rounded-md border bg-background px-3 py-2.5">
            <Checkbox
              id="qris-final-confirm-check"
              checked={qrisChecked}
              disabled={loading}
              onCheckedChange={(checked) => setQrisChecked(checked === true)}
              className="mt-0.5"
            />
            <Label
              htmlFor="qris-final-confirm-check"
              className="cursor-pointer text-xs leading-snug font-medium"
            >
              Saya sudah memastikan dana masuk
            </Label>
          </div>
        )}

        <DialogFooter className="flex-row items-center justify-between gap-3 sm:justify-between">
          <Button
            ref={backButtonRef}
            type="button"
            variant="outline"
            autoFocus
            disabled={loading}
            onClick={onBack}
            className="flex-1"
          >
            Periksa Lagi
          </Button>
          <Button
            type="button"
            disabled={confirmDisabled}
            loading={loading}
            onClick={() => {
              if (!confirmDisabled) {
                onConfirm();
              }
            }}
            className="flex-1"
          >
            {loading ? "Memproses..." : "Ya, Selesaikan"}
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}
