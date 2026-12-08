import { NextResponse } from "next/server";
import { apiError, categoryDto, getApiUser, unauthorized } from "@/lib/api";
import { createCategory, listCategories } from "@/lib/services/categories";
import { categoryInput } from "@budgethero/validation";

/** GET /api/v1/categories */
export async function GET(request: Request) {
  const user = await getApiUser(request);
  if (!user) return unauthorized();
  const categories = await listCategories(user.id);
  return NextResponse.json(categories.map(categoryDto));
}

/** POST /api/v1/categories  body: { name, color, kind } */
export async function POST(request: Request) {
  const user = await getApiUser(request);
  if (!user) return unauthorized();
  try {
    const input = categoryInput.parse(await request.json());
    const created = await createCategory(user.id, input);
    return NextResponse.json(categoryDto(created), { status: 201 });
  } catch (error) {
    return apiError(error);
  }
}
