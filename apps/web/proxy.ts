import { getSessionCookie } from "better-auth/cookies";
import { NextResponse, type NextRequest } from "next/server";

// Convenience only: redirects visitors without a session cookie to the login page.
// It does NOT check that the session is valid; requireUser() in each page does that.
export function proxy(request: NextRequest) {
  if (!getSessionCookie(request)) {
    return NextResponse.redirect(new URL("/connexion", request.url));
  }
  return NextResponse.next();
}

export const config = {
  matcher: [
    "/tableau-de-bord/:path*",
    "/transactions/:path*",
    "/categories/:path*",
    "/objectifs/:path*",
    "/admin/:path*",
  ],
};
