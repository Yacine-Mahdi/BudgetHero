import { NextResponse } from "next/server";

export const dynamic = "force-dynamic";

/** Liveness: the process is up. No dependencies are touched (used by the container healthcheck). */
export function GET() {
  return NextResponse.json({ status: "ok" });
}
