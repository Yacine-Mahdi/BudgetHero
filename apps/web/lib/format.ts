import { MILLIMES_PER_TND } from "@budgethero/validation";

/** A DATE column comes back as UTC midnight: format it in UTC so the day never shifts. */
export function formatDate(date: Date) {
  return new Intl.DateTimeFormat("fr-TN", { dateStyle: "medium", timeZone: "UTC" }).format(date);
}

/** Date -> "2026-12-01", the value an <input type="date"> expects. */
export function toIsoDate(date: Date) {
  return date.toISOString().slice(0, 10);
}

/** 12500 -> "12.500", the text put back into an amount input (parseTnd reads it again). */
export function millimesToInput(millimes: number) {
  // Integer maths only: no floating point for money.
  const dinars = Math.floor(millimes / MILLIMES_PER_TND);
  const rest = String(millimes % MILLIMES_PER_TND).padStart(3, "0");
  return `${dinars}.${rest}`;
}
