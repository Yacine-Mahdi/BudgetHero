import "server-only";
import { getPrisma, type Prisma } from "@budgethero/db";
import type { TransactionFilter, TransactionInput } from "@budgethero/validation";
import { UserError } from "./errors";

/** Builds the WHERE clause from the search form. userId is always part of it. */
function buildWhere(userId: string, filter: TransactionFilter): Prisma.TransactionWhereInput {
  return {
    userId,
    kind: filter.kind,
    categoryId: filter.categoryId,
    occurredOn: {
      gte: filter.from ? new Date(filter.from) : undefined,
      lte: filter.to ? new Date(filter.to) : undefined,
    },
    // Text search in the merchant and the note, case-insensitive.
    OR: filter.q
      ? [
          { merchant: { contains: filter.q, mode: "insensitive" } },
          { note: { contains: filter.q, mode: "insensitive" } },
        ]
      : undefined,
  };
}

/** One page of transactions plus the total count, for the pagination links. */
export async function listTransactions(userId: string, filter: TransactionFilter) {
  const where = buildWhere(userId, filter);
  const prisma = getPrisma();
  const [items, total] = await prisma.$transaction([
    prisma.transaction.findMany({
      where,
      include: { category: { select: { name: true, color: true } } },
      orderBy: [{ occurredOn: "desc" }, { createdAt: "desc" }],
      skip: (filter.page - 1) * filter.pageSize,
      take: filter.pageSize,
    }),
    prisma.transaction.count({ where }),
  ]);
  return {
    items,
    total,
    page: filter.page,
    pageSize: filter.pageSize,
    pageCount: Math.ceil(total / filter.pageSize),
  };
}

export async function getTransaction(userId: string, id: string) {
  return getPrisma().transaction.findFirst({ where: { id, userId } });
}

/** Never trust a categoryId from the client: it must belong to the same user. */
async function assertOwnCategory(userId: string, categoryId: string) {
  const category = await getPrisma().category.findFirst({ where: { id: categoryId, userId } });
  if (!category) throw new UserError("Catégorie introuvable.");
}

/** The form speaks TND and text; the columns are millimes and NULLs. */
function toData(input: TransactionInput) {
  return {
    kind: input.kind,
    amountMillimes: input.amount,
    occurredOn: new Date(input.occurredOn), // "2026-12-01" is parsed as UTC midnight: stored as that DATE
    categoryId: input.categoryId,
    merchant: input.merchant ?? null,
    note: input.note ?? null,
  };
}

export async function createTransaction(userId: string, input: TransactionInput) {
  await assertOwnCategory(userId, input.categoryId);
  return getPrisma().transaction.create({ data: { ...toData(input), userId } });
}

export async function updateTransaction(userId: string, id: string, input: TransactionInput) {
  await assertOwnCategory(userId, input.categoryId);
  const { count } = await getPrisma().transaction.updateMany({ where: { id, userId }, data: toData(input) });
  if (count === 0) throw new UserError("Transaction introuvable.", 404);
}

export async function deleteTransaction(userId: string, id: string) {
  const { count } = await getPrisma().transaction.deleteMany({ where: { id, userId } });
  if (count === 0) throw new UserError("Transaction introuvable.", 404);
}

/** Every transaction matching the filter (no pagination), for the CSV export. */
export async function listTransactionsForExport(userId: string, filter: TransactionFilter) {
  return getPrisma().transaction.findMany({
    where: buildWhere(userId, filter),
    include: { category: { select: { name: true } } },
    orderBy: [{ occurredOn: "asc" }, { createdAt: "asc" }],
  });
}
