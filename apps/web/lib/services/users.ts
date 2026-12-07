import "server-only";
import { getPrisma } from "@budgethero/db";

/**
 * Accounts for the admin screen. Deliberately selects no financial fields:
 * the admin manages accounts and must not see transactions, goals or receipts.
 */
export function listUsers() {
  return getPrisma().user.findMany({
    select: { id: true, name: true, email: true, role: true, banned: true, createdAt: true },
    orderBy: { createdAt: "desc" },
  });
}

/**
 * Ban or unban an account. Banning also ends every open session, so the user is
 * signed out immediately. An administrator cannot lock out their own account.
 */
export async function setUserBanned(adminId: string, userId: string, banned: boolean) {
  if (adminId === userId) {
    throw new Error("An administrator cannot deactivate their own account");
  }

  await getPrisma().$transaction(async (tx) => {
    await tx.user.update({ where: { id: userId }, data: { banned } });
    if (banned) await tx.session.deleteMany({ where: { userId } });
  });
}
