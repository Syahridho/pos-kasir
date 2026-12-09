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
    <Card>
      <CardHeader className="pb-2">
        <CardTitle className="text-base">Penjualan Per Jam (WIB)</CardTitle>
      </CardHeader>
      <CardContent>
        <ChartContainer config={chartConfig} className="h-60 w-full">
          <BarChart data={data} margin={{ top: 8, right: 8, left: 0, bottom: 0 }}>
            <CartesianGrid vertical={false} />
            <XAxis
              dataKey="label"
              tickLine={false}
              axisLine={false}
              interval={2}
              fontSize={12}
            />
            <YAxis
              tickLine={false}
              axisLine={false}
              width={72}
              fontSize={12}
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
      </CardContent>
    </Card>
  );
}
