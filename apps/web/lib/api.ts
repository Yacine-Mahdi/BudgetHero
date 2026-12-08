import "server-only";
import { NextResponse } from "next/server";
import { z } from "zod";
import { auth } from "@/lib/auth";
import { toIsoDate } from "@/lib/format";
import { UserError } from "@/lib/services/errors";

/** The user of an API request (session cookie or Bearer token), or null. */
export async function getApiUser(request: Request) {
  const session = await auth.api.getSession({ headers: request.headers });
  if (!session || session.user.banned) return null;
  return session.user;
}

export function unauthorized() {
  return NextResponse.json({ error: "Authentification requise." }, { status: 401 });
}

export function notFound() {
  return NextResponse.json({ error: "Ressource introuvable." }, { status: 404 });
}

/** Maps an error to a JSON response. Unknown errors are logged and never sent to the client. */
export function apiError(error: unknown) {
  if (error instanceof z.ZodError) {
    return NextResponse.json(
      { error: "Données invalides.", fields: z.flattenError(error).fieldErrors },
      { status: 400 },
    );
  }
  if (error instanceof SyntaxError) {
    return NextResponse.json({ error: "Corps JSON invalide." }, { status: 400 });
  }
  if (error instanceof UserError) {
    return NextResponse.json({ error: error.message }, { status: error.status });
  }
  console.error(error);
  return NextResponse.json({ error: "Erreur interne." }, { status: 500 });
}

// --- What the API returns: DATE columns as "YYYY-MM-DD", amounts as integer millimes. ---

type TransactionRow = {
  id: string;
  kind: "INCOME" | "EXPENSE";
  amountMillimes: number;
  occurredOn: Date;
  categoryId: string;
  merchant: string | null;
  note: string | null;
};

export function transactionDto(t: TransactionRow) {
  return {
    id: t.id,
    kind: t.kind,
    amountMillimes: t.amountMillimes,
    occurredOn: toIsoDate(t.occurredOn),
    categoryId: t.categoryId,
    merchant: t.merchant,
    note: t.note,
  };
}

type GoalRow = { id: string; name: string; targetMillimes: number; savedMillimes: number; deadline: Date | null };

export function goalDto(g: GoalRow) {
  return {
    id: g.id,
    name: g.name,
    targetMillimes: g.targetMillimes,
    savedMillimes: g.savedMillimes,
    deadline: g.deadline ? toIsoDate(g.deadline) : null,
  };
}

export function categoryDto(c: { id: string; name: string; color: string; kind: "INCOME" | "EXPENSE" }) {
  return { id: c.id, name: c.name, color: c.color, kind: c.kind };
}
