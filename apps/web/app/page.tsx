import Link from "next/link";
import { redirect } from "next/navigation";
import { getCurrentUser } from "@/lib/session";
import { Button } from "@/components/ui/button";

export default async function Home() {
  const user = await getCurrentUser();
  if (user) redirect("/tableau-de-bord");

  return (
    <main className="mx-auto flex min-h-screen max-w-xl flex-col items-center justify-center gap-4 px-4 text-center">
      <h1 className="text-3xl font-semibold tracking-tight">BudgetHero</h1>
      <p className="text-muted-foreground">
        Suivez vos dépenses en dinars tunisiens, fixez des objectifs d{"'"}épargne et gardez le
        contrôle de votre budget.
      </p>
      <div className="flex flex-wrap justify-center gap-3">
        <Button asChild>
          <Link href="/inscription">Créer un compte</Link>
        </Button>
        <Button variant="outline" asChild>
          <Link href="/connexion">Se connecter</Link>
        </Button>
      </div>
      <Link
        href="/api-docs"
        className="text-sm text-muted-foreground underline underline-offset-4"
      >
        Documentation de l&apos;API REST
      </Link>
    </main>
  );
}
