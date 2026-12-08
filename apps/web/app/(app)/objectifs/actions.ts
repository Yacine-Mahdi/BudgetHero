"use server";

import { revalidatePath } from "next/cache";
import { redirect } from "next/navigation";
import { goalInput } from "@budgethero/validation";
import { type ActionState, toActionState } from "@/lib/action-state";
import { createGoal, deleteGoal, updateGoal } from "@/lib/services/goals";
import { requireUser } from "@/lib/session";

// Thin actions: check the session, validate with Zod, call the service.

export async function createGoalAction(_state: ActionState, formData: FormData): Promise<ActionState> {
  const user = await requireUser();
  try {
    await createGoal(user.id, goalInput.parse(Object.fromEntries(formData)));
  } catch (error) {
    return toActionState(error);
  }
  revalidatePath("/objectifs");
  return {}; // the form resets, the new card is already on the page
}

export async function updateGoalAction(_state: ActionState, formData: FormData): Promise<ActionState> {
  const user = await requireUser();
  try {
    await updateGoal(user.id, String(formData.get("id")), goalInput.parse(Object.fromEntries(formData)));
  } catch (error) {
    return toActionState(error);
  }
  revalidatePath("/objectifs");
  redirect("/objectifs"); // outside try: redirect() works by throwing
}

export async function deleteGoalAction(_state: ActionState, formData: FormData): Promise<ActionState> {
  const user = await requireUser();
  try {
    await deleteGoal(user.id, String(formData.get("id")));
  } catch (error) {
    return toActionState(error);
  }
  revalidatePath("/objectifs");
  return {};
}
