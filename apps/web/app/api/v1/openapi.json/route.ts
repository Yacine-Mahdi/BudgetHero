import { NextResponse } from "next/server";
import { openApiSpec } from "@/lib/openapi";

/** The machine-readable API description (OpenAPI 3.1), public. */
export function GET() {
  return NextResponse.json(openApiSpec);
}
