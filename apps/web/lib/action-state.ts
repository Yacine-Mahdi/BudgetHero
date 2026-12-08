import { z } from "zod";
import { UserError } from "@/lib/services/errors";

/** What a form's Server Action returns to the page (useActionState). */
export type ActionState = {
  error?: string;
  message?: string; // success text to show, e.g. after an integrity check
  fieldErrors?: Record<string, string[] | undefined>;
};

export const initialState: ActionState = {};

/** Turns a thrown error into something safe to show. Unknown errors are logged, never shown. */
export function toActionState(error: unknown): ActionState {
  if (error instanceof z.ZodError) {
    return { fieldErrors: z.flattenError(error).fieldErrors };
  }
  if (error instanceof UserError) {
    return { error: error.message };
  }
  console.error(error);
  return { error: "Une erreur inattendue est survenue." };
}
