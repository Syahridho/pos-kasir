import { useCallback, useEffect, useRef, useState } from "react";
import { Banknote, QrCode } from "lucide-react";

import { Money } from "@/components/atoms/Money";
import { ReceiptPreview } from "@/components/molecules/ReceiptPreview";
import { CashPayment } from "@/components/organisms/CashPayment";
import { PaymentFinalConfirmModal } from "@/components/organisms/PaymentFinalConfirmModal";
import {
  PrintReceiptSection,
  type PrintReceiptProps,
} from "@/components/organisms/PrintReceiptSection";
import {
  QrisPayment,
  type QrisLoadStatus,
} from "@/components/organisms/QrisPayment";
import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { Separator } from "@/components/ui/separator";
import type { DynamicQrisSession } from "@/hooks/useCheckout";
import { errorText } from "@/lib/pos";
import type { ReceiptData } from "@/lib/receiptEscPos";

type PaymentStep = "choose" | "cash" | "qris";

type PaymentMethodDialogProps = {
  open: boolean;
  isOwner: boolean;
  isOffline?: boolean;
  total: number;
  cash: string;
  change: number;
  canPayCash: boolean;
  isSubmitting: boolean;
  printProps: Omit<PrintReceiptProps, "disabled" | "onPreview">;
  buildPreviewReceipt: (method: "cash" | "qris") => ReceiptData;
  onOpenChange: (open: boolean) => void;
  onCashChange: (value: string) => void;
  onSetCash: (value: string) => void;
  onConfirmCash: () => void;
  onCreateQris: (signal?: AbortSignal) => Promise<DynamicQrisSession>;
  onConfirmQris: (transactionId: string) => void;
  onResetCash: () => void;
};

const stepTitles: Record<PaymentStep, string> = {
  choose: "Pilih Metode Pembayaran",
  cash: "Pembayaran Tunai (Cash)",
  qris: "Pembayaran QRIS",
};

function friendlyQrisError(err: unknown, isOwner: boolean): string {
  const raw = errorText(err).toLowerCase();
  if (raw.includes("belum dikonfigurasi") || raw.includes("tidak valid")) {
    return isOwner
      ? "QRIS toko belum diatur. Unggah QRIS di Pengaturan Struk & QRIS."
      : "Hubungi pemilik toko untuk mengatur QRIS.";
  }
  return "Gagal terhubung ke server.";
}

export function PaymentMethodDialog({
  open,
  isOwner,
  isOffline = false,
  total,
  cash,
  change,
  canPayCash,
  isSubmitting,
  printProps,
  buildPreviewReceipt,
  onOpenChange,
  onCashChange,
  onSetCash,
  onConfirmCash,
  onCreateQris,
  onConfirmQris,
  onResetCash,
}: PaymentMethodDialogProps) {
  const [step, setStep] = useState<PaymentStep>("choose");
  const [, setMethod] = useState<"cash" | "qris" | null>(null);
  const [previewOpen, setPreviewOpen] = useState(false);
  const [qrisFullscreenOpen, setQrisFullscreenOpen] = useState(false);
  const [finalConfirmOpen, setFinalConfirmOpen] = useState(false);

  const [qrisSession, setQrisSession] = useState<DynamicQrisSession | null>(null);
  const [qrisStatus, setQrisStatus] = useState<QrisLoadStatus>("loading");
  const [qrisError, setQrisError] = useState<string | null>(null);
  const [qrisRetryTick, setQrisRetryTick] = useState(0);

  const abortRef = useRef<AbortController | null>(null);
  const createQrisRef = useRef(onCreateQris);
  const checkPrinterRef = useRef(printProps.onCheckPrinter);
  const resetCashRef = useRef(onResetCash);

  useEffect(() => {
    createQrisRef.current = onCreateQris;
    checkPrinterRef.current = printProps.onCheckPrinter;
    resetCashRef.current = onResetCash;
  });

  const resetPayment = useCallback(() => {
    abortRef.current?.abort();
    abortRef.current = null;
    setStep("choose");
    setMethod(null);
    setPreviewOpen(false);
    setQrisFullscreenOpen(false);
    setFinalConfirmOpen(false);
    setQrisSession(null);
    setQrisStatus("loading");
    setQrisError(null);
    setQrisRetryTick(0);
    resetCashRef.current();
  }, []);

  useEffect(() => {
    if (open) {
      void checkPrinterRef.current();
      return;
    }
    abortRef.current?.abort();
    const frameId = requestAnimationFrame(resetPayment);
    return () => cancelAnimationFrame(frameId);
  }, [open, resetPayment]);

  useEffect(() => {
    if (!open || step !== "qris") {
      abortRef.current?.abort();
      abortRef.current = null;
      return;
    }

    let cancelled = false;
    const controller = new AbortController();
    abortRef.current?.abort();
    abortRef.current = controller;

    setQrisStatus("loading");
    setQrisError(null);
    setQrisSession(null);

    createQrisRef
      .current(controller.signal)
      .then((session) => {
        if (cancelled) return;
        if (!session.dynamicPayload?.trim()) {
          setQrisStatus("error");
          setQrisError("Payload QRIS tidak valid.");
          return;
        }
        setQrisSession(session);
        setQrisStatus("ready");
      })
      .catch((e) => {
        if (cancelled || controller.signal.aborted) return;
        setQrisSession(null);
        setQrisStatus("error");
        setQrisError(friendlyQrisError(e, isOwner));
      });

    return () => {
      cancelled = true;
      controller.abort();
    };
  }, [open, step, total, isOwner, qrisRetryTick]);

  const handleRetryQris = useCallback(() => {
    setQrisRetryTick((n) => n + 1);
  }, []);

  const handleOpenChange = (next: boolean) => {
    if (!next && (qrisFullscreenOpen || finalConfirmOpen)) {
      return;
    }
    if (!next && !isSubmitting) {
      resetPayment();
    }
    if (!isSubmitting) {
      onOpenChange(next);
    }
  };

  const printSection = (
    <PrintReceiptSection
      {...printProps}
      disabled={isSubmitting}
      onPreview={() => setPreviewOpen(true)}
    />
  );

  return (
    <>
      <Dialog open={open} onOpenChange={handleOpenChange}>
        <DialogContent className="sm:max-w-md">
          <DialogHeader>
            <DialogTitle>{stepTitles[step]}</DialogTitle>
            {step === "choose" ? (
              <DialogDescription>
                Pilih metode pembayaran untuk melanjutkan transaksi.
              </DialogDescription>
            ) : null}
          </DialogHeader>

          {step === "choose" && (
            <div className="space-y-4">
              <div className="flex items-center justify-between rounded-md bg-muted px-4 py-3">
                <span className="text-sm text-muted-foreground">
                  Total Belanja
                </span>
                <span className="text-lg font-bold">
                  <Money value={total} />
                </span>
              </div>

              <Separator />

              <div className="grid grid-cols-2 gap-3">
                <button
                  type="button"
                  onClick={() => {
                    setMethod("cash");
                    setStep("cash");
                  }}
                  className="flex flex-col items-center justify-center gap-2 rounded-lg border bg-background p-5 text-center transition hover:border-primary hover:bg-muted/40 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
                >
                  <Banknote className="size-8 text-primary" />
                  <span className="text-sm font-semibold">Cash</span>
                  <span className="text-xs text-muted-foreground">
                    Bayar tunai
                  </span>
                </button>

                <button
                  type="button"
                  disabled={isOffline}
                  title={isOffline ? "Butuh internet" : undefined}
                  onClick={() => {
                    setMethod("qris");
                    setStep("qris");
                  }}
                  className="flex flex-col items-center justify-center gap-2 rounded-lg border bg-background p-5 text-center transition hover:border-primary hover:bg-muted/40 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring disabled:cursor-not-allowed disabled:opacity-50"
                >
                  <QrCode className="size-8 text-primary" />
                  <span className="text-sm font-semibold">QRIS</span>
                  <span className="text-xs text-muted-foreground">
                    {isOffline ? "Butuh internet" : "QRIS Dinamis"}
                  </span>
                </button>
              </div>
            </div>
          )}

          {step === "cash" && (
            <CashPayment
              total={total}
              cash={cash}
              change={change}
              canConfirm={canPayCash}
              isSubmitting={isSubmitting}
              printSection={printSection}
              onCashChange={onCashChange}
              onSetCash={onSetCash}
              onConfirm={() => {
                if (canPayCash && !isSubmitting) {
                  setFinalConfirmOpen(true);
                }
              }}
              onBack={resetPayment}
            />
          )}

          {step === "qris" && (
            <QrisPayment
              amount={qrisSession?.total ?? total}
              status={qrisStatus}
              dynamicPayload={qrisSession?.dynamicPayload ?? null}
              merchantName={qrisSession?.merchantName ?? ""}
              errorMessage={qrisError}
              isSubmitting={isSubmitting}
              printSection={printSection}
              onFullscreenChange={setQrisFullscreenOpen}
              onRetry={handleRetryQris}
              onConfirm={() => {
                if (qrisSession && !isSubmitting) {
                  setFinalConfirmOpen(true);
                }
              }}
              onCancel={resetPayment}
            />
          )}
        </DialogContent>
      </Dialog>

      <PaymentFinalConfirmModal
        open={open && finalConfirmOpen}
        method={step === "qris" ? "qris" : "cash"}
        total={step === "qris" ? (qrisSession?.total ?? total) : total}
        received={Number(cash || 0)}
        change={change}
        printReceipt={printProps.printEnabled}
        loading={isSubmitting}
        onBack={() => setFinalConfirmOpen(false)}
        onConfirm={() => {
          if (step === "qris") {
            if (qrisSession) {
              onConfirmQris(qrisSession.transactionId);
            }
          } else {
            onConfirmCash();
          }
        }}
      />

      <Dialog open={previewOpen} onOpenChange={setPreviewOpen}>
        <DialogContent className="sm:max-w-xs">
          <DialogHeader>
            <DialogTitle>Pratinjau Struk (58mm)</DialogTitle>
          </DialogHeader>
          <ReceiptPreview
            receipt={buildPreviewReceipt(step === "qris" ? "qris" : "cash")}
          />
          <DialogFooter>
            <Button
              type="button"
              variant="outline"
              onClick={() => setPreviewOpen(false)}
            >
              Tutup
            </Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>
    </>
  );
}
