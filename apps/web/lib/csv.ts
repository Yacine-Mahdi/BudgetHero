/**
 * Minimal CSV writer for spreadsheet users (Excel in French uses ";" as separator).
 * No dependency: the rules fit in a few lines and are easy to explain.
 */

// A cell starting with one of these can be run as a formula by Excel/LibreOffice (CSV injection).
const FORMULA_START = /^[=+\-@\t\r]/;

export function csvCell(value: string | number | null | undefined): string {
  let text = value == null ? "" : String(value);
  if (FORMULA_START.test(text)) text = `'${text}`; // a leading quote makes it plain text
  // Quote the cell if it contains the separator, a quote or a line break; double inner quotes.
  if (/[";\n\r]/.test(text)) text = `"${text.replace(/"/g, '""')}"`;
  return text;
}

/** Rows to CSV text, with a UTF-8 BOM so Excel shows accents (é, è) correctly. */
export function toCsv(header: string[], rows: (string | number | null | undefined)[][]): string {
  const lines = [header, ...rows].map((row) => row.map(csvCell).join(";"));
  return "﻿" + lines.join("\r\n") + "\r\n";
}
