import type { Metadata } from "next";
import Link from "next/link";
import { redirect } from "next/navigation";
import { Paperclip } from "lucide-react";
import { formatTnd, transactionFilter } from "@budgethero/validation";
import { DeleteForm } from "@/components/forms/delete-form";
import { Pagination } from "@/components/pagination";
import { Filters } from "@/components/transactions/filters";
import { Button } from "@/components/ui/button";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { formatDate } from "@/lib/format";
import { listCategories } from "@/lib/services/categories";
import { listTransactions } from "@/lib/services/transactions";
import { requireUser } from "@/lib/session";
import { deleteTransactionAction } from "./actions";

/** The current filters as a query string, without the page number (CSV export link, empty state, redirect). */
function exportQuery(params: Record<string, string | string[] | undefined>) {
  const query = new URLSearchParams();
  for (const key of ["q", "kind", "categoryId", "from", "to"]) {
    const value = params[key];
    if (typeof value === "string" && value) query.set(key, value);
  }
  return query.toString();
}

export const metadata: Metadata = { title: "Transactions" };

export default async function TransactionsPage({
  searchParams,
}: {
  searchParams: Promise<Record<string, string | string[] | undefined>>;
}) {
  const user = await requireUser();
  const params = await searchParams;
  // Bad URL values fall back to "no filter" instead of failing the whole page.
  const filter = transactionFilter.parse(params);
  const [{ items, total, page, pageCount }, categories] = await Promise.all([
    listTransactions(user.id, filter),
    listCategories(user.id),
  ]);

  // A page number past the end (old bookmark, typed URL) goes to the last page instead of an empty list.
  const query = exportQuery(params);
  if (pageCount > 0 && page > pageCount) {
    redirect(`/transactions?${query ? `${query}&` : ""}page=${pageCount}`);
  }
  // No filter and no result: the user has no transaction yet, so say so and offer the first step.
  const emptyText = query
    ? "Aucune transaction ne correspond aux filtres."
    : "Aucune transaction pour l'instant.";

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <h1 className="text-2xl font-semibold">Transactions</h1>
        <div className="flex flex-wrap gap-2">
          {/* Same filters as the list: the export contains exactly what is shown (all pages). */}
          <Button asChild variant="outline">
            <a href={`/api/v1/transactions/export?${query}`} download>
              Exporter en CSV
            </a>
          </Button>
          <Button asChild>
            <Link href="/transactions/nouvelle">Nouvelle transaction</Link>
          </Button>
        </div>
      </div>

      <Filters filter={filter} categories={categories} />

      <p className="text-sm text-muted-foreground">
        {total} transaction{total === 1 ? "" : "s"}
      </p>

      {/* Phones: one compact row per transaction, so the amount is always visible.
          From sm: the full table below. Both read the same `items`. */}
      <ul className="divide-y rounded-md border bg-background sm:hidden">
        {items.length === 0 ? (
          <li className="p-3 text-sm text-muted-foreground">
            {emptyText}{" "}
            {!query && (
              <Link href="/transactions/nouvelle" className="text-foreground underline underline-offset-4">
                Ajouter la première
              </Link>
            )}
          </li>
        ) : (
          items.map((item) => (
            <li key={item.id} className="flex items-center gap-3 p-3">
              <span aria-hidden className="size-3 shrink-0 rounded-full" style={{ backgroundColor: item.category.color }} />
              <Link href={`/transactions/${item.id}`} className="min-w-0 flex-1">
                <span className="block truncate font-medium">
                  {item.merchant || item.note || item.category.name}
                </span>
                <span className="block text-xs text-muted-foreground">
                  {formatDate(item.occurredOn)} · {item.category.name}
                  {item.receiptId && " · justificatif"}
                </span>
              </Link>
              <div className="flex flex-col items-end">
                <span className={`text-sm whitespace-nowrap ${item.kind === "INCOME" ? "text-income" : ""}`}>
                  {item.kind === "INCOME" ? "+" : "−"} {formatTnd(item.amountMillimes)}
                </span>
                <DeleteForm
                  id={item.id}
                  action={deleteTransactionAction}
                  confirmText={`Supprimer la transaction du ${formatDate(item.occurredOn)} ?`}
                />
              </div>
            </li>
          ))
        )}
      </ul>

      <div className="hidden overflow-x-auto rounded-md border sm:block">
        <Table>
          <TableHeader>
            <TableRow>
              <TableHead>Date</TableHead>
              <TableHead>Catégorie</TableHead>
              <TableHead>Commerçant / note</TableHead>
              <TableHead className="text-right">Montant</TableHead>
              <TableHead>Actions</TableHead>
            </TableRow>
          </TableHeader>
          <TableBody>
            {items.length === 0 ? (
              <TableRow>
                <TableCell colSpan={5} className="text-muted-foreground">
                  {emptyText}{" "}
                  {!query && (
                    <Link href="/transactions/nouvelle" className="text-foreground underline underline-offset-4">
                      Ajouter la première
                    </Link>
                  )}
                </TableCell>
              </TableRow>
            ) : (
              items.map((item) => (
                <TableRow key={item.id}>
                  <TableCell className="whitespace-nowrap">{formatDate(item.occurredOn)}</TableCell>
                  <TableCell>
                    <span className="flex items-center gap-2">
                      <span
                        aria-hidden
                        className="size-3 rounded-full"
                        style={{ backgroundColor: item.category.color }}
                      />
                      {item.category.name}
                    </span>
                  </TableCell>
                  <TableCell>
                    <span className="block max-w-64 truncate">
                      {item.receiptId && (
                        <Paperclip className="mr-1 inline size-3.5" aria-label="Justificatif joint" />
                      )}
                      {[item.merchant, item.note].filter(Boolean).join(" · ")}
                    </span>
                  </TableCell>
                  <TableCell
                    className={`text-right whitespace-nowrap ${item.kind === "INCOME" ? "text-income" : ""}`}
                  >
                    {item.kind === "INCOME" ? "+" : "−"} {formatTnd(item.amountMillimes)}
                  </TableCell>
                  <TableCell>
                    <div className="flex flex-wrap items-center gap-1">
                      <Button asChild variant="ghost" size="sm">
                        <Link href={`/transactions/${item.id}`}>Modifier</Link>
                      </Button>
                      <DeleteForm
                        id={item.id}
                        action={deleteTransactionAction}
                        confirmText={`Supprimer la transaction du ${formatDate(item.occurredOn)} ?`}
                      />
                    </div>
                  </TableCell>
                </TableRow>
              ))
            )}
          </TableBody>
        </Table>
      </div>

      <Pagination page={page} pageCount={pageCount} searchParams={params} />
    </div>
  );
}
