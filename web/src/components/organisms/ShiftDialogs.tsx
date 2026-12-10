import { useState } from "react";
import { ArrowDownLeft, ArrowUpRight, LockKeyhole, Wallet } from "lucide-react";

import { CurrencyInput } from "@/components/atoms/CurrencyInput";
import { Money } from "@/components/atoms/Money";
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
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Separator } from "@/components/ui/separator";
import type { ShiftData, ShiftSummaryData } from "@/hooks/useShift";
import { formatRupiah } from "@/lib/format";
import { errorText } from "@/lib/pos";
import { formatWibDateTime } from "@/lib/reportFilter";

type OpenShiftDialogProps = {
  open: boolean;
  isSubmitting: boolean;
  isOffline: boolean;
  onOpenChange: (open: boolean) => void;
  onSubmit: (openingCash: number, note: string) => Promise<void>;
};

export function OpenShiftDialog({
  open,
  isSubmitting,
  isOffline,
  onOpenChange,
  onSubmit,
}: OpenShiftDialogProps) {
  const [openingCash, setOpeningCash] = useState(0);
  const [note, setNote] = useState("");
  const [err, setErr] = useState("");

  const handleOpenChange = (next: boolean) => {
    setErr("");
    onOpenChange(next);
  };

  const isValid = Number.isInteger(openingCash) && openingCash >= 0;

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!isValid) return;
    if (isOffline) {
      setErr("Membuka shift kasir memerlukan koneksi internet.");
      return;
    }
    setErr("");
    try {
      await onSubmit(openingCash, note.trim());
      setOpeningCash(0);
      setNote("");
      onOpenChange(false);
    } catch (e) {
      setErr(errorText(e));
    }
  };

  return (
    <Dialog open={open} onOpenChange={handleOpenChange}>
      <DialogContent className="sm:max-w-md">
        <DialogHeader>
          <DialogTitle className="flex items-center gap-2">
            <Wallet className="size-4 text-primary" />
            Buka Kasir (Modal Awal)
          </DialogTitle>
          <DialogDescription>
            Catat uang kembalian (modal awal laci) sebelum mulai melayani
            transaksi. Modal awal tidak dihitung sebagai omzet.
          </DialogDescription>
        </DialogHeader>

        <form onSubmit={handleSubmit} className="space-y-4">
          <div className="space-y-2">
            <Label htmlFor="shift-opening-cash">Modal Awal Laci</Label>
            <CurrencyInput
              id="shift-opening-cash"
              value={openingCash}
              onChange={setOpeningCash}
              placeholder="0"
              disabled={isSubmitting}
              autoFocus
            />
          </div>

          <div className="space-y-2">
            <Label htmlFor="shift-open-note">Catatan (opsional)</Label>
            <Input
              id="shift-open-note"
              value={note}
              onChange={(e) => setNote(e.target.value)}
              placeholder="Contoh: Shift pagi, uang receh"
              disabled={isSubmitting}
            />
          </div>

          {err ? <p className="text-xs text-destructive">{err}</p> : null}

          <DialogFooter>
            <Button
              type="button"
              variant="outline"
              onClick={() => onOpenChange(false)}
              disabled={isSubmitting}
            >
              Nanti Saja
            </Button>
            <Button type="submit" disabled={isSubmitting || isOffline || !isValid}>
              {isSubmitting ? "Membuka..." : "Buka Kasir"}
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}

type CashMovementDialogProps = {
  open: boolean;
  isSubmitting: boolean;
  isOffline: boolean;
  onOpenChange: (open: boolean) => void;
  onSubmit: (type: "in" | "out", amount: number, reason: string) => Promise<void>;
};

export function CashMovementDialog({
  open,
  isSubmitting,
  isOffline,
  onOpenChange,
  onSubmit,
}: CashMovementDialogProps) {
  const [type, setType] = useState<"in" | "out">("out");
  const [amount, setAmount] = useState(0);
  const [reason, setReason] = useState("");
  const [err, setErr] = useState("");

  const handleOpenChange = (next: boolean) => {
    setErr("");
    onOpenChange(next);
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (isOffline) {
      setErr("Mencatat kas masuk/keluar memerlukan koneksi internet.");
      return;
    }
    if (amount <= 0) {
      setErr("Nominal harus lebih dari 0.");
      return;
    }
    if (!reason.trim()) {
      setErr("Alasan wajib diisi.");
      return;
    }
    setErr("");
    try {
      await onSubmit(type, amount, reason.trim());
      setAmount(0);
      setReason("");
      onOpenChange(false);
    } catch (e) {
      setErr(errorText(e));
    }
  };

  return (
    <Dialog open={open} onOpenChange={handleOpenChange}>
      <DialogContent className="sm:max-w-md">
        <DialogHeader>
          <DialogTitle>Kas Masuk / Keluar</DialogTitle>
          <DialogDescription>
            Catat penambahan atau pengambilan uang tunai di laci di luar
            transaksi penjualan.
          </DialogDescription>
        </DialogHeader>

        <form onSubmit={handleSubmit} className="space-y-4">
          <div className="grid grid-cols-2 gap-2">
            <Button
              type="button"
              variant={type === "in" ? "default" : "outline"}
              onClick={() => setType("in")}
              disabled={isSubmitting}
              className="gap-1.5"
            >
              <ArrowDownLeft className="size-4" />
              Kas Masuk
            </Button>
            <Button
              type="button"
              variant={type === "out" ? "default" : "outline"}
              onClick={() => setType("out")}
              disabled={isSubmitting}
              className="gap-1.5"
            >
              <ArrowUpRight className="size-4" />
              Kas Keluar
            </Button>
          </div>

          <div className="space-y-2">
            <Label htmlFor="cm-amount">Nominal</Label>
            <CurrencyInput
              id="cm-amount"
              value={amount}
              onChange={setAmount}
              placeholder="0"
              disabled={isSubmitting}
            />
          </div>

          <div className="space-y-2">
            <Label htmlFor="cm-reason">Alasan</Label>
            <Input
              id="cm-reason"
              value={reason}
              onChange={(e) => setReason(e.target.value)}
              placeholder={
                type === "in"
                  ? "Contoh: Tambah uang kembalian"
                  : "Contoh: Beli es batu / plastik"
              }
              disabled={isSubmitting}
            />
          </div>

          {err ? <p className="text-xs text-destructive">{err}</p> : null}

          <DialogFooter>
            <Button
              type="button"
              variant="outline"
              onClick={() => onOpenChange(false)}
              disabled={isSubmitting}
            >
              Batal
            </Button>
            <Button type="submit" disabled={isSubmitting || isOffline}>
              {isSubmitting ? "Menyimpan..." : "Simpan"}
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}

type CloseShiftDialogProps = {
  open: boolean;
  shift: ShiftData | null;
  summary: ShiftSummaryData | null;
  isSubmitting: boolean;
  isOffline: boolean;
  onOpenChange: (open: boolean) => void;
  onConfirm: (closingCash: number, note: string) => Promise<void>;
};

export function CloseShiftDialog({
  open,
  shift,
  summary,
  isSubmitting,
  isOffline,
  onOpenChange,
  onConfirm,
}: CloseShiftDialogProps) {
  const [closingCashInput, setClosingCashInput] = useState<number | null>(null);
  const [note, setNote] = useState("");
  const [err, setErr] = useState("");

  const handleOpenChange = (next: boolean) => {
    setErr("");
    if (!next) {
      setClosingCashInput(null);
    }
    onOpenChange(next);
  };

  if (!shift || !summary) return null;

  const closingCash =
    closingCashInput ?? Math.max(0, summary.expectedCash);
  const diff = closingCash - summary.expectedCash;

  const diffBadge =
    diff === 0
      ? {
          label: "Pas (Rp0)",
          className: "bg-emerald-600 text-white hover:bg-emerald-600",
        }
      : diff > 0
        ? {
            label: `Lebih +${formatRupiah(diff)}`,
            className: "bg-amber-500 text-white hover:bg-amber-500",
          }
        : {
            label: `Kurang -${formatRupiah(Math.abs(diff))}`,
            className: "bg-destructive text-destructive-foreground",
          };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (isOffline) {
      setErr("Menutup shift kasir memerlukan koneksi internet.");
      return;
    }
    setErr("");
    try {
      await onConfirm(closingCash, note.trim());
      setClosingCashInput(null);
      setNote("");
      onOpenChange(false);
    } catch (e) {
      setErr(errorText(e));
    }
  };

  return (
    <Dialog open={open} onOpenChange={handleOpenChange}>
      <DialogContent className="sm:max-w-lg">
        <DialogHeader>
          <DialogTitle className="flex items-center gap-2">
            <LockKeyhole className="size-4 text-primary" />
            Tutup Kasir & Rekonsiliasi
          </DialogTitle>
          <DialogDescription>
            Shift dibuka {formatWibDateTime(shift.openedAt)} WIB oleh{" "}
            {shift.cashierName}.
          </DialogDescription>
        </DialogHeader>

        <form onSubmit={handleSubmit} className="space-y-4">
          <div className="space-y-2 rounded-lg border bg-muted/30 p-3 text-sm">
            <div className="flex justify-between">
              <span className="text-muted-foreground">Modal Awal Laci</span>
              <Money value={summary.openingCash} />
            </div>
            <div className="flex justify-between">
              <span className="text-muted-foreground">Penjualan Tunai (Bersih)</span>
              <Money value={summary.cashSalesTotal} />
            </div>
            <div className="flex justify-between">
              <span className="text-muted-foreground">Kas Masuk Lain</span>
              <Money value={summary.cashInTotal} />
            </div>
            <div className="flex justify-between">
              <span className="text-muted-foreground">Kas Keluar</span>
              <span>-{formatRupiah(summary.cashOutTotal)}</span>
            </div>
            {summary.cashRefundTotal > 0 ? (
              <div className="flex justify-between">
                <span className="text-muted-foreground">Refund Tunai</span>
                <span>-{formatRupiah(summary.cashRefundTotal)}</span>
              </div>
            ) : null}
            <Separator />
            <div className="flex justify-between font-semibold">
              <span>Uang Seharusnya di Laci</span>
              <Money value={summary.expectedCash} />
            </div>
            <div className="flex justify-between text-xs text-muted-foreground">
              <span>Penjualan Non-Tunai (QRIS, dll — tidak masuk laci)</span>
              <Money value={summary.nonCashSalesTotal} />
            </div>
          </div>

          <div className="space-y-2">
            <div className="flex items-center justify-between gap-2">
              <Label htmlFor="shift-closing-cash">
                Uang Fisik Hasil Hitung
              </Label>
              <Badge className={diffBadge.className}>{diffBadge.label}</Badge>
            </div>
            <CurrencyInput
              id="shift-closing-cash"
              value={closingCash}
              onChange={setClosingCashInput}
              placeholder="0"
              disabled={isSubmitting}
            />
          </div>

          <div className="space-y-2">
            <Label htmlFor="shift-close-note">Catatan Tutup (opsional)</Label>
            <Input
              id="shift-close-note"
              value={note}
              onChange={(e) => setNote(e.target.value)}
              placeholder="Catatan selisih atau serah terima shift"
              disabled={isSubmitting}
            />
          </div>

          {err ? <p className="text-xs text-destructive">{err}</p> : null}

          <DialogFooter>
            <Button
              type="button"
              variant="outline"
              onClick={() => onOpenChange(false)}
              disabled={isSubmitting}
            >
              Batal
            </Button>
            <Button type="submit" disabled={isSubmitting || isOffline}>
              {isSubmitting ? "Menutup..." : "Konfirmasi Tutup Kasir"}
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}
