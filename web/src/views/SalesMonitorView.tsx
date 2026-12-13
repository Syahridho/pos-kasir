import { useState } from "react";
import { Volume2, VolumeX } from "lucide-react";

import { HourlySalesChart } from "@/components/organisms/HourlySalesChart";
import { LiveSalesFeed } from "@/components/organisms/LiveSalesFeed";
import { PaymentProofModal } from "@/components/organisms/PaymentProofModal";
import { SalesSummaryCards } from "@/components/organisms/SalesSummaryCards";
import { PosLayout } from "@/components/templates/PosLayout";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Skeleton } from "@/components/ui/skeleton";
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from "@/components/ui/table";
import type { ConnectionState } from "@/hooks/useSalesStream";
import { formatRupiah } from "@/lib/format";
import type { SaleEventData, TodaySummary } from "@/lib/salesMonitor";

type SalesMonitorViewProps = {
  summary: TodaySummary | null;
  feed: SaleEventData[];
  isLoading: boolean;
  loadError: string | null;
  connection: ConnectionState;
  latestSaleId: string | null;
  soundEnabled: boolean;
  onToggleSound: () => void;
  onRetryLoad: () => void;
  onFetchProofUrl?: (
    proofId: string,
  ) => Promise<{ url: string; expiresAt: string }>;
};

const connectionBadge: Record<
  ConnectionState,
  { label: string; className: string }
> = {
  live: {
    label: "Live",
    className: "bg-emerald-600 text-white hover:bg-emerald-600",
  },
  connecting: {
    label: "Menyambung...",
    className: "bg-amber-500 text-white hover:bg-amber-500",
  },
  disconnected: {
    label: "Terputus",
    className: "bg-destructive text-destructive-foreground",
  },
};

export function SalesMonitorView({
  summary,
  feed,
  isLoading,
  loadError,
  connection,
  latestSaleId,
  soundEnabled,
  onToggleSound,
  onRetryLoad,
  onFetchProofUrl,
}: SalesMonitorViewProps) {
  const [proofModalId, setProofModalId] = useState<string | null>(null);
  const conn = connectionBadge[connection];

  return (
    <PosLayout>
      <div className="w-full min-w-0 max-w-full space-y-6 overflow-x-clip">
        <div className="flex min-w-0 flex-wrap items-center justify-between gap-3">
          <div className="min-w-0 flex-1">
            <h1 className="truncate text-lg font-semibold text-foreground">
              Pantau Penjualan
            </h1>
            <p className="text-sm text-muted-foreground">
              Ringkasan hari ini dan transaksi masuk secara langsung (WIB).
            </p>
          </div>
          <div className="flex shrink-0 flex-wrap items-center gap-2">
            <Badge className={conn.className}>{conn.label}</Badge>
            <Button
              variant="outline"
              size="sm"
              className="min-h-10"
              onClick={onToggleSound}
              title={soundEnabled ? "Matikan suara notifikasi" : "Nyalakan suara notifikasi"}
            >
              {soundEnabled ? (
                <Volume2 className="size-4" />
              ) : (
                <VolumeX className="size-4" />
              )}
              {soundEnabled ? "Suara Aktif" : "Suara Mati"}
            </Button>
          </div>
        </div>

        {isLoading ? (
          <div aria-busy="true" className="space-y-4">
            <span className="sr-only">Memuat data penjualan</span>
            <div className="grid gap-4 sm:grid-cols-3">
              <Skeleton className="h-24 w-full motion-reduce:animate-none" />
              <Skeleton className="h-24 w-full motion-reduce:animate-none" />
              <Skeleton className="h-24 w-full motion-reduce:animate-none" />
            </div>
            <Skeleton className="h-64 w-full motion-reduce:animate-none" />
          </div>
        ) : loadError ? (
          <div className="flex items-center justify-between rounded-lg border bg-background p-4 text-sm">
            <span className="text-destructive">{loadError}</span>
            <Button variant="outline" size="sm" onClick={onRetryLoad}>
              Coba lagi
            </Button>
          </div>
        ) : (
          <>
            <SalesSummaryCards
              totalRevenue={summary?.totalRevenue ?? 0}
              transactionCount={summary?.transactionCount ?? 0}
              averageOrderValue={summary?.averageOrderValue ?? 0}
              totalDiscount={summary?.totalDiscount ?? 0}
              openShiftOpeningCash={summary?.openShiftOpeningCash ?? 0}
              estimatedDrawerCash={summary?.estimatedDrawerCash ?? 0}
              openShiftCount={summary?.openShiftCount ?? 0}
            />

            <div className="grid grid-cols-[minmax(0,1fr)] gap-6 lg:grid-cols-[minmax(0,1.2fr)_minmax(0,1fr)]">
              <div className="min-w-0 space-y-6">
                <HourlySalesChart data={summary?.hourly ?? []} />

                <div className="grid grid-cols-[minmax(0,1fr)] gap-6 md:grid-cols-2">
                  <Card className="min-w-0 max-w-full overflow-hidden">
                    <CardHeader className="pb-2">
                      <CardTitle className="truncate text-base">
                        Produk Terlaris (Top 5)
                      </CardTitle>
                    </CardHeader>
                    <CardContent className="min-w-0 p-0">
                      <div className="w-full min-w-0 overflow-x-auto">
                        <Table>
                        <TableHeader>
                          <TableRow>
                            <TableHead>Produk</TableHead>
                            <TableHead className="text-right">Qty</TableHead>
                            <TableHead className="text-right">Omzet</TableHead>
                          </TableRow>
                        </TableHeader>
                        <TableBody>
                          {(summary?.topProducts.length ?? 0) === 0 ? (
                            <TableRow>
                              <TableCell
                                colSpan={3}
                                className="py-6 text-center text-xs text-muted-foreground"
                              >
                                Belum ada data.
                              </TableCell>
                            </TableRow>
                          ) : (
                            summary?.topProducts.map((p) => (
                              <TableRow key={p.productId}>
                                <TableCell className="font-medium">
                                  {p.productName}
                                </TableCell>
                                <TableCell className="text-right tabular-nums">
                                  {p.totalQty}
                                </TableCell>
                                <TableCell className="text-right tabular-nums">
                                  {formatRupiah(p.totalRevenue)}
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
                    <CardHeader className="pb-2">
                      <CardTitle className="truncate text-base">
                        Penjualan Per Karyawan
                      </CardTitle>
                    </CardHeader>
                    <CardContent className="min-w-0 p-0">
                      <div className="w-full min-w-0 overflow-x-auto">
                        <Table>
                        <TableHeader>
                          <TableRow>
                            <TableHead>Karyawan</TableHead>
                            <TableHead className="text-right">Trx</TableHead>
                            <TableHead className="text-right">Total</TableHead>
                          </TableRow>
                        </TableHeader>
                        <TableBody>
                          {(summary?.byCashier.length ?? 0) === 0 ? (
                            <TableRow>
                              <TableCell
                                colSpan={3}
                                className="py-6 text-center text-xs text-muted-foreground"
                              >
                                Belum ada data.
                              </TableCell>
                            </TableRow>
                          ) : (
                            summary?.byCashier.map((c) => (
                              <TableRow key={c.cashierId}>
                                <TableCell className="font-medium">
                                  {c.cashierName}
                                </TableCell>
                                <TableCell className="text-right tabular-nums">
                                  {c.transactionCount}
                                </TableCell>
                                <TableCell className="text-right tabular-nums">
                                  {formatRupiah(c.totalRevenue)}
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
              </div>

              <LiveSalesFeed
                sales={feed}
                latestSaleId={latestSaleId}
                onViewProof={
                  onFetchProofUrl ? (id) => setProofModalId(id) : undefined
                }
              />
            </div>
          </>
        )}
      </div>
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
    </PosLayout>
  );
}
