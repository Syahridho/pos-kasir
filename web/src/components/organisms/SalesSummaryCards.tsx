import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { formatRupiah } from "@/lib/format";

type SalesSummaryCardsProps = {
  totalRevenue: number;
  transactionCount: number;
  averageOrderValue: number;
  totalDiscount?: number;
  openShiftOpeningCash?: number;
  estimatedDrawerCash?: number;
  openShiftCount?: number;
};

export function SalesSummaryCards({
  totalRevenue,
  transactionCount,
  averageOrderValue,
  totalDiscount = 0,
  openShiftOpeningCash = 0,
  estimatedDrawerCash = 0,
  openShiftCount = 0,
}: SalesSummaryCardsProps) {
  return (
    <div className="grid grid-cols-[minmax(0,1fr)] gap-4 sm:grid-cols-2 lg:grid-cols-3">
      <Card className="min-w-0 max-w-full overflow-hidden">
        <CardHeader className="pb-2">
          <CardTitle className="text-sm font-medium text-muted-foreground">
            Total Omzet Hari Ini
          </CardTitle>
        </CardHeader>
        <CardContent>
          <p className="text-2xl font-bold tabular-nums">
            {formatRupiah(totalRevenue)}
          </p>
        </CardContent>
      </Card>

      <Card className="min-w-0 max-w-full overflow-hidden">
        <CardHeader className="pb-2">
          <CardTitle className="text-sm font-medium text-muted-foreground">
            Jumlah Transaksi
          </CardTitle>
        </CardHeader>
        <CardContent>
          <p className="text-2xl font-bold tabular-nums">
            {transactionCount}
          </p>
        </CardContent>
      </Card>

      <Card className="min-w-0 max-w-full overflow-hidden">
        <CardHeader className="pb-2">
          <CardTitle className="text-sm font-medium text-muted-foreground">
            Rata-rata Transaksi
          </CardTitle>
        </CardHeader>
        <CardContent>
          <p className="text-2xl font-bold tabular-nums">
            {formatRupiah(averageOrderValue)}
          </p>
        </CardContent>
      </Card>

      <Card className="min-w-0 max-w-full overflow-hidden">
        <CardHeader className="pb-2">
          <CardTitle className="text-sm font-medium text-muted-foreground">
            Total Diskon Hari Ini
          </CardTitle>
        </CardHeader>
        <CardContent>
          <p className="text-2xl font-bold tabular-nums text-emerald-600">
            {formatRupiah(totalDiscount)}
          </p>
        </CardContent>
      </Card>

      <Card className="min-w-0 max-w-full overflow-hidden">
        <CardHeader className="pb-2">
          <CardTitle className="text-sm font-medium text-muted-foreground">
            Modal Awal Laci ({openShiftCount} shift aktif)
          </CardTitle>
        </CardHeader>
        <CardContent>
          <p className="text-2xl font-bold tabular-nums">
            {formatRupiah(openShiftOpeningCash)}
          </p>
        </CardContent>
      </Card>

      <Card className="min-w-0 max-w-full overflow-hidden">
        <CardHeader className="pb-2">
          <CardTitle className="text-sm font-medium text-muted-foreground">
            Uang di Laci (Estimasi)
          </CardTitle>
        </CardHeader>
        <CardContent>
          <p className="text-2xl font-bold tabular-nums">
            {formatRupiah(estimatedDrawerCash)}
          </p>
        </CardContent>
      </Card>
    </div>
  );
}
