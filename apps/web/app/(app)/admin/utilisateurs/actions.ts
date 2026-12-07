"use server";

import { revalidatePath } from "next/cache";
import { toggleBanInput } from "@budgethero/validation";
import { requireAdmin } from "@/lib/session";
import { setUserBanned } from "@/lib/services/users";

export async function toggleBanAction(formData: FormData) {
  const admin = await requireAdmin();

  const parsed = toggleBanInput.safeParse({
    userId: formData.get("userId"),
    banned: formData.get("banned"),
  });
  if (!parsed.success) return;

  await setUserBanned(admin.id, parsed.data.userId, parsed.data.banned);
  revalidatePath("/admin/utilisateurs");
}
