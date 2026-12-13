import { useRef, useState, type ChangeEvent } from "react";
import {
  AlertTriangle,
  Camera,
  Check,
  Eye,
  Loader2,
  Printer,
  RefreshCw,
  RotateCcw,
  Trash2,
} from "lucide-react";

import { PaymentProofCamera } from "@/components/organisms/PaymentProofCamera";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Separator } from "@/components/ui/separator";
import {
  Sheet,
  SheetContent,
  SheetDescription,
  SheetFooter,
  SheetHeader,
  SheetTitle,
} from "@/components/ui/sheet";
import { Skeleton } from "@/components/ui/skeleton";
import { formatRupiah } from "@/lib/format";
import { canUseInAppCamera, compressProofImage } from "@/lib/proofImage";
import type { ReceiptData } from "@/lib/receiptEscPos";
import { formatWibDateTime } from "@/lib/reportFilter";
import { voidReasonLabel } from "@/lib/void";
import { cn } from "@/lib/utils";

type SaleDetailSheetProps = {
  open: boolean;
  isOwner?: boolean;
  qrisProofEnabled?: boolean;
  receipt: ReceiptData | null;
  loading: boolean;
  error: string | null;
  onOpenChange: (open: boolean) => void;
  onReprint: (receipt: ReceiptData) => void;
  onRequestVoid: (receipt: ReceiptData) => void;
  onMarkReviewed?: (saleId: string) => void;
  onViewProof?: (proofId: string) => void;
  onUploadProof?: (
    transactionId: string,
    bytes: Uint8Array,
    mimeType: string,
  ) => Promise<void>;
  onDeleteProof?: (proofId: string) => Promise<void>;
};

export function SaleDetailSheet({
  open,
  isOwner = false,
  qrisProofEnabled = false,
  receipt,
  loading,
  error,
  onOpenChange,
  onReprint,
  onRequestVoid,
  onMarkReviewed,
  onViewProof,
  onUploadProof,
  onDeleteProof,
}: SaleDetailSheetProps) {
  const isVoided = receipt?.status === "voided";
  const fileInputRef = useRef<HTMLInputElement | null>(null);
  const captureBtnRef = useRef<HTMLButtonElement | null>(null);
  const [cameraOpen, setCameraOpen] = useState(false);
  const [proofBusy, setProofBusy] = useState(false);
  const [proofError, setProofError] = useState<string | null>(null);

  const submitProofBytes = async (bytes: Uint8Array, mimeType: string) => {
    if (!receipt || !onUploadProof) return;
    setProofError(null);
    setProofBusy(true);
    try {
      await onUploadProof(receipt.transactionId, bytes, mimeType);
    } catch (err) {
      setProofError(
        err instanceof Error ? err.message : "Gagal mengunggah bukti.",
      );
    } finally {
      setProofBusy(false);
    }
  };

  const handleProofFileChange = async (e: ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    e.target.value = "";
    if (!file || !receipt || !onUploadProof) return;
    setProofError(null);
    setProofBusy(true);
    try {
      const compressed = await compressProofImage(file);
      URL.revokeObjectURL(compressed.previewUrl);
      await onUploadProof(
        receipt.transactionId,
        compressed.bytes,
        compressed.mimeType,
      );
    } catch (err) {
      setProofError(
        err instanceof Error ? err.message : "Gagal mengunggah bukti.",
      );
    } finally {
      setProofBusy(false);
    }
  };

  const handleDeleteProofClick = async () => {
    if (!receipt?.proofId || !onDeleteProof) return;
    setProofError(null);
    setProofBusy(true);
    try {
      await onDeleteProof(receipt.proofId);
    } catch (err) {
      setProofError(
        err instanceof Error ? err.message : "Gagal menghapus bukti.",
      );
    } finally {
      setProofBusy(false);
    }
  };

  return (
    <>
    <Sheet open={open} onOpenChange={onOpenChange}>
      <SheetContent className="flex w-full flex-col sm:max-w-md">
        <SheetHeader>
          <SheetTitle className="flex items-center gap-2">
            <span>{receipt?.receiptNo || "Detail Transaksi"}</span>
            {receipt && (
              <Badge variant={isVoided ? "destructive" : "default"}>
                {isVoided ? "Dibatalkan" : "Berhasil"}
              </Badge>
            )}
          </SheetTitle>
          <SheetDescription>
            {receipt
              ? `${formatWibDateTime(receipt.createdAt)} WIB · Kasir: ${receipt.cashierName}`
              : "Memuat rincian transaksi"}
          </SheetDescription>
        </SheetHeader>

        <div className="flex-1 space-y-4 overflow-y-auto px-4 py-2 text-sm">
          {loading ? (
            <div aria-busy="true" className="space-y-3">
              <span className="sr-only">Memuat detail transaksi</span>
              <Skeleton className="h-16 w-full motion-reduce:animate-none" />
              <Skeleton className="h-24 w-full motion-reduce:animate-none" />
            </div>
          ) : error ? (
            <p className="text-sm text-destructive">{error}</p>
          ) : receipt ? (
            <>
              <div className="space-y-2 rounded-lg border bg-card p-3">
                <p className="text-xs font-medium text-muted-foreground">
                  Item Transaksi
                </p>
                {receipt.items.map((it, idx) => (
                  <div
                    key={`${it.name}-${idx}`}
                    className="flex items-start justify-between gap-2 text-xs"
                  >
                    <div>
                      <p className="font-medium text-foreground">{it.name}</p>
                      <p className="text-muted-foreground">
                        {it.qty} x {formatRupiah(it.price)}
                      </p>
                    </div>
                    <span className="tabular-nums font-medium">
                      {formatRupiah(it.subtotal)}
                    </span>
                  </div>
                ))}
              </div>

              <div className="space-y-1.5 rounded-lg border bg-card p-3 text-xs">
                <div className="flex justify-between text-muted-foreground">
                  <span>Subtotal</span>
                  <span className="tabular-nums">
                    {formatRupiah(receipt.subtotal ?? receipt.total)}
                  </span>
                </div>
                {(receipt.discountAmount ?? 0) > 0 && (
                  <div className="flex justify-between text-emerald-600">
                    <span>
                      Diskon ({receipt.discountName || receipt.couponCode || "Promo"})
                    </span>
                    <span className="tabular-nums">
                      -{formatRupiah(receipt.discountAmount ?? 0)}
                    </span>
                  </div>
                )}
                <Separator />
                <div className="flex justify-between text-sm font-semibold">
                  <span>Total</span>
                  <span
                    className={cn(
                      "tabular-nums",
                      isVoided && "line-through text-muted-foreground",
                    )}
                  >
                    {formatRupiah(receipt.total)}
                  </span>
                </div>
                <div className="flex justify-between text-muted-foreground">
                  <span>Metode Bayar</span>
                  <span className="uppercase">{receipt.paymentMethod}</span>
                </div>
                {receipt.paymentMethod === "cash" && (
                  <>
                    <div className="flex justify-between text-muted-foreground">
                      <span>Uang Diterima</span>
                      <span className="tabular-nums">
                        {formatRupiah(receipt.cashReceived)}
                      </span>
                    </div>
                    <div className="flex justify-between text-muted-foreground">
                      <span>Kembalian</span>
                      <span className="tabular-nums">
                        {formatRupiah(receipt.change)}
                      </span>
                    </div>
                  </>
                )}
              </div>

              {receipt.paymentMethod === "qris" && (
                <div className="space-y-2 rounded-lg border bg-card p-3 text-xs">
                  <div className="flex items-center justify-between gap-2">
                    <span className="font-medium text-foreground">
                      Bukti Transfer QRIS
                    </span>
                    {receipt.hasProof ? (
                      <Badge
                        variant="secondary"
                        className="bg-emerald-500/15 text-emerald-700 dark:text-emerald-300"
                      >
                        Ada bukti
                      </Badge>
                    ) : (
                      <Badge variant="outline">Belum ada</Badge>
                    )}
                  </div>

                  <input
                    ref={fileInputRef}
                    type="file"
                    accept="image/*"
                    capture="environment"
                    className="sr-only"
                    onChange={(e) => {
                      void handleProofFileChange(e);
                    }}
                  />

                  <div className="flex flex-wrap gap-2">
                    {receipt.hasProof && receipt.proofId && onViewProof && (
                      <Button
                        type="button"
                        size="xs"
                        variant="outline"
                        disabled={proofBusy}
                        onClick={() => onViewProof(receipt.proofId!)}
                      >
                        <Eye className="size-3.5" />
                        Lihat bukti
                      </Button>
                    )}
                    {!isVoided && qrisProofEnabled && onUploadProof && (
                      <Button
                        ref={captureBtnRef}
                        type="button"
                        size="xs"
                        variant="outline"
                        disabled={proofBusy}
                        onClick={() => {
                          if (canUseInAppCamera()) {
                            setCameraOpen(true);
                          } else {
                            fileInputRef.current?.click();
                          }
                        }}
                      >
                        {proofBusy ? (
                          <Loader2 className="size-3.5 animate-spin" />
                        ) : receipt.hasProof ? (
                          <RefreshCw className="size-3.5" />
                        ) : (
                          <Camera className="size-3.5" />
                        )}
                        {receipt.hasProof ? "Ganti bukti" : "Tambah bukti"}
                      </Button>
                    )}
                    {!isVoided &&
                      isOwner &&
                      receipt.hasProof &&
                      receipt.proofId &&
                      onDeleteProof && (
                        <Button
                          type="button"
                          size="xs"
                          variant="ghost"
                          disabled={proofBusy}
                          className="text-destructive hover:text-destructive"
                          onClick={() => {
                            void handleDeleteProofClick();
                          }}
                        >
                          <Trash2 className="size-3.5" />
                          Hapus bukti
                        </Button>
                      )}
                  </div>

                  {proofError && (
                    <p className="text-xs text-destructive">{proofError}</p>
                  )}
                </div>
              )}

              {isVoided && (
                <div className="space-y-1.5 rounded-lg border border-destructive/40 bg-destructive/5 p-3 text-xs">
                  <p className="font-semibold text-destructive">
                    Informasi Pembatalan
                  </p>
                  <p className="text-muted-foreground">
                    Waktu:{" "}
                    {receipt.voidedAt
                      ? `${formatWibDateTime(receipt.voidedAt)} WIB`
                      : "-"}
                  </p>
                  <p className="text-muted-foreground">
                    Dibatalkan oleh: {receipt.voidedByName || "-"}
                  </p>
                  <p className="text-muted-foreground">
                    Alasan: {voidReasonLabel(receipt.voidReasonCode || "")}
                  </p>
                  {receipt.voidNote && (
                    <p className="text-muted-foreground">
                      Catatan: {receipt.voidNote}
                    </p>
                  )}
                  <p className="font-medium text-foreground">
                    Refund manual:{" "}
                    {formatRupiah(receipt.refundAmount ?? receipt.total)} (
                    {(receipt.refundMethod || receipt.paymentMethod).toUpperCase()}
                    )
                  </p>
                </div>
              )}

              {receipt.needsReview && (
                <div className="space-y-2 rounded-lg border border-amber-500/40 bg-amber-500/10 p-3 text-xs">
                  <div className="flex items-center gap-1.5 font-semibold text-amber-800 dark:text-amber-300">
                    <AlertTriangle className="size-4" />
                    Perlu Ditinjau ({receipt.reviewReason || "transaksi offline"})
                  </div>
                  {receipt.clientReceiptNo && (
                    <p className="text-muted-foreground">
                      Nomor sementara: {receipt.clientReceiptNo}
                    </p>
                  )}
                  {isOwner && onMarkReviewed && (
                    <Button
                      type="button"
                      size="xs"
                      variant="outline"
                      onClick={() => onMarkReviewed(receipt.transactionId)}
                    >
                      <Check className="size-3.5" />
                      Tandai sudah ditinjau
                    </Button>
                  )}
                </div>
              )}
            </>
          ) : null}
        </div>

        {receipt && !loading && (
          <SheetFooter className="flex-row justify-end gap-2 border-t pt-3">
            <Button
              type="button"
              variant="outline"
              size="sm"
              onClick={() => onReprint(receipt)}
            >
              <Printer className="size-4" />
              Cetak ulang struk
            </Button>
            {!isVoided && (
              <Button
                type="button"
                variant="destructive"
                size="sm"
                onClick={() => onRequestVoid(receipt)}
              >
                <RotateCcw className="size-4" />
                Batalkan Transaksi
              </Button>
            )}
          </SheetFooter>
        )}
      </SheetContent>
    </Sheet>

    <PaymentProofCamera
      open={cameraOpen}
      onOpenChange={(next) => {
        setCameraOpen(next);
        if (!next) {
          requestAnimationFrame(() => {
            captureBtnRef.current?.focus();
          });
        }
      }}
      onCapture={(bytes, mimeType, previewUrl) => {
        URL.revokeObjectURL(previewUrl);
        void submitProofBytes(bytes, mimeType);
      }}
      onUseFallbackCapture={() => {
        fileInputRef.current?.click();
      }}
    />
    </>
  );
}
