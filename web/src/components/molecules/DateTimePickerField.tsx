import { useState } from "react";
import { format } from "date-fns";
import { id as idLocale } from "date-fns/locale";
import { CalendarIcon, X } from "lucide-react";

import { Button } from "@/components/ui/button";
import { Calendar } from "@/components/ui/calendar";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import {
  Popover,
  PopoverContent,
  PopoverTrigger,
} from "@/components/ui/popover";
import { cn } from "@/lib/utils";

type DateTimePickerFieldProps = {
  id: string;
  label: string;
  value: string; // YYYY-MM-DDTHH:mm (WIB) atau ""
  minDate?: Date;
  clearable?: boolean;
  disabled?: boolean;
  error?: string | null;
  onChange: (value: string) => void;
};

function parseLocalDate(val: string): Date | undefined {
  if (!val) return undefined;
  const datePart = val.split("T")[0];
  if (!datePart) return undefined;
  const [y, m, d] = datePart.split("-").map(Number);
  if (!y || !m || !d) return undefined;
  return new Date(y, m - 1, d);
}

function parseLocalTime(val: string): string {
  if (!val || !val.includes("T")) return "00:00";
  return val.split("T")[1]?.slice(0, 5) || "00:00";
}

function toYMD(date: Date): string {
  const y = date.getFullYear();
  const m = String(date.getMonth() + 1).padStart(2, "0");
  const d = String(date.getDate()).padStart(2, "0");
  return `${y}-${m}-${d}`;
}

export function DateTimePickerField({
  id,
  label,
  value,
  minDate,
  clearable = false,
  disabled = false,
  error,
  onChange,
}: DateTimePickerFieldProps) {
  const [open, setOpen] = useState(false);

  const selectedDate = parseLocalDate(value);
  const timePart = parseLocalTime(value);

  const handleSelectDate = (date: Date | undefined) => {
    if (!date) return;
    const nextTime = value ? timePart : "00:00";
    onChange(`${toYMD(date)}T${nextTime}`);
    setOpen(false);
  };

  const handleTimeChange = (nextTime: string) => {
    const baseDate = selectedDate ?? new Date();
    onChange(`${toYMD(baseDate)}T${nextTime || "00:00"}`);
  };

  const displayText = selectedDate
    ? `${format(selectedDate, "dd MMM yyyy", { locale: idLocale })}, ${timePart}`
    : "Pilih tanggal & jam";

  const minDay = minDate
    ? new Date(minDate.getFullYear(), minDate.getMonth(), minDate.getDate())
    : undefined;

  return (
    <div className="space-y-2">
      <div className="flex items-center justify-between gap-2">
        <Label htmlFor={id}>{label}</Label>
        {clearable && value && (
          <Button
            type="button"
            variant="ghost"
            size="xs"
            disabled={disabled}
            onClick={() => onChange("")}
            className="h-5 px-1.5 text-xs text-muted-foreground hover:text-foreground"
          >
            <X className="size-3" />
            Hapus
          </Button>
        )}
      </div>

      <div className="flex items-center gap-2">
        <Popover open={open} onOpenChange={setOpen}>
          <PopoverTrigger
            render={
              <Button
                id={id}
                type="button"
                variant="outline"
                disabled={disabled}
                className={cn(
                  "flex-1 justify-start text-left font-normal",
                  !selectedDate && "text-muted-foreground",
                )}
              >
                <CalendarIcon className="size-4 shrink-0 text-muted-foreground" />
                <span className="truncate">{displayText}</span>
              </Button>
            }
          />
          <PopoverContent align="start" className="z-[60] w-auto p-0">
            <Calendar
              mode="single"
              locale={idLocale}
              weekStartsOn={1}
              selected={selectedDate}
              onSelect={handleSelectDate}
              disabled={minDay ? { before: minDay } : undefined}
              autoFocus
            />
          </PopoverContent>
        </Popover>

        <Input
          type="time"
          step={60}
          aria-label={`Jam ${label}`}
          value={value ? timePart : ""}
          onChange={(e) => handleTimeChange(e.target.value)}
          disabled={disabled}
          className="w-28 shrink-0"
        />
      </div>

      {error && <p className="text-xs text-destructive">{error}</p>}
    </div>
  );
}
