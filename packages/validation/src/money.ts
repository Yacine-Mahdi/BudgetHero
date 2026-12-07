/**
 * Money helpers. The dinar has 3 decimals, so money is ALWAYS an integer number of
 * millimes (1 TND = 1000 millimes). Never store or add floating-point amounts.
 */

export const MILLIMES_PER_TND = 1000;

/** Postgres INTEGER upper bound (the column type used for amounts). */
export const MAX_MILLIMES = 2_147_483_647;

/** "12.5" | "12,500" | "12" -> 12500. Throws RangeError on anything else. */
export function parseTnd(input: string): number {
  const s = input.trim().replace(/\s/g, "").replace(",", ".");
  const m = /^(\d+)(?:\.(\d{1,3}))?$/.exec(s);
  if (!m) {
    throw new RangeError(`Invalid TND amount: "${input}"`);
  }
  const dinars = Number(m[1]);
  const millimes = Number((m[2] ?? "").padEnd(3, "0"));
  const total = dinars * MILLIMES_PER_TND + millimes;
  if (!Number.isSafeInteger(total) || total > MAX_MILLIMES) {
    throw new RangeError(`TND amount out of range: "${input}"`);
  }
  return total;
}

/** 12500 -> "12,500 TND" (locale-dependent; for display only). */
export function formatTnd(millimes: number, locale = "fr-TN"): string {
  return new Intl.NumberFormat(locale, {
    style: "currency",
    currency: "TND",
    minimumFractionDigits: 3,
    maximumFractionDigits: 3,
  }).format(millimes / MILLIMES_PER_TND);
}
