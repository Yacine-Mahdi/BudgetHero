import { NextResponse } from "next/server";
import { transactionFilter, transactionInput } from "@budgethero/validation";
import { apiError, getApiUser, transactionDto, unauthorized } from "@/lib/api";
import { createTransaction, listTransactions } from "@/lib/services/transactions";

/** GET /api/v1/transactions?q=&kind=&categoryId=&from=&to=&page=&pageSize= */
export async function GET(request: Request) {
  const user = await getApiUser(request);
  if (!user) return unauthorized();
  const params = Object.fromEntries(new URL(request.url).searchParams);
  const result = await listTransactions(user.id, transactionFilter.parse(params));
  return NextResponse.json({ ...result, items: result.items.map(transactionDto) });
}

/** POST /api/v1/transactions  body: { kind, amount: "12.500", occurredOn, categoryId, merchant?, note? } */
export async function POST(request: Request) {
  const user = await getApiUser(request);
  if (!user) return unauthorized();
  try {
    const input = transactionInput.parse(await request.json());
    const created = await createTransaction(user.id, input);
    return NextResponse.json(transactionDto(created), { status: 201 });
  } catch (error) {
    return apiError(error);
  }
}
