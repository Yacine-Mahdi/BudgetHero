import { getPrisma } from "@budgethero/db";
import { afterAll, beforeAll, describe, expect, it } from "vitest";
import { deleteCategory, getCategory, listCategories, updateCategory } from "./categories";
import { deleteGoal, getGoal, listGoals, updateGoal } from "./goals";
import { attachReceipt, removeReceipt } from "./receipts";
import {
  createTransaction,
  deleteTransaction,
  getTransaction,
  listTransactions,
  updateTransaction,
} from "./transactions";

// Needs the database from `pnpm stack:up` with migrations applied.
// Alice owns data; Bob tries to read and change it with Alice's ids.

const prisma = getPrisma();
const suffix = Date.now();
let alice: string;
let bob: string;
let aliceCategory: string;
let bobCategory: string;
let aliceTransaction: string;
let aliceGoal: string;

const filter = { page: 1, pageSize: 10 };
const txInput = (categoryId: string) => ({
  kind: "EXPENSE" as const,
  amount: 5_000,
  occurredOn: "2026-12-01",
  categoryId,
});

beforeAll(async () => {
  const a = await prisma.user.create({ data: { name: "Alice", email: `alice-${suffix}@test.tn` } });
  const b = await prisma.user.create({ data: { name: "Bob", email: `bob-${suffix}@test.tn` } });
  alice = a.id;
  bob = b.id;
  aliceCategory = (await prisma.category.create({ data: { userId: alice, name: "Courses", color: "#16a34a" } })).id;
  bobCategory = (await prisma.category.create({ data: { userId: bob, name: "Courses", color: "#16a34a" } })).id;
  aliceTransaction = (await createTransaction(alice, txInput(aliceCategory))).id;
  aliceGoal = (
    await prisma.savingsGoal.create({ data: { userId: alice, name: "Vélo", targetMillimes: 300_000 } })
  ).id;
});

afterAll(async () => {
  // Cascades delete their categories, transactions and goals.
  await prisma.user.deleteMany({ where: { id: { in: [alice, bob] } } });
});

describe("tenant isolation", () => {
  it("lists only the caller's rows", async () => {
    expect((await listTransactions(bob, filter)).total).toBe(0);
    expect(await listGoals(bob)).toHaveLength(0);
    expect((await listCategories(bob)).map((c) => c.id)).toEqual([bobCategory]);
  });

  it("does not return another user's row by id", async () => {
    expect(await getTransaction(bob, aliceTransaction)).toBeNull();
    expect(await getCategory(bob, aliceCategory)).toBeNull();
    expect(await getGoal(bob, aliceGoal)).toBeNull();
  });

  it("refuses to update or delete another user's rows", async () => {
    await expect(updateTransaction(bob, aliceTransaction, txInput(bobCategory))).rejects.toThrow();
    await expect(deleteTransaction(bob, aliceTransaction)).rejects.toThrow();
    await expect(
      updateCategory(bob, aliceCategory, { name: "Piraté", color: "#000000", kind: "EXPENSE" }),
    ).rejects.toThrow();
    await expect(deleteCategory(bob, aliceCategory)).rejects.toThrow();
    await expect(updateGoal(bob, aliceGoal, { name: "Piraté", target: 1, saved: 0 })).rejects.toThrow();
    await expect(deleteGoal(bob, aliceGoal)).rejects.toThrow();

    // Alice's data is unchanged.
    expect(await getTransaction(alice, aliceTransaction)).toMatchObject({ amountMillimes: 5_000 });
    expect(await getCategory(alice, aliceCategory)).toMatchObject({ name: "Courses" });
    expect(await getGoal(alice, aliceGoal)).toMatchObject({ name: "Vélo" });
  });

  it("refuses a transaction that points to another user's category", async () => {
    await expect(createTransaction(bob, txInput(aliceCategory))).rejects.toThrow("Catégorie introuvable.");
  });

  it("refuses to attach or remove a receipt on another user's transaction", async () => {
    const file = new File([new Uint8Array([1, 2, 3])], "recu.png", { type: "image/png" });
    await expect(attachReceipt(bob, aliceTransaction, file)).rejects.toThrow("Transaction introuvable.");
    await expect(removeReceipt(bob, aliceTransaction)).rejects.toThrow("Transaction introuvable.");
  });
});

describe("search, filters and pagination", () => {
  it("filters by text and pages the results", async () => {
    for (let i = 0; i < 12; i++) {
      await createTransaction(alice, { ...txInput(aliceCategory), merchant: i % 2 ? "Monoprix" : "Aziza" });
    }
    const page2 = await listTransactions(alice, { page: 2, pageSize: 5, q: "mono" });
    expect(page2.total).toBe(6);
    expect(page2.pageCount).toBe(2);
    expect(page2.items).toHaveLength(1);
    expect(page2.items.every((t) => t.merchant === "Monoprix")).toBe(true);
  });
});
