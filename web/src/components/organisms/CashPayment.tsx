import type { FormEvent, ReactNode } from "react";
import { ArrowLeft } from "lucide-react";

import { Money } from "@/components/atoms/Money";
import { QuickCashButtons } from "@/components/molecules/QuickCashButtons";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { formatRupiah } from "@/lib/format";

type CashPaymentProps = {
  total: number;
  cash: string;
  change: number;
  canConfirm: boolean;
  isSubmitting: boolean;
  printSection?: ReactNode;
  onCashChange: (value: string) => void;
  onSetCash: (value: string) => void;
  onConfirm: () => void;
  onBack: () => void;
};

export function CashPayment({
  total,
  cash,
  change,
  canConfirm,
  isSubmitting,
  printSection,
  onCashChange,
  onSetCash,
  onConfirm,
  onBack,
}: CashPaymentProps) {
  const formattedCash = cash === "" ? "" : formatRupiah(Number(cash));

  const handleSubmit = (e: FormEvent) => {
    e.preventDefault();
    if (canConfirm && !isSubmitting) {
      onConfirm();
    }
  };

  return (
    <form onSubmit={handleSubmit} className="space-y-4">
      <div className="flex items-center justify-between rounded-md bg-muted px-3 py-2.5">
        <span className="text-sm text-muted-foreground">Total Belanja</span>
        <span className="text-base font-semibold">
          <Money value={total} />
        </span>
      </div>

      <div className="space-y-2">
        <Label htmlFor="cash-dialog-input">Uang diterima</Label>
        <Input
          id="cash-dialog-input"
          inputMode="numeric"
          autoComplete="off"
          autoFocus
          value={formattedCash}
          onChange={(e) => onCashChange(e.target.value)}
          placeholder="Rp0"
          disabled={isSubmitting}
        />
        <QuickCashButtons total={total} onSetCash={onSetCash} />
      </div>

      {cash !== "" && (
        <div className="flex items-center justify-between rounded-md bg-muted p-3">
          <span className="text-sm">Kembalian</span>
          <span
            className={
              change >= 0 ? "font-semibold" : "font-semibold text-destructive"
            }
          >
            {change >= 0 ? <Money value={change} /> : "Uang kurang"}
          </span>
        </div>
      )}

      {printSection}

      <div className="flex items-center justify-between gap-2 pt-2">
        <Button
          type="button"
          variant="outline"
          onClick={onBack}
          disabled={isSubmitting}
        >
          <ArrowLeft className="size-4" />
          Kembali
        </Button>
        <Button type="submit" disabled={!canConfirm || isSubmitting}>
          {isSubmitting ? "Memproses..." : "Konfirmasi Pembayaran"}
        </Button>
      </div>
    </form>
  );
}
