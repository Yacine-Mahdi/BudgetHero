import "server-only";
import { getPrisma, Prisma } from "@budgethero/db";
import type { CategoryInput } from "@budgethero/validation";
import { UserError } from "./errors";

// Tenant isolation: every function takes userId first and filters on it.

export async function listCategories(userId: string) {
  return getPrisma().category.findMany({
    where: { userId },
    orderBy: [{ kind: "asc" }, { name: "asc" }],
    include: { _count: { select: { transactions: true } } },
  });
}

export async function getCategory(userId: string, id: string) {
  return getPrisma().category.findFirst({ where: { id, userId } });
}

export async function createCategory(userId: string, input: CategoryInput) {
  try {
    return await getPrisma().category.create({ data: { ...input, userId } });
  } catch (error) {
    throw duplicateNameError(error);
  }
}

export async function updateCategory(userId: string, id: string, input: CategoryInput) {
  // updateMany with userId in the filter: another user's id simply matches nothing.
  try {
    const { count } = await getPrisma().category.updateMany({ where: { id, userId }, data: input });
    if (count === 0) throw new UserError("Catégorie introuvable.", 404);
  } catch (error) {
    throw duplicateNameError(error);
  }
}

export async function deleteCategory(userId: string, id: string) {
  const used = await getPrisma().transaction.count({ where: { userId, categoryId: id } });
  if (used > 0) {
    throw new UserError("Cette catégorie contient des transactions : supprimez-les ou déplacez-les d'abord.", 409);
  }
  const { count } = await getPrisma().category.deleteMany({ where: { id, userId } });
  if (count === 0) throw new UserError("Catégorie introuvable.", 404);
}

/** Default categories so a new account is usable at once. */
export async function createDefaultCategories(userId: string) {
  await getPrisma().category.createMany({
    data: [
      { userId, name: "Alimentation", color: "#16a34a", kind: "EXPENSE" },
      { userId, name: "Transport", color: "#2563eb", kind: "EXPENSE" },
      { userId, name: "Logement", color: "#9333ea", kind: "EXPENSE" },
      { userId, name: "Loisirs", color: "#ea580c", kind: "EXPENSE" },
      { userId, name: "Études", color: "#0891b2", kind: "EXPENSE" },
      { userId, name: "Salaire / Bourse", color: "#15803d", kind: "INCOME" },
    ],
    skipDuplicates: true,
  });
}

// P2002 = unique constraint failed, here @@unique([userId, name]).
function duplicateNameError(error: unknown) {
  if (error instanceof Prisma.PrismaClientKnownRequestError && error.code === "P2002") {
    return new UserError("Une catégorie porte déjà ce nom.", 409);
  }
  return error;
}
