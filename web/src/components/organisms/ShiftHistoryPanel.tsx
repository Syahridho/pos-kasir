import { useState } from "react";
import { Download, Eye } from "lucide-react";

import { Money } from "@/components/atoms/Money";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { Separator } from "@/components/ui/separator";
import { Skeleton } from "@/components/ui/skeleton";
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from "@/components/ui/table";
import { PaymentMethod } from "@/gen/pos/v1/sale_pb";
import type { GetShiftDetailResponse } from "@/gen/pos/v1/shift_pb";
import type { ShiftData } from "@/hooks/useShift";
import { formatRupiah } from "@/lib/format";
import { errorText } from "@/lib/pos";
import { formatWibDateTime } from "@/lib/reportFilter";

type ShiftHistoryPanelProps = {
  shifts: ShiftData[];
  isLoading: boolean;
  error: string | null;
  from: string;
  to: string;
  onRetry: () => void;
  onFetchDetail: (shiftId: string) => Promise<GetShiftDetailResponse>;
};

function renderDiffBadge(diff: number | null) {
  if (diff === null) return <span className="text-muted-foreground">-</span>;
  if (diff === 0) {
    return (
      <Badge className="bg-emerald-600 text-white hover:bg-emerald-600">
        Pas (Rp0)
      </Badge>
    );
  }
  if (diff > 0) {
    return (
      <Badge className="bg-amber-500 text-white hover:bg-amber-500">
        +{formatRupiah(diff)}
      </Badge>
    );
  }
  return (
    <Badge variant="destructive">-{formatRupiah(Math.abs(diff))}</Badge>
  );
}

function downloadShiftsCsv(shifts: ShiftData[], from: string, to: string) {
  const header = [
    "Waktu Buka (WIB)",
    "Waktu Tutup (WIB)",
    "Kasir",
    "Status",
    "Modal Awal",
    "Ekspektasi Laci",
    "Uang Fisik",
    "Selisih",
    "Catatan Buka",
    "Catatan Tutup",
  ];
  const esc = (v: string) => `"${v.replace(/"/g, '""')}"`;
  const rows = shifts.map((s) =>
    [
      formatWibDateTime(s.openedAt),
      s.closedAt ? formatWibDateTime(s.closedAt) : "-",
      s.cashierName,
      s.status === "open" ? "Buka" : "Tutup",
      String(s.openingCash),
      s.expectedCash !== null ? String(s.expectedCash) : "",
      s.closingCash !== null ? String(s.closingCash) : "",
      s.difference !== null ? String(s.difference) : "",
      s.noteOpen,
      s.noteClose,
    ]
      .map(esc)
      .join(","),
  );
  const csv = "\uFEFF" + [header.map(esc).join(","), ...rows].join("\n");
  const blob = new Blob([csv], { type: "text/csv;charset=utf-8;" });
  const url = URL.createObjectURL(blob);
  const a = document.createElement("a");
  a.href = url;
  a.download = `riwayat-shift-${from}_${to}.csv`;
  a.click();
  URL.revokeObjectURL(url);
}

export function ShiftHistoryPanel({
  shifts,
  isLoading,
  error,
  from,
  to,
  onRetry,
  onFetchDetail,
}: ShiftHistoryPanelProps) {
  const [detailOpen, setDetailOpen] = useState(false);
  const [detailLoading, setDetailLoading] = useState(false);
  const [detailError, setDetailError] = useState<string | null>(null);
  const [detail, setDetail] = useState<GetShiftDetailResponse | null>(null);

  const openDetail = async (shiftId: string) => {
    setDetailOpen(true);
    setDetailLoading(true);
    setDetailError(null);
    try {
      const res = await onFetchDetail(shiftId);
      setDetail(res);
    } catch (e) {
      setDetailError(errorText(e));
    } finally {
      setDetailLoading(false);
    }
  };

  return (
    <>
      <Card>
        <CardHeader className="flex flex-row items-center justify-between gap-2 pb-2">
          <CardTitle className="text-sm">Riwayat Shift Kasir</CardTitle>
          <Button
            type="button"
            variant="outline"
            size="sm"
            disabled={shifts.length === 0}
            onClick={() => downloadShiftsCsv(shifts, from, to)}
          >
            <Download className="size-4" />
            Ekspor CSV
          </Button>
        </CardHeader>
        <CardContent className="overflow-x-auto">
          {isLoading ? (
            <div aria-busy="true" className="space-y-2">
              <span className="sr-only">Memuat riwayat shift</span>
              <Skeleton className="h-10 w-full motion-reduce:animate-none" />
              <Skeleton className="h-10 w-full motion-reduce:animate-none" />
              <Skeleton className="h-10 w-full motion-reduce:animate-none" />
            </div>
          ) : error ? (
            <div className="flex items-center justify-between rounded-lg border p-4 text-sm">
              <span className="text-destructive">{error}</span>
              <Button variant="outline" size="sm" onClick={onRetry}>
                Coba lagi
              </Button>
            </div>
          ) : (
            <Table>
              <TableHeader>
                <TableRow>
                  <TableHead>Waktu Buka</TableHead>
                  <TableHead>Waktu Tutup</TableHead>
                  <TableHead>Kasir</TableHead>
                  <TableHead>Status</TableHead>
                  <TableHead className="text-right">Modal Awal</TableHead>
                  <TableHead className="text-right">Ekspektasi</TableHead>
                  <TableHead className="text-right">Fisik</TableHead>
                  <TableHead className="text-right">Selisih</TableHead>
                  <TableHead className="text-right">Aksi</TableHead>
                </TableRow>
              </TableHeader>
              <TableBody>
                {shifts.length === 0 ? (
                  <TableRow>
                    <TableCell
                      colSpan={9}
                      className="text-center text-xs text-muted-foreground"
                    >
                      Belum ada data shift pada rentang tanggal ini
                    </TableCell>
                  </TableRow>
                ) : (
                  shifts.map((s) => (
                    <TableRow key={s.id}>
                      <TableCell className="whitespace-nowrap text-xs">
                        {formatWibDateTime(s.openedAt)}
                      </TableCell>
                      <TableCell className="whitespace-nowrap text-xs">
                        {s.closedAt ? formatWibDateTime(s.closedAt) : "-"}
                      </TableCell>
                      <TableCell className="font-medium">
                        {s.cashierName}
                      </TableCell>
                      <TableCell>
                        <Badge
                          variant={
                            s.status === "open" ? "default" : "secondary"
                          }
                        >
                          {s.status === "open" ? "Buka" : "Tutup"}
                        </Badge>
                      </TableCell>
                      <TableCell className="text-right tabular-nums">
                        {formatRupiah(s.openingCash)}
                      </TableCell>
                      <TableCell className="text-right tabular-nums">
                        {s.expectedCash !== null
                          ? formatRupiah(s.expectedCash)
                          : "-"}
                      </TableCell>
                      <TableCell className="text-right tabular-nums">
                        {s.closingCash !== null
                          ? formatRupiah(s.closingCash)
                          : "-"}
                      </TableCell>
                      <TableCell className="text-right">
                        {renderDiffBadge(s.difference)}
                      </TableCell>
                      <TableCell className="text-right">
                        <Button
                          type="button"
                          variant="ghost"
                          size="xs"
                          onClick={() => void openDetail(s.id)}
                        >
                          <Eye className="size-3.5" />
                          Detail
                        </Button>
                      </TableCell>
                    </TableRow>
                  ))
                )}
              </TableBody>
            </Table>
          )}
        </CardContent>
      </Card>

      <Dialog open={detailOpen} onOpenChange={setDetailOpen}>
        <DialogContent className="sm:max-w-2xl">
          <DialogHeader>
            <DialogTitle>Detail Shift Kasir</DialogTitle>
            {detail?.shift ? (
              <DialogDescription>
                {detail.shift.cashierName} · Buka{" "}
                {formatWibDateTime(detail.shift.openedAt)} WIB
                {detail.shift.closedAt
                  ? ` · Tutup ${formatWibDateTime(detail.shift.closedAt)} WIB`
                  : ""}
              </DialogDescription>
            ) : null}
          </DialogHeader>

          {detailLoading ? (
            <div className="space-y-2">
              <Skeleton className="h-24 w-full motion-reduce:animate-none" />
              <Skeleton className="h-32 w-full motion-reduce:animate-none" />
            </div>
          ) : detailError ? (
            <p className="text-sm text-destructive">{detailError}</p>
          ) : detail?.shift && detail?.summary ? (
            <div className="max-h-[70vh] space-y-4 overflow-y-auto pr-1 text-sm">
              <div className="space-y-1.5 rounded-lg border bg-muted/30 p-3">
                <div className="flex justify-between">
                  <span className="text-muted-foreground">Modal Awal</span>
                  <Money value={Number(detail.summary.openingCash)} />
                </div>
                <div className="flex justify-between">
                  <span className="text-muted-foreground">
                    Penjualan Tunai (Bersih)
                  </span>
                  <Money value={Number(detail.summary.cashSalesTotal)} />
                </div>
                <div className="flex justify-between">
                  <span className="text-muted-foreground">Kas Masuk</span>
                  <Money value={Number(detail.summary.cashInTotal)} />
                </div>
                <div className="flex justify-between">
                  <span className="text-muted-foreground">Kas Keluar</span>
                  <span>
                    -{formatRupiah(Number(detail.summary.cashOutTotal))}
                  </span>
                </div>
                {Number(detail.summary.cashRefundTotal) > 0 ? (
                  <div className="flex justify-between">
                    <span className="text-muted-foreground">Refund Tunai</span>
                    <span>
                      -{formatRupiah(Number(detail.summary.cashRefundTotal))}
                    </span>
                  </div>
                ) : null}
                <Separator />
                <div className="flex justify-between font-semibold">
                  <span>Ekspektasi Uang di Laci</span>
                  <Money value={Number(detail.summary.expectedCash)} />
                </div>
                {detail.shift.hasClosingCash ? (
                  <>
                    <div className="flex justify-between">
                      <span className="text-muted-foreground">Uang Fisik</span>
                      <Money value={Number(detail.shift.closingCash)} />
                    </div>
                    <div className="flex items-center justify-between">
                      <span className="text-muted-foreground">Selisih</span>
                      {renderDiffBadge(Number(detail.shift.difference))}
                    </div>
                  </>
                ) : null}
                <div className="flex justify-between text-xs text-muted-foreground">
                  <span>Penjualan Non-Tunai</span>
                  <Money value={Number(detail.summary.nonCashSalesTotal)} />
                </div>
              </div>

              <div>
                <h3 className="mb-2 text-xs font-semibold uppercase tracking-wide text-muted-foreground">
                  Kas Masuk / Keluar ({detail.movements.length})
                </h3>
                {detail.movements.length === 0 ? (
                  <p className="text-xs text-muted-foreground">
                    Tidak ada catatan kas masuk/keluar.
                  </p>
                ) : (
                  <div className="space-y-1.5">
                    {detail.movements.map((mv) => (
                      <div
                        key={mv.id}
                        className="flex items-center justify-between rounded border px-3 py-2 text-xs"
                      >
                        <div>
                          <span className="font-medium">
                            {mv.type === "in" ? "Kas Masuk" : "Kas Keluar"}
                          </span>{" "}
                          · {mv.reason}
                          <div className="text-muted-foreground">
                            {formatWibDateTime(mv.createdAt)} ·{" "}
                            {mv.createdByName}
                          </div>
                        </div>
                        <span
                          className={
                            mv.type === "in"
                              ? "font-semibold text-emerald-600"
                              : "font-semibold text-destructive"
                          }
                        >
                          {mv.type === "in" ? "+" : "-"}
                          {formatRupiah(Number(mv.amount))}
                        </span>
                      </div>
                    ))}
                  </div>
                )}
              </div>

              <div>
                <h3 className="mb-2 text-xs font-semibold uppercase tracking-wide text-muted-foreground">
                  Transaksi di Shift Ini ({detail.sales.length})
                </h3>
                {detail.sales.length === 0 ? (
                  <p className="text-xs text-muted-foreground">
                    Belum ada transaksi.
                  </p>
                ) : (
                  <div className="space-y-1.5">
                    {detail.sales.map((sl) => (
                      <div
                        key={sl.id}
                        className="flex items-center justify-between rounded border px-3 py-2 text-xs"
                      >
                        <div>
                          <span className="font-medium">{sl.receiptNo}</span> ·{" "}
                          {sl.paymentMethod === PaymentMethod.QRIS
                            ? "QRIS"
                            : "Tunai"}
                          {sl.status === "voided" ? " (Dibatalkan)" : ""}
                          <div className="text-muted-foreground">
                            {formatWibDateTime(sl.occurredAt)}
                          </div>
                        </div>
                        <Money value={Number(sl.total)} />
                      </div>
                    ))}
                  </div>
                )}
              </div>
            </div>
          ) : null}
        </DialogContent>
      </Dialog>
    </>
  );
}
