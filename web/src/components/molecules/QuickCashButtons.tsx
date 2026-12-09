import { Button } from "@/components/ui/button";

const QUICK_CASH = [50000, 100000, 200000];

type QuickCashButtonsProps = {
  total: number;
  onSetCash: (value: string) => void;
};

export function QuickCashButtons({ total, onSetCash }: QuickCashButtonsProps) {
  return (
    <div className="flex flex-wrap gap-2">
      <Button
        size="sm"
        variant="secondary"
        disabled={total === 0}
        onClick={() => onSetCash(String(total))}
      >
        Uang pas
      </Button>
      {QUICK_CASH.map((n) => (
        <Button
          key={n}
          size="sm"
          variant="secondary"
          onClick={() => onSetCash(String(n))}
        >
          {n / 1000}rb
        </Button>
      ))}
    </div>
  );
}
