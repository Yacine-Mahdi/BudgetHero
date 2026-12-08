"use client";

import { categoryInput } from "@budgethero/validation";
import { Field, selectClassName } from "@/components/forms/field";
import { FormError } from "@/components/forms/form-error";
import { useValidatedAction } from "@/components/forms/use-validated-action";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import type { ActionState } from "@/lib/action-state";

type Props = {
  action: (state: ActionState, formData: FormData) => Promise<ActionState>;
  category?: { id: string; name: string; color: string; kind: "EXPENSE" | "INCOME" };
};

export function CategoryForm({ action, category }: Props) {
  const { formAction, pending, onSubmit, fieldErrors, error } = useValidatedAction(categoryInput, action);

  return (
    <form action={formAction} onSubmit={onSubmit} noValidate className="grid gap-4 sm:grid-cols-[1fr_auto_auto_auto] sm:items-start">
      {category && <input type="hidden" name="id" value={category.id} />}
      <Field id="name" label="Nom" errors={fieldErrors.name}>
        <Input id="name" name="name" defaultValue={category?.name} maxLength={40} required />
      </Field>
      <Field id="kind" label="Type" errors={fieldErrors.kind}>
        <select id="kind" name="kind" defaultValue={category?.kind ?? "EXPENSE"} className={selectClassName}>
          <option value="EXPENSE">Dépense</option>
          <option value="INCOME">Revenu</option>
        </select>
      </Field>
      <Field id="color" label="Couleur" errors={fieldErrors.color}>
        <Input id="color" name="color" type="color" defaultValue={category?.color ?? "#64748b"} className="w-16 p-1" />
      </Field>
      <div className="sm:pt-6">
        <Button type="submit" disabled={pending} className="w-full">
          {category ? "Enregistrer" : "Ajouter"}
        </Button>
      </div>
      <div className="sm:col-span-4">
        <FormError message={error} />
      </div>
    </form>
  );
}
