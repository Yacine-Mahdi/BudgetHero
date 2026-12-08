# BudgetHero

Personal budget tracker in Tunisian dinars: transactions, categories, savings goals, interactive charts (Recharts),
search / filters / pagination, a documented REST API, CSV export, and receipts stored in RustFS with a SHA-256
fingerprint (proof of spending). UI in French.

ENET'Com Sfax, 2e année IDSD, module *Développement Web Dynamique* (2026 – 2027).
Roadmap: [`docs/ROADMAP.md`](docs/ROADMAP.md) · Data model: [`docs/erd.png`](docs/erd.png)

## Features (cahier des charges)

| Ref. | Feature                                                                              | Where                                                              |
| ---- | ------------------------------------------------------------------------------------ | ------------------------------------------------------------------ |
| F1   | Sign-up, login, logout; Argon2id; sessions in DB, HttpOnly cookie; USER / ADMIN      | `/inscription`, `/connexion`, `/admin/utilisateurs`, `lib/auth.ts` |
| F2   | Transactions CRUD                                                                    | `/transactions`, `lib/services/transactions.ts`                    |
| F3   | Categories (name, colour)                                                            | `/categories`, `lib/services/categories.ts`                        |
| F4   | Savings goals with progress                                                          | `/objectifs`, `lib/services/goals.ts`                              |
| F5   | Dashboard: KPIs, 6-month trend, spending by category (drill-down, table alternative) | `/tableau-de-bord`, `lib/services/analytics.ts`                    |
| F6   | Search, filters, pagination; REST API documented with OpenAPI                        | `/transactions?q=…`, `/api/v1/*`, `/api-docs`                      |
| +    | CSV export (formula-injection safe, UTF-8 BOM)                                       | "Exporter en CSV" on `/transactions`                               |
| +    | Receipts in RustFS: SHA-256, owner-only viewing, integrity check, soft delete        | transaction edit page, `lib/services/receipts.ts`                  |

Database dump for the submission: `pnpm db:dump` writes `database/budgethero.sql`.

## Architecture

```
Browser ─▶ Next.js (UI, Server Actions, REST /api/v1) ─┬─▶ PostgreSQL   (Prisma)
                                                       ├─▶ RustFS       (S3 API, private receipts bucket)
                                                       ├─▶ OCR service  (FastAPI, optional, stateless)
                                                       └─▶ LLM provider (advisor, optional)
```

Next.js is the **only** service that touches the database, so every authorization decision lives in one place.
The OCR service has no database, storage or auth access; it only turns an image into suggested fields.

```
apps/web/             Next.js (App Router), Tailwind v4, shadcn/ui
packages/db/          Prisma schema, migrations, lazy client (getPrisma)
packages/validation/  Zod schemas + money helpers shared by forms and server
services/ocr/         FastAPI OCR stub (phase 9)
infra/                Containerfile.web (web + migrator images)
compose.yaml          db, rustfs, bucket bootstrap, migrate, web; profile: ocr
scripts/bootstrap.sh  creates .env with generated secrets
```

## Quick start (development)

Prerequisites: Node 22+, pnpm 10 (`corepack enable`), Podman (or Docker).

```bash
./scripts/bootstrap.sh            # creates .env with random secrets (git-ignored)
pnpm install                      # first run creates pnpm-lock.yaml -> commit it
pnpm stack:up                     # PostgreSQL + RustFS + receipts bucket
pnpm db:migrate --name init       # first run creates prisma/migrations/ -> commit it
pnpm dev                          # http://localhost:3000
```

Check the wiring: `curl localhost:3000/api/health/ready` should return `{"status":"ok","db":"ok","storage":"ok",...}`.
The RustFS console is at http://localhost:9001 (credentials: `RUSTFS_ACCESS_KEY` / `RUSTFS_SECRET_KEY` in `.env`).

Useful commands: `pnpm db:dump`, `pnpm stack:logs`, `pnpm stack:down`, `pnpm stack:reset` (also deletes volumes), `pnpm db:psql`,
`pnpm db:studio`, `pnpm lint`, `pnpm typecheck`, `pnpm test`.

### Fully containerised run (demo)

`./scripts/bootstrap.sh` (once), then `pnpm stack:app` starts everything (database, RustFS, bucket, migrations,
web app) at http://localhost:3000.

```bash
pnpm stack:app                    # db + rustfs + bucket + migrate + web, one command
pnpm stack:seed                   # optional: demo accounts and 6 months of transactions
pnpm stack:ocr                    # optional: OCR service, then set FEATURE_OCR=true and OCR_URL=http://ocr:8000
```

Demo data — on the host instead run `pnpm seed` (needs `pnpm stack:up` first):

| Account | Role | Password |
|---|---|---|
| the address in `ADMIN_EMAIL` | Administrateur | `BudgetHero2026!` |
| `etudiant@budgethero.tn` | Utilisateur | `BudgetHero2026!` |

`pnpm stack:seed` is safe to re-run: it recreates those two accounts and their 6 months of transactions.

`COMPOSE="docker compose"` switches to Docker.

## Conventions

AI coding agents: read [`AGENTS.md`](AGENTS.md).

- **Money** is an integer number of millimes (1 TND = 1000 millimes), never a float. See `packages/validation/src/money.ts`.
- **Tenant isolation:** every service function takes `userId` first and filters on it. Add a test per entity.
- **Validation:** one Zod schema, used by the form (client) and by the Server Action / route (server).
- **Optional features** (OCR, advisor) sit behind `FEATURE_*` flags; the core app must work with both off.
- **Git:** `main` is always demoable. Work on `feat/<topic>` branches, merge through pull requests,
  [Conventional Commits](https://www.conventionalcommits.org/) (`feat:`, `fix:`, `chore:`, `docs:`, `test:`).
  Small, frequent commits: the history is part of the grade.

## Troubleshooting

- **`pnpm install --frozen-lockfile` fails in the container build:** you have not committed `pnpm-lock.yaml` yet.
- **`prisma generate` complains about `DATABASE_URL`:** run `./scripts/bootstrap.sh`, or export any placeholder URL.
- **Rootless Podman and permissions:** the stack uses named volumes only, so no `:Z` or UID mapping is needed.
  If you later add a bind mount on an SELinux host, append `:Z` to it.
- **RustFS misbehaves after an update:** it is pre-release software. Pin `RUSTFS_IMAGE` in `.env` to a tag that works for you,
  and keep your own backup of the bucket and of the database dump.
- **`depends_on` conditions ignored by `podman-compose`:** run `pnpm stack:up` first, then `pnpm stack:app`.
