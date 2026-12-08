"use server";

import { revalidatePath } from "next/cache";
import { redirect } from "next/navigation";
import { transactionInput } from "@budgethero/validation";
import { type ActionState, toActionState } from "@/lib/action-state";
import { createTransaction, deleteTransaction, updateTransaction } from "@/lib/services/transactions";
import { requireUser } from "@/lib/session";

// Thin actions: check the session, validate with Zod, call the service.

export async function createTransactionAction(_state: ActionState, formData: FormData): Promise<ActionState> {
  const user = await requireUser();
  try {
    await createTransaction(user.id, transactionInput.parse(Object.fromEntries(formData)));
  } catch (error) {
    return toActionState(error);
  }
  revalidatePath("/transactions");
  redirect("/transactions"); // outside try: redirect() works by throwing
}

export async function updateTransactionAction(_state: ActionState, formData: FormData): Promise<ActionState> {
  const user = await requireUser();
  try {
    await updateTransaction(user.id, String(formData.get("id")), transactionInput.parse(Object.fromEntries(formData)));
  } catch (error) {
    return toActionState(error);
  }
  revalidatePath("/transactions");
  redirect("/transactions"); // outside try: redirect() works by throwing
}

export async function deleteTransactionAction(_state: ActionState, formData: FormData): Promise<ActionState> {
  const user = await requireUser();
  try {
    await deleteTransaction(user.id, String(formData.get("id")));
  } catch (error) {
    return toActionState(error);
  }
  revalidatePath("/transactions");
  return {};
}
