import Link from "next/link";
import { requireUser } from "@/lib/session";
import { SignOutButton } from "@/components/auth/sign-out-button";
import { NavLinks } from "@/components/nav-links";

export default async function AppLayout({ children }: { children: React.ReactNode }) {
  const user = await requireUser();

  return (
    <div className="min-h-screen bg-muted/40">
      {/* Keyboard users can jump over the navigation (WCAG 2.4.1). Visible only when focused. */}
      <a
        href="#contenu"
        className="sr-only focus:not-sr-only focus:fixed focus:top-2 focus:left-2 focus:z-50 focus:rounded-md focus:bg-background focus:px-3 focus:py-2 focus:shadow"
      >
        Aller au contenu
      </a>
      <header className="border-b bg-background">
        {/* Mobile: logo + sign out on the first row, the navigation on its own row.
            From md: everything on one row. */}
        <div className="mx-auto grid max-w-5xl grid-cols-[1fr_auto] items-center gap-x-4 gap-y-2 px-4 py-3 md:grid-cols-[auto_1fr_auto]">
          <Link href="/tableau-de-bord" className="font-semibold">
            BudgetHero
          </Link>
          <div className="col-span-2 row-start-2 md:col-span-1 md:row-start-1 md:col-start-2">
            <NavLinks isAdmin={user.role === "ADMIN"} />
          </div>
          <div className="flex items-center gap-3">
            <span className="hidden text-sm text-muted-foreground lg:inline">{user.name}</span>
            <SignOutButton />
          </div>
        </div>
      </header>
      <main id="contenu" className="mx-auto max-w-5xl px-4 py-6">
        {children}
      </main>
    </div>
  );
}
