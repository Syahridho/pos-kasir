import { useCallback, useEffect, useRef, useState } from "react";
import { format } from "date-fns";
import { id as idLocale } from "date-fns/locale";
import {
  AlertTriangle,
  CalendarIcon,
  Download,
  FileSpreadsheet,
  FileText,
  Loader2,
  Search,
  X,
} from "lucide-react";
import type { DateRange } from "react-day-picker";
import { Bar, BarChart, CartesianGrid, XAxis, YAxis } from "recharts";

import { PaymentProofModal } from "@/components/organisms/PaymentProofModal";
import { SaleDetailSheet } from "@/components/organisms/SaleDetailSheet";
import { ShiftHistoryPanel } from "@/components/organisms/ShiftHistoryPanel";
import { VoidSaleDialog } from "@/components/organisms/VoidSaleDialog";
import { PosLayout } from "@/components/templates/PosLayout";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Calendar } from "@/components/ui/calendar";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import {
  ChartContainer,
  ChartTooltip,
  ChartTooltipContent,
} from "@/components/ui/chart";
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuGroup,
  DropdownMenuItem,
  DropdownMenuLabel,
  DropdownMenuTrigger,
} from "@/components/ui/dropdown-menu";
import { Input } from "@/components/ui/input";
import {
  Popover,
  PopoverContent,
  PopoverTrigger,
} from "@/components/ui/popover";
import {
  Select,
  SelectContent,
  SelectGroup,
  SelectItem,
  SelectLabel,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import { Skeleton } from "@/components/ui/skeleton";
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from "@/components/ui/table";
import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs";
import type {
  GetSalesReportResponse,
  SaleSummaryRow,
} from "@/gen/pos/v1/report_pb";
import { PaymentMethod } from "@/gen/pos/v1/sale_pb";
import type { GetShiftDetailResponse } from "@/gen/pos/v1/shift_pb";
import type { ShiftData } from "@/hooks/useShift";
import type { Employee } from "@/lib/auth";
import { formatRupiah } from "@/lib/format";
import type { ReceiptData } from "@/lib/receiptEscPos";
import {
  formatWibDateTime,
  getPresetRange,
  toWibDateStr,
  type ReportFilters,
  type ReportTab,
} from "@/lib/reportFilter";
import { cn } from "@/lib/utils";

type ReportsViewProps = {
  isOwner: boolean;
  filters: ReportFilters;
  onFiltersChange: (next: Partial<ReportFilters>) => void;
  sales: SaleSummaryRow[];
  hasMore: boolean;
  isLoadingList: boolean;
  isLoadingMore: boolean;
  listError: string | null;
  report: GetSalesReportResponse | null;
  isLoadingReport: boolean;
  reportError: string | null;
  cashiers: Employee[];
  isExporting: boolean;
  onRetry: () => void;
  onLoadMore: () => void;
  onExportExcel: () => void;
  onExportPdf: () => void;
  detailOpen: boolean;
  detailReceipt: ReceiptData | null;
  detailLoading: boolean;
  detailError: string | null;
  onOpenDetail: (saleId: string) => void;
  onDetailOpenChange: (open: boolean) => void;
  onReprintReceipt: (receipt: ReceiptData) => void;
  onMarkReviewed?: (saleId: string) => void;
  qrisProofEnabled?: boolean;
  onFetchProofUrl?: (
    proofId: string,
  ) => Promise<{ url: string; expiresAt: string }>;
  onUploadProof?: (
    transactionId: string,
    bytes: Uint8Array,
    mimeType: string,
  ) => Promise<void>;
  onDeleteProof?: (proofId: string) => Promise<void>;
  voidOpen: boolean;
  voidTarget: ReceiptData | null;
  onOpenVoid: (receipt: ReceiptData) => void;
  onVoidOpenChange: (open: boolean) => void;
  onVoidSuccess: () => void;
  shifts: ShiftData[];
  isLoadingShifts: boolean;
  shiftsError: string | null;
  onRetryShifts: () => void;
  onFetchShiftDetail: (shiftId: string) => Promise<GetShiftDetailResponse>;
};

function parseDayLocal(ymd: string): Date | undefined {
  if (!/^\d{4}-\d{2}-\d{2}$/.test(ymd)) return undefined;
  const [y, m, d] = ymd.split("-").map(Number);
  return new Date(y, m - 1, d);
}

function useHorizontalScrollFade(depKey: string) {
  const containerRef = useRef<HTMLDivElement | null>(null);
  const [canLeft, setCanLeft] = useState(false);
  const [canRight, setCanRight] = useState(false);

  const onScroll = useCallback(() => {
    const el = containerRef.current;
    if (!el) return;
    setCanLeft(el.scrollLeft > 4);
    setCanRight(el.scrollLeft + el.clientWidth < el.scrollWidth - 4);
  }, []);

  useEffect(() => {
    const el = containerRef.current;
    if (!el) return;
    queueMicrotask(onScroll);
    const ro =
      typeof ResizeObserver !== "undefined"
        ? new ResizeObserver(onScroll)
        : null;
    ro?.observe(el);
    window.addEventListener("resize", onScroll);
    return () => {
      ro?.disconnect();
      window.removeEventListener("resize", onScroll);
    };
  }, [onScroll, depKey]);

  return { containerRef, canLeft, canRight, onScroll };
}

export function ReportsView({
  isOwner,
  filters,
  onFiltersChange,
  sales,
  hasMore,
  isLoadingList,
  isLoadingMore,
  listError,
  report,
  isLoadingReport,
  reportError,
  cashiers,
  isExporting,
  onRetry,
  onLoadMore,
  onExportExcel,
  onExportPdf,
  detailOpen,
  detailReceipt,
  detailLoading,
  detailError,
  onOpenDetail,
  onDetailOpenChange,
  onReprintReceipt,
  onMarkReviewed,
  qrisProofEnabled = false,
  onFetchProofUrl,
  onUploadProof,
  onDeleteProof,
  voidOpen,
  voidTarget,
  onOpenVoid,
  onVoidOpenChange,
  onVoidSuccess,
  shifts,
  isLoadingShifts,
  shiftsError,
  onRetryShifts,
  onFetchShiftDetail,
}: ReportsViewProps) {
  const [calendarOpen, setCalendarOpen] = useState(false);
  const [productSort, setProductSort] = useState<"revenue" | "qty">("revenue");
  const [proofModalId, setProofModalId] = useState<string | null>(null);

  const rangeValue: DateRange = {
    from: parseDayLocal(filters.from),
    to: parseDayLocal(filters.to),
  };

  const rangeLabel =
    filters.from === filters.to
      ? rangeValue.from
        ? format(rangeValue.from, "dd MMM yyyy", { locale: idLocale })
        : filters.from
      : `${rangeValue.from ? format(rangeValue.from, "dd MMM", { locale: idLocale }) : filters.from} - ${rangeValue.to ? format(rangeValue.to, "dd MMM yyyy", { locale: idLocale }) : filters.to}`;

  const sortedProducts = [...(report?.topProducts ?? [])].sort((a, b) =>
    productSort === "qty"
      ? Number(b.totalQty) - Number(a.totalQty)
      : Number(b.totalRevenue) - Number(a.totalRevenue),
  );

  const summary = report?.summary;
  const trendData = (report?.trend ?? []).map((t) => ({
    label: t.label,
    omzet: Number(t.netRevenue),
    transaksi: Number(t.transactionCount),
  }));

  const defaultToday = getPresetRange("today");
  const hasNonDefaultFilters =
    filters.search !== "" ||
    filters.cashierId !== "" ||
    filters.paymentMethod !== "" ||
    filters.status !== "" ||
    filters.onlyNeedsReview ||
    filters.from !== defaultToday.from ||
    filters.to !== defaultToday.to;

  const needsReviewCount = sales.filter((s) => s.needsReview).length;

  const selectedCashierLabel = filters.cashierId
    ? (() => {
        const found = cashiers.find((c) => c.id === filters.cashierId);
        return found ? found.name || found.email : "Semua kasir";
      })()
    : "Semua kasir";
  const selectedMethodLabel =
    filters.paymentMethod === "cash"
      ? "Cash"
      : filters.paymentMethod === "qris"
        ? "QRIS"
        : "Semua metode";
  const selectedStatusLabel =
    filters.status === "paid"
      ? "Berhasil"
      : filters.status === "voided"
        ? "Dibatalkan"
        : "Semua status";

  const {
    containerRef: presetRef,
    canLeft: presetCanLeft,
    canRight: presetCanRight,
    onScroll: onPresetScroll,
  } = useHorizontalScrollFade(`${isOwner}`);
  const {
    containerRef: tabsRef,
    canLeft: tabsCanLeft,
    canRight: tabsCanRight,
    onScroll: onTabsScroll,
  } = useHorizontalScrollFade(`${isOwner}-${filters.tab}`);

  const activeTabValue = isOwner
    ? filters.tab
    : filters.tab === "shift"
      ? "shift"
      : "transaksi";

  const handleTabChange = (nextTab: ReportTab) => {
    onFiltersChange({ tab: nextTab });
    requestAnimationFrame(() => {
      const container = tabsRef.current;
      if (!container) return;
      const activeEl = container.querySelector<HTMLElement>(
        `[role="tab"][data-value="${nextTab}"], [role="tab"][aria-selected="true"]`,
      );
      if (activeEl && typeof activeEl.scrollIntoView === "function") {
        const reduced =
          typeof window.matchMedia === "function" &&
          window.matchMedia("(prefers-reduced-motion: reduce)").matches;
        activeEl.scrollIntoView({
          behavior: reduced ? "auto" : "smooth",
          inline: "center",
          block: "nearest",
        });
      }
    });
  };

  return (
    <PosLayout>
      <div className="w-full min-w-0 max-w-full space-y-4 overflow-x-clip">
        <div className="flex min-w-0 flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
          <div className="min-w-0 flex-1">
            <h1 className="truncate text-lg font-semibold text-foreground">
              {isOwner ? "Laporan Penjualan & Riwayat" : "Riwayat Transaksi Saya"}
            </h1>
            <p className="text-sm text-muted-foreground">
              {isOwner
                ? "Pantau omzet, rincian transaksi, pembatalan, dan ekspor laporan (WIB)."
                : "Daftar transaksi Anda dalam 7 hari terakhir (WIB)."}
            </p>
          </div>

          {isOwner && (
            <DropdownMenu>
              <DropdownMenuTrigger
                render={
                  <Button
                    variant="outline"
                    disabled={isExporting || isLoadingReport}
                    className="h-10 w-full shrink-0 sm:w-auto"
                  >
                    {isExporting ? (
                      <Loader2 className="size-4 animate-spin" />
                    ) : (
                      <Download className="size-4" />
                    )}
                    Ekspor
                  </Button>
                }
              />
              <DropdownMenuContent align="end">
                <DropdownMenuGroup>
                  <DropdownMenuLabel>Format Laporan</DropdownMenuLabel>
                  <DropdownMenuItem onClick={onExportExcel}>
                    <FileSpreadsheet />
                    Excel (.xlsx)
                  </DropdownMenuItem>
                  <DropdownMenuItem
                    disabled={!report}
                    onClick={onExportPdf}
                  >
                    <FileText />
                    PDF (A4)
                  </DropdownMenuItem>
                </DropdownMenuGroup>
              </DropdownMenuContent>
            </DropdownMenu>
          )}
        </div>

        {/* Card Filter */}
        <div className="min-w-0 max-w-full space-y-3 rounded-lg border bg-background p-3 shadow-xs sm:p-4">
          <div className="flex min-w-0 flex-col gap-2 sm:flex-row sm:items-center sm:justify-between">
            <Popover open={calendarOpen} onOpenChange={setCalendarOpen}>
              <PopoverTrigger
                render={
                  <Button
                    type="button"
                    variant="outline"
                    className="h-10 w-full min-w-0 justify-start gap-2 font-normal sm:w-auto"
                  >
                    <CalendarIcon className="size-4 shrink-0 text-muted-foreground" />
                    <span className="truncate">{rangeLabel}</span>
                  </Button>
                }
              />
              <PopoverContent align="start" className="z-50 w-auto max-w-[calc(100vw-1.5rem)] p-0">
                <Calendar
                  mode="range"
                  locale={idLocale}
                  weekStartsOn={1}
                  numberOfMonths={1}
                  selected={rangeValue}
                  onSelect={(next) => {
                    if (!next?.from) return;
                    const fromStr = toWibDateStr(next.from);
                    const toStr = next.to ? toWibDateStr(next.to) : fromStr;
                    onFiltersChange({ from: fromStr, to: toStr });
                    if (next.from && next.to) setCalendarOpen(false);
                  }}
                />
              </PopoverContent>
            </Popover>

            <div className="relative min-w-0 max-w-full flex-1">
              <div
                ref={presetRef}
                onScroll={onPresetScroll}
                className="-mx-3 flex gap-2 overflow-x-auto px-3 no-scrollbar sm:mx-0 sm:flex-wrap sm:overflow-visible sm:px-0"
              >
                {(
                  [
                    ["today", "Hari ini"],
                    ["yesterday", "Kemarin"],
                    ["7d", "7 hari"],
                    ...(isOwner
                      ? ([
                          ["this_month", "Bulan ini"],
                          ["last_month", "Bulan lalu"],
                        ] as const)
                      : []),
                  ] as const
                ).map(([preset, label]) => {
                  const pRange = getPresetRange(preset);
                  const active =
                    filters.from === pRange.from && filters.to === pRange.to;
                  return (
                    <button
                      key={preset}
                      type="button"
                      onClick={() => onFiltersChange(pRange)}
                      className={cn(
                        "h-8 shrink-0 rounded-full border px-3 text-sm font-medium transition-colors",
                        active
                          ? "border-primary bg-primary text-primary-foreground"
                          : "border-border bg-background text-foreground hover:bg-muted",
                      )}
                    >
                      {label}
                    </button>
                  );
                })}
              </div>
              <div
                aria-hidden="true"
                className={cn(
                  "pointer-events-none absolute inset-y-0 -left-3 w-6 bg-gradient-to-r from-background to-transparent transition-opacity sm:hidden",
                  presetCanLeft ? "opacity-100" : "opacity-0",
                )}
              />
              <div
                aria-hidden="true"
                className={cn(
                  "pointer-events-none absolute inset-y-0 -right-3 w-6 bg-gradient-to-l from-background to-transparent transition-opacity sm:hidden",
                  presetCanRight ? "opacity-100" : "opacity-0",
                )}
              />
            </div>
          </div>

          <div className="relative w-full min-w-0">
            <Search className="pointer-events-none absolute top-3 left-3 size-4 shrink-0 text-muted-foreground" />
            <Input
              placeholder="Cari nomor struk..."
              value={filters.search}
              onChange={(e) => onFiltersChange({ search: e.target.value })}
              className="h-10 w-full pl-9 pr-10"
            />
            {filters.search && (
              <button
                type="button"
                aria-label="Hapus pencarian"
                onClick={() => onFiltersChange({ search: "" })}
                className="absolute top-0 right-0 flex size-10 items-center justify-center text-muted-foreground hover:text-foreground"
              >
                <X className="size-4" />
              </button>
            )}
          </div>

          <div
            className={cn(
              "grid min-w-0 grid-cols-1 gap-2 min-[420px]:grid-cols-2",
              isOwner ? "lg:grid-cols-3" : "lg:grid-cols-2",
            )}
          >
            {isOwner && (
              <div className="min-w-0 space-y-1">
                <span className="block text-xs text-muted-foreground">
                  Kasir
                </span>
                <Select
                  value={filters.cashierId || "all"}
                  onValueChange={(v) =>
                    onFiltersChange({ cashierId: !v || v === "all" ? "" : v })
                  }
                >
                  <SelectTrigger className="h-10 w-full min-w-0 data-[size=default]:h-10">
                    <SelectValue className="truncate">
                      {selectedCashierLabel}
                    </SelectValue>
                  </SelectTrigger>
                  <SelectContent>
                    <SelectGroup>
                      <SelectLabel>Kasir</SelectLabel>
                      <SelectItem value="all">Semua kasir</SelectItem>
                      {cashiers.map((c) => (
                        <SelectItem key={c.id} value={c.id}>
                          {c.name || c.email}
                        </SelectItem>
                      ))}
                    </SelectGroup>
                  </SelectContent>
                </Select>
              </div>
            )}

            <div className="min-w-0 space-y-1">
              <span className="block text-xs text-muted-foreground">
                Metode bayar
              </span>
              <Select
                value={filters.paymentMethod || "all"}
                onValueChange={(v) =>
                  onFiltersChange({
                    paymentMethod:
                      v === "cash" || v === "qris" ? v : "",
                  })
                }
              >
                <SelectTrigger className="h-10 w-full min-w-0 data-[size=default]:h-10">
                  <SelectValue className="truncate">
                    {selectedMethodLabel}
                  </SelectValue>
                </SelectTrigger>
                <SelectContent>
                  <SelectGroup>
                    <SelectLabel>Metode Bayar</SelectLabel>
                    <SelectItem value="all">Semua metode</SelectItem>
                    <SelectItem value="cash">Cash</SelectItem>
                    <SelectItem value="qris">QRIS</SelectItem>
                  </SelectGroup>
                </SelectContent>
              </Select>
            </div>

            <div className="min-w-0 space-y-1">
              <span className="block text-xs text-muted-foreground">
                Status
              </span>
              <Select
                value={filters.status || "all"}
                onValueChange={(v) =>
                  onFiltersChange({
                    status: v === "paid" || v === "voided" ? v : "",
                  })
                }
              >
                <SelectTrigger className="h-10 w-full min-w-0 data-[size=default]:h-10">
                  <SelectValue className="truncate">
                    {selectedStatusLabel}
                  </SelectValue>
                </SelectTrigger>
                <SelectContent>
                  <SelectGroup>
                    <SelectLabel>Status</SelectLabel>
                    <SelectItem value="all">Semua status</SelectItem>
                    <SelectItem value="paid">Berhasil</SelectItem>
                    <SelectItem value="voided">Dibatalkan</SelectItem>
                  </SelectGroup>
                </SelectContent>
              </Select>
            </div>
          </div>

          {(isOwner || hasNonDefaultFilters) && (
            <div className="flex min-w-0 flex-wrap items-center justify-between gap-2">
              {isOwner ? (
                <Button
                  type="button"
                  variant={filters.onlyNeedsReview ? "default" : "outline"}
                  onClick={() =>
                    onFiltersChange({
                      onlyNeedsReview: !filters.onlyNeedsReview,
                    })
                  }
                  className="h-10 w-full justify-center gap-2 sm:w-auto"
                >
                  <AlertTriangle className="size-4 shrink-0" />
                  <span>
                    Perlu ditinjau
                    {needsReviewCount > 0 ? ` (${needsReviewCount})` : ""}
                  </span>
                </Button>
              ) : (
                <span />
              )}

              {hasNonDefaultFilters && (
                <Button
                  type="button"
                  variant="ghost"
                  size="sm"
                  onClick={() =>
                    onFiltersChange({
                      ...defaultToday,
                      search: "",
                      cashierId: "",
                      paymentMethod: "",
                      status: "",
                      onlyNeedsReview: false,
                    })
                  }
                  className="h-10 px-2 text-xs text-muted-foreground"
                >
                  Reset filter
                </Button>
              )}
            </div>
          )}
        </div>

        <Tabs
          value={activeTabValue}
          onValueChange={(v) => handleTabChange(v as ReportTab)}
          className="min-w-0 max-w-full"
        >
          <div className="relative min-w-0 max-w-full">
            <div
              ref={tabsRef}
              onScroll={onTabsScroll}
              className="w-full min-w-0 overflow-x-auto no-scrollbar snap-x snap-proximity overscroll-x-contain rounded-lg bg-muted p-1"
            >
              {isOwner ? (
                <TabsList className="inline-flex h-auto w-max min-w-full justify-start gap-1 bg-transparent p-0">
                  <TabsTrigger
                    value="ringkasan"
                    data-value="ringkasan"
                    className="h-9 shrink-0 snap-start whitespace-nowrap px-3"
                  >
                    Ringkasan
                  </TabsTrigger>
                  <TabsTrigger
                    value="transaksi"
                    data-value="transaksi"
                    className="h-9 shrink-0 snap-start whitespace-nowrap px-3"
                  >
                    Transaksi
                  </TabsTrigger>
                  <TabsTrigger
                    value="produk"
                    data-value="produk"
                    className="h-9 shrink-0 snap-start whitespace-nowrap px-3"
                  >
                    Produk & Kategori
                  </TabsTrigger>
                  <TabsTrigger
                    value="shift"
                    data-value="shift"
                    className="h-9 shrink-0 snap-start whitespace-nowrap px-3"
                  >
                    Riwayat Shift
                  </TabsTrigger>
                </TabsList>
              ) : (
                <TabsList className="inline-flex h-auto w-max min-w-full justify-start gap-1 bg-transparent p-0">
                  <TabsTrigger
                    value="transaksi"
                    data-value="transaksi"
                    className="h-9 shrink-0 snap-start whitespace-nowrap px-3"
                  >
                    Transaksi
                  </TabsTrigger>
                  <TabsTrigger
                    value="shift"
                    data-value="shift"
                    className="h-9 shrink-0 snap-start whitespace-nowrap px-3"
                  >
                    Riwayat Shift
                  </TabsTrigger>
                </TabsList>
              )}
            </div>
            <div
              aria-hidden="true"
              className={cn(
                "pointer-events-none absolute inset-y-0 left-0 w-6 rounded-l-lg bg-gradient-to-r from-muted to-transparent transition-opacity",
                tabsCanLeft ? "opacity-100" : "opacity-0",
              )}
            />
            <div
              aria-hidden="true"
              className={cn(
                "pointer-events-none absolute inset-y-0 right-0 w-6 rounded-r-lg bg-gradient-to-l from-muted to-transparent transition-opacity",
                tabsCanRight ? "opacity-100" : "opacity-0",
              )}
            />
          </div>

          {isOwner && (
            <TabsContent value="ringkasan" className="space-y-4 pt-2">
              {isLoadingReport ? (
                <div aria-busy="true" className="space-y-4">
                  <span className="sr-only">Memuat ringkasan laporan</span>
                  <div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-5">
                    {Array.from({ length: 5 }).map((_, i) => (
                      <Skeleton
                        key={i}
                        className="h-24 w-full motion-reduce:animate-none"
                      />
                    ))}
                  </div>
                  <Skeleton className="h-64 w-full motion-reduce:animate-none" />
                </div>
              ) : reportError ? (
                <div className="flex items-center justify-between rounded-lg border bg-background p-4 text-sm">
                  <span className="text-destructive">{reportError}</span>
                  <Button variant="outline" size="sm" onClick={onRetry}>
                    Coba lagi
                  </Button>
                </div>
              ) : (
                <>
                  <div className="grid grid-cols-2 gap-3 lg:grid-cols-5">
                    <Card className="col-span-2 min-w-0 overflow-hidden lg:col-span-1">
                      <CardHeader className="p-3 pb-1 sm:p-4 sm:pb-1">
                        <CardTitle className="truncate text-xs font-medium text-muted-foreground">
                          Omzet Bersih
                        </CardTitle>
                      </CardHeader>
                      <CardContent className="p-3 pt-0 font-bold tabular-nums text-[clamp(1.125rem,5vw,1.5rem)] sm:p-4 sm:pt-0">
                        <span className="block truncate">
                          {formatRupiah(Number(summary?.netRevenue ?? 0))}
                        </span>
                      </CardContent>
                    </Card>
                    <Card className="min-w-0 overflow-hidden">
                      <CardHeader className="p-3 pb-1 sm:p-4 sm:pb-1">
                        <CardTitle className="truncate text-xs font-medium text-muted-foreground">
                          Transaksi Berhasil
                        </CardTitle>
                      </CardHeader>
                      <CardContent className="p-3 pt-0 font-bold tabular-nums text-[clamp(1.125rem,5vw,1.5rem)] sm:p-4 sm:pt-0">
                        <span className="block truncate">
                          {String(summary?.paidCount ?? 0)}
                        </span>
                      </CardContent>
                    </Card>
                    <Card className="min-w-0 overflow-hidden">
                      <CardHeader className="p-3 pb-1 sm:p-4 sm:pb-1">
                        <CardTitle className="truncate text-xs font-medium text-muted-foreground">
                          Rata-rata
                        </CardTitle>
                      </CardHeader>
                      <CardContent className="p-3 pt-0 font-bold tabular-nums text-[clamp(1.125rem,5vw,1.5rem)] sm:p-4 sm:pt-0">
                        <span className="block truncate">
                          {formatRupiah(Number(summary?.averageOrderValue ?? 0))}
                        </span>
                      </CardContent>
                    </Card>
                    <Card className="min-w-0 overflow-hidden">
                      <CardHeader className="p-3 pb-1 sm:p-4 sm:pb-1">
                        <CardTitle className="truncate text-xs font-medium text-muted-foreground">
                          Total Diskon
                        </CardTitle>
                      </CardHeader>
                      <CardContent className="p-3 pt-0 font-bold tabular-nums text-[clamp(1.125rem,5vw,1.5rem)] text-emerald-600 sm:p-4 sm:pt-0">
                        <span className="block truncate">
                          {formatRupiah(Number(summary?.totalDiscount ?? 0))}
                        </span>
                      </CardContent>
                    </Card>
                    <Card className="min-w-0 overflow-hidden">
                      <CardHeader className="p-3 pb-1 sm:p-4 sm:pb-1">
                        <CardTitle className="truncate text-xs font-medium text-muted-foreground">
                          Dibatalkan
                        </CardTitle>
                      </CardHeader>
                      <CardContent className="space-y-0.5 p-3 pt-0 sm:p-4 sm:pt-0">
                        <p className="truncate font-bold tabular-nums text-[clamp(1.125rem,5vw,1.5rem)] text-destructive">
                          {String(summary?.voidedCount ?? 0)}
                        </p>
                        <p className="truncate text-xs text-muted-foreground tabular-nums">
                          {formatRupiah(Number(summary?.voidedAmount ?? 0))}
                        </p>
                      </CardContent>
                    </Card>
                  </div>

                  <Card className="min-w-0 max-w-full overflow-hidden">
                    <CardHeader className="flex flex-wrap items-center justify-between gap-2 p-3 pb-2 sm:p-6 sm:pb-2">
                      <CardTitle className="min-w-0 truncate text-sm">
                        Tren Penjualan
                      </CardTitle>
                      <div className="flex shrink-0 gap-1">
                        <Button
                          type="button"
                          size="xs"
                          variant={
                            filters.groupBy === "day" ? "default" : "outline"
                          }
                          onClick={() => onFiltersChange({ groupBy: "day" })}
                        >
                          Per hari
                        </Button>
                        <Button
                          type="button"
                          size="xs"
                          variant={
                            filters.groupBy === "hour" ? "default" : "outline"
                          }
                          onClick={() => onFiltersChange({ groupBy: "hour" })}
                        >
                          Per jam
                        </Button>
                      </div>
                    </CardHeader>
                    <CardContent className="min-w-0 p-3 pt-0 sm:p-6 sm:pt-0">
                      {trendData.length === 0 ? (
                        <p className="py-10 text-center text-sm text-muted-foreground">
                          Tidak ada data untuk periode ini.
                        </p>
                      ) : (
                        <div className="h-56 w-full min-w-0 overflow-hidden sm:h-72">
                          <ChartContainer
                            config={{
                              omzet: {
                                label: "Omzet",
                                color: "var(--color-primary)",
                              },
                            }}
                            className="h-full w-full min-w-0"
                          >
                            <BarChart
                              data={trendData}
                              margin={{ top: 8, right: 4, left: 0, bottom: 0 }}
                            >
                              <CartesianGrid vertical={false} />
                              <XAxis
                                dataKey="label"
                                tickLine={false}
                                axisLine={false}
                                interval="preserveStartEnd"
                                fontSize={10}
                              />
                              <YAxis
                                tickLine={false}
                                axisLine={false}
                                width={52}
                                fontSize={10}
                                tickFormatter={(v) =>
                                  `Rp${Math.round(Number(v) / 1000)}rb`
                                }
                              />
                              <ChartTooltip content={<ChartTooltipContent />} />
                              <Bar
                                dataKey="omzet"
                                fill="var(--color-omzet)"
                                radius={[4, 4, 0, 0]}
                              />
                            </BarChart>
                          </ChartContainer>
                        </div>
                      )}
                    </CardContent>
                  </Card>

                  <div className="grid grid-cols-[minmax(0,1fr)] gap-4 lg:grid-cols-2">
                    <Card className="min-w-0 max-w-full overflow-hidden">
                      <CardHeader className="p-3 pb-2 sm:p-6 sm:pb-2">
                        <CardTitle className="truncate text-sm">
                          Rekonsiliasi Metode Bayar
                        </CardTitle>
                      </CardHeader>
                      <CardContent className="min-w-0 p-3 pt-0 sm:p-6 sm:pt-0">
                        <div className="w-full min-w-0 overflow-x-auto">
                          <Table>
                            <TableHeader>
                              <TableRow>
                                <TableHead>Metode</TableHead>
                                <TableHead className="text-right">
                                  Transaksi
                                </TableHead>
                                <TableHead className="text-right">
                                  Omzet
                                </TableHead>
                              </TableRow>
                            </TableHeader>
                            <TableBody>
                              {(report?.byPaymentMethod ?? []).length === 0 ? (
                                <TableRow>
                                  <TableCell
                                    colSpan={3}
                                    className="text-center text-xs text-muted-foreground"
                                  >
                                    Tidak ada data untuk periode ini
                                  </TableCell>
                                </TableRow>
                              ) : (
                                (report?.byPaymentMethod ?? []).map((m) => (
                                  <TableRow key={m.paymentMethod}>
                                    <TableCell className="font-medium">
                                      {m.paymentMethod === PaymentMethod.QRIS
                                        ? "QRIS"
                                        : "Cash"}
                                    </TableCell>
                                    <TableCell className="text-right tabular-nums">
                                      {String(m.transactionCount)}
                                    </TableCell>
                                    <TableCell className="text-right tabular-nums">
                                      {formatRupiah(Number(m.netRevenue))}
                                    </TableCell>
                                  </TableRow>
                                ))
                              )}
                            </TableBody>
                          </Table>
                        </div>
                      </CardContent>
                    </Card>

                    <Card className="min-w-0 max-w-full overflow-hidden">
                      <CardHeader className="p-3 pb-2 sm:p-6 sm:pb-2">
                        <CardTitle className="truncate text-sm">
                          Per Kasir
                        </CardTitle>
                      </CardHeader>
                      <CardContent className="min-w-0 p-3 pt-0 sm:p-6 sm:pt-0">
                        <div className="w-full min-w-0 overflow-x-auto">
                          <Table>
                            <TableHeader>
                              <TableRow>
                                <TableHead>Kasir</TableHead>
                                <TableHead className="text-right">
                                  Transaksi
                                </TableHead>
                                <TableHead className="text-right">
                                  Omzet
                                </TableHead>
                              </TableRow>
                            </TableHeader>
                            <TableBody>
                              {(report?.byCashier ?? []).length === 0 ? (
                                <TableRow>
                                  <TableCell
                                    colSpan={3}
                                    className="text-center text-xs text-muted-foreground"
                                  >
                                    Tidak ada data untuk periode ini
                                  </TableCell>
                                </TableRow>
                              ) : (
                                (report?.byCashier ?? []).map((c) => (
                                  <TableRow key={c.cashierId}>
                                    <TableCell className="font-medium">
                                      {c.cashierName}
                                    </TableCell>
                                    <TableCell className="text-right tabular-nums">
                                      {String(c.transactionCount)}
                                    </TableCell>
                                    <TableCell className="text-right tabular-nums">
                                      {formatRupiah(Number(c.netRevenue))}
                                    </TableCell>
                                  </TableRow>
                                ))
                              )}
                            </TableBody>
                          </Table>
                        </div>
                      </CardContent>
                    </Card>
                  </div>
                </>
              )}
            </TabsContent>
          )}

          <TabsContent value="transaksi" className="space-y-3 pt-2">
            {isLoadingList ? (
              <div aria-busy="true" className="space-y-2 rounded-lg border bg-background p-4">
                <span className="sr-only">Memuat daftar transaksi</span>
                <Skeleton className="h-10 w-full motion-reduce:animate-none" />
                <Skeleton className="h-10 w-full motion-reduce:animate-none" />
                <Skeleton className="h-10 w-full motion-reduce:animate-none" />
              </div>
            ) : listError ? (
              <div className="flex flex-wrap items-center justify-between gap-2 rounded-lg border bg-background p-4 text-sm">
                <span className="min-w-0 flex-1 text-destructive">
                  {listError}
                </span>
                <Button
                  variant="outline"
                  size="sm"
                  className="h-10 shrink-0"
                  onClick={onRetry}
                >
                  Coba lagi
                </Button>
              </div>
            ) : sales.length === 0 ? (
              <div className="rounded-lg border bg-background p-8 text-center text-sm text-muted-foreground">
                Tidak ada data untuk periode ini.
              </div>
            ) : (
              <>
                <div className="space-y-2 md:hidden">
                  {sales.map((s) => {
                    const voided = s.status === "voided";
                    return (
                      <button
                        key={s.id}
                        type="button"
                        onClick={() => onOpenDetail(s.id)}
                        className={cn(
                          "w-full min-w-0 rounded-lg border bg-background p-3 text-left transition-colors hover:bg-muted/40",
                          voided && "opacity-65",
                        )}
                      >
                        <div className="flex min-w-0 items-start justify-between gap-2">
                          <div className="min-w-0 flex-1">
                            <p className="truncate text-sm font-semibold text-foreground">
                              {s.receiptNo}
                            </p>
                            <p className="break-words text-xs text-muted-foreground">
                              {formatWibDateTime(s.createdAt)} · {s.cashierName}
                            </p>
                          </div>
                          <span
                            className={cn(
                              "shrink-0 text-sm font-bold tabular-nums",
                              voided && "line-through text-muted-foreground",
                            )}
                          >
                            {formatRupiah(Number(s.total))}
                          </span>
                        </div>
                        <div className="mt-2 flex flex-wrap items-center gap-1.5">
                          <Badge
                            variant="outline"
                            className="shrink-0 text-[11px]"
                          >
                            {s.paymentMethod === PaymentMethod.QRIS
                              ? "QRIS"
                              : "Cash"}
                          </Badge>
                          {s.paymentMethod === PaymentMethod.QRIS &&
                            s.hasProof && (
                              <Badge
                                variant="secondary"
                                className="shrink-0 bg-emerald-500/15 text-[11px] text-emerald-700 dark:text-emerald-300"
                              >
                                Ada bukti
                              </Badge>
                            )}
                          <Badge
                            variant={voided ? "destructive" : "default"}
                            className="shrink-0 text-[11px]"
                          >
                            {voided ? "Dibatalkan" : "Berhasil"}
                          </Badge>
                          {s.needsReview && (
                            <Badge
                              variant="secondary"
                              className="shrink-0 bg-amber-500/15 text-[11px] text-amber-800 dark:text-amber-300"
                            >
                              Perlu ditinjau
                            </Badge>
                          )}
                        </div>
                      </button>
                    );
                  })}
                </div>

                <div className="hidden overflow-x-auto rounded-lg border bg-background md:block">
                  <Table>
                    <TableHeader>
                      <TableRow>
                        <TableHead>Nomor Struk</TableHead>
                        <TableHead>Waktu (WIB)</TableHead>
                        <TableHead>Kasir</TableHead>
                        <TableHead>Metode</TableHead>
                        <TableHead className="text-right">Total</TableHead>
                        <TableHead>Status</TableHead>
                      </TableRow>
                    </TableHeader>
                    <TableBody>
                      {sales.map((s) => {
                        const voided = s.status === "voided";
                        return (
                          <TableRow
                            key={s.id}
                            className={cn(
                              "cursor-pointer hover:bg-muted/40",
                              voided && "opacity-65",
                            )}
                            onClick={() => onOpenDetail(s.id)}
                          >
                            <TableCell className="font-medium">
                              {s.receiptNo}
                            </TableCell>
                            <TableCell className="text-muted-foreground">
                              {formatWibDateTime(s.createdAt)}
                            </TableCell>
                            <TableCell>{s.cashierName}</TableCell>
                            <TableCell>
                              <div className="flex flex-wrap items-center gap-1">
                                <Badge variant="outline">
                                  {s.paymentMethod === PaymentMethod.QRIS
                                    ? "QRIS"
                                    : "Cash"}
                                </Badge>
                                {s.paymentMethod === PaymentMethod.QRIS &&
                                  s.hasProof && (
                                    <Badge
                                      variant="secondary"
                                      className="bg-emerald-500/15 text-emerald-700 dark:text-emerald-300"
                                    >
                                      Ada bukti
                                    </Badge>
                                  )}
                              </div>
                            </TableCell>
                            <TableCell
                              className={cn(
                                "text-right tabular-nums font-medium",
                                voided && "line-through text-muted-foreground",
                              )}
                            >
                              {formatRupiah(Number(s.total))}
                            </TableCell>
                            <TableCell>
                              <div className="flex flex-wrap items-center gap-1">
                                <Badge
                                  variant={voided ? "destructive" : "default"}
                                >
                                  {voided ? "Dibatalkan" : "Berhasil"}
                                </Badge>
                                {s.needsReview && (
                                  <Badge
                                    variant="secondary"
                                    className="bg-amber-500/15 text-amber-800 dark:text-amber-300"
                                  >
                                    Perlu ditinjau
                                  </Badge>
                                )}
                              </div>
                            </TableCell>
                          </TableRow>
                        );
                      })}
                    </TableBody>
                  </Table>
                </div>
              </>
            )}

            {hasMore && !isLoadingList && (
              <div className="flex flex-wrap items-center justify-center gap-2">
                <Button
                  type="button"
                  variant="outline"
                  disabled={isLoadingMore}
                  onClick={onLoadMore}
                  className="h-10 w-full sm:w-auto"
                >
                  {isLoadingMore && <Loader2 className="size-4 animate-spin" />}
                  Muat lebih banyak
                </Button>
              </div>
            )}
          </TabsContent>

          {isOwner && (
            <TabsContent value="produk" className="space-y-4 pt-2">
              {isLoadingReport ? (
                <Skeleton className="h-64 w-full motion-reduce:animate-none" />
              ) : (
                <div className="grid grid-cols-[minmax(0,1fr)] gap-4 lg:grid-cols-2">
                  <Card className="min-w-0 max-w-full overflow-hidden">
                    <CardHeader className="flex flex-wrap items-center justify-between gap-2 p-3 pb-2 sm:p-6 sm:pb-2">
                      <CardTitle className="min-w-0 truncate text-sm">
                        Top Produk
                      </CardTitle>
                      <div className="flex shrink-0 gap-1">
                        <Button
                          type="button"
                          size="xs"
                          variant={
                            productSort === "revenue" ? "default" : "outline"
                          }
                          onClick={() => setProductSort("revenue")}
                        >
                          Omzet
                        </Button>
                        <Button
                          type="button"
                          size="xs"
                          variant={productSort === "qty" ? "default" : "outline"}
                          onClick={() => setProductSort("qty")}
                        >
                          Qty
                        </Button>
                      </div>
                    </CardHeader>
                    <CardContent className="min-w-0 p-3 pt-0 sm:p-6 sm:pt-0">
                      {sortedProducts.length === 0 ? (
                        <p className="py-6 text-center text-xs text-muted-foreground">
                          Tidak ada data untuk periode ini
                        </p>
                      ) : (
                        <>
                          <div className="space-y-2 md:hidden">
                            {sortedProducts.map((p) => (
                              <div
                                key={p.productId}
                                className="flex min-w-0 items-center justify-between gap-2 rounded-md border p-2.5 text-sm"
                              >
                                <span className="min-w-0 flex-1 truncate font-medium">
                                  {p.productName}
                                </span>
                                <span className="shrink-0 text-xs text-muted-foreground tabular-nums">
                                  {String(p.totalQty)} qty
                                </span>
                                <span className="shrink-0 font-semibold tabular-nums">
                                  {formatRupiah(Number(p.totalRevenue))}
                                </span>
                              </div>
                            ))}
                          </div>
                          <div className="hidden w-full min-w-0 overflow-x-auto md:block">
                            <Table>
                              <TableHeader>
                                <TableRow>
                                  <TableHead>Produk</TableHead>
                                  <TableHead className="text-right">Qty</TableHead>
                                  <TableHead className="text-right">
                                    Omzet
                                  </TableHead>
                                </TableRow>
                              </TableHeader>
                              <TableBody>
                                {sortedProducts.map((p) => (
                                  <TableRow key={p.productId}>
                                    <TableCell className="font-medium">
                                      {p.productName}
                                    </TableCell>
                                    <TableCell className="text-right tabular-nums">
                                      {String(p.totalQty)}
                                    </TableCell>
                                    <TableCell className="text-right tabular-nums">
                                      {formatRupiah(Number(p.totalRevenue))}
                                    </TableCell>
                                  </TableRow>
                                ))}
                              </TableBody>
                            </Table>
                          </div>
                        </>
                      )}
                    </CardContent>
                  </Card>

                  <Card className="min-w-0 max-w-full overflow-hidden">
                    <CardHeader className="p-3 pb-2 sm:p-6 sm:pb-2">
                      <CardTitle className="truncate text-sm">
                        Per Kategori
                      </CardTitle>
                    </CardHeader>
                    <CardContent className="min-w-0 p-3 pt-0 sm:p-6 sm:pt-0">
                      {(report?.byCategory ?? []).length === 0 ? (
                        <p className="py-6 text-center text-xs text-muted-foreground">
                          Tidak ada data untuk periode ini
                        </p>
                      ) : (
                        <>
                          <div className="space-y-2 md:hidden">
                            {(report?.byCategory ?? []).map((c) => (
                              <div
                                key={c.categoryName}
                                className="flex min-w-0 items-center justify-between gap-2 rounded-md border p-2.5 text-sm"
                              >
                                <span className="min-w-0 flex-1 truncate font-medium">
                                  {c.categoryName}
                                </span>
                                <span className="shrink-0 text-xs text-muted-foreground tabular-nums">
                                  {String(c.totalQty)} qty
                                </span>
                                <span className="shrink-0 font-semibold tabular-nums">
                                  {formatRupiah(Number(c.totalRevenue))}
                                </span>
                              </div>
                            ))}
                          </div>
                          <div className="hidden w-full min-w-0 overflow-x-auto md:block">
                            <Table>
                              <TableHeader>
                                <TableRow>
                                  <TableHead>Kategori</TableHead>
                                  <TableHead className="text-right">Qty</TableHead>
                                  <TableHead className="text-right">
                                    Omzet
                                  </TableHead>
                                </TableRow>
                              </TableHeader>
                              <TableBody>
                                {(report?.byCategory ?? []).map((c) => (
                                  <TableRow key={c.categoryName}>
                                    <TableCell className="font-medium">
                                      {c.categoryName}
                                    </TableCell>
                                    <TableCell className="text-right tabular-nums">
                                      {String(c.totalQty)}
                                    </TableCell>
                                    <TableCell className="text-right tabular-nums">
                                      {formatRupiah(Number(c.totalRevenue))}
                                    </TableCell>
                                  </TableRow>
                                ))}
                              </TableBody>
                            </Table>
                          </div>
                        </>
                      )}
                    </CardContent>
                  </Card>
                </div>
              )}
            </TabsContent>
          )}

          <TabsContent value="shift" className="space-y-4 pt-2">
            <ShiftHistoryPanel
              shifts={shifts}
              isLoading={isLoadingShifts}
              error={shiftsError}
              from={filters.from}
              to={filters.to}
              onRetry={onRetryShifts}
              onFetchDetail={onFetchShiftDetail}
            />
          </TabsContent>
        </Tabs>
      </div>

      <SaleDetailSheet
        open={detailOpen}
        isOwner={isOwner}
        qrisProofEnabled={qrisProofEnabled}
        receipt={detailReceipt}
        loading={detailLoading}
        error={detailError}
        onOpenChange={onDetailOpenChange}
        onReprint={onReprintReceipt}
        onRequestVoid={onOpenVoid}
        onMarkReviewed={onMarkReviewed}
        onViewProof={onFetchProofUrl ? (id) => setProofModalId(id) : undefined}
        onUploadProof={onUploadProof}
        onDeleteProof={onDeleteProof}
      />

      {onFetchProofUrl && (
        <PaymentProofModal
          open={proofModalId !== null}
          proofId={proofModalId}
          onOpenChange={(open) => {
            if (!open) setProofModalId(null);
          }}
          onFetchUrl={onFetchProofUrl}
        />
      )}

      <VoidSaleDialog
        open={voidOpen}
        receipt={voidTarget}
        isOwner={isOwner}
        onOpenChange={onVoidOpenChange}
        onVoided={onVoidSuccess}
      />
    </PosLayout>
  );
}
