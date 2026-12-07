import { getPrisma } from "@budgethero/db";
import { NextResponse } from "next/server";
import { getEnv } from "@/lib/env";
import { checkBucket } from "@/lib/storage/s3";

export const dynamic = "force-dynamic";
export const runtime = "nodejs";

/** Readiness: can we reach PostgreSQL and the RustFS bucket? Errors are logged, never returned. */
export async function GET() {
  let env;
  try {
    env = getEnv();
  } catch (error) {
    console.error(error);
    return NextResponse.json({ status: "misconfigured" }, { status: 500 });
  }

  const [db, storage] = await Promise.allSettled([getPrisma().$queryRaw`SELECT 1`, checkBucket()]);
  for (const result of [db, storage]) {
    if (result.status === "rejected") console.error(result.reason);
  }

  const ok = db.status === "fulfilled" && storage.status === "fulfilled";
  return NextResponse.json(
    {
      status: ok ? "ok" : "degraded",
      db: db.status === "fulfilled" ? "ok" : "error",
      storage: storage.status === "fulfilled" ? "ok" : "error",
      features: { ocr: env.FEATURE_OCR && Boolean(env.OCR_URL), advisor: env.FEATURE_ADVISOR },
    },
    { status: ok ? 200 : 503 },
  );
}
