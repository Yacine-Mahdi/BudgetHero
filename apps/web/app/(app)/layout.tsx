import Link from "next/link";
import { requireUser } from "@/lib/session";
import { SignOutButton } from "@/components/auth/sign-out-button";

export default async function AppLayout({ children }: { children: React.ReactNode }) {
  const user = await requireUser();

  return (
    <div className="min-h-screen bg-muted/40">
      <header className="border-b bg-background">
        <div className="mx-auto flex max-w-5xl flex-wrap items-center gap-3 px-4 py-3">
          <Link href="/tableau-de-bord" className="font-semibold">
            BudgetHero
          </Link>
          <nav className="flex flex-wrap items-center gap-3 text-sm">
            <Link href="/tableau-de-bord" className="text-muted-foreground hover:text-foreground">
              Tableau de bord
            </Link>
            <Link href="/transactions" className="text-muted-foreground hover:text-foreground">
              Transactions
            </Link>
            <Link href="/categories" className="text-muted-foreground hover:text-foreground">
              Catégories
            </Link>
            <Link href="/objectifs" className="text-muted-foreground hover:text-foreground">
              Objectifs
            </Link>
            {user.role === "ADMIN" ? (
              <Link
                href="/admin/utilisateurs"
                className="text-muted-foreground hover:text-foreground"
              >
                Administration
              </Link>
            ) : null}
          </nav>
          <div className="ml-auto flex items-center gap-3">
            <span className="hidden text-sm text-muted-foreground sm:inline">{user.name}</span>
            <SignOutButton />
          </div>
        </div>
      </header>
      <main className="mx-auto max-w-5xl px-4 py-6">{children}</main>
    </div>
  );
}
