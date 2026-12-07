import { beforeEach, describe, expect, it, vi } from "vitest";

const mocks = vi.hoisted(() => ({
  findMany: vi.fn(),
  update: vi.fn(),
  deleteMany: vi.fn(),
}));

// `server-only` throws when it is imported outside a React Server Component,
// and these tests run in plain Node. The package is a build-time guard only.
vi.mock("server-only", () => ({}));

vi.mock("@budgethero/db", () => ({
  getPrisma: () => ({
    user: { findMany: mocks.findMany, update: mocks.update },
    session: { deleteMany: mocks.deleteMany },
    $transaction: (run: (tx: unknown) => Promise<unknown>) =>
      run({ user: { update: mocks.update }, session: { deleteMany: mocks.deleteMany } }),
  }),
}));

import { listUsers, setUserBanned } from "./users";

beforeEach(() => {
  vi.clearAllMocks();
  mocks.findMany.mockResolvedValue([]);
});

describe("listUsers", () => {
  it("selects no financial fields: the admin manages accounts only", async () => {
    await listUsers();

    const arg = mocks.findMany.mock.calls[0][0] as {
      select: Record<string, boolean>;
      orderBy: Record<string, string>;
    };
    expect(Object.keys(arg.select).sort()).toEqual([
      "banned",
      "createdAt",
      "email",
      "id",
      "name",
      "role",
    ]);
    expect(arg.orderBy).toEqual({ createdAt: "desc" });
  });
});

describe("setUserBanned", () => {
  it("refuses to let an administrator lock out their own account", async () => {
    await expect(setUserBanned("admin-1", "admin-1", true)).rejects.toThrow();

    expect(mocks.update).not.toHaveBeenCalled();
    expect(mocks.deleteMany).not.toHaveBeenCalled();
  });

  it("ends the open sessions when banning", async () => {
    await setUserBanned("admin-1", "user-2", true);

    expect(mocks.update).toHaveBeenCalledWith({
      where: { id: "user-2" },
      data: { banned: true },
    });
    expect(mocks.deleteMany).toHaveBeenCalledWith({ where: { userId: "user-2" } });
  });

  it("keeps the sessions when unbanning", async () => {
    await setUserBanned("admin-1", "user-2", false);

    expect(mocks.update).toHaveBeenCalledWith({
      where: { id: "user-2" },
      data: { banned: false },
    });
    expect(mocks.deleteMany).not.toHaveBeenCalled();
  });
});
