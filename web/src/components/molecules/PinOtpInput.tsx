import { useState, type Ref } from "react";
import { REGEXP_ONLY_DIGITS } from "input-otp";
import { Eye, EyeOff } from "lucide-react";

import {
  InputOTP,
  InputOTPGroup,
  InputOTPSlot,
} from "@/components/ui/input-otp";
import { cn } from "@/lib/utils";

type PinOtpInputProps = {
  id?: string;
  inputRef?: Ref<HTMLInputElement>;
  value: string;
  onChange: (value: string) => void;
  onComplete?: (value: string) => void;
  disabled?: boolean;
  autoFocus?: boolean;
  invalid?: boolean;
  ariaLabel?: string;
  showVisibilityToggle?: boolean;
};

/**
 * Input PIN 6 angka (3 + 3 kotak terpisah celah) memakai shadcn InputOTP.
 * Mendukung toggle tampilkan/sembunyikan angka, 3 status visual jelas
 * (kosong, terisi, aktif dengan ring hijau 2px tanpa layout shift),
 * dan responsif pada layar <400px.
 */
export function PinOtpInput({
  id,
  inputRef,
  value,
  onChange,
  onComplete,
  disabled = false,
  autoFocus = false,
  invalid = false,
  ariaLabel = "PIN 6 angka",
  showVisibilityToggle = true,
}: PinOtpInputProps) {
  const [revealed, setRevealed] = useState(false);

  const renderSlot = (index: number) => {
    const filled = index < value.length;
    return (
      <div key={index} className="relative">
        <InputOTPSlot
          index={index}
          aria-label={`Digit ${index + 1} dari 6`}
          aria-invalid={invalid}
          className={cn(
            "h-12 w-10 rounded-[var(--radius-md)] border text-lg font-semibold select-none transition-colors first:rounded-[var(--radius-md)] last:rounded-[var(--radius-md)]",
            "max-[359px]:h-11 max-[359px]:w-9 min-[400px]:h-14 min-[400px]:w-12 min-[400px]:text-xl",
            revealed
              ? "text-foreground"
              : "text-transparent caret-transparent",
            // Keadaan kosong vs terisi
            filled
              ? "border-foreground/40 bg-background dark:border-foreground/45 dark:bg-background"
              : "border-border bg-background dark:bg-background",
            // Keadaan aktif: ring hijau 2px tanpa bergeser tata letak (nonaktif saat disabled)
            disabled
              ? "cursor-not-allowed opacity-60 data-[active=true]:border-border data-[active=true]:ring-0 [&_.animate-caret-blink]:hidden"
              : "data-[active=true]:z-10 data-[active=true]:border-primary data-[active=true]:ring-2 data-[active=true]:ring-primary/35",
            // Keadaan invalid
            invalid &&
              "border-destructive data-[active=true]:border-destructive data-[active=true]:ring-destructive/25 dark:data-[active=true]:aria-invalid:ring-destructive/25",
          )}
        />
        {filled && !revealed && (
          <span
            aria-hidden="true"
            className="pointer-events-none absolute inset-0 flex items-center justify-center"
          >
            <span className="size-2.5 rounded-full bg-foreground" />
          </span>
        )}
      </div>
    );
  };

  return (
    <div className="flex max-w-full items-center justify-center gap-1 min-[400px]:gap-2">
      <InputOTP
        id={id}
        ref={inputRef}
        maxLength={6}
        pattern={REGEXP_ONLY_DIGITS}
        inputMode="numeric"
        autoComplete="one-time-code"
        autoFocus={autoFocus}
        disabled={disabled}
        aria-label={ariaLabel}
        value={value}
        pasteTransformer={(pasted) => pasted.replace(/\D/g, "").slice(0, 6)}
        onChange={(next) => onChange(next.replace(/\D/g, "").slice(0, 6))}
        onComplete={onComplete}
        containerClassName="justify-center gap-2 min-[400px]:gap-4"
      >
        <InputOTPGroup className="gap-1 rounded-none has-aria-invalid:border-transparent has-aria-invalid:ring-0 dark:has-aria-invalid:ring-0 min-[400px]:gap-1.5">
          {[0, 1, 2].map(renderSlot)}
        </InputOTPGroup>
        <InputOTPGroup className="gap-1 rounded-none has-aria-invalid:border-transparent has-aria-invalid:ring-0 dark:has-aria-invalid:ring-0 min-[400px]:gap-1.5">
          {[3, 4, 5].map(renderSlot)}
        </InputOTPGroup>
      </InputOTP>

      {showVisibilityToggle && (
        <button
          type="button"
          disabled={disabled}
          onClick={() => setRevealed((prev) => !prev)}
          aria-label={revealed ? "Sembunyikan PIN" : "Tampilkan PIN"}
          aria-pressed={revealed}
          className="inline-flex size-8 shrink-0 items-center justify-center rounded-lg text-muted-foreground transition-colors hover:bg-muted hover:text-foreground focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring disabled:pointer-events-none disabled:opacity-50 min-[400px]:size-9"
        >
          {revealed ? (
            <EyeOff className="size-4" aria-hidden="true" />
          ) : (
            <Eye className="size-4" aria-hidden="true" />
          )}
        </button>
      )}
    </div>
  );
}
