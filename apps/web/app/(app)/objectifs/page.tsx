import type { Metadata } from "next";
import Link from "next/link";
import { formatTnd } from "@budgethero/validation";
import { DeleteForm } from "@/components/forms/delete-form";
import { GoalForm } from "@/components/goals/goal-form";
import { Button } from "@/components/ui/button";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { formatDate } from "@/lib/format";
import { goalProgress, listGoals } from "@/lib/services/goals";
import { requireUser } from "@/lib/session";
import { createGoalAction, deleteGoalAction } from "./actions";

export const metadata: Metadata = { title: "Objectifs" };

export default async function GoalsPage() {
  const user = await requireUser();
  const goals = await listGoals(user.id);

  return (
    <div className="space-y-6">
      <h1 className="text-2xl font-semibold">Objectifs</h1>

      <Card>
        <CardHeader>
          <CardTitle>Nouvel objectif</CardTitle>
        </CardHeader>
        <CardContent>
          <GoalForm action={createGoalAction} />
        </CardContent>
      </Card>

      {goals.length === 0 ? (
        <p className="text-muted-foreground">Aucun objectif pour le moment.</p>
      ) : (
        <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
          {goals.map((goal) => {
            const progress = goalProgress(goal);
            return (
              <Card key={goal.id}>
                <CardHeader>
                  <CardTitle>{goal.name}</CardTitle>
                </CardHeader>
                <CardContent className="space-y-3">
                  {goal.deadline && (
                    <p className="text-sm text-muted-foreground">Échéance : {formatDate(goal.deadline)}</p>
                  )}
                  <p className="text-sm">
                    {formatTnd(goal.savedMillimes)} sur {formatTnd(goal.targetMillimes)}
                  </p>
                  <div
                    role="progressbar"
                    aria-valuenow={progress}
                    aria-valuemin={0}
                    aria-valuemax={100}
                    aria-label={`Progression de ${goal.name}`}
                    className="h-2 rounded-full bg-muted"
                  >
                    <div className="h-2 rounded-full bg-primary" style={{ width: `${progress}%` }} />
                  </div>
                  <p className="text-sm text-muted-foreground">
                    {progress} %{progress === 100 ? " · atteint !" : ""}
                  </p>
                  <div className="flex flex-wrap items-center gap-1">
                    <Button asChild variant="ghost" size="sm">
                      <Link href={`/objectifs/${goal.id}`}>Modifier</Link>
                    </Button>
                    <DeleteForm
                      id={goal.id}
                      action={deleteGoalAction}
                      confirmText={`Supprimer l'objectif « ${goal.name} » ?`}
                    />
                  </div>
                </CardContent>
              </Card>
            );
          })}
        </div>
      )}
    </div>
  );
}
