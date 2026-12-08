import { NextResponse } from "next/server";
import { transactionInput } from "@budgethero/validation";
import { apiError, getApiUser, notFound, transactionDto, unauthorized } from "@/lib/api";
import { deleteTransaction, getTransaction, updateTransaction } from "@/lib/services/transactions";

type Context = { params: Promise<{ id: string }> };

export async function GET(request: Request, { params }: Context) {
  const user = await getApiUser(request);
  if (!user) return unauthorized();
  const transaction = await getTransaction(user.id, (await params).id);
  return transaction ? NextResponse.json(transactionDto(transaction)) : notFound();
}

export async function PUT(request: Request, { params }: Context) {
  const user = await getApiUser(request);
  if (!user) return unauthorized();
  try {
    const { id } = await params;
    await updateTransaction(user.id, id, transactionInput.parse(await request.json()));
    return NextResponse.json(transactionDto((await getTransaction(user.id, id))!));
  } catch (error) {
    return apiError(error);
  }
}

export async function DELETE(request: Request, { params }: Context) {
  const user = await getApiUser(request);
  if (!user) return unauthorized();
  try {
    await deleteTransaction(user.id, (await params).id);
    return new NextResponse(null, { status: 204 });
  } catch (error) {
    return apiError(error);
  }
}
