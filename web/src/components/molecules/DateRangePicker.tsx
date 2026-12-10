import { useEffect, useRef, useState } from "react";
import { id as idLocale } from "date-fns/locale";
import { CalendarIcon } from "lucide-react";
import type { DateRange, Matcher } from "react-day-picker";

import { Badge } from "@/components/ui/badge";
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
  countInclusiveDays,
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

type DateRangePickerProps = {
  id?: string;
  startDate: string; // "YYYY-MM-DD"
  endDate: string; // "YYYY-MM-DD"
  onChange: (next: { startDate: string; endDate: string }) => void;
  placeholder?: string;
  disabled?: boolean;
  disabledDays?: Matcher | Matcher[];
  holidayDates?: string[];
  overlapDates?: string[];
  className?: string;
  title?: string;
};

export function DateRangePicker({
  id,
  startDate,
  endDate,
  onChange,
  placeholder = "Pilih tanggal mulai & selesai",
  disabled = false,
  disabledDays,
  holidayDates = [],
  overlapDates = [],
  className,
  title = "Pilih rentang tanggal",
}: DateRangePickerProps) {
  const [open, setOpen] = useState(false);
  const [awaitingEnd, setAwaitingEnd] = useState(false);
  const triggerRef = useRef<HTMLButtonElement | null>(null);
  const isMobile = useIsMobileViewport();

  const fromDate = parseDateKey(startDate);
  const toDate = parseDateKey(endDate);
  const selectedRange: DateRange | undefined = fromDate
    ? { from: fromDate, to: toDate }
    : undefined;

  const holidayMatchers = holidayDates
    .map(parseDateKey)
    .filter((d): d is Date => Boolean(d));
  const overlapMatchers = overlapDates
    .map(parseDateKey)
    .filter((d): d is Date => Boolean(d));

  const dayCount = countInclusiveDays(startDate, endDate);

  const handleOpenChange = (next: boolean) => {
    setOpen(next);
    if (next) {
      setAwaitingEnd(false);
    } else {
      requestAnimationFrame(() => triggerRef.current?.focus());
    }
  };

  const handleSelect = (next: DateRange | undefined, triggerDay: Date) => {
    if (!awaitingEnd) {
      // Klik pertama: mulai rentang baru dari tanggal yang diklik
      const key = formatDateKey(triggerDay);
      onChange({ startDate: key, endDate: key });
      setAwaitingEnd(true);
      return;
    }

    // Klik kedua: selesaikan rentang & tutup picker
    if (next?.from) {
      const fromKey = formatDateKey(next.from);
      const toKey = next.to ? formatDateKey(next.to) : fromKey;
      onChange({ startDate: fromKey, endDate: toKey });
    }
    setAwaitingEnd(false);
    handleOpenChange(false);
  };

  const labelText =
    startDate && endDate
      ? startDate === endDate
        ? formatIndoDayDate(startDate)
        : `${formatIndoDayDate(startDate)} – ${formatIndoDayDate(endDate)}`
      : placeholder;

  const triggerButton = (
    <Button
      ref={triggerRef}
      id={id}
      type="button"
      variant="outline"
      disabled={disabled}
      onClick={isMobile ? () => handleOpenChange(true) : undefined}
      className={cn(
        "min-h-11 w-full justify-between gap-2 text-left font-normal",
        !startDate && "text-muted-foreground",
        className,
      )}
    >
      <span className="flex min-w-0 items-center gap-2">
        <CalendarIcon className="size-4 shrink-0 text-muted-foreground" />
        <span className="truncate">{labelText}</span>
      </span>
      {dayCount > 0 && (
        <Badge variant="secondary" className="shrink-0">
          {dayCount} hari
        </Badge>
      )}
    </Button>
  );

  const calendarNode = (
    <Calendar
      mode="range"
      locale={idLocale}
      weekStartsOn={1}
      selected={selectedRange}
      defaultMonth={fromDate}
      disabled={disabledDays}
      modifiers={{
        ...(holidayMatchers.length > 0 ? { holiday: holidayMatchers } : {}),
        ...(overlapMatchers.length > 0 ? { overlap: overlapMatchers } : {}),
      }}
      modifiersClassNames={{
        holiday: "text-rose-600 font-semibold underline decoration-dotted",
        overlap: "line-through opacity-50",
      }}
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
