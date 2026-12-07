# AGENTS.md

Instructions for AI coding agents (omp, Claude Code, Codex, etc.) working in this repository.
Humans: see README.md.

## Project

BudgetHero is a personal budget tracker in Tunisian dinars (TND) for the "Développement Web Dynamique"
module at ENET'Com. It is a solo student project due 2026-12-08. The owner must be able to explain every
line at an oral defense, so simple and readable code beats clever code.

Spec in one line: auth (Argon2id, USER/ADMIN) + CRUD for transactions, categories and savings goals +
dashboard (Recharts) + search/filter/pagination + documented REST API + responsive UI.
Optional, in this order: CSV export, receipts in RustFS (SHA-256), AI advisor, OCR, PDF export.

## Workflow (read this first)

1. Do the task the user gives you. If the user points you to a local task list, take its first unchecked
   task only, unless they name another one.
2. Do exactly what the task asks. No unrelated refactors, renames or "improvements".
3. When the task's acceptance check passes, tick its checkbox in that list. Do not edit other tasks.
4. Propose one Conventional Commit message for the task (`feat:`, `fix:`, `chore:`, `docs:`, `test:`, `refactor:`).
   Only commit if the user asks. One task = one small commit.
5. If a task is unclear or blocked, say so and stop instead of guessing.
6. Local task lists and notes are not part of the repository. Never stage them, and never add them to
   `.gitignore` or any other tracked file. Stage files by name, never with `git add -A` or `git add .`.

## Commands

```bash
pnpm install                      # first run creates pnpm-lock.yaml (commit it)
pnpm stack:up                     # PostgreSQL + RustFS + receipts bucket only (for pnpm dev)
pnpm db:migrate --name <name>     # create + apply a Prisma migration (commit prisma/migrations)
pnpm db:generate                  # regenerate the Prisma client after schema changes
pnpm db:psql                      # SQL shell in the db container
pnpm dev                          # Next.js on http://localhost:3000
pnpm lint && pnpm typecheck && pnpm test
pnpm --filter @budgethero/web run build
pnpm stack:app                    # the whole app in containers (db, rustfs, migrate, web)
```

Containers: Docker or Podman. Use `COMPOSE="docker compose" pnpm stack:up` for Docker.
Before reporting a task done, run `pnpm lint && pnpm typecheck && pnpm test`.
Run the web `build` too when you touched routes, config, env or dependencies.

## Layout

```
apps/web/             Next.js 16 App Router, Tailwind v4, shadcn/ui, Recharts
  app/                routes: (auth)/, (app)/ for protected pages, api/ for route handlers
  lib/services/       ALL business logic and DB access (one file per entity)
  lib/env.ts          validated environment (add every new variable here + .env.example)
  lib/storage/s3.ts   RustFS (S3) client
packages/db/          Prisma schema, migrations, getPrisma()
packages/validation/  Zod schemas + money helpers (shared by forms and server)
services/ocr/         FastAPI OCR stub (optional)
compose.yaml          db, rustfs, bucket bootstrap, migrate, web; profile: ocr
```

## Architecture rules (do not break)

- Server Actions and API route handlers are thin: validate with Zod, call a function in `lib/services/`, return.
  Business logic and Prisma calls live only in `lib/services/`.
- Next.js is the only code that talks to PostgreSQL and RustFS. The OCR service has no DB or storage access.
- Tenant isolation: every service function takes `userId` as its first argument and filters on it
  (`where: { id, userId }`). Never trust an id from the client. Never return another user's rows.
- Every protected page, Server Action and route handler calls `requireUser()` (or `requireAdmin()`)
  from `lib/session.ts`. Middleware/proxy is only a redirect convenience, never the real check.
- Admin can manage accounts (list, ban/unban) but must not see transactions, goals or receipts of users.
- Money is an integer number of millimes (1 TND = 1000). Never use floating point for money.
  Use `parseTnd` / `formatTnd` from `@budgethero/validation`. Dates of transactions are DATE (no time zone).
- One Zod schema per input, in `packages/validation`, used by the form (client) and the server action/route.
- Optional features (OCR, advisor) stay behind `FEATURE_*` flags. The core app must work with them off.

## Security rules

- Passwords: Argon2id via `@node-rs/argon2`. Sessions stored in the database, HttpOnly cookies.
- Never read, print, log or commit `.env` or any secret. New variables go in `.env.example` (placeholder values only).
- No string-built SQL. Use Prisma, or tagged-template `$queryRaw`. Validate all input on the server.
- Receipts: private bucket, random object keys, served only through an authenticated route that checks ownership.
- CSV export: prefix cells starting with `=`, `+`, `-`, `@` with `'` to block formula injection.
- Do not return stack traces or raw error messages to the browser.

## Code style

- TypeScript strict. No `any` unless commented why. Named exports. Small functions.
- Code identifiers and comments in English. User-visible UI text in French (accents included).
- Comment the why, not the what. Keep it simple: no new abstraction layers, no generic frameworks.
- Prefer the libraries already installed. Do not add a dependency without saying why in your reply.
- UI: shadcn/ui components (`pnpm dlx shadcn@latest add <name>` inside `apps/web`), Tailwind utilities,
  mobile first. Every page must work at 375, 768 and 1280 px. Charts need a table alternative.
- Recharts charts use the shadcn `chart` component. Category colors come from user data, so build the
  `ChartConfig` at runtime.

## Version warnings

Next.js 16, Prisma 7, Zod 4, Tailwind 4 and Better Auth change APIs between releases. Do not rely on memory:
check the installed version in `node_modules` or the official docs before using an API you are unsure about.
Prisma 7 reads `DATABASE_URL` from `packages/db/prisma.config.ts`; the generated client is in
`packages/db/src/generated` (git-ignored, rebuilt by `pnpm db:generate`).

## Out of scope

Bank sync, online payments, native mobile app, multi-currency, shared budgets. Do not build them.

## Definition of done (per task)

- The task's acceptance check passes.
- `pnpm lint && pnpm typecheck && pnpm test` pass.
- A user cannot read or change another user's data through the new code (add or extend a test when it touches data).
- Works at 375 px and 1280 px when it has UI.
- The change is small enough to explain in one minute.
