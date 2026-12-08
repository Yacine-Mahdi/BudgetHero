import "server-only";
import { getPrisma } from "@budgethero/db";
import type { GoalInput } from "@budgethero/validation";
import { UserError } from "./errors";

// Tenant isolation: every function takes userId first and filters on it.

export async function listGoals(userId: string) {
  return getPrisma().savingsGoal.findMany({
    where: { userId },
    // Goals with a deadline come first; ones without one go last, in creation order.
    orderBy: [{ deadline: { sort: "asc", nulls: "last" } }, { createdAt: "asc" }],
  });
}

export async function getGoal(userId: string, id: string) {
  return getPrisma().savingsGoal.findFirst({ where: { id, userId } });
}

/** The form speaks TND and text; the columns are millimes and NULLs. */
function toData(input: GoalInput) {
  return {
    name: input.name,
    targetMillimes: input.target,
    savedMillimes: input.saved,
    deadline: input.deadline ? new Date(input.deadline) : null,
  };
}

export async function createGoal(userId: string, input: GoalInput) {
  return getPrisma().savingsGoal.create({ data: { ...toData(input), userId } });
}

// updateMany with userId in the filter: another user's id simply matches nothing.
export async function updateGoal(userId: string, id: string, input: GoalInput) {
  const { count } = await getPrisma().savingsGoal.updateMany({ where: { id, userId }, data: toData(input) });
  if (count === 0) throw new UserError("Objectif introuvable.", 404);
}

export async function deleteGoal(userId: string, id: string) {
  const { count } = await getPrisma().savingsGoal.deleteMany({ where: { id, userId } });
  if (count === 0) throw new UserError("Objectif introuvable.", 404);
}

/** Progress in percent, capped at 100, for the progress bar. */
export function goalProgress(goal: { savedMillimes: number; targetMillimes: number }) {
  return Math.min(100, Math.round((goal.savedMillimes / goal.targetMillimes) * 100));
}
