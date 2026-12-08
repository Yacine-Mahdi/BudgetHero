"use client";

import { useActionState, useState } from "react";
import { z } from "zod";
import { type ActionState, initialState } from "@/lib/action-state";

/**
 * Client-side validation in front of a Server Action: the same Zod schema runs in the browser
 * (instant errors, no request) and again on the server (the real check).
 */
export function useValidatedAction(
  schema: z.ZodType,
  action: (state: ActionState, formData: FormData) => Promise<ActionState>,
) {
  const [serverState, formAction, pending] = useActionState(action, initialState);
  const [clientErrors, setClientErrors] = useState<ActionState["fieldErrors"]>();

  function onSubmit(event: React.FormEvent<HTMLFormElement>) {
    const parsed = schema.safeParse(Object.fromEntries(new FormData(event.currentTarget)));
    if (!parsed.success) {
      event.preventDefault(); // the Server Action is not called
      setClientErrors(z.flattenError(parsed.error).fieldErrors);
    } else {
      setClientErrors(undefined);
    }
  }

  const fieldErrors = clientErrors ?? serverState.fieldErrors ?? {};
  return { formAction, pending, onSubmit, fieldErrors, error: serverState.error };
}
