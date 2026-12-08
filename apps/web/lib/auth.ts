import "server-only";
import { hash, verify } from "@node-rs/argon2";
import { getPrisma } from "@budgethero/db";
import { betterAuth } from "better-auth";
import { prismaAdapter } from "better-auth/adapters/prisma";
import { nextCookies } from "better-auth/next-js";
import { bearer } from "better-auth/plugins";
import { createDefaultCategories } from "@/lib/services/categories";

// OWASP minimum for Argon2id: 19 MiB memory, 2 iterations, 1 lane.
// @node-rs/argon2 uses Argon2id by default.
const argon2Options = { memoryCost: 19456, timeCost: 2, parallelism: 1 };

export const auth = betterAuth({
  database: prismaAdapter(getPrisma(), { provider: "postgresql" }),
  emailAndPassword: {
    enabled: true,
    minPasswordLength: 8,
    password: {
      hash: (password) => hash(password, argon2Options),
      verify: ({ hash: stored, password }) => verify(stored, password),
    },
  },
  user: {
    additionalFields: {
      // input: false = the client can never set these at sign-up.
      role: { type: "string", defaultValue: "USER", input: false },
      banned: { type: "boolean", defaultValue: false, input: false },
    },
  },
  databaseHooks: {
    user: {
      create: {
        // The account whose e-mail matches ADMIN_EMAIL becomes ADMIN when it signs up.
        before: async (user) => {
          const adminEmail = process.env.ADMIN_EMAIL?.toLowerCase();
          const role = adminEmail && user.email.toLowerCase() === adminEmail ? "ADMIN" : "USER";
          return { data: { ...user, role } };
        },
        // Every new account starts with a few categories, so it is usable at once.
        after: async (user) => {
          await createDefaultCategories(user.id);
        },
      },
    },
    session: {
      create: {
        // A deactivated account cannot open a new session.
        before: async (session) => {
          const user = await getPrisma().user.findUnique({
            where: { id: session.userId },
            select: { banned: true },
          });
          if (user?.banned) return false;
          return { data: session };
        },
      },
    },
  },
  // bearer: REST API clients can send "Authorization: Bearer <token>" instead of the cookie.
  // nextCookies: lets Server Actions set the session cookie. It must stay last (Better Auth warns otherwise).
  plugins: [bearer(), nextCookies()],
});
