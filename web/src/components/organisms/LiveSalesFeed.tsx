import { Eye } from "lucide-react";

import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { ScrollArea } from "@/components/ui/scroll-area";
import { formatRupiah } from "@/lib/format";
import { formatWibTime, type SaleEventData } from "@/lib/salesMonitor";
import { cn } from "@/lib/utils";

type LiveSalesFeedProps = {
  sales: SaleEventData[];
  latestSaleId: string | null;
  onViewProof?: (proofId: string) => void;
};

export function LiveSalesFeed({
  sales,
  latestSaleId,
  onViewProof,
}: LiveSalesFeedProps) {
  return (
    <Card className="flex min-w-0 max-w-full flex-col overflow-hidden">
      <CardHeader className="pb-3">
        <div className="flex min-w-0 flex-wrap items-center justify-between gap-x-3 gap-y-1">
          <CardTitle className="min-w-0 flex-1 truncate text-base">
            Transaksi Masuk (Live)
          </CardTitle>
          <span className="shrink-0 text-xs text-muted-foreground">
            Maks. 50
          </span>
        </div>
      </CardHeader>
      <CardContent className="min-w-0 p-0">
        <ScrollArea className="h-[520px] w-full min-w-0 px-3 pb-4 sm:px-4">
          {sales.length === 0 ? (
            <p className="py-12 text-center text-sm text-muted-foreground">
              Belum ada transaksi masuk hari ini.
            </p>
          ) : (
            <div className="min-w-0 space-y-3">
              {sales.map((sale) => {
                const isNew = sale.id === latestSaleId;
                return (
                  <div
                    key={sale.id}
                    className={cn(
                      "min-w-0 max-w-full rounded-lg border p-3 transition-colors duration-700 motion-reduce:transition-none",
                      isNew
                        ? "border-emerald-500/60 bg-emerald-500/5 animate-in fade-in slide-in-from-top-2 motion-reduce:animate-none"
                        : "bg-background",
                    )}
                  >
                    <div className="flex min-w-0 items-start justify-between gap-2">
                      <div className="min-w-0 flex-1">
                        <p className="truncate text-sm font-semibold text-foreground">
                          {sale.receiptNo}
                        </p>
                        <p className="break-words text-xs text-muted-foreground">
                          {formatWibTime(sale.createdAt)} WIB · Kasir:{" "}
                          {sale.cashierName}
                        </p>
                      </div>
                      <div className="flex shrink-0 flex-wrap items-center justify-end gap-1">
                        <Badge
                          variant="outline"
                          className="px-2 py-0.5 text-[11px]"
                        >
                          {sale.paymentMethod === "qris" ? "QRIS" : "Cash"}
                        </Badge>
                        {sale.paymentMethod === "qris" && sale.hasProof && (
                          <Badge
                            variant="secondary"
                            className="bg-emerald-500/15 px-2 py-0.5 text-[11px] text-emerald-700 dark:text-emerald-300"
                          >
                            Ada bukti
                          </Badge>
                        )}
                        <Badge
                          variant="secondary"
                          className="px-2 py-0.5 text-[11px] tabular-nums"
                        >
                          {formatRupiah(sale.total)}
                        </Badge>
                      </div>
                    </div>

                    <ul className="mt-2 space-y-0.5 border-t pt-2 text-sm text-muted-foreground">
                      {sale.items.map((it, idx) => (
                        <li
                          key={`${sale.id}-${it.productId}-${idx}`}
                          className="flex min-w-0 items-baseline justify-between gap-2"
                        >
                          <span className="min-w-0 flex-1 truncate">
                            {it.productName}
                          </span>
                          <span className="shrink-0 text-xs tabular-nums">
                            × {it.qty} · {formatRupiah(it.subtotal)}
                          </span>
                        </li>
                      ))}
                    </ul>

                    <div className="mt-2 grid grid-cols-2 gap-x-3 gap-y-1 border-t pt-2 text-sm">
                      <div className="flex min-w-0 items-baseline justify-between gap-1">
                        <span className="text-muted-foreground">Tunai</span>
                        <span className="truncate text-right tabular-nums">
                          {formatRupiah(sale.cashReceived)}
                        </span>
                      </div>
                      <div className="flex min-w-0 items-baseline justify-between gap-1">
                        <span className="text-muted-foreground">Kembali</span>
                        <span className="truncate text-right tabular-nums">
                          {formatRupiah(sale.change)}
                        </span>
                      </div>
                      {(sale.discountAmount ?? 0) > 0 && (
                        <div className="col-span-2 flex min-w-0 items-baseline justify-between gap-1 text-emerald-600 dark:text-emerald-400">
                          <span>Diskon</span>
                          <span className="text-right tabular-nums">
                            -{formatRupiah(sale.discountAmount ?? 0)}
                          </span>
                        </div>
                      )}
                    </div>

                    {sale.paymentMethod === "qris" &&
                      sale.hasProof &&
                      sale.proofId &&
                      onViewProof && (
                        <div className="mt-2 border-t pt-2">
                          <Button
                            type="button"
                            variant="outline"
                            onClick={() => onViewProof(sale.proofId!)}
                            className="h-10 w-full sm:w-auto"
                          >
                            <Eye className="size-4 shrink-0" />
                            <span>Lihat bukti</span>
                          </Button>
                        </div>
                      )}
                  </div>
                );
              })}
            </div>
          )}
        </ScrollArea>
      </CardContent>
    </Card>
  );
}
