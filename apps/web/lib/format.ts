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

/**
 * Today's date in Tunisia, as "2026-12-08". `new Date().toISOString()` gives the UTC day,
 * which is still yesterday between 00:00 and 01:00 in Tunis (UTC+1). The fixed time zone also
 * gives the same value on the server and in the browser (no hydration mismatch).
 */
export function todayInTunis() {
  // The en-CA locale formats dates as YYYY-MM-DD.
  return new Intl.DateTimeFormat("en-CA", { timeZone: "Africa/Tunis" }).format(new Date());
}
