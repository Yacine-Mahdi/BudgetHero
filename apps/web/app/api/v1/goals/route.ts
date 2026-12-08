import { NextResponse } from "next/server";
import { goalInput } from "@budgethero/validation";
import { apiError, getApiUser, goalDto, unauthorized } from "@/lib/api";
import { createGoal, listGoals } from "@/lib/services/goals";

/** GET /api/v1/goals */
export async function GET(request: Request) {
  const user = await getApiUser(request);
  if (!user) return unauthorized();
  const goals = await listGoals(user.id);
  return NextResponse.json(goals.map(goalDto));
}

/** POST /api/v1/goals  body: { name, target: "1500", saved: "250", deadline? } */
export async function POST(request: Request) {
  const user = await getApiUser(request);
  if (!user) return unauthorized();
  try {
    const input = goalInput.parse(await request.json());
    const created = await createGoal(user.id, input);
    return NextResponse.json(goalDto(created), { status: 201 });
  } catch (error) {
    return apiError(error);
  }
}
