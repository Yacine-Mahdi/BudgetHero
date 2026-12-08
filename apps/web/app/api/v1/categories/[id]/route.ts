import { NextResponse } from "next/server";
import { categoryInput } from "@budgethero/validation";
import { apiError, categoryDto, getApiUser, notFound, unauthorized } from "@/lib/api";
import { deleteCategory, getCategory, updateCategory } from "@/lib/services/categories";

type Context = { params: Promise<{ id: string }> };

export async function GET(request: Request, { params }: Context) {
  const user = await getApiUser(request);
  if (!user) return unauthorized();
  const category = await getCategory(user.id, (await params).id);
  return category ? NextResponse.json(categoryDto(category)) : notFound();
}

export async function PUT(request: Request, { params }: Context) {
  const user = await getApiUser(request);
  if (!user) return unauthorized();
  try {
    const { id } = await params;
    await updateCategory(user.id, id, categoryInput.parse(await request.json()));
    return NextResponse.json(categoryDto((await getCategory(user.id, id))!));
  } catch (error) {
    return apiError(error);
  }
}

export async function DELETE(request: Request, { params }: Context) {
  const user = await getApiUser(request);
  if (!user) return unauthorized();
  try {
    await deleteCategory(user.id, (await params).id);
    return new NextResponse(null, { status: 204 });
  } catch (error) {
    return apiError(error);
  }
}
