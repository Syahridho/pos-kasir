import { useLayoutEffect, useRef, type InputHTMLAttributes } from "react";

import { Input } from "@/components/ui/input";
import { formatThousandsId } from "@/lib/format";
import { cn } from "@/lib/utils";

type CurrencyInputProps = Omit<
  InputHTMLAttributes<HTMLInputElement>,
  "type" | "value" | "onChange" | "inputMode"
> & {
  value: number;
  onChange: (value: number) => void;
  min?: number;
  maxDigits?: number;
};

export function CurrencyInput({
  value,
  onChange,
  min = 0,
  maxDigits = 12,
  className,
  placeholder = "0",
  ...props
}: CurrencyInputProps) {
  const inputRef = useRef<HTMLInputElement | null>(null);
  const pendingDigitsBeforeCursorRef = useRef<number | null>(null);

  const safeValue = Number.isFinite(value) ? Math.max(min, Math.trunc(value)) : 0;
  const display = safeValue > 0 ? formatThousandsId(safeValue) : "";

  useLayoutEffect(() => {
    const targetDigits = pendingDigitsBeforeCursorRef.current;
    pendingDigitsBeforeCursorRef.current = null;
    const el = inputRef.current;
    if (targetDigits === null || !el || document.activeElement !== el) {
      return;
    }

    let seenDigits = 0;
    let cursorPos = 0;
    while (cursorPos < display.length && seenDigits < targetDigits) {
      if (/\d/.test(display[cursorPos])) {
        seenDigits += 1;
      }
      cursorPos += 1;
    }
    el.setSelectionRange(cursorPos, cursorPos);
  }, [display]);

  const handleChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    const raw = e.target.value;
    const sel = e.target.selectionStart ?? raw.length;
    const rawDigitsBefore = raw.slice(0, sel).replace(/\D/g, "").length;

    const allDigitsRaw = raw.replace(/\D/g, "");
    const strippedLeading = allDigitsRaw.replace(/^0+(?=\d)/, "");
    const leadingRemoved = allDigitsRaw.length - strippedLeading.length;
    const digits = strippedLeading.slice(0, maxDigits);

    const parsed = digits ? parseInt(digits, 10) : 0;
    const nextValue = Math.max(min, parsed);

    const adjustedDigitsBefore = Math.max(
      0,
      Math.min(digits.length, rawDigitsBefore - leadingRemoved),
    );
    pendingDigitsBeforeCursorRef.current = adjustedDigitsBefore;

    onChange(nextValue);
  };

  return (
    <div className="relative">
      <span
        aria-hidden="true"
        className="pointer-events-none absolute top-1/2 left-3 -translate-y-1/2 text-sm text-muted-foreground"
      >
        Rp
      </span>
      <Input
        ref={inputRef}
        {...props}
        type="text"
        inputMode="numeric"
        value={display}
        onChange={handleChange}
        placeholder={placeholder}
        className={cn("pl-9 tabular-nums", className)}
      />
    </div>
  );
}
