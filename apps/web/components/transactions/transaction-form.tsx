"use client";

import { useState } from "react";
import { transactionInput } from "@budgethero/validation";
import { Field, selectClassName } from "@/components/forms/field";
import { FormError } from "@/components/forms/form-error";
import { useValidatedAction } from "@/components/forms/use-validated-action";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import type { ActionState } from "@/lib/action-state";
import { todayInTunis } from "@/lib/format";

type Kind = "EXPENSE" | "INCOME";

type Props = {
  action: (state: ActionState, formData: FormData) => Promise<ActionState>;
  categories: { id: string; name: string; kind: Kind }[];
  transaction?: {
    id: string;
    kind: Kind;
    amount: string;
    occurredOn: string;
    categoryId: string;
    merchant: string;
    note: string;
  };
};

export function TransactionForm({ action, categories, transaction }: Props) {
  const { formAction, pending, onSubmit, fieldErrors, error } = useValidatedAction(transactionInput, action);
  const [kind, setKind] = useState<Kind>(transaction?.kind ?? "EXPENSE");
  // A category belongs to one kind: show only the ones that can hold this transaction.
  const visible = categories.filter((c) => c.kind === kind);

  return (
    <form action={formAction} onSubmit={onSubmit} noValidate className="grid gap-4 sm:grid-cols-2">
      {transaction && <input type="hidden" name="id" value={transaction.id} />}

      <Field id="kind" label="Type" errors={fieldErrors.kind}>
        <select
          id="kind"
          name="kind"
          value={kind}
          onChange={(event) => setKind(event.target.value as Kind)}
          className={selectClassName}
        >
          <option value="EXPENSE">Dépense</option>
          <option value="INCOME">Revenu</option>
        </select>
      </Field>

      <Field id="amount" label="Montant (TND)" errors={fieldErrors.amount}>
        <Input
          id="amount"
          name="amount"
          inputMode="decimal"
          placeholder="12,500"
          defaultValue={transaction?.amount}
        />
      </Field>

      <Field id="occurredOn" label="Date" errors={fieldErrors.occurredOn}>
        <Input
          id="occurredOn"
          name="occurredOn"
          type="date"
          defaultValue={transaction?.occurredOn ?? todayInTunis()}
        />
      </Field>

      <Field id="categoryId" label="Catégorie" errors={fieldErrors.categoryId}>
        <select
          id="categoryId"
          name="categoryId"
          key={kind}
          defaultValue={transaction?.categoryId}
          className={selectClassName}
        >
          <option value="">Choisir…</option>
          {visible.map((category) => (
            <option key={category.id} value={category.id}>
              {category.name}
            </option>
          ))}
        </select>
      </Field>

      <Field id="merchant" label="Commerçant (facultatif)" errors={fieldErrors.merchant}>
        <Input id="merchant" name="merchant" defaultValue={transaction?.merchant} maxLength={120} />
      </Field>

      <Field id="note" label="Note (facultatif)" errors={fieldErrors.note}>
        <Input id="note" name="note" defaultValue={transaction?.note} maxLength={500} />
      </Field>

      <div className="flex sm:col-span-2">
        <Button type="submit" disabled={pending}>
          {transaction ? "Enregistrer" : "Ajouter la transaction"}
        </Button>
      </div>
      <div className="sm:col-span-2">
        <FormError message={error} />
      </div>
    </form>
  );
}
