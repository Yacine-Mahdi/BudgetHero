import path from "node:path";
import { loadEnvConfig } from "@next/env";
import type { NextConfig } from "next";

// pnpm runs this from apps/web, so the monorepo root is two levels up.
const repoRoot = path.join(process.cwd(), "../..");

// Load the repo-root .env for `next dev` / `next build` (Next only reads apps/web/.env by default).
// In containers there is no .env file: variables come from compose.yaml.
// forceReload: Next has already loaded apps/web (no .env there) and would return that cached result.
loadEnvConfig(repoRoot, process.env.NODE_ENV !== "production", undefined, true);

const nextConfig: NextConfig = {
  // Self-contained server bundle for the container image (see infra/Containerfile.web).
  output: "standalone",
  // Trace files from the monorepo root so workspace packages end up in the standalone output.
  outputFileTracingRoot: repoRoot,
  // Workspace packages are shipped as TypeScript source.
  transpilePackages: ["@budgethero/db", "@budgethero/validation"],
  poweredByHeader: false,
  experimental: {
    // Receipts are uploaded through a Server Action: allow 5 MB files (+ form overhead).
    serverActions: { bodySizeLimit: "6mb" },
  },
  async headers() {
    return [
      {
        source: "/:path*",
        headers: [
          { key: "X-Content-Type-Options", value: "nosniff" },
          { key: "X-Frame-Options", value: "DENY" },
          { key: "Referrer-Policy", value: "strict-origin-when-cross-origin" },
        ],
      },
    ];
  },
};

export default nextConfig;
