import { useState } from "react";
import { format } from "date-fns";
import { id as idLocale } from "date-fns/locale";
import {
  CalendarIcon,
  Download,
  FileSpreadsheet,
  FileText,
  Loader2,
  Search,
} from "lucide-react";
import type { DateRange } from "react-day-picker";
import { Bar, BarChart, CartesianGrid, XAxis, YAxis } from "recharts";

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

  return (
    <PosLayout>
      <div className="space-y-4">
        <div className="flex flex-wrap items-center justify-between gap-3">
          <div>
            <h1 className="text-lg font-semibold text-foreground">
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
                    size="sm"
                    disabled={isExporting || isLoadingReport}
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

        {/* Filter bar sticky */}
        <div className="sticky top-0 z-10 space-y-2 rounded-lg border bg-background p-3 shadow-xs">
          <div className="flex flex-wrap items-center gap-2">
            <Popover open={calendarOpen} onOpenChange={setCalendarOpen}>
              <PopoverTrigger
                render={
                  <Button
                    type="button"
                    variant="outline"
                    size="sm"
                    className="justify-start gap-2 font-normal"
                  >
                    <CalendarIcon className="size-4 text-muted-foreground" />
                    <span>{rangeLabel}</span>
                  </Button>
                }
              />
              <PopoverContent align="start" className="z-50 w-auto p-0">
                <Calendar
                  mode="range"
                  locale={idLocale}
                  weekStartsOn={1}
                  numberOfMonths={2}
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

            <div className="flex flex-wrap gap-1">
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
              ).map(([preset, label]) => (
                <Button
                  key={preset}
                  type="button"
                  variant="ghost"
                  size="xs"
                  onClick={() => onFiltersChange(getPresetRange(preset))}
                >
                  {label}
                </Button>
              ))}
            </div>
          </div>

          <div className="flex flex-wrap items-center gap-2">
            <div className="relative min-w-44 flex-1">
              <Search className="pointer-events-none absolute top-2.5 left-2.5 size-4 text-muted-foreground" />
              <Input
                placeholder="Cari nomor struk..."
                value={filters.search}
                onChange={(e) => onFiltersChange({ search: e.target.value })}
                className="h-9 pl-8"
              />
            </div>

            {isOwner && (
              <Select
                value={filters.cashierId || "all"}
                onValueChange={(v) =>
                  onFiltersChange({ cashierId: !v || v === "all" ? "" : v })
                }
              >
                <SelectTrigger className="w-40">
                  <SelectValue placeholder="Semua kasir" />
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
            )}

            <Select
              value={filters.paymentMethod || "all"}
              onValueChange={(v) =>
                onFiltersChange({
                  paymentMethod:
                    v === "cash" || v === "qris" ? v : "",
                })
              }
            >
              <SelectTrigger className="w-36">
                <SelectValue placeholder="Metode" />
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

            <Select
              value={filters.status || "all"}
              onValueChange={(v) =>
                onFiltersChange({
                  status: v === "paid" || v === "voided" ? v : "",
                })
              }
            >
              <SelectTrigger className="w-36">
                <SelectValue placeholder="Status" />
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

            {isOwner && (
              <Button
                type="button"
                size="sm"
                variant={filters.onlyNeedsReview ? "default" : "outline"}
                onClick={() =>
                  onFiltersChange({
                    onlyNeedsReview: !filters.onlyNeedsReview,
                  })
                }
              >
                Perlu ditinjau
              </Button>
            )}
          </div>
        </div>

        <Tabs
          value={
            isOwner
              ? filters.tab
              : filters.tab === "shift"
                ? "shift"
                : "transaksi"
          }
          onValueChange={(v) =>
            onFiltersChange({ tab: v as ReportTab })
          }
        >
          {isOwner ? (
            <TabsList>
              <TabsTrigger value="ringkasan">Ringkasan</TabsTrigger>
              <TabsTrigger value="transaksi">Transaksi</TabsTrigger>
              <TabsTrigger value="produk">Produk & Kategori</TabsTrigger>
              <TabsTrigger value="shift">Riwayat Shift</TabsTrigger>
            </TabsList>
          ) : (
            <TabsList>
              <TabsTrigger value="transaksi">Transaksi</TabsTrigger>
              <TabsTrigger value="shift">Riwayat Shift</TabsTrigger>
            </TabsList>
          )}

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
                  <div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-5">
                    <Card>
                      <CardHeader className="pb-1">
                        <CardTitle className="text-xs font-medium text-muted-foreground">
                          Omzet Bersih
                        </CardTitle>
                      </CardHeader>
                      <CardContent className="text-xl font-bold tabular-nums">
                        {formatRupiah(Number(summary?.netRevenue ?? 0))}
                      </CardContent>
                    </Card>
                    <Card>
                      <CardHeader className="pb-1">
                        <CardTitle className="text-xs font-medium text-muted-foreground">
                          Transaksi Berhasil
                        </CardTitle>
                      </CardHeader>
                      <CardContent className="text-xl font-bold tabular-nums">
                        {String(summary?.paidCount ?? 0)}
                      </CardContent>
                    </Card>
                    <Card>
                      <CardHeader className="pb-1">
                        <CardTitle className="text-xs font-medium text-muted-foreground">
                          Rata-rata
                        </CardTitle>
                      </CardHeader>
                      <CardContent className="text-xl font-bold tabular-nums">
                        {formatRupiah(Number(summary?.averageOrderValue ?? 0))}
                      </CardContent>
                    </Card>
                    <Card>
                      <CardHeader className="pb-1">
                        <CardTitle className="text-xs font-medium text-muted-foreground">
                          Total Diskon
                        </CardTitle>
                      </CardHeader>
                      <CardContent className="text-xl font-bold tabular-nums text-emerald-600">
                        {formatRupiah(Number(summary?.totalDiscount ?? 0))}
                      </CardContent>
                    </Card>
                    <Card>
                      <CardHeader className="pb-1">
                        <CardTitle className="text-xs font-medium text-muted-foreground">
                          Dibatalkan
                        </CardTitle>
                      </CardHeader>
                      <CardContent className="space-y-0.5">
                        <p className="text-xl font-bold tabular-nums text-destructive">
                          {String(summary?.voidedCount ?? 0)}
                        </p>
                        <p className="text-xs text-muted-foreground tabular-nums">
                          {formatRupiah(Number(summary?.voidedAmount ?? 0))}
                        </p>
                      </CardContent>
                    </Card>
                  </div>

                  <Card>
                    <CardHeader className="flex flex-row items-center justify-between gap-2 pb-2">
                      <CardTitle className="text-sm">Tren Penjualan</CardTitle>
                      <div className="flex gap-1">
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
                    <CardContent>
                      {trendData.length === 0 ? (
                        <p className="py-10 text-center text-sm text-muted-foreground">
                          Belum ada transaksi pada rentang ini.
                        </p>
                      ) : (
                        <ChartContainer
                          config={{
                            omzet: {
                              label: "Omzet",
                              color: "var(--color-primary)",
                            },
                          }}
                          className="h-64 w-full"
                        >
                          <BarChart data={trendData}>
                            <CartesianGrid vertical={false} />
                            <XAxis
                              dataKey="label"
                              tickLine={false}
                              axisLine={false}
                              fontSize={11}
                            />
                            <YAxis
                              tickLine={false}
                              axisLine={false}
                              fontSize={11}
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
                      )}
                    </CardContent>
                  </Card>

                  <div className="grid gap-4 lg:grid-cols-2">
                    <Card>
                      <CardHeader className="pb-2">
                        <CardTitle className="text-sm">
                          Rekonsiliasi Metode Bayar
                        </CardTitle>
                      </CardHeader>
                      <CardContent className="overflow-x-auto">
                        <Table>
                          <TableHeader>
                            <TableRow>
                              <TableHead>Metode</TableHead>
                              <TableHead className="text-right">
                                Transaksi
                              </TableHead>
                              <TableHead className="text-right">Omzet</TableHead>
                            </TableRow>
                          </TableHeader>
                          <TableBody>
                            {(report?.byPaymentMethod ?? []).length === 0 ? (
                              <TableRow>
                                <TableCell
                                  colSpan={3}
                                  className="text-center text-xs text-muted-foreground"
                                >
                                  Belum ada data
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
                      </CardContent>
                    </Card>

                    <Card>
                      <CardHeader className="pb-2">
                        <CardTitle className="text-sm">Per Kasir</CardTitle>
                      </CardHeader>
                      <CardContent className="overflow-x-auto">
                        <Table>
                          <TableHeader>
                            <TableRow>
                              <TableHead>Kasir</TableHead>
                              <TableHead className="text-right">
                                Transaksi
                              </TableHead>
                              <TableHead className="text-right">Omzet</TableHead>
                            </TableRow>
                          </TableHeader>
                          <TableBody>
                            {(report?.byCashier ?? []).length === 0 ? (
                              <TableRow>
                                <TableCell
                                  colSpan={3}
                                  className="text-center text-xs text-muted-foreground"
                                >
                                  Belum ada data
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
              <div className="flex items-center justify-between rounded-lg border bg-background p-4 text-sm">
                <span className="text-destructive">{listError}</span>
                <Button variant="outline" size="sm" onClick={onRetry}>
                  Coba lagi
                </Button>
              </div>
            ) : (
              <div className="overflow-x-auto rounded-lg border bg-background">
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
                    {sales.length === 0 ? (
                      <TableRow>
                        <TableCell
                          colSpan={6}
                          className="py-10 text-center text-sm text-muted-foreground"
                        >
                          Belum ada transaksi pada rentang ini.
                        </TableCell>
                      </TableRow>
                    ) : (
                      sales.map((s) => {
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
                            <TableCell className="whitespace-nowrap text-muted-foreground">
                              {formatWibDateTime(s.createdAt)}
                            </TableCell>
                            <TableCell>{s.cashierName}</TableCell>
                            <TableCell>
                              <Badge variant="outline">
                                {s.paymentMethod === PaymentMethod.QRIS
                                  ? "QRIS"
                                  : "Cash"}
                              </Badge>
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
                      })
                    )}
                  </TableBody>
                </Table>
              </div>
            )}

            {hasMore && !isLoadingList && (
              <div className="flex justify-center">
                <Button
                  type="button"
                  variant="outline"
                  size="sm"
                  disabled={isLoadingMore}
                  onClick={onLoadMore}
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
                <div className="grid gap-4 lg:grid-cols-2">
                  <Card>
                    <CardHeader className="flex flex-row items-center justify-between gap-2 pb-2">
                      <CardTitle className="text-sm">Top Produk</CardTitle>
                      <div className="flex gap-1">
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
                    <CardContent className="overflow-x-auto">
                      <Table>
                        <TableHeader>
                          <TableRow>
                            <TableHead>Produk</TableHead>
                            <TableHead className="text-right">Qty</TableHead>
                            <TableHead className="text-right">Omzet</TableHead>
                          </TableRow>
                        </TableHeader>
                        <TableBody>
                          {sortedProducts.length === 0 ? (
                            <TableRow>
                              <TableCell
                                colSpan={3}
                                className="text-center text-xs text-muted-foreground"
                              >
                                Belum ada data produk
                              </TableCell>
                            </TableRow>
                          ) : (
                            sortedProducts.map((p) => (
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
                            ))
                          )}
                        </TableBody>
                      </Table>
                    </CardContent>
                  </Card>

                  <Card>
                    <CardHeader className="pb-2">
                      <CardTitle className="text-sm">Per Kategori</CardTitle>
                    </CardHeader>
                    <CardContent className="overflow-x-auto">
                      <Table>
                        <TableHeader>
                          <TableRow>
                            <TableHead>Kategori</TableHead>
                            <TableHead className="text-right">Qty</TableHead>
                            <TableHead className="text-right">Omzet</TableHead>
                          </TableRow>
                        </TableHeader>
                        <TableBody>
                          {(report?.byCategory ?? []).length === 0 ? (
                            <TableRow>
                              <TableCell
                                colSpan={3}
                                className="text-center text-xs text-muted-foreground"
                              >
                                Belum ada data kategori
                              </TableCell>
                            </TableRow>
                          ) : (
                            (report?.byCategory ?? []).map((c) => (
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
                            ))
                          )}
                        </TableBody>
                      </Table>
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
        receipt={detailReceipt}
        loading={detailLoading}
        error={detailError}
        onOpenChange={onDetailOpenChange}
        onReprint={onReprintReceipt}
        onRequestVoid={onOpenVoid}
        onMarkReviewed={onMarkReviewed}
      />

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
