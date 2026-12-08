import { cloneElement, isValidElement } from "react";
import { Label } from "@/components/ui/label";

/**
 * A label, the input (children) and its first error message.
 * When there is an error, the input gets aria-invalid (red border) and aria-describedby
 * (a screen reader reads the message when the input gets focus). WCAG 1.3.1 and 3.3.1.
 */
export function Field({
  id,
  label,
  errors,
  children,
}: {
  id: string;
  label: string;
  errors?: string[];
  children: React.ReactElement<React.AriaAttributes>;
}) {
  const error = errors?.[0];
  const errorId = `${id}-error`;
  const control =
    error && isValidElement(children)
      ? cloneElement(children, { "aria-invalid": true, "aria-describedby": errorId })
      : children;

  return (
    <div className="space-y-2">
      <Label htmlFor={id}>{label}</Label>
      {control}
      {error && (
        <p id={errorId} className="text-sm text-destructive">
          {error}
        </p>
      )}
    </div>
  );
}

/** Native <select> with the same look as the shadcn Input (simpler than a custom select). */
export const selectClassName =
  "h-9 w-full rounded-md border border-input bg-transparent px-3 py-1 text-sm shadow-xs outline-none focus-visible:border-ring focus-visible:ring-[3px] focus-visible:ring-ring/50 aria-invalid:border-destructive aria-invalid:ring-destructive/20";
