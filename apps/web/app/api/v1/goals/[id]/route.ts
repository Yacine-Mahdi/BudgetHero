import { NextResponse } from "next/server";
import { goalInput } from "@budgethero/validation";
import { apiError, getApiUser, goalDto, notFound, unauthorized } from "@/lib/api";
import { deleteGoal, getGoal, updateGoal } from "@/lib/services/goals";

type Context = { params: Promise<{ id: string }> };

export async function GET(request: Request, { params }: Context) {
  const user = await getApiUser(request);
  if (!user) return unauthorized();
  const goal = await getGoal(user.id, (await params).id);
  return goal ? NextResponse.json(goalDto(goal)) : notFound();
}

export async function PUT(request: Request, { params }: Context) {
  const user = await getApiUser(request);
  if (!user) return unauthorized();
  try {
    const { id } = await params;
    await updateGoal(user.id, id, goalInput.parse(await request.json()));
    return NextResponse.json(goalDto((await getGoal(user.id, id))!));
  } catch (error) {
    return apiError(error);
  }
}

export async function DELETE(request: Request, { params }: Context) {
  const user = await getApiUser(request);
  if (!user) return unauthorized();
  try {
    await deleteGoal(user.id, (await params).id);
    return new NextResponse(null, { status: 204 });
  } catch (error) {
    return apiError(error);
  }
}
