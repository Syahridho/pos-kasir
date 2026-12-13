import { useCallback, useEffect, useRef, useState } from "react";
import { ArrowLeft, Banknote, QrCode, X } from "lucide-react";

import { Money } from "@/components/atoms/Money";
import { ReceiptPreview } from "@/components/molecules/ReceiptPreview";
import { CashPayment } from "@/components/organisms/CashPayment";
import { PaymentFinalConfirmModal } from "@/components/organisms/PaymentFinalConfirmModal";
import { QrisProofUploadSection } from "@/components/organisms/QrisProofUploadSection";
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
  qrisProofEnabled?: boolean;
  onUploadProof?: (params: {
    clientRef: string;
    bytes: Uint8Array;
    mimeType: string;
  }) => Promise<{ proofId: string }>;
  onDeleteProof?: (proofId: string) => Promise<void>;
  buildPreviewReceipt: (method: "cash" | "qris") => ReceiptData;
  onOpenChange: (open: boolean) => void;
  onCashChange: (value: string) => void;
  onSetCash: (value: string) => void;
  onConfirmCash: () => void;
  onCreateQris: (signal?: AbortSignal) => Promise<DynamicQrisSession>;
  onConfirmQris: (transactionId: string, proofId?: string) => void;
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
  qrisProofEnabled = false,
  onUploadProof,
  onDeleteProof,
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

  const [proofId, setProofId] = useState<string | null>(null);
  const [proofUploading, setProofUploading] = useState(false);
  const [proofError, setProofError] = useState<string | null>(null);
  const proofClientRef = useRef<string>(crypto.randomUUID());

  const abortRef = useRef<AbortController | null>(null);
  const closeButtonRef = useRef<HTMLButtonElement | null>(null);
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
    setProofId(null);
    setProofUploading(false);
    setProofError(null);
    proofClientRef.current = crypto.randomUUID();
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

  useEffect(() => {
    if (!open || step !== "qris") return;
    const frame = requestAnimationFrame(() => {
      closeButtonRef.current?.focus();
    });
    return () => cancelAnimationFrame(frame);
  }, [open, step]);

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

  const qrisReady =
    qrisStatus === "ready" &&
    typeof qrisSession?.dynamicPayload === "string" &&
    qrisSession.dynamicPayload.trim().length > 0;

  const qrisCanConfirm =
    qrisReady && !proofUploading && (!qrisProofEnabled || proofId !== null);

  const handleCaptureProofBytes = useCallback(
    async (bytes: Uint8Array, mimeType: string) => {
      if (!onUploadProof) return;
      setProofUploading(true);
      setProofError(null);
      try {
        const res = await onUploadProof({
          clientRef: proofClientRef.current,
          bytes,
          mimeType,
        });
        setProofId(res.proofId);
      } catch (err) {
        setProofError(errorText(err));
      } finally {
        setProofUploading(false);
      }
    },
    [onUploadProof],
  );

  const handleRetakeProofBytes = useCallback(
    async (bytes: Uint8Array, mimeType: string) => {
      if (!onUploadProof) return;
      const previousProofId = proofId;
      const nextClientRef = crypto.randomUUID();
      proofClientRef.current = nextClientRef;
      setProofUploading(true);
      setProofError(null);
      try {
        const res = await onUploadProof({
          clientRef: nextClientRef,
          bytes,
          mimeType,
        });
        setProofId(res.proofId);
        if (previousProofId && previousProofId !== res.proofId && onDeleteProof) {
          void onDeleteProof(previousProofId).catch(() => {
            // Abaikan error hapus bukti pending sebelumnya.
          });
        }
      } catch (err) {
        setProofError(errorText(err));
      } finally {
        setProofUploading(false);
      }
    },
    [onDeleteProof, onUploadProof, proofId],
  );

  const proofSection =
    qrisProofEnabled && onUploadProof ? (
      <QrisProofUploadSection
        disabled={isSubmitting}
        isUploading={proofUploading}
        proofId={proofId}
        error={proofError}
        onCaptureBytes={handleCaptureProofBytes}
        onRetakeBytes={handleRetakeProofBytes}
      />
    ) : undefined;

  return (
    <>
      <Dialog open={open} onOpenChange={handleOpenChange}>
        <DialogContent
          showCloseButton={false}
          className="flex max-h-[90dvh] w-[calc(100%-1.5rem)] max-w-md flex-col gap-0 overflow-hidden p-0"
        >
          <DialogHeader className="shrink-0 border-b px-4 py-3">
            <div className="flex min-w-0 items-center justify-between gap-2">
              <div className="min-w-0 flex-1">
                <DialogTitle className="truncate text-base font-semibold">
                  {stepTitles[step]}
                </DialogTitle>
                {step === "choose" ? (
                  <DialogDescription className="mt-0.5 text-xs">
                    Pilih metode pembayaran untuk melanjutkan transaksi.
                  </DialogDescription>
                ) : null}
              </div>
              <Button
                ref={closeButtonRef}
                type="button"
                variant="outline"
                size="icon-sm"
                aria-label="Tutup"
                disabled={isSubmitting}
                onClick={() => handleOpenChange(false)}
                className="size-9 shrink-0 rounded-[var(--radius-sm)] border-b-2"
              >
                <X className="size-4" />
              </Button>
            </div>
          </DialogHeader>

          <div className="min-h-0 min-w-0 flex-1 space-y-4 overflow-x-hidden overflow-y-auto px-4 py-4 [scrollbar-width:thin]">
            {step === "choose" && (
              <div className="min-w-0 space-y-4">
                <div className="flex min-w-0 items-center justify-between gap-2 rounded-md bg-muted px-4 py-3">
                  <span className="text-sm text-muted-foreground">
                    Total Belanja
                  </span>
                  <span className="text-lg font-bold tabular-nums">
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
                    className="flex min-w-0 flex-col items-center justify-center gap-2 rounded-lg border bg-background p-5 text-center transition hover:border-primary hover:bg-muted/40 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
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
                    className="flex min-w-0 flex-col items-center justify-center gap-2 rounded-lg border bg-background p-5 text-center transition hover:border-primary hover:bg-muted/40 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring disabled:cursor-not-allowed disabled:opacity-50"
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
                hideFooter
                formId="cash-payment-form"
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
                hideFooter
                amount={qrisSession?.total ?? total}
                status={qrisStatus}
                dynamicPayload={qrisSession?.dynamicPayload ?? null}
                merchantName={qrisSession?.merchantName ?? ""}
                errorMessage={qrisError}
                isSubmitting={isSubmitting}
                printSection={printSection}
                proofSection={proofSection}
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
          </div>

          {step === "cash" && (
            <div className="shrink-0 border-t bg-card px-4 py-3">
              <div className="flex flex-col-reverse gap-2 min-[360px]:grid min-[360px]:grid-cols-[auto_1fr]">
                <Button
                  type="button"
                  variant="outline"
                  onClick={resetPayment}
                  disabled={isSubmitting}
                  className="h-11 w-full min-[360px]:w-auto"
                >
                  <ArrowLeft className="size-4 shrink-0" />
                  <span className="truncate">Kembali</span>
                </Button>
                <Button
                  type="submit"
                  form="cash-payment-form"
                  disabled={!canPayCash || isSubmitting}
                  className="h-11 w-full min-w-0"
                >
                  <span className="truncate">
                    {isSubmitting ? "Memproses..." : "Konfirmasi Pembayaran"}
                  </span>
                </Button>
              </div>
            </div>
          )}

          {step === "qris" && (
            <div className="shrink-0 space-y-2 border-t bg-card px-4 py-3">
              {qrisProofEnabled && proofId === null && (
                <p className="text-center text-xs text-muted-foreground">
                  Ambil foto bukti transfer untuk melanjutkan.
                </p>
              )}
              <div className="flex flex-col-reverse gap-2 min-[360px]:grid min-[360px]:grid-cols-[auto_1fr]">
                <Button
                  type="button"
                  variant="outline"
                  onClick={resetPayment}
                  disabled={isSubmitting}
                  className="h-11 w-full min-[360px]:w-auto"
                >
                  <ArrowLeft className="size-4 shrink-0" />
                  <span className="truncate">Kembali</span>
                </Button>
                <Button
                  type="button"
                  onClick={() => {
                    if (qrisSession && !isSubmitting && qrisCanConfirm) {
                      setFinalConfirmOpen(true);
                    }
                  }}
                  disabled={isSubmitting || !qrisCanConfirm}
                  className="h-11 w-full min-w-0"
                >
                  <span className="truncate">
                    {isSubmitting ? "Memproses..." : "Tandai Sudah Dibayar"}
                  </span>
                </Button>
              </div>
            </div>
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
              onConfirmQris(qrisSession.transactionId, proofId ?? undefined);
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
