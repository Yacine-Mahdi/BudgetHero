import { config } from "dotenv";
import { defineConfig, env } from "prisma/config";

// Host development: load the repo-root .env (pnpm runs this from packages/db).
// Containers: DATABASE_URL is injected by compose.yaml and these files simply don't exist.
config({ path: ["../../.env", ".env"], quiet: true });

export default defineConfig({
  schema: "prisma/schema.prisma",
  migrations: {
    path: "prisma/migrations",
  },
  datasource: {
    url: env("DATABASE_URL"),
  },
});
