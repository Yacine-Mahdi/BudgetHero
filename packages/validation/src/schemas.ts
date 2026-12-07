import { z } from "zod";
import { MAX_MILLIMES } from "./money";

// One set of schemas, used by the forms (client) AND the Server Actions / API routes (server).

export const transactionKind = z.enum(["EXPENSE", "INCOME"]);

const millimes = z.number().int().positive().max(MAX_MILLIMES);
const isoDate = z.iso.date(); // "2026-11-26"
const id = z.string().min(1);

export const transactionInput = z.object({
  kind: transactionKind,
  amountMillimes: millimes,
  occurredOn: isoDate,
  categoryId: id,
  merchant: z.string().trim().max(120).optional(),
  note: z.string().trim().max(500).optional(),
  receiptId: id.optional(),
});

export const categoryInput = z.object({
  name: z.string().trim().min(1).max(40),
  color: z.string().regex(/^#[0-9a-fA-F]{6}$/, "Expected a hex color like #1f4e79"),
  kind: transactionKind.default("EXPENSE"),
});

export const goalInput = z.object({
  name: z.string().trim().min(1).max(80),
  targetMillimes: millimes,
  deadline: isoDate.optional(),
});

export const pageQuery = z.object({
  page: z.coerce.number().int().min(1).default(1),
  pageSize: z.coerce.number().int().min(1).max(100).default(20),
});

export const transactionFilter = pageQuery.extend({
  q: z.string().trim().max(100).optional(),
  categoryId: id.optional(),
  kind: transactionKind.optional(),
  from: isoDate.optional(),
  to: isoDate.optional(),
});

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

export type TransactionInput = z.infer<typeof transactionInput>;
export type CategoryInput = z.infer<typeof categoryInput>;
export type GoalInput = z.infer<typeof goalInput>;
export type PageQuery = z.infer<typeof pageQuery>;
export type TransactionFilter = z.infer<typeof transactionFilter>;
export type SignUpInput = z.infer<typeof signUpInput>;
export type SignInInput = z.infer<typeof signInInput>;
export type ToggleBanInput = z.infer<typeof toggleBanInput>;
