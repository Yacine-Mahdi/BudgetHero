import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { GoalForm } from "@/components/goals/goal-form";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { millimesToInput, toIsoDate } from "@/lib/format";
import { getGoal } from "@/lib/services/goals";
import { requireUser } from "@/lib/session";
import { updateGoalAction } from "../actions";

export const metadata: Metadata = { title: "Modifier l'objectif" };

export default async function EditGoalPage({ params }: { params: Promise<{ id: string }> }) {
  const user = await requireUser();
  const { id } = await params;
  // A missing id and another user's id both return null: both give 404.
  const goal = await getGoal(user.id, id);
  if (!goal) notFound();

  return (
    <div className="mx-auto max-w-2xl space-y-6">
      <Card>
        <CardHeader>
          <CardTitle>
            <h1>{"Modifier l'objectif"}</h1>
          </CardTitle>
        </CardHeader>
        <CardContent>
          <GoalForm
            action={updateGoalAction}
            goal={{
              id: goal.id,
              name: goal.name,
              target: millimesToInput(goal.targetMillimes),
              saved: millimesToInput(goal.savedMillimes),
              deadline: goal.deadline ? toIsoDate(goal.deadline) : "",
            }}
          />
        </CardContent>
      </Card>
    </div>
  );
}
