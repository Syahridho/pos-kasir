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
  hideFooter?: boolean;
  formId?: string;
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
  hideFooter = false,
  formId = "cash-payment-form",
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
    <form
      id={formId}
      onSubmit={handleSubmit}
      className="w-full min-w-0 max-w-full space-y-4"
    >
      <div className="flex min-w-0 items-center justify-between gap-2 rounded-md bg-muted px-3 py-2.5">
        <span className="text-sm text-muted-foreground">Total Belanja</span>
        <span className="text-base font-semibold tabular-nums">
          <Money value={total} />
        </span>
      </div>

      <div className="min-w-0 space-y-2">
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
          className="h-12 w-full max-w-full text-lg tabular-nums"
        />
        <QuickCashButtons total={total} onSetCash={onSetCash} />
      </div>

      {cash !== "" && (
        <div className="flex min-w-0 items-center justify-between gap-2 rounded-md bg-muted p-3">
          <span className="text-sm">Kembalian</span>
          <span
            className={
              change >= 0
                ? "font-semibold text-emerald-600 tabular-nums dark:text-emerald-400"
                : "font-semibold text-destructive"
            }
          >
            {change >= 0 ? <Money value={change} /> : "Uang kurang"}
          </span>
        </div>
      )}

      {printSection}

      {!hideFooter && (
        <div className="flex flex-col-reverse gap-2 pt-2 min-[360px]:grid min-[360px]:grid-cols-[auto_1fr]">
          <Button
            type="button"
            variant="outline"
            onClick={onBack}
            disabled={isSubmitting}
            className="h-11 w-full min-[360px]:w-auto"
          >
            <ArrowLeft className="size-4 shrink-0" />
            <span className="truncate">Kembali</span>
          </Button>
          <Button
            type="submit"
            disabled={!canConfirm || isSubmitting}
            className="h-11 w-full min-w-0"
          >
            <span className="truncate">
              {isSubmitting ? "Memproses..." : "Konfirmasi Pembayaran"}
            </span>
          </Button>
        </div>
      )}
    </form>
  );
}
