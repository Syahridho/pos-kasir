import { Bar, BarChart, CartesianGrid, XAxis, YAxis } from "recharts";

import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import {
  ChartContainer,
  ChartTooltip,
  ChartTooltipContent,
  type ChartConfig,
} from "@/components/ui/chart";
import { formatRupiah } from "@/lib/format";
import type { HourlySales } from "@/lib/salesMonitor";

const chartConfig = {
  totalRevenue: {
    label: "Omzet",
    color: "hsl(var(--primary))",
  },
} satisfies ChartConfig;

type HourlySalesChartProps = {
  data: HourlySales[];
};

export function HourlySalesChart({ data }: HourlySalesChartProps) {
  return (
    <Card className="min-w-0 max-w-full overflow-hidden">
      <CardHeader className="pb-2">
        <CardTitle className="truncate text-base">
          Penjualan Per Jam (WIB)
        </CardTitle>
      </CardHeader>
      <CardContent className="min-w-0">
        <div className="h-48 w-full min-w-0 overflow-hidden sm:h-64">
          <ChartContainer config={chartConfig} className="h-full w-full min-w-0">
            <BarChart
              data={data}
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
                tickFormatter={(v: number) =>
                  v === 0 ? "Rp0" : `Rp${Math.round(v / 1000)}rb`
                }
              />
              <ChartTooltip
                content={
                  <ChartTooltipContent
                    formatter={(value) => formatRupiah(Number(value ?? 0))}
                  />
                }
              />
              <Bar
                dataKey="totalRevenue"
                fill="var(--color-totalRevenue)"
                radius={[4, 4, 0, 0]}
              />
            </BarChart>
          </ChartContainer>
        </div>
      </CardContent>
    </Card>
  );
}
