import { Eye, Printer, RefreshCw } from "lucide-react";

import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Label } from "@/components/ui/label";
import { RadioGroup, RadioGroupItem } from "@/components/ui/radio-group";
import { Separator } from "@/components/ui/separator";
import { Skeleton } from "@/components/ui/skeleton";
import { Switch } from "@/components/ui/switch";
import type {
  ConnectedPrinterInfo,
  PrinterStatus,
  PrintOutputMode,
} from "@/lib/printer/types";
import { cn } from "@/lib/utils";

export type PrintReceiptProps = {
  printEnabled: boolean;
  outputMode: PrintOutputMode;
  status: PrinterStatus;
  printer: ConnectedPrinterInfo | null;
  isBrowserSupported: boolean;
  disabled?: boolean;
  onTogglePrint: (enabled: boolean) => void;
  onChangeOutput: (mode: PrintOutputMode) => void;
  onConnectPrinter: () => void;
  onCheckPrinter: () => void;
  onPreview: () => void;
};

function statusView(
  status: PrinterStatus,
  printer: ConnectedPrinterInfo | null,
): { label: string; className: string } {
  switch (status) {
    case "checking":
      return {
        label: "Memeriksa...",
        className: "bg-muted text-muted-foreground",
      };
    case "connected":
      return {
        label: `Printer terhubung: ${printer?.name ?? "Printer"}`,
        className: "bg-emerald-600 text-white hover:bg-emerald-600",
      };
    case "permission_denied":
      return {
        label: "Izin ditolak",
        className: "bg-destructive text-destructive-foreground",
      };
    case "unsupported":
      return {
        label: "Browser tidak mendukung",
        className: "bg-amber-500 text-white hover:bg-amber-500",
      };
    default:
      return {
        label: "Printer tidak ditemukan",
        className: "bg-amber-500 text-white hover:bg-amber-500",
      };
  }
}

export function PrintReceiptSection({
  printEnabled,
  outputMode,
  status,
  printer,
  isBrowserSupported,
  disabled,
  onTogglePrint,
  onChangeOutput,
  onConnectPrinter,
  onCheckPrinter,
  onPreview,
}: PrintReceiptProps) {
  const badge = statusView(status, printer);

  return (
    <div className="w-full min-w-0 max-w-full space-y-3 rounded-lg border bg-muted/20 p-3">
      <div className="flex min-w-0 items-center justify-between gap-3">
        <Label
          htmlFor="print-receipt-switch"
          className="flex min-w-0 cursor-pointer items-center gap-2 text-sm font-medium"
        >
          <Printer className="size-4 shrink-0 text-muted-foreground" />
          <span className="truncate">Cetak struk</span>
        </Label>
        <Switch
          id="print-receipt-switch"
          checked={printEnabled}
          onCheckedChange={onTogglePrint}
          disabled={disabled}
          className="shrink-0"
        />
      </div>

      {printEnabled && (
        <>
          <Separator />
          <div className="min-w-0 space-y-2.5">
            <div className="flex min-w-0 flex-wrap items-center gap-2">
              {status === "checking" ? (
                <div aria-busy="true" className="flex items-center gap-2">
                  <span className="sr-only">Memeriksa status printer</span>
                  <Skeleton className="h-5 w-32 rounded-full motion-reduce:animate-none" />
                </div>
              ) : (
                <Badge
                  className={cn(
                    "max-w-full whitespace-normal text-left",
                    badge.className,
                  )}
                >
                  {badge.label}
                </Badge>
              )}
              <div className="flex min-w-0 flex-wrap gap-2">
                {isBrowserSupported && status !== "connected" && (
                  <Button
                    type="button"
                    size="sm"
                    variant="outline"
                    onClick={onConnectPrinter}
                    disabled={disabled || status === "checking"}
                    className="h-9 text-sm"
                  >
                    Hubungkan Printer
                  </Button>
                )}
                <Button
                  type="button"
                  size="sm"
                  variant="ghost"
                  onClick={onCheckPrinter}
                  disabled={disabled || status === "checking"}
                  title="Cek ulang printer"
                  className="h-9 text-sm"
                >
                  <RefreshCw className="size-3.5 shrink-0" />
                  Cek ulang
                </Button>
                <Button
                  type="button"
                  size="sm"
                  variant="ghost"
                  onClick={onPreview}
                  disabled={disabled}
                  className="h-9 text-sm"
                >
                  <Eye className="size-3.5 shrink-0" />
                  Pratinjau
                </Button>
              </div>
            </div>

            {!isBrowserSupported && (
              <p className="text-xs text-muted-foreground">
                Browser ini tidak mendukung Web Serial/WebUSB (gunakan Chrome/Edge
                desktop untuk printer thermal). Otomatis memakai PDF.
              </p>
            )}

            <RadioGroup
              value={outputMode}
              onValueChange={(v) =>
                onChangeOutput(v === "printer" ? "printer" : "pdf")
              }
              className="flex flex-wrap gap-x-4 gap-y-2 pt-1"
              disabled={disabled}
            >
              <div className="flex items-center gap-2">
                <RadioGroupItem
                  id="out-printer"
                  value="printer"
                  disabled={status !== "connected"}
                />
                <Label
                  htmlFor="out-printer"
                  className={
                    status !== "connected"
                      ? "text-xs text-muted-foreground"
                      : "cursor-pointer text-xs"
                  }
                >
                  Printer thermal
                </Label>
              </div>
              <div className="flex items-center gap-2">
                <RadioGroupItem id="out-pdf" value="pdf" />
                <Label htmlFor="out-pdf" className="cursor-pointer text-xs">
                  PDF
                </Label>
              </div>
            </RadioGroup>
          </div>
        </>
      )}
    </div>
  );
}
