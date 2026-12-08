// packages/validation/src/schemas.test.ts
import { describe, expect, it } from "vitest";
import { goalInput, transactionFilter, transactionInput } from "./schemas";

describe("transactionInput", () => {
  const valid = { kind: "EXPENSE", amount: "12,5", occurredOn: "2026-12-01", categoryId: "c1", merchant: "" };

  it("turns the typed amount into millimes and empty fields into undefined", () => {
    const parsed = transactionInput.parse(valid);
    expect(parsed.amount).toBe(12_500);
    expect(parsed.merchant).toBeUndefined();
  });

  it("rejects a zero or malformed amount and a missing category", () => {
    expect(transactionInput.safeParse({ ...valid, amount: "0" }).success).toBe(false);
    expect(transactionInput.safeParse({ ...valid, amount: "12 TND" }).success).toBe(false);
    expect(transactionInput.safeParse({ ...valid, categoryId: "" }).success).toBe(false);
  });
});

describe("goalInput", () => {
  it("defaults the saved amount to 0", () => {
    const parsed = goalInput.parse({ name: "Ordinateur", target: "1500", saved: "" });
    expect(parsed).toMatchObject({ target: 1_500_000, saved: 0 });
  });
});

describe("transactionFilter", () => {
  it("ignores bad URL values instead of failing", () => {
    expect(transactionFilter.parse({ page: "-3", kind: "OOPS", from: "hier" })).toEqual({
      page: 1,
      pageSize: 10,
      q: undefined,
      categoryId: undefined,
      kind: undefined,
      from: undefined,
      to: undefined,
    });
  });
});
