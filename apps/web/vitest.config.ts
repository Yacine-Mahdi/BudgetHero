import path from "node:path";
import { loadEnvConfig } from "@next/env";
import { defineConfig } from "vitest/config";

// Tests use the same database as `pnpm dev` (DATABASE_URL from the root .env).
loadEnvConfig(path.join(__dirname, "../.."));

export default defineConfig({
  resolve: {
    alias: {
      "@": __dirname,
      // "server-only" throws outside a React Server Component; in tests it is a no-op.
      "server-only": path.join(__dirname, "test/empty.ts"),
    },
  },
  test: {
    include: ["**/*.test.ts"],
    exclude: ["node_modules/**", ".next/**"],
    fileParallelism: false,
  },
});
