"use client";

import { useRouter } from "next/navigation";
import { Cell, Pie, PieChart } from "recharts";
import { formatTnd } from "@budgethero/validation";
import { type ChartConfig, ChartContainer, ChartTooltip, ChartTooltipContent } from "@/components/ui/chart";

type Slice = { id: string; name: string; color: string; total: number };

/** Donut of the month's expenses. Clicking a slice opens the matching transactions (drill-down). */
export function CategoryChart({ data, from, to }: { data: Slice[]; from: string; to: string }) {
  const router = useRouter();

  // Category colours come from the user's data, so the config is built at runtime.
  const config: ChartConfig = Object.fromEntries(data.map((d) => [d.id, { label: d.name, color: d.color }]));

  return (
    <ChartContainer config={config} className="mx-auto aspect-square h-64">
      {/* No keyboard layer: the "Dépenses par catégorie" list under the chart has the same data and
          the same drill-down links, for keyboard and screen reader users. */}
      <PieChart accessibilityLayer={false}>
        <ChartTooltip
          content={
            <ChartTooltipContent
              nameKey="id"
              hideLabel
              formatter={(value, _name, item) => (
                <span>
                  {item.payload.name} : {formatTnd(Number(value))}
                </span>
              )}
            />
          }
        />
        <Pie
          data={data}
          dataKey="total"
          nameKey="id"
          innerRadius={60}
          rootTabIndex={-1}
          className="cursor-pointer"
          onClick={(_slice, index) => {
            router.push(`/transactions?categoryId=${data[index].id}&from=${from}&to=${to}`);
          }}
        >
          {data.map((d) => (
            <Cell key={d.id} fill={d.color} />
          ))}
        </Pie>
      </PieChart>
    </ChartContainer>
  );
}
