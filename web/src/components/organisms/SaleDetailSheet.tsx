import { AlertTriangle, Check, Printer, RotateCcw } from "lucide-react";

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
import type { ReceiptData } from "@/lib/receiptEscPos";
import { formatWibDateTime } from "@/lib/reportFilter";
import { voidReasonLabel } from "@/lib/void";
import { cn } from "@/lib/utils";

type SaleDetailSheetProps = {
  open: boolean;
  isOwner?: boolean;
  receipt: ReceiptData | null;
  loading: boolean;
  error: string | null;
  onOpenChange: (open: boolean) => void;
  onReprint: (receipt: ReceiptData) => void;
  onRequestVoid: (receipt: ReceiptData) => void;
  onMarkReviewed?: (saleId: string) => void;
};

export function SaleDetailSheet({
  open,
  isOwner = false,
  receipt,
  loading,
  error,
  onOpenChange,
  onReprint,
  onRequestVoid,
  onMarkReviewed,
}: SaleDetailSheetProps) {
  const isVoided = receipt?.status === "voided";

  return (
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
  );
}
