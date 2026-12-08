import { z } from "zod";
import { parseTnd } from "./money";

// One set of schemas, used by the forms (client) AND the Server Actions / API routes (server).

export const transactionKind = z.enum(["EXPENSE", "INCOME"], "Type invalide (EXPENSE ou INCOME).");

const id = z.string().min(1);

// HTML forms send "" for an empty field: treat it as "not given".
const emptyToUndefined = (v: unknown) => (v === "" ? undefined : v);

const isoDate = z.iso.date("Date invalide (AAAA-MM-JJ)."); // "2026-11-26"
const optionalDate = z.preprocess(emptyToUndefined, isoDate.optional());
const optionalText = (max: number) =>
  z.preprocess(emptyToUndefined, z.string().trim().max(max, `${max} caractères maximum.`).optional());

/**
 * An amount typed in dinars ("12,5", "12.500", "12") turned into an integer number of millimes.
 * Forms and the REST API both send text, so the same rule applies everywhere.
 */
const tndAmount = z.string("Montant requis.").transform((value, ctx) => {
  try {
    return parseTnd(value);
  } catch {
    ctx.addIssue({ code: "custom", message: "Montant invalide (ex. 12,500)." });
    return z.NEVER;
  }
});
const positiveTnd = tndAmount.refine((m) => m > 0, "Le montant doit être supérieur à 0.");

export const transactionInput = z.object({
  kind: transactionKind,
  amount: positiveTnd,
  occurredOn: isoDate,
  categoryId: z.string("Choisissez une catégorie.").min(1, "Choisissez une catégorie."),
  merchant: optionalText(120),
  note: optionalText(500),
});

export const categoryInput = z.object({
  name: z.string("Nom requis.").trim().min(1, "Nom requis.").max(40, "40 caractères maximum."),
  color: z.string("Couleur requise.").regex(/^#[0-9a-fA-F]{6}$/, "Couleur invalide (ex. #1f4e79)."),
  kind: transactionKind.default("EXPENSE"),
});

export const goalInput = z.object({
  name: z.string("Nom requis.").trim().min(1, "Nom requis.").max(80, "80 caractères maximum."),
  target: positiveTnd,
  saved: z.preprocess((v) => (v === "" || v === undefined ? "0" : v), tndAmount),
  deadline: optionalDate,
});

export const pageQuery = z.object({
  page: z.coerce.number().int().min(1).catch(1),
  pageSize: z.coerce.number().int().min(1).max(100).catch(10),
});

// Read from the URL (?q=...&kind=...), so bad values fall back to "no filter" instead of failing.
export const transactionFilter = pageQuery.extend({
  q: optionalText(100).catch(undefined),
  categoryId: z.preprocess(emptyToUndefined, id.optional()).catch(undefined),
  kind: z.preprocess(emptyToUndefined, transactionKind.optional()).catch(undefined),
  from: optionalDate.catch(undefined),
  to: optionalDate.catch(undefined),
});

export type TransactionInput = z.infer<typeof transactionInput>;
export type CategoryInput = z.infer<typeof categoryInput>;
export type GoalInput = z.infer<typeof goalInput>;
export type PageQuery = z.infer<typeof pageQuery>;
export type TransactionFilter = z.infer<typeof transactionFilter>;

export const signUpInput = z.object({
  name: z.string().trim().min(2, "Le nom doit contenir au moins 2 caractères.").max(60),
  email: z.email("Adresse e-mail invalide."),
  password: z.string().min(8, "Le mot de passe doit contenir au moins 8 caractères.").max(128),
});

export const signInInput = z.object({
  email: z.email("Adresse e-mail invalide."),
  password: z.string().min(1, "Mot de passe requis."),
});

export const toggleBanInput = z.object({
  userId: id,
  banned: z.enum(["true", "false"]).transform((v) => v === "true"),
});

export type SignUpInput = z.infer<typeof signUpInput>;
export type SignInInput = z.infer<typeof signInInput>;
export type ToggleBanInput = z.infer<typeof toggleBanInput>;

// --- Receipts ----------------------------------------------------------------

export const RECEIPT_MAX_BYTES = 5 * 1024 * 1024;
export const RECEIPT_MIME_TYPES = ["image/jpeg", "image/png", "image/webp", "application/pdf"];

/** The uploaded file (checked in the browser and again on the server). SVG is refused: it can contain scripts. */
export const receiptInput = z.object({
  transactionId: z.string().min(1),
  file: z
    .file("Choisissez un fichier.")
    .min(1, "Choisissez un fichier.")
    .max(RECEIPT_MAX_BYTES, "5 Mo maximum.")
    .mime(RECEIPT_MIME_TYPES, "Format accepté : JPEG, PNG, WebP ou PDF."),
});
