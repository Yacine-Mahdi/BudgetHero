import Link from "next/link";

export default function AuthLayout({ children }: { children: React.ReactNode }) {
  return (
    <div className="flex min-h-screen items-center justify-center bg-muted/40 px-4">
      <div className="w-full max-w-sm space-y-6">
        {/* The product name and what it does, so the sign-in page says where the user is. */}
        <div className="text-center">
          <Link href="/" className="text-2xl font-semibold">
            BudgetHero
          </Link>
          <p className="text-sm text-muted-foreground">Votre budget étudiant, en dinars tunisiens.</p>
        </div>
        {children}
      </div>
    </div>
  );
}
