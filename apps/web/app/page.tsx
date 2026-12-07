export default function Home() {
  return (
    <main className="mx-auto flex min-h-screen max-w-xl flex-col items-center justify-center gap-4 px-4 text-center">
      <h1 className="text-3xl font-semibold tracking-tight">BudgetHero</h1>
      <p className="text-muted-foreground">
        Scaffold OK. Phase 1 is complete once{" "}
        <a className="underline underline-offset-4" href="/api/health/ready">
          /api/health/ready
        </a>{" "}
        reports the database and the object storage as healthy.
      </p>
    </main>
  );
}
