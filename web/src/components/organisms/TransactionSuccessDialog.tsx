import { useEffect, useRef, useState } from "react";
import { Check, Copy, Printer, X } from "lucide-react";

import {
  Accordion,
  AccordionContent,
  AccordionItem,
  AccordionTrigger,
} from "@/components/ui/accordion";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogTitle,
} from "@/components/ui/dialog";
import { formatRupiah } from "@/lib/format";
import {
  formatTransactionWibDateTime,
  type TransactionSuccessData,
} from "@/lib/transactionSuccess";

type TransactionSuccessDialogProps = {
  open: boolean;
  data: TransactionSuccessData | null;
  canPrint: boolean;
  onPrint: () => void;
  onClose: () => void;
};

const ROLE_LABEL: Record<TransactionSuccessData["cashierRole"], string> = {
  owner: "Owner",
  cashier: "Kasir",
};

async function copyText(text: string): Promise<boolean> {
  if (typeof navigator !== "undefined" && navigator.clipboard?.writeText) {
    try {
      await navigator.clipboard.writeText(text);
      return true;
    } catch {
      // Fallback di bawah untuk konteks non-HTTPS
    }
  }
  if (typeof document === "undefined") return false;
  try {
    const textarea = document.createElement("textarea");
    textarea.value = text;
    textarea.setAttribute("readonly", "");
    textarea.style.position = "fixed";
    textarea.style.opacity = "0";
    document.body.appendChild(textarea);
    textarea.select();
    const ok = document.execCommand("copy");
    document.body.removeChild(textarea);
    return ok;
  } catch {
    return false;
  }
}

export function TransactionSuccessDialog({
  open,
  data,
  canPrint,
  onPrint,
  onClose,
}: TransactionSuccessDialogProps) {
  const [accordionValue, setAccordionValue] = useState<string[]>([]);
  const [copied, setCopied] = useState(false);
  const copyTimerRef = useRef<number | null>(null);
  const newTransactionBtnRef = useRef<HTMLButtonElement | null>(null);

  useEffect(() => {
    return () => {
      if (copyTimerRef.current !== null) {
        window.clearTimeout(copyTimerRef.current);
      }
    };
  }, []);

  if (!data) return null;

  const isCash = data.paymentMethod === "cash";
  const hasCashSummary =
    isCash &&
    typeof data.cashReceived === "number" &&
    typeof data.change === "number";

  const closeAndReset = () => {
    setAccordionValue([]);
    setCopied(false);
    if (copyTimerRef.current !== null) {
      window.clearTimeout(copyTimerRef.current);
      copyTimerRef.current = null;
    }
    onClose();
  };

  const handleOpenChange = (
    nextOpen: boolean,
    eventDetails?: { reason?: string },
  ) => {
    if (!nextOpen) {
      // Klik di luar popup tidak menutup konfirmasi kasir; gunakan tombol Tutup, Transaksi Baru, atau Esc.
      if (eventDetails?.reason === "outside-press") {
        return;
      }
      closeAndReset();
    }
  };

  const handleCopyReceiptNo = async () => {
    const ok = await copyText(data.receiptNo);
    if (!ok) return;
    setCopied(true);
    if (copyTimerRef.current !== null) {
      window.clearTimeout(copyTimerRef.current);
    }
    copyTimerRef.current = window.setTimeout(() => {
      setCopied(false);
      copyTimerRef.current = null;
    }, 2000);
  };

  return (
    <Dialog
      open={open}
      disablePointerDismissal
      onOpenChange={handleOpenChange}
    >
      <DialogContent
        showCloseButton={false}
        initialFocus={newTransactionBtnRef}
        className="flex max-h-[90dvh] w-[calc(100%-1.5rem)] max-w-md flex-col gap-0 overflow-hidden rounded-[var(--radius-lg)] border border-border bg-card p-0 text-card-foreground shadow-lg duration-150 motion-reduce:animate-none motion-reduce:transition-none sm:max-w-md"
      >
        <DialogTitle className="sr-only">Transaksi berhasil</DialogTitle>
        <DialogDescription className="sr-only">
          Konfirmasi kasir untuk transaksi {data.receiptNo} sebesar{" "}
          {formatRupiah(data.total)}.
        </DialogDescription>
        <div role="status" aria-live="polite" className="sr-only">
          Transaksi berhasil, total {formatRupiah(data.total)}
        </div>

        {/* Konten utama dengan scroll internal */}
        <div className="min-h-0 flex-1 overflow-y-auto overflow-x-hidden px-5 pt-4 pb-5 [scrollbar-width:thin]">
          {/* Baris atas: badge Lunas + tombol tutup (X) + waktu */}
          <div className="flex items-center justify-between gap-3">
            <Badge
              variant="success"
              className="h-7 gap-1.5 px-2.5 text-xs font-semibold [&>svg]:size-4!"
            >
              <svg
                viewBox="0 0 16 16"
                fill="none"
                aria-hidden="true"
                className="size-4 shrink-0"
              >
                <path
                  d="M3.25 8.5L6.5 11.75L12.75 4.75"
                  stroke="currentColor"
                  strokeWidth="2.2"
                  strokeLinecap="round"
                  strokeLinejoin="round"
                  strokeDasharray="20"
                  className="animate-check-draw motion-reduce:animate-none"
                />
              </svg>
              <span>Lunas</span>
            </Badge>

            <Button
              type="button"
              variant="ghost"
              size="icon-lg"
              aria-label="Tutup"
              onClick={closeAndReset}
              className="-mr-2 text-muted-foreground hover:text-foreground"
            >
              <X className="size-4" aria-hidden="true" />
              <span className="sr-only">Tutup</span>
            </Button>
          </div>

          <p className="mt-1 text-xs text-muted-foreground">
            {formatTransactionWibDateTime(data.createdAt)}
          </p>

          {/* Blok total */}
          <div className="mt-4 text-left">
            <p className="text-xs font-medium text-muted-foreground">
              Total dibayar
            </p>
            <p className="mt-1 text-4xl leading-tight font-bold tracking-tight text-primary tabular-nums">
              {formatRupiah(data.total)}
            </p>

            {hasCashSummary && (
              <div className="mt-3 space-y-1 text-xs tabular-nums">
                <div className="flex items-center justify-between gap-3 text-muted-foreground">
                  <span>Uang diterima</span>
                  <span className="font-medium text-foreground">
                    {formatRupiah(data.cashReceived!)}
                  </span>
                </div>
                <div className="flex items-center justify-between gap-3 text-sm font-semibold text-foreground">
                  <span>Kembalian</span>
                  <span className="font-bold text-foreground">
                    {formatRupiah(data.change!)}
                  </span>
                </div>
              </div>
            )}
          </div>

          {/* Ringkasan 2 kolom label-nilai */}
          <dl className="mt-5 divide-y divide-dashed divide-border border-y border-dashed border-border text-xs">
            <div className="grid grid-cols-[auto_minmax(0,1fr)] items-center gap-x-3 py-2.5">
              <dt className="text-muted-foreground">No. Transaksi</dt>
              <dd className="flex min-w-0 items-center justify-end gap-1.5">
                <span className="truncate font-mono text-xs font-semibold text-foreground">
                  {data.receiptNo}
                </span>
                <button
                  type="button"
                  aria-label={
                    copied ? "Nomor transaksi tersalin" : "Salin nomor transaksi"
                  }
                  onClick={() => {
                    void handleCopyReceiptNo();
                  }}
                  className="inline-flex min-h-7 shrink-0 items-center gap-1 rounded-[var(--radius-sm)] border border-border bg-surface-muted px-2 text-[11px] font-medium text-foreground transition-colors hover:bg-muted focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
                >
                  {copied ? (
                    <>
                      <Check
                        className="size-3 text-primary"
                        aria-hidden="true"
                      />
                      <span className="text-primary">Tersalin</span>
                    </>
                  ) : (
                    <>
                      <Copy
                        className="size-3 text-muted-foreground"
                        aria-hidden="true"
                      />
                      <span>Salin</span>
                    </>
                  )}
                </button>
              </dd>
            </div>

            <div className="grid grid-cols-[auto_minmax(0,1fr)] items-center gap-x-3 py-2.5">
              <dt className="text-muted-foreground">Kasir</dt>
              <dd className="flex min-w-0 items-center justify-end gap-1.5">
                <span className="truncate font-semibold text-foreground">
                  {data.cashierName}
                </span>
                <Badge variant="neutral" className="h-5 px-2 text-[11px]">
                  {ROLE_LABEL[data.cashierRole]}
                </Badge>
              </dd>
            </div>

            <div className="grid grid-cols-[auto_minmax(0,1fr)] items-center gap-x-3 py-2.5">
              <dt className="text-muted-foreground">Metode bayar</dt>
              <dd className="text-right font-semibold text-foreground">
                {isCash ? "Tunai (Cash)" : "QRIS"}
              </dd>
            </div>

            <div className="grid grid-cols-[auto_minmax(0,1fr)] items-center gap-x-3 py-2.5">
              <dt className="text-muted-foreground">Jenis transaksi</dt>
              <dd className="text-right font-medium text-foreground">
                {data.transactionType}
              </dd>
            </div>
          </dl>

          {/* Rincian item (Accordion shadcn, default tertutup) */}
          <Accordion
            key={data.receiptNo}
            value={accordionValue}
            onValueChange={setAccordionValue}
            className="mt-2"
          >
            <AccordionItem value="items" className="border-b-0">
              <AccordionTrigger>
                Rincian item ({data.items.length})
              </AccordionTrigger>
              <AccordionContent>
                <div className="space-y-3 border-t border-dashed border-border pt-3">
                  <div className="space-y-2">
                    {data.items.map((item, idx) => (
                      <div
                        key={`${item.name}-${idx}`}
                        className="flex items-start justify-between gap-3"
                      >
                        <div className="min-w-0 flex-1">
                          <p className="truncate font-medium text-foreground">
                            {item.name}
                          </p>
                          <p className="text-[11px] text-muted-foreground tabular-nums">
                            {item.qty} x {formatRupiah(item.price)}
                          </p>
                        </div>
                        <span className="shrink-0 font-medium text-foreground tabular-nums">
                          {formatRupiah(item.subtotal)}
                        </span>
                      </div>
                    ))}
                  </div>

                  <div className="space-y-1.5 border-t border-dashed border-border pt-2.5 tabular-nums">
                    <div className="flex items-center justify-between text-muted-foreground">
                      <span>Subtotal</span>
                      <span>{formatRupiah(data.subtotal)}</span>
                    </div>
                    {data.discountAmount > 0 && (
                      <div className="flex items-center justify-between text-primary">
                        <span className="truncate pr-2">
                          Diskon
                          {data.discountName ? ` (${data.discountName})` : ""}
                        </span>
                        <span className="shrink-0 font-medium">
                          -{formatRupiah(data.discountAmount)}
                        </span>
                      </div>
                    )}
                    <div className="flex items-center justify-between pt-1 text-sm font-bold text-foreground">
                      <span>Total</span>
                      <span>{formatRupiah(data.total)}</span>
                    </div>
                  </div>
                </div>
              </AccordionContent>
            </AccordionItem>
          </Accordion>
        </div>

        {/* Footer aksi menempel di bawah */}
        <div className="flex shrink-0 flex-col-reverse gap-2 border-t border-border bg-card p-4 sm:flex-row">
          <Button
            type="button"
            variant="outline"
            disabled={!canPrint}
            onClick={onPrint}
            className="h-11 w-full sm:flex-1"
          >
            <Printer className="size-4" aria-hidden="true" />
            Cetak Struk
          </Button>
          <Button
            ref={newTransactionBtnRef}
            type="button"
            onClick={closeAndReset}
            className="h-11 w-full sm:flex-1"
          >
            Transaksi Baru
          </Button>
        </div>
      </DialogContent>
    </Dialog>
  );
}
