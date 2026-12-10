import { useEffect, useRef, useState } from "react";
import { id as idLocale } from "date-fns/locale";
import { CalendarIcon } from "lucide-react";
import type { Matcher } from "react-day-picker";

import { Button } from "@/components/ui/button";
import { Calendar } from "@/components/ui/calendar";
import {
  Popover,
  PopoverContent,
  PopoverTrigger,
} from "@/components/ui/popover";
import {
  Sheet,
  SheetContent,
  SheetHeader,
  SheetTitle,
} from "@/components/ui/sheet";
import {
  formatDateKey,
  formatIndoDayDate,
  parseDateKey,
} from "@/lib/workSchedule";
import { cn } from "@/lib/utils";

function useIsMobileViewport(): boolean {
  const [mobile, setMobile] = useState(() =>
    typeof window !== "undefined" && typeof window.matchMedia === "function"
      ? window.matchMedia("(max-width: 767px)").matches
      : false,
  );
  useEffect(() => {
    if (typeof window.matchMedia !== "function") return;
    const mql = window.matchMedia("(max-width: 767px)");
    const sync = () => setMobile(mql.matches);
    mql.addEventListener?.("change", sync);
    return () => mql.removeEventListener?.("change", sync);
  }, []);
  return mobile;
}

type DatePickerProps = {
  id?: string;
  value: string; // "YYYY-MM-DD"
  onChange: (value: string) => void;
  placeholder?: string;
  disabled?: boolean;
  disabledDays?: Matcher | Matcher[];
  holidayDates?: string[];
  className?: string;
  title?: string;
};

export function DatePicker({
  id,
  value,
  onChange,
  placeholder = "Pilih tanggal",
  disabled = false,
  disabledDays,
  holidayDates = [],
  className,
  title = "Pilih tanggal",
}: DatePickerProps) {
  const [open, setOpen] = useState(false);
  const triggerRef = useRef<HTMLButtonElement | null>(null);
  const isMobile = useIsMobileViewport();
  const selected = parseDateKey(value);

  const holidayMatchers = holidayDates
    .map(parseDateKey)
    .filter((d): d is Date => Boolean(d));

  const handleOpenChange = (next: boolean) => {
    setOpen(next);
    if (!next) {
      requestAnimationFrame(() => triggerRef.current?.focus());
    }
  };

  const handleSelect = (day: Date | undefined) => {
    if (!day) return;
    onChange(formatDateKey(day));
    handleOpenChange(false);
  };

  const triggerButton = (
    <Button
      ref={triggerRef}
      id={id}
      type="button"
      variant="outline"
      disabled={disabled}
      onClick={isMobile ? () => handleOpenChange(true) : undefined}
      className={cn(
        "min-h-11 w-full justify-start gap-2 text-left font-normal",
        !selected && "text-muted-foreground",
        className,
      )}
    >
      <CalendarIcon className="size-4 shrink-0 text-muted-foreground" />
      <span className="truncate">
        {value ? formatIndoDayDate(value) : placeholder}
      </span>
    </Button>
  );

  const calendarNode = (
    <Calendar
      mode="single"
      locale={idLocale}
      weekStartsOn={1}
      selected={selected}
      defaultMonth={selected}
      disabled={disabledDays}
      modifiers={
        holidayMatchers.length > 0 ? { holiday: holidayMatchers } : undefined
      }
      modifiersClassNames={
        holidayMatchers.length > 0
          ? { holiday: "text-rose-600 font-semibold underline decoration-dotted" }
          : undefined
      }
      onSelect={handleSelect}
      className="[--cell-size:2.75rem]"
    />
  );

  if (isMobile) {
    return (
      <>
        {triggerButton}
        <Sheet open={open} onOpenChange={handleOpenChange}>
          <SheetContent side="bottom" className="rounded-t-2xl pb-6">
            <SheetHeader>
              <SheetTitle>{title}</SheetTitle>
            </SheetHeader>
            <div className="mt-2 flex justify-center">{calendarNode}</div>
          </SheetContent>
        </Sheet>
      </>
    );
  }

  return (
    <Popover open={open} onOpenChange={handleOpenChange}>
      <PopoverTrigger render={triggerButton} />
      <PopoverContent align="start" className="z-[60] w-auto p-0">
        {calendarNode}
      </PopoverContent>
    </Popover>
  );
}
