"use client";

import { Button } from "@/components/ui/button";

/**
 * Shown when a page throws (for example the database is down). Must be a Client Component.
 * The technical details stay in the server logs; the user only sees a French message.
 */
export default function Error({ reset }: { error: Error & { digest?: string }; reset: () => void }) {
  return (
    <main className="mx-auto flex min-h-[60vh] max-w-md flex-col items-center justify-center gap-4 px-4 text-center">
      <h1 className="text-2xl font-semibold">Une erreur est survenue</h1>
      <p className="text-muted-foreground">Réessayez dans un instant.</p>
      <Button onClick={reset}>Réessayer</Button>
    </main>
  );
}
