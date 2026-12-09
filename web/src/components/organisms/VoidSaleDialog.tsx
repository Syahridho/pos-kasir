import { useEffect, useState } from "react";
import { AlertTriangle, CheckCircle2, Loader2 } from "lucide-react";

import { saleClient } from "@/api";
import { Alert, AlertDescription } from "@/components/ui/alert";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import {
  InputOTP,
  InputOTPGroup,
  InputOTPSlot,
} from "@/components/ui/input-otp";
import { Label } from "@/components/ui/label";
import {
  Select,
  SelectContent,
  SelectGroup,
  SelectItem,
  SelectLabel,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import { Textarea } from "@/components/ui/textarea";
import type { VoidSaleResponse } from "@/gen/pos/v1/sale_pb";
import { formatRupiah } from "@/lib/format";
import { errorText } from "@/lib/pos";
import type { ReceiptData } from "@/lib/receiptEscPos";
import { formatReceiptDateTime } from "@/lib/receiptEscPos";
import { VOID_REASONS, validateVoidForm } from "@/lib/void";

type VoidSaleDialogProps = {
  open: boolean;
  receipt: ReceiptData | null;
  isOwner: boolean;
  onOpenChange: (open: boolean) => void;
  onVoided: (res: VoidSaleResponse) => void;
};

export function VoidSaleDialog({
  open,
  receipt,
  isOwner,
  onOpenChange,
  onVoided,
}: VoidSaleDialogProps) {
  const [reasonCode, setReasonCode] = useState<string>("salah_input");
  const [note, setNote] = useState("");
  const [ownerPin, setOwnerPin] = useState("");
  const [submitting, setSubmitting] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [result, setResult] = useState<VoidSaleResponse | null>(null);

  useEffect(() => {
    if (!open) return;
    setReasonCode("salah_input");
    setNote("");
    setOwnerPin("");
    setError(null);
    setResult(null);
    setSubmitting(false);
  }, [open, receipt?.transactionId]);

  if (!receipt) return null;

  const handleSubmit = async () => {
    if (submitting) return;
    const validationErr = validateVoidForm({
      reasonCode,
      note,
      isOwner,
      ownerPin,
    });
    if (validationErr) {
      setError(validationErr);
      return;
    }

    setError(null);
    setSubmitting(true);
    try {
      const res = await saleClient.voidSale({
        saleId: receipt.transactionId,
        reasonCode,
        note: note.trim(),
        ownerPin: isOwner ? "" : ownerPin.trim(),
      });
      setResult(res);
      onVoided(res);
    } catch (e) {
      setError(errorText(e));
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <Dialog
      open={open}
      onOpenChange={(next) => {
        if (!submitting) onOpenChange(next);
      }}
    >
      <DialogContent className="sm:max-w-lg">
        <DialogHeader>
          <DialogTitle>
            {result ? "Transaksi Dibatalkan" : "Batalkan Transaksi"}
          </DialogTitle>
          <DialogDescription>
            {result
              ? "Pembatalan berhasil dicatat."
              : "Tindakan ini mengubah status transaksi menjadi Dibatalkan (Void)."}
          </DialogDescription>
        </DialogHeader>

        {result ? (
          <div className="space-y-4">
            <Alert className="border-amber-500/40 bg-amber-500/10 text-amber-900 dark:text-amber-200">
              <AlertTriangle className="size-4" />
              <AlertDescription className="text-xs font-medium">
                Kembalikan uang ke pelanggan secara manual sebesar{" "}
                <span className="font-bold">
                  {formatRupiah(Number(result.refundAmount))}
                </span>{" "}
                ({result.refundMethod.toUpperCase()}).
              </AlertDescription>
            </Alert>

            <div className="space-y-2 rounded-lg border bg-muted/20 p-3 text-xs">
              <div className="flex items-center gap-1.5 font-medium text-emerald-700 dark:text-emerald-400">
                <CheckCircle2 className="size-4" />
                Ringkasan Efek Pembatalan
              </div>
              {result.restoredItems.length > 0 ? (
                <div>
                  <p className="font-medium text-foreground">
                    Stok dikembalikan:
                  </p>
                  <ul className="mt-1 list-inside list-disc text-muted-foreground">
                    {result.restoredItems.map((it) => (
                      <li key={it.productId}>
                        {it.productName} (+{it.restoredQty})
                      </li>
                    ))}
                  </ul>
                </div>
              ) : (
                <p className="text-muted-foreground">
                  Tidak ada stok yang dikembalikan.
                </p>
              )}
              {result.couponRestored && (
                <p className="text-foreground">
                  Kuota kupon telah dikembalikan (+1).
                </p>
              )}
            </div>

            <DialogFooter>
              <Button onClick={() => onOpenChange(false)}>Tutup</Button>
            </DialogFooter>
          </div>
        ) : (
          <div className="space-y-4">
            <div className="space-y-1.5 rounded-lg border bg-muted/30 p-3 text-xs">
              <div className="flex items-center justify-between">
                <span className="font-semibold text-foreground">
                  {receipt.receiptNo}
                </span>
                <Badge variant="outline">
                  {receipt.paymentMethod.toUpperCase()}
                </Badge>
              </div>
              <p className="text-muted-foreground">
                {formatReceiptDateTime(receipt.createdAt)} WIB · Kasir:{" "}
                {receipt.cashierName}
              </p>
              <div className="flex items-center justify-between pt-1 text-sm font-semibold text-foreground">
                <span>Total Transaksi</span>
                <span>{formatRupiah(receipt.total)}</span>
              </div>
            </div>

            <div className="space-y-2">
              <Label htmlFor="void-reason">Alasan Pembatalan</Label>
              <Select
                value={reasonCode}
                onValueChange={(v) => {
                  setReasonCode(v || "salah_input");
                  setError(null);
                }}
                disabled={submitting}
              >
                <SelectTrigger id="void-reason" className="w-full">
                  <SelectValue placeholder="Pilih alasan" />
                </SelectTrigger>
                <SelectContent>
                  <SelectGroup>
                    <SelectLabel>Alasan Pembatalan</SelectLabel>
                    {VOID_REASONS.map((r) => (
                      <SelectItem key={r.value} value={r.value}>
                        {r.label}
                      </SelectItem>
                    ))}
                  </SelectGroup>
                </SelectContent>
              </Select>
            </div>

            <div className="space-y-2">
              <Label htmlFor="void-note">
                Catatan{" "}
                {reasonCode === "lainnya" ? "(wajib diisi)" : "(opsional)"}
              </Label>
              <Textarea
                id="void-note"
                rows={2}
                placeholder="Tambahkan keterangan pembatalan..."
                value={note}
                disabled={submitting}
                onChange={(e) => {
                  setNote(e.target.value);
                  setError(null);
                }}
              />
            </div>

            {!isOwner && (
              <div className="space-y-2">
                <Label>PIN Otorisasi Owner (6 digit)</Label>
                <InputOTP
                  maxLength={6}
                  value={ownerPin}
                  disabled={submitting}
                  onChange={(v) => {
                    setOwnerPin(v.replace(/\D/g, ""));
                    setError(null);
                  }}
                >
                  <InputOTPGroup>
                    <InputOTPSlot index={0} />
                    <InputOTPSlot index={1} />
                    <InputOTPSlot index={2} />
                    <InputOTPSlot index={3} />
                    <InputOTPSlot index={4} />
                    <InputOTPSlot index={5} />
                  </InputOTPGroup>
                </InputOTP>
                <p className="text-xs text-muted-foreground">
                  Minta pemilik toko memasukkan PIN 6 digit untuk mengizinkan
                  pembatalan.
                </p>
              </div>
            )}

            {error && (
              <Alert variant="destructive">
                <AlertDescription className="text-xs">{error}</AlertDescription>
              </Alert>
            )}

            <DialogFooter>
              <Button
                type="button"
                variant="outline"
                disabled={submitting}
                onClick={() => onOpenChange(false)}
              >
                Batal
              </Button>
              <Button
                type="button"
                variant="destructive"
                disabled={submitting}
                onClick={() => {
                  void handleSubmit();
                }}
              >
                {submitting && <Loader2 className="size-4 animate-spin" />}
                Batalkan Transaksi
              </Button>
            </DialogFooter>
          </div>
        )}
      </DialogContent>
    </Dialog>
  );
}
