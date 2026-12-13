import { Button } from "@/components/ui/button";

const QUICK_CASH = [50000, 100000, 200000];

type QuickCashButtonsProps = {
  total: number;
  onSetCash: (value: string) => void;
};

export function QuickCashButtons({ total, onSetCash }: QuickCashButtonsProps) {
  return (
    <div className="grid w-full min-w-0 grid-cols-2 gap-2 sm:grid-cols-4">
      <Button
        type="button"
        size="sm"
        variant="secondary"
        disabled={total === 0}
        onClick={() => onSetCash(String(total))}
        className="h-10 w-full min-w-0 truncate"
      >
        Uang pas
      </Button>
      {QUICK_CASH.map((n) => (
        <Button
          key={n}
          type="button"
          size="sm"
          variant="secondary"
          onClick={() => onSetCash(String(n))}
          className="h-10 w-full min-w-0 truncate"
        >
          {n / 1000}rb
        </Button>
      ))}
    </div>
  );
}
