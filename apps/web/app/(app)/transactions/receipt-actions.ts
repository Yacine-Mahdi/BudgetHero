"use server";

import { revalidatePath } from "next/cache";
import { receiptInput } from "@budgethero/validation";
import { type ActionState, toActionState } from "@/lib/action-state";
import { attachReceipt, removeReceipt, verifyReceipt } from "@/lib/services/receipts";
import { requireUser } from "@/lib/session";

export async function uploadReceiptAction(
  _state: ActionState,
  formData: FormData,
): Promise<ActionState> {
  const user = await requireUser();
  try {
    const { transactionId, file } = receiptInput.parse(Object.fromEntries(formData));
    await attachReceipt(user.id, transactionId, file);
  } catch (error) {
    return toActionState(error);
  }
  revalidatePath("/transactions", "layout");
  return { message: "Justificatif enregistré." };
}

export async function verifyReceiptAction(
  _state: ActionState,
  formData: FormData,
): Promise<ActionState> {
  const user = await requireUser();
  try {
    const intact = await verifyReceipt(user.id, String(formData.get("receiptId")));
    return intact
      ? { message: "Intégrité vérifiée : le fichier est identique à celui envoyé." }
      : { error: "Attention : le fichier a été modifié depuis son envoi (empreinte différente)." };
  } catch (error) {
    return toActionState(error);
  }
}

export async function removeReceiptAction(
  _state: ActionState,
  formData: FormData,
): Promise<ActionState> {
  const user = await requireUser();
  try {
    await removeReceipt(user.id, String(formData.get("transactionId")));
  } catch (error) {
    return toActionState(error);
  }
  revalidatePath("/transactions", "layout");
  return { message: "Justificatif retiré." };
}
