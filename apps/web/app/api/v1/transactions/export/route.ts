import { transactionFilter } from "@budgethero/validation";
import { apiError, getApiUser, unauthorized } from "@/lib/api";
import { toCsv } from "@/lib/csv";
import { millimesToInput, toIsoDate } from "@/lib/format";
import { listTransactionsForExport } from "@/lib/services/transactions";

/** GET /api/v1/transactions/export?<same filters as the list> : CSV download. */
export async function GET(request: Request) {
  const user = await getApiUser(request);
  if (!user) return unauthorized();

  try {
    const params = Object.fromEntries(new URL(request.url).searchParams);
    const rows = await listTransactionsForExport(user.id, transactionFilter.parse(params));

    const csv = toCsv(
      ["Date", "Type", "Catégorie", "Montant (TND)", "Commerçant", "Note"],
      rows.map((t) => [
        toIsoDate(t.occurredOn),
        t.kind === "INCOME" ? "Revenu" : "Dépense",
        t.category.name,
        millimesToInput(t.amountMillimes).replace(".", ","), // "12,500": read as a number by French Excel
        t.merchant,
        t.note,
      ]),
    );

    const filename = `budgethero-transactions-${toIsoDate(new Date())}.csv`;
    return new Response(csv, {
      headers: {
        "Content-Type": "text/csv; charset=utf-8",
        "Content-Disposition": `attachment; filename="${filename}"`,
      },
    });
  } catch (error) {
    return apiError(error);
  }
}
