"use server";

import { revalidatePath } from "next/cache";
import { redirect } from "next/navigation";
import { categoryInput } from "@budgethero/validation";
import { type ActionState, toActionState } from "@/lib/action-state";
import { createCategory, deleteCategory, updateCategory } from "@/lib/services/categories";
import { requireUser } from "@/lib/session";

// Thin actions: check the session, validate with Zod, call the service.

export async function createCategoryAction(_state: ActionState, formData: FormData): Promise<ActionState> {
  const user = await requireUser();
  try {
    await createCategory(user.id, categoryInput.parse(Object.fromEntries(formData)));
  } catch (error) {
    return toActionState(error);
  }
  revalidatePath("/categories");
  return {};
}

export async function updateCategoryAction(_state: ActionState, formData: FormData): Promise<ActionState> {
  const user = await requireUser();
  try {
    await updateCategory(user.id, String(formData.get("id")), categoryInput.parse(Object.fromEntries(formData)));
  } catch (error) {
    return toActionState(error);
  }
  revalidatePath("/categories");
  redirect("/categories"); // outside try: redirect() works by throwing
}

export async function deleteCategoryAction(_state: ActionState, formData: FormData): Promise<ActionState> {
  const user = await requireUser();
  try {
    await deleteCategory(user.id, String(formData.get("id")));
  } catch (error) {
    return toActionState(error);
  }
  revalidatePath("/categories");
  return {};
}
