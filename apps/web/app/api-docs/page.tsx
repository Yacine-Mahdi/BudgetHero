import type { Metadata } from "next";
import Link from "next/link";
import { Badge } from "@/components/ui/badge";
import { openApiSpec } from "@/lib/openapi";

export const metadata: Metadata = { title: "Documentation de l'API" };

const methodColors: Record<string, string> = {
  get: "bg-blue-600",
  post: "bg-green-600",
  put: "bg-amber-600",
  delete: "bg-red-600",
};

/** Human-readable docs, rendered from the same OpenAPI object as /api/v1/openapi.json. */
export default function ApiDocsPage() {
  return (
    <main className="mx-auto max-w-4xl space-y-8 px-4 py-8">
      <header className="space-y-3">
        <h1 className="text-3xl font-semibold">{openApiSpec.info.title}</h1>
        <p className="text-muted-foreground">{openApiSpec.info.description}</p>
        <p className="text-sm">
          Base : <code>/api/v1</code> · Spécification OpenAPI :{" "}
          <Link className="underline" href="/api/v1/openapi.json">
            /api/v1/openapi.json
          </Link>
        </p>
      </header>

      <section className="space-y-2">
        <h2 className="text-xl font-semibold">Authentification</h2>
        <p className="text-sm">
          Dans le navigateur, le cookie de session suffit. Depuis un script, connectez-vous puis envoyez le jeton :
        </p>
        <pre className="overflow-x-auto rounded-md bg-muted p-3 text-xs">{`curl -X POST http://localhost:3000/api/auth/sign-in/email \\
  -H 'Content-Type: application/json' -H 'Origin: http://localhost:3000' \\
  -d '{"email":"etudiant@budgethero.tn","password":"BudgetHero2026!"}'
# -> {"token":"<TOKEN>", ...}

curl http://localhost:3000/api/v1/transactions?kind=EXPENSE -H 'Authorization: Bearer <TOKEN>'`}</pre>
      </section>

      {Object.entries(openApiSpec.paths).map(([path, operations]) => (
        <section key={path} className="space-y-3">
          <h2 className="font-mono text-lg font-semibold">{path}</h2>
          {Object.entries(operations).map(([method, op]) => (
            <article key={method} className="space-y-2 rounded-md border p-4">
              <div className="flex flex-wrap items-center gap-2">
                <Badge className={`${methodColors[method]} uppercase text-white`}>{method}</Badge>
                <code className="text-sm">/api/v1{path}</code>
              </div>
              <p className="font-medium">{op.summary}</p>
              {op.parameters && (
                <ul className="list-disc pl-5 text-sm">
                  {(op.parameters as { name: string; in: string; description?: string }[]).map((p) => (
                    <li key={p.name}>
                      <code>{p.name}</code> ({p.in === "path" ? "chemin" : "paramètre d&apos;URL"})
                      {p.description && ` : ${p.description}`}
                    </li>
                  ))}
                </ul>
              )}
              {op.requestBody && (
                <pre className="overflow-x-auto rounded-md bg-muted p-3 text-xs">
                  {JSON.stringify(op.requestBody.content["application/json"].example, null, 2)}
                </pre>
              )}
              <ul className="text-sm text-muted-foreground">
                {Object.entries(op.responses).map(([code, r]) => (
                  <li key={code}>
                    <code>{code}</code> {r.description}
                  </li>
                ))}
              </ul>
            </article>
          ))}
        </section>
      ))}
    </main>
  );
}
