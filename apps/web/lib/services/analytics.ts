import "server-only";
import { getPrisma } from "@budgethero/db";
import { todayInTunis } from "@/lib/format";

/** "2026-12" -> first day of that month and first day of the next one (UTC, like the DATE column). */
export function monthRange(month: string) {
  const [year, m] = month.split("-").map(Number);
  return { start: new Date(Date.UTC(year, m - 1, 1)), end: new Date(Date.UTC(year, m, 1)) };
}

/** The current month as "YYYY-MM". */
export function currentMonth() {
  return todayInTunis().slice(0, 7); // "2026-12"
}

/** "2026-12", -1 -> "2026-11" */
export function addMonths(month: string, delta: number) {
  const { start } = monthRange(month);
  start.setUTCMonth(start.getUTCMonth() + delta);
  return start.toISOString().slice(0, 7);
}

/** Income, expenses and balance of one month, in millimes. */
export async function getMonthTotals(userId: string, month: string) {
  const { start, end } = monthRange(month);
  const rows = await getPrisma().transaction.groupBy({
    by: ["kind"],
    where: { userId, occurredOn: { gte: start, lt: end } },
    _sum: { amountMillimes: true },
    _count: true,
  });
  const income = rows.find((r) => r.kind === "INCOME")?._sum.amountMillimes ?? 0;
  const expense = rows.find((r) => r.kind === "EXPENSE")?._sum.amountMillimes ?? 0;
  const count = rows.reduce((sum, r) => sum + r._count, 0);
  return { income, expense, balance: income - expense, count };
}

/**
 * Income and expenses per month for the `months` months ending with `lastMonth`.
 * The SUM is done by PostgreSQL (uses the index on userId, occurredOn); months without data get 0.
 */
export async function getMonthlyTrend(userId: string, lastMonth: string, months = 6) {
  const firstMonth = addMonths(lastMonth, -(months - 1));
  const start = monthRange(firstMonth).start;
  const end = monthRange(lastMonth).end;

  // Tagged template: values are sent as parameters, never pasted into the SQL string.
  const rows = await getPrisma().$queryRaw<{ month: string; kind: "INCOME" | "EXPENSE"; total: bigint }[]>`
    SELECT to_char("occurredOn", 'YYYY-MM') AS month, kind, SUM("amountMillimes") AS total
    FROM transactions
    WHERE "userId" = ${userId} AND "occurredOn" >= ${start} AND "occurredOn" < ${end}
    GROUP BY month, kind`;

  const result = [];
  for (let i = 0; i < months; i++) {
    const month = addMonths(firstMonth, i);
    const total = (kind: string) => Number(rows.find((r) => r.month === month && r.kind === kind)?.total ?? 0);
    result.push({ month, income: total("INCOME"), expense: total("EXPENSE") });
  }
  return result;
}

/** Expenses of one month per category, biggest first. */
export async function getExpensesByCategory(userId: string, month: string) {
  const { start, end } = monthRange(month);
  const prisma = getPrisma();
  const groups = await prisma.transaction.groupBy({
    by: ["categoryId"],
    where: { userId, kind: "EXPENSE", occurredOn: { gte: start, lt: end } },
    _sum: { amountMillimes: true },
  });
  const categories = await prisma.category.findMany({
    where: { userId, id: { in: groups.map((g) => g.categoryId) } },
    select: { id: true, name: true, color: true },
  });
  return groups
    .map((g) => {
      // Every group's category was just fetched above, filtered on the same userId.
      const category = categories.find((c) => c.id === g.categoryId)!;
      return { ...category, total: g._sum.amountMillimes ?? 0 };
    })
    .sort((a, b) => b.total - a.total);
}
