"use client";

import { goalInput } from "@budgethero/validation";
import { Field } from "@/components/forms/field";
import { FormError } from "@/components/forms/form-error";
import { useValidatedAction } from "@/components/forms/use-validated-action";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import type { ActionState } from "@/lib/action-state";

type Props = {
  action: (state: ActionState, formData: FormData) => Promise<ActionState>;
  goal?: { id: string; name: string; target: string; saved: string; deadline: string };
};

export function GoalForm({ action, goal }: Props) {
  const { formAction, pending, onSubmit, fieldErrors, error } = useValidatedAction(goalInput, action);

  return (
    <form action={formAction} onSubmit={onSubmit} noValidate className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
      {goal && <input type="hidden" name="id" value={goal.id} />}

      <Field id="name" label="Nom" errors={fieldErrors.name}>
        <Input id="name" name="name" placeholder="Nouvel ordinateur" defaultValue={goal?.name} maxLength={80} />
      </Field>

      <Field id="target" label="Montant cible (TND)" errors={fieldErrors.target}>
        <Input id="target" name="target" inputMode="decimal" defaultValue={goal?.target} />
      </Field>

      <Field id="saved" label="Déjà épargné (TND)" errors={fieldErrors.saved}>
        <Input id="saved" name="saved" inputMode="decimal" placeholder="0" defaultValue={goal?.saved} />
      </Field>

      <Field id="deadline" label="Échéance (facultatif)" errors={fieldErrors.deadline}>
        <Input id="deadline" name="deadline" type="date" defaultValue={goal?.deadline} />
      </Field>

      <div className="flex sm:col-span-2 lg:col-span-4">
        <Button type="submit" disabled={pending}>
          {goal ? "Enregistrer" : "Ajouter"}
        </Button>
      </div>
      <div className="sm:col-span-2 lg:col-span-4">
        <FormError message={error} />
      </div>
    </form>
  );
}
