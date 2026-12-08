import type { Metadata } from "next";
import Link from "next/link";
import { formatTnd } from "@budgethero/validation";
import { CategoryChart } from "@/components/dashboard/category-chart";
import { TrendChart } from "@/components/dashboard/trend-chart";
import { Button } from "@/components/ui/button";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { toIsoDate } from "@/lib/format";
import {
  addMonths,
  currentMonth,
  getExpensesByCategory,
  getMonthlyTrend,
  getMonthTotals,
  monthRange,
} from "@/lib/services/analytics";
import { goalProgress, listGoals } from "@/lib/services/goals";
import { requireUser } from "@/lib/session";

export const metadata: Metadata = { title: "Tableau de bord" };

function monthLabel(month: string) {
  return new Intl.DateTimeFormat("fr-TN", { month: "long", year: "numeric", timeZone: "UTC" }).format(
    new Date(`${month}-01`),
  );
}

export default async function DashboardPage({ searchParams }: { searchParams: Promise<{ mois?: string }> }) {
  const user = await requireUser();
  const { mois } = await searchParams;
  // A malformed ?mois falls back to the current month instead of failing the page.
  const month = mois && /^\d{4}-(0[1-9]|1[0-2])$/.test(mois) ? mois : currentMonth();

  const [totals, trend, byCategory, goals] = await Promise.all([
    getMonthTotals(user.id, month),
    getMonthlyTrend(user.id, month),
    getExpensesByCategory(user.id, month),
    listGoals(user.id),
  ]);

  // Date range of the month, for the drill-down links to /transactions.
  const { start, end } = monthRange(month);
  const from = toIsoDate(start);
  const to = toIsoDate(new Date(end.getTime() - 86_400_000)); // last day of the month

  const kpis = [
    { label: "Revenus", value: totals.income, className: "text-income" },
    { label: "Dépenses", value: totals.expense, className: "text-expense" },
    { label: "Solde", value: totals.balance, className: totals.balance < 0 ? "text-expense" : "" },
  ];

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <h1 className="text-2xl font-semibold">Tableau de bord</h1>
        <div className="flex flex-wrap items-center gap-3">
          <nav aria-label="Choix du mois" className="flex items-center gap-2">
            <Button asChild variant="outline" size="sm">
              <Link href={`?mois=${addMonths(month, -1)}`} aria-label="Mois précédent">
                ‹
              </Link>
            </Button>
            <span className="min-w-36 text-center font-medium capitalize">{monthLabel(month)}</span>
            <Button asChild variant="outline" size="sm">
              <Link href={`?mois=${addMonths(month, 1)}`} aria-label="Mois suivant">
                ›
              </Link>
            </Button>
          </nav>
          {/* The most frequent task, one click from the first screen. */}
          <Button asChild>
            <Link href="/transactions/nouvelle">Nouvelle transaction</Link>
          </Button>
        </div>
      </div>

      <div className="grid gap-4 sm:grid-cols-3">
        {kpis.map((kpi) => (
          <Card key={kpi.label}>
            <CardHeader>
              <CardTitle className="text-sm font-medium text-muted-foreground">{kpi.label}</CardTitle>
            </CardHeader>
            <CardContent>
              <p className={`text-2xl font-semibold ${kpi.className}`}>{formatTnd(kpi.value)}</p>
            </CardContent>
          </Card>
        ))}
      </div>

      <div className="grid gap-4 lg:grid-cols-2">
        <Card>
          <CardHeader>
            <CardTitle className="text-base">Évolution sur 6 mois</CardTitle>
          </CardHeader>
          <CardContent className="space-y-3">
            <TrendChart data={trend} />
            {/* Table alternative for screen readers and for reading exact values. */}
            <details>
              <summary className="cursor-pointer text-sm text-muted-foreground">Voir les données</summary>
              <Table>
                <TableHeader>
                  <TableRow>
                    <TableHead>Mois</TableHead>
                    <TableHead className="text-right">Revenus</TableHead>
                    <TableHead className="text-right">Dépenses</TableHead>
                  </TableRow>
                </TableHeader>
                <TableBody>
                  {trend.map((row) => (
                    <TableRow key={row.month}>
                      <TableCell className="capitalize">{monthLabel(row.month)}</TableCell>
                      <TableCell className="text-right">{formatTnd(row.income)}</TableCell>
                      <TableCell className="text-right">{formatTnd(row.expense)}</TableCell>
                    </TableRow>
                  ))}
                </TableBody>
              </Table>
            </details>
          </CardContent>
        </Card>

        <Card>
          <CardHeader>
            <CardTitle className="text-base">Dépenses par catégorie</CardTitle>
          </CardHeader>
          <CardContent className="space-y-3">
            {byCategory.length === 0 ? (
              <p className="text-muted-foreground">Aucune dépense ce mois-ci.</p>
            ) : (
              <>
                <CategoryChart data={byCategory} from={from} to={to} />
                {/* Also the table alternative: each row links to the filtered transactions. */}
                <ul className="space-y-1 text-sm">
                  {byCategory.map((c) => (
                    <li key={c.id}>
                      <Link
                        href={`/transactions?categoryId=${c.id}&from=${from}&to=${to}`}
                        className="flex items-center justify-between gap-2 rounded px-1 hover:bg-muted"
                      >
                        <span className="flex items-center gap-2">
                          <span className="size-3 rounded-full" style={{ backgroundColor: c.color }} aria-hidden />
                          {c.name}
                        </span>
                        <span>{formatTnd(c.total)}</span>
                      </Link>
                    </li>
                  ))}
                </ul>
              </>
            )}
          </CardContent>
        </Card>
      </div>

      {goals.length > 0 && (
        <Card>
          <CardHeader>
            <CardTitle className="text-base">Objectifs d&apos;épargne</CardTitle>
          </CardHeader>
          <CardContent className="space-y-3">
            {goals.map((goal) => (
              <div key={goal.id} className="space-y-1">
                <div className="flex justify-between text-sm">
                  <span>{goal.name}</span>
                  <span className="text-muted-foreground">{goalProgress(goal)} %</span>
                </div>
                <div
                  role="progressbar"
                  aria-valuenow={goalProgress(goal)}
                  aria-valuemin={0}
                  aria-valuemax={100}
                  aria-label={`Progression de ${goal.name}`}
                  className="h-2 overflow-hidden rounded-full bg-muted"
                >
                  <div className="h-full bg-primary" style={{ width: `${goalProgress(goal)}%` }} />
                </div>
              </div>
            ))}
          </CardContent>
        </Card>
      )}
    </div>
  );
}
