"use client";

import { CartesianGrid, Line, LineChart, XAxis, YAxis } from "recharts";
import { formatTnd } from "@budgethero/validation";
import {
  type ChartConfig,
  ChartContainer,
  ChartLegend,
  ChartLegendContent,
  ChartTooltip,
  ChartTooltipContent,
} from "@/components/ui/chart";

const config = {
  income: { label: "Revenus", color: "var(--income)" },
  expense: { label: "Dépenses", color: "var(--expense)" },
} satisfies ChartConfig;

/** "2026-12" -> "déc." */
function shortMonth(month: string) {
  return new Intl.DateTimeFormat("fr-TN", { month: "short", timeZone: "UTC" }).format(new Date(`${month}-01`));
}

export function TrendChart({ data }: { data: { month: string; income: number; expense: number }[] }) {
  return (
    <ChartContainer config={config} className="aspect-auto h-64 w-full">
      {/* No keyboard layer: the "Voir les données" table under the chart gives the same values. */}
      <LineChart accessibilityLayer={false} data={data} margin={{ left: 4, right: 12, top: 8 }}>
        <CartesianGrid vertical={false} />
        <XAxis dataKey="month" tickFormatter={shortMonth} tickLine={false} axisLine={false} />
        {/* Ticks in whole dinars; the data stays in millimes. The axis goes up to at least 100 DT,
            so a month without data shows 0 to 100 instead of five ticks that all read "0". */}
        <YAxis
          domain={[0, (dataMax: number) => Math.max(dataMax, 100_000)]}
          tickFormatter={(v: number) => String(Math.round(v / 1000))}
          tickLine={false}
          axisLine={false}
          width={48}
        />
        <ChartTooltip
          content={
            <ChartTooltipContent
              labelFormatter={(_, payload) => shortMonth(String(payload?.[0]?.payload?.month ?? ""))}
              formatter={(value, name) => (
                <span>
                  {config[name as keyof typeof config]?.label} : {formatTnd(Number(value))}
                </span>
              )}
            />
          }
        />
        <ChartLegend content={<ChartLegendContent />} />
        <Line dataKey="income" stroke="var(--color-income)" strokeWidth={2} dot />
        <Line dataKey="expense" stroke="var(--color-expense)" strokeWidth={2} dot />
      </LineChart>
    </ChartContainer>
  );
}
