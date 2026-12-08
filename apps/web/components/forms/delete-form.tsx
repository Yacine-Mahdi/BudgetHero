"use client";

import { useActionState } from "react";
import { Button } from "@/components/ui/button";
import { type ActionState, initialState } from "@/lib/action-state";

/** A one-button form that deletes a row after a confirmation, and shows the error if it fails. */
export function DeleteForm({
  id,
  action,
  confirmText,
}: {
  id: string;
  action: (state: ActionState, formData: FormData) => Promise<ActionState>;
  confirmText: string;
}) {
  const [state, formAction, pending] = useActionState(action, initialState);

  return (
    <form action={formAction} className="inline-flex flex-col items-end">
      <input type="hidden" name="id" value={id} />
      <Button
        type="submit"
        variant="ghost"
        size="sm"
        className="text-destructive"
        disabled={pending}
        onClick={(event) => {
          if (!window.confirm(confirmText)) event.preventDefault();
        }}
      >
        Supprimer
      </Button>
      {state.error && <p className="max-w-56 text-right text-xs text-destructive">{state.error}</p>}
    </form>
  );
}
