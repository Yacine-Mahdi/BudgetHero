# Roadmap

Each phase ends with something demoable, so the project can stop after any phase and still be complete.
Turn each phase into a GitHub milestone and each checkbox into an issue.

**Must** (covers every mandatory requirement) = phases 1 – 5. **Should** = 6 – 8. **Could** = 9 – 10.

- [ ] **1. Foundation:** monorepo, compose (db, RustFS), Prisma schema + first migration, Next.js + Tailwind + shadcn/ui, CI green, `/api/health/ready` OK
- [ ] **2. Auth:** Better Auth with Argon2id (`@node-rs/argon2`), `requireUser()`, route protection, USER/ADMIN roles
- [ ] **3. Core CRUD:** categories, transactions, savings goals; shared Zod validation; tenant-isolation tests
- [ ] **4. Dashboard:** `services/analytics.ts`, Recharts (trend line, stacked bars by category, donut) with drill-down to filtered transactions
- [ ] **5. Search / filter / pagination + REST API:** `/api/v1/*`, OpenAPI docs page
- [ ] **6. Receipts:** upload to RustFS, SHA-256, authenticated viewing, integrity check, soft delete
- [ ] **7. AI advisor:** read-only tools scoped to the session user, streaming chat, persistence, rate limit
- [ ] **8. Exports:** CSV (formula-injection safe, UTF-8 BOM), then PDF
- [ ] **9. OCR:** FastAPI + Tesseract (`fra+eng`), pre-filled transaction form; user always confirms
- [ ] **10. Extras:** insight cards on the dashboard, Ollama fallback, deployment
- [ ] **11. Finish:** seed data, responsive pass (375 / 768 / 1280 px), README, SQL dump, report, slides, scripted demo

**Cut order if time runs short:** deployment → insight cards / Ollama → OCR (keep plain upload) → PDF → roles.

## Definition of done (per feature)

- Works at 375 px and 1280 px
- Validated on client **and** server
- Cannot read or modify another user's data (test)
- Committed in small steps, merged through a PR
