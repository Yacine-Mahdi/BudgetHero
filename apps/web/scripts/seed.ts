/**
 * Demo data: an admin and a student with 6 months of transactions and two goals.
 * Run: pnpm --filter @budgethero/web run seed   (safe to re-run: existing demo accounts are recreated)
 */
import { getPrisma } from "@budgethero/db";
import { auth } from "@/lib/auth";

const PASSWORD = "BudgetHero2026!";
const prisma = getPrisma();

async function createAccount(name: string, email: string) {
  // Delete then sign up through Better Auth, so the password gets the real Argon2id hash
  // and the default categories are created by the same hook as in the app.
  await prisma.user.deleteMany({ where: { email } });
  const { user } = await auth.api.signUpEmail({ body: { name, email, password: PASSWORD } });
  return user.id;
}

/** Deterministic "random" numbers, so every seed run gives the same data. */
let state = 42;
function random() {
  state = (state * 1_103_515_245 + 12_345) % 2 ** 31;
  return state / 2 ** 31;
}

async function main() {
  const adminEmail = process.env.ADMIN_EMAIL ?? "admin@budgethero.tn";
  await createAccount("Administrateur", adminEmail);
  const userId = await createAccount("Yacine Étudiant", "etudiant@budgethero.tn");

  const categories = await prisma.category.findMany({ where: { userId } });
  const byName = (name: string) => categories.find((c) => c.name === name)!.id;

  const expenses = [
    { category: "Alimentation", merchants: ["Monoprix", "Carrefour", "Aziza", "Boulangerie"], min: 5, max: 60, perMonth: 10 },
    { category: "Transport", merchants: ["Louage", "Taxi", "Métro"], min: 1, max: 15, perMonth: 8 },
    { category: "Loisirs", merchants: ["Cinéma", "Café", "Restaurant"], min: 5, max: 40, perMonth: 4 },
    { category: "Études", merchants: ["Librairie", "Photocopie"], min: 2, max: 50, perMonth: 2 },
  ];

  const today = new Date();
  const data = [];
  for (let back = 5; back >= 0; back--) {
    const year = today.getUTCFullYear();
    const month = today.getUTCMonth() - back;
    const lastDay = back === 0 ? today.getUTCDate() : 28;
    const day = (d: number) => new Date(Date.UTC(year, month, Math.min(d, lastDay)));

    data.push({ userId, categoryId: byName("Salaire / Bourse"), kind: "INCOME" as const, amountMillimes: 450_000, occurredOn: day(1), merchant: "Bourse" });
    data.push({ userId, categoryId: byName("Salaire / Bourse"), kind: "INCOME" as const, amountMillimes: 380_000, occurredOn: day(15), merchant: "Job étudiant" });
    data.push({ userId, categoryId: byName("Logement"), kind: "EXPENSE" as const, amountMillimes: 220_000, occurredOn: day(2), merchant: "Loyer foyer" });
    for (const e of expenses) {
      for (let i = 0; i < e.perMonth; i++) {
        // Whole millimes: amount in dinars with 3 decimals, converted once to an integer.
        const millimes = Math.round((e.min + random() * (e.max - e.min)) * 1000);
        data.push({
          userId,
          categoryId: byName(e.category),
          kind: "EXPENSE" as const,
          amountMillimes: millimes,
          occurredOn: day(1 + Math.floor(random() * 28)),
          merchant: e.merchants[Math.floor(random() * e.merchants.length)],
        });
      }
    }
  }
  await prisma.transaction.createMany({ data });

  await prisma.savingsGoal.createMany({
    data: [
      { userId, name: "Nouvel ordinateur", targetMillimes: 1_800_000, savedMillimes: 650_000, deadline: new Date(Date.UTC(today.getUTCFullYear() + 1, 5, 30)) },
      { userId, name: "Vacances à Djerba", targetMillimes: 600_000, savedMillimes: 120_000 },
    ],
  });

  console.log(`Seed OK: ${data.length} transactions. Accounts: ${adminEmail} and etudiant@budgethero.tn, password ${PASSWORD}`);
}

main()
  .catch((error) => {
    console.error(error);
    process.exitCode = 1;
  })
  .finally(() => prisma.$disconnect());
