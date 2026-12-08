import { NextResponse } from "next/server";
import { getApiUser, unauthorized } from "@/lib/api";
import { currentMonth, getExpensesByCategory, getMonthlyTrend, getMonthTotals } from "@/lib/services/analytics";

/** GET /api/v1/summary?month=2026-12 : the dashboard numbers as JSON. */
export async function GET(request: Request) {
  const user = await getApiUser(request);
  if (!user) return unauthorized();
  const param = new URL(request.url).searchParams.get("month");
  // A malformed ?month falls back to the current month instead of failing the request.
  const month = param && /^\d{4}-(0[1-9]|1[0-2])$/.test(param) ? param : currentMonth();

  const [totals, trend, byCategory] = await Promise.all([
    getMonthTotals(user.id, month),
    getMonthlyTrend(user.id, month),
    getExpensesByCategory(user.id, month),
  ]);
  return NextResponse.json({ month, totals, trend, byCategory });
}
