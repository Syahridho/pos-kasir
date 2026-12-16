import { useState } from "react";
import {
  Banknote,
  Check,
  ChevronDown,
  ChevronUp,
  Printer,
  QrCode,
} from "lucide-react";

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

export function TransactionSuccessDialog({
  open,
  data,
  canPrint,
  onPrint,
  onClose,
}: TransactionSuccessDialogProps) {
  const [detailOpen, setDetailOpen] = useState(false);

  if (!data) return null;

  const isCash = data.paymentMethod === "cash";

  const handleOpenChange = (
    nextOpen: boolean,
    eventDetails?: { reason?: string },
  ) => {
    if (!nextOpen) {
      // Klik di luar popup tidak menutup popup; hanya tombol "Transaksi Baru" atau Esc.
      if (eventDetails?.reason === "outside-press") {
        return;
      }
      setDetailOpen(false);
      onClose();
    }
  };

  return (
    <Dialog
      open={open}
      disablePointerDismissal
      onOpenChange={handleOpenChange}
    >
      <DialogContent
        showCloseButton={false}
        className="flex max-h-[90dvh] w-[calc(100%-1.5rem)] max-w-[420px] flex-col gap-0 overflow-hidden rounded-[var(--radius-xl)] border-2 border-border bg-surface-muted p-0 shadow-xl"
      >
        <DialogDescription className="sr-only">
          Bukti transaksi {data.receiptNo} sebesar {formatRupiah(data.total)}.
        </DialogDescription>

        <div className="min-h-0 flex-1 overflow-y-auto [scrollbar-width:thin]">
          {/* Header hijau primary dengan gelombang halus */}
          <div className="relative overflow-hidden bg-primary px-6 pt-7 pb-14 text-center text-primary-foreground">
            <svg
              aria-hidden="true"
              viewBox="0 0 420 64"
              preserveAspectRatio="none"
              className="pointer-events-none absolute inset-x-0 bottom-0 h-10 w-full opacity-20"
            >
              <path
                d="M0,28 C90,62 180,0 280,32 C345,52 385,22 420,16 L420,64 L0,64 Z"
                fill="currentColor"
              />
            </svg>
            <svg
              aria-hidden="true"
              viewBox="0 0 420 56"
              preserveAspectRatio="none"
              className="pointer-events-none absolute inset-x-0 top-0 h-14 w-full opacity-10"
            >
              <path
                d="M0,0 L420,0 L420,26 C330,54 220,8 120,34 C65,48 25,38 0,28 Z"
                fill="currentColor"
              />
            </svg>

            <div className="relative z-10 flex flex-col items-center">
              <div className="flex size-14 items-center justify-center rounded-full bg-white text-primary ring-8 ring-white/25">
                <Check className="size-7 stroke-[3]" aria-hidden="true" />
              </div>
              <DialogTitle className="mt-4 text-lg font-bold tracking-tight text-primary-foreground">
                Transaksi Berhasil
              </DialogTitle>
              <p className="mt-1 text-xs text-primary-foreground/90">
                {formatTransactionWibDateTime(data.createdAt)}
              </p>
            </div>
          </div>

          {/* Kartu tiket putih yang sedikit menimpa header */}
          <div className="relative z-10 mx-4 -mt-7 mb-5">
            <div className="relative rounded-t-2xl border-x border-t border-border bg-card text-card-foreground shadow-sm">
              {/* Total Transaksi */}
              <div className="px-5 pt-5 pb-4 text-center">
                <p className="text-xs font-medium text-muted-foreground">
                  Total Transaksi
                </p>
                <p className="mt-1 text-2xl font-bold tracking-tight text-primary tabular-nums sm:text-3xl">
                  {formatRupiah(data.total)}
                </p>
              </div>

              {/* Pemisah garis putus-putus dengan lekukan setengah lingkaran kiri-kanan */}
              <div className="relative flex items-center py-2">
                <span
                  aria-hidden="true"
                  className="absolute -left-2.5 size-5 rounded-full border border-border bg-surface-muted"
                />
                <div className="mx-3 w-full border-t border-dashed border-border" />
                <span
                  aria-hidden="true"
                  className="absolute -right-2.5 size-5 rounded-full border border-border bg-surface-muted"
                />
              </div>

              {/* Isi detail ringkas */}
              <div className="space-y-3.5 px-5 pt-2 pb-5 text-sm">
                <div className="flex items-center justify-between gap-3">
                  <span className="text-xs text-muted-foreground">
                    No. Transaksi
                  </span>
                  <span className="truncate font-mono text-xs font-semibold text-foreground">
                    {data.receiptNo}
                  </span>
                </div>

                {/* Kotak berbingkai Kasir + Pembayaran */}
                <div className="rounded-xl border border-border bg-surface-muted/40 p-3">
                  <div className="flex items-center gap-3">
                    <div
                      aria-hidden="true"
                      className="flex size-9 shrink-0 items-center justify-center rounded-full bg-primary/15 text-xs font-bold text-primary"
                    >
                      {data.cashierInitials}
                    </div>
                    <div className="min-w-0 flex-1">
                      <p className="text-[11px] text-muted-foreground">Kasir</p>
                      <div className="flex items-center gap-1.5">
                        <p className="truncate text-sm font-semibold text-foreground">
                          {data.cashierName}
                        </p>
                        <span className="shrink-0 rounded-full bg-muted px-2 py-0.5 text-[10px] font-medium text-muted-foreground">
                          {ROLE_LABEL[data.cashierRole]}
                        </span>
                      </div>
                    </div>
                  </div>

                  <div className="my-3 border-t border-border" />

                  <div className="flex items-center gap-3">
                    <div
                      aria-hidden="true"
                      className="flex size-9 shrink-0 items-center justify-center rounded-full bg-muted text-foreground"
                    >
                      {isCash ? (
                        <Banknote className="size-4" />
                      ) : (
                        <QrCode className="size-4" />
                      )}
                    </div>
                    <div className="min-w-0 flex-1">
                      <p className="text-[11px] text-muted-foreground">
                        Pembayaran
                      </p>
                      <p className="text-sm font-semibold text-foreground">
                        {isCash ? "Tunai (Cash)" : "QRIS"}
                      </p>
                    </div>
                  </div>
                </div>

                <div className="flex items-center justify-between gap-3">
                  <span className="text-xs text-muted-foreground">
                    Jenis Transaksi
                  </span>
                  <span className="text-xs font-medium text-foreground">
                    {data.transactionType}
                  </span>
                </div>

                {/* Tautan Lihat Detail Transaksi */}
                <div className="border-t border-border pt-3">
                  <button
                    type="button"
                    aria-expanded={detailOpen}
                    onClick={() => setDetailOpen((prev) => !prev)}
                    className="flex min-h-10 w-full items-center justify-center gap-1.5 rounded-lg text-xs font-semibold text-primary transition-colors hover:bg-primary/5 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
                  >
                    <span>
                      {detailOpen
                        ? "Sembunyikan Detail Transaksi"
                        : "Lihat Detail Transaksi"}
                    </span>
                    {detailOpen ? (
                      <ChevronUp className="size-4" aria-hidden="true" />
                    ) : (
                      <ChevronDown className="size-4" aria-hidden="true" />
                    )}
                  </button>

                  {detailOpen && (
                    <div className="mt-3 space-y-3 border-t border-dashed border-border pt-3 text-xs">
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

                      <div className="space-y-1.5 border-t border-border pt-2.5 tabular-nums">
                        <div className="flex items-center justify-between text-muted-foreground">
                          <span>Subtotal</span>
                          <span>{formatRupiah(data.subtotal)}</span>
                        </div>
                        {data.discountAmount > 0 && (
                          <div className="flex items-center justify-between text-primary">
                            <span className="truncate pr-2">
                              Diskon
                              {data.discountName
                                ? ` (${data.discountName})`
                                : ""}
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

                        {isCash &&
                          typeof data.cashReceived === "number" &&
                          typeof data.change === "number" && (
                            <div className="space-y-1 border-t border-dashed border-border pt-2 text-muted-foreground">
                              <div className="flex items-center justify-between">
                                <span>Uang diterima</span>
                                <span>{formatRupiah(data.cashReceived)}</span>
                              </div>
                              <div className="flex items-center justify-between font-semibold text-foreground">
                                <span>Kembalian</span>
                                <span>{formatRupiah(data.change)}</span>
                              </div>
                            </div>
                          )}
                      </div>
                    </div>
                  )}
                </div>
              </div>
            </div>

            {/* Tepi bawah bergerigi seperti tiket */}
            <svg
              aria-hidden="true"
              viewBox="0 0 360 12"
              preserveAspectRatio="none"
              className="block h-3 w-full"
            >
              <path
                d="M0,0 L0,6 Q9,12 18,6 Q27,0 36,6 Q45,12 54,6 Q63,0 72,6 Q81,12 90,6 Q99,0 108,6 Q117,12 126,6 Q135,0 144,6 Q153,12 162,6 Q171,0 180,6 Q189,12 198,6 Q207,0 216,6 Q225,12 234,6 Q243,0 252,6 Q261,12 270,6 Q279,0 288,6 Q297,12 306,6 Q315,0 324,6 Q333,12 342,6 Q351,0 360,6 L360,0 Z"
                className="fill-card"
              />
              <path
                d="M0,6 Q9,12 18,6 Q27,0 36,6 Q45,12 54,6 Q63,0 72,6 Q81,12 90,6 Q99,0 108,6 Q117,12 126,6 Q135,0 144,6 Q153,12 162,6 Q171,0 180,6 Q189,12 198,6 Q207,0 216,6 Q225,12 234,6 Q243,0 252,6 Q261,12 270,6 Q279,0 288,6 Q297,12 306,6 Q315,0 324,6 Q333,12 342,6 Q351,0 360,6"
                fill="none"
                className="stroke-border"
                strokeWidth="1.2"
              />
            </svg>
          </div>
        </div>

        {/* Footer aksi selalu terlihat */}
        <div className="flex shrink-0 flex-col gap-2 border-t border-border bg-card p-4 sm:flex-row">
          <Button
            type="button"
            variant="outline"
            disabled={!canPrint}
            onClick={onPrint}
            className="min-h-11 flex-1"
          >
            <Printer className="size-4" aria-hidden="true" />
            Cetak Struk
          </Button>
          <Button
            type="button"
            onClick={() => {
              setDetailOpen(false);
              onClose();
            }}
            className="min-h-11 flex-1"
          >
            Transaksi Baru
          </Button>
        </div>
      </DialogContent>
    </Dialog>
  );
}
