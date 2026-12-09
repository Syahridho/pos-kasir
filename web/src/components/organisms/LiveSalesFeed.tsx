import { Badge } from "@/components/ui/badge";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { ScrollArea } from "@/components/ui/scroll-area";
import { formatRupiah } from "@/lib/format";
import { formatWibTime, type SaleEventData } from "@/lib/salesMonitor";
import { cn } from "@/lib/utils";

type LiveSalesFeedProps = {
  sales: SaleEventData[];
  latestSaleId: string | null;
};

export function LiveSalesFeed({ sales, latestSaleId }: LiveSalesFeedProps) {
  return (
    <Card className="flex flex-col">
      <CardHeader className="pb-3">
        <div className="flex items-center justify-between">
          <CardTitle className="text-base">Transaksi Masuk (Live)</CardTitle>
          <span className="text-xs text-muted-foreground">
            Maks. 50 terbaru
          </span>
        </div>
      </CardHeader>
      <CardContent className="p-0">
        <ScrollArea className="h-[520px] px-4 pb-4">
          {sales.length === 0 ? (
            <p className="py-12 text-center text-sm text-muted-foreground">
              Belum ada transaksi masuk hari ini.
            </p>
          ) : (
            <div className="space-y-3">
              {sales.map((sale) => {
                const isNew = sale.id === latestSaleId;
                return (
                  <div
                    key={sale.id}
                    className={cn(
                      "rounded-lg border p-3 transition-colors duration-700",
                      isNew
                        ? "border-emerald-500/60 bg-emerald-500/5 animate-in fade-in slide-in-from-top-2"
                        : "bg-background",
                    )}
                  >
                    <div className="flex items-start justify-between gap-2">
                      <div>
                        <p className="text-sm font-semibold text-foreground">
                          {sale.receiptNo}
                        </p>
                        <p className="text-xs text-muted-foreground">
                          {formatWibTime(sale.createdAt)} WIB · Kasir:{" "}
                          {sale.cashierName}
                        </p>
                      </div>
                      <div className="flex items-center gap-1.5">
                        <Badge variant="outline">
                          {sale.paymentMethod === "qris" ? "QRIS" : "Cash"}
                        </Badge>
                        <Badge variant="secondary" className="tabular-nums">
                          {formatRupiah(sale.total)}
                        </Badge>
                      </div>
                    </div>

                    <ul className="mt-2 space-y-1 border-t pt-2 text-xs text-muted-foreground">
                      {sale.items.map((it, idx) => (
                        <li
                          key={`${sale.id}-${it.productId}-${idx}`}
                          className="flex justify-between gap-2"
                        >
                          <span className="truncate">
                            {it.productName} × {it.qty}
                          </span>
                          <span className="shrink-0 tabular-nums">
                            {formatRupiah(it.subtotal)}
                          </span>
                        </li>
                      ))}
                    </ul>

                    <div className="mt-2 flex items-center justify-between border-t pt-2 text-xs text-muted-foreground">
                      <span>Tunai: {formatRupiah(sale.cashReceived)}</span>
                      {(sale.discountAmount ?? 0) > 0 && (
                        <span className="text-emerald-600">
                          Diskon: -{formatRupiah(sale.discountAmount ?? 0)}
                        </span>
                      )}
                      <span>Kembalian: {formatRupiah(sale.change)}</span>
                    </div>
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
