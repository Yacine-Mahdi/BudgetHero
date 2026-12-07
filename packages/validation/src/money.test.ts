import { describe, expect, it } from "vitest";
import { MAX_MILLIMES, parseTnd } from "./money";

describe("parseTnd", () => {
  it("parses whole dinars", () => {
    expect(parseTnd("12")).toBe(12_000);
  });

  it("parses 1 to 3 decimals, with dot or comma", () => {
    expect(parseTnd("12.5")).toBe(12_500);
    expect(parseTnd("12,50")).toBe(12_500);
    expect(parseTnd("0.001")).toBe(1);
    expect(parseTnd(" 3 456,789 ")).toBe(3_456_789);
  });

  it("is exact where floats are not (0.1 + 0.2 style)", () => {
    expect(parseTnd("0.1") + parseTnd("0.2")).toBe(parseTnd("0.3"));
  });

  it("rejects garbage, negatives and more than 3 decimals", () => {
    for (const bad of ["", "abc", "-5", "1.2345", "1.2.3", "12 TND"]) {
      expect(() => parseTnd(bad)).toThrow(RangeError);
    }
  });

  it("rejects amounts that overflow a Postgres INTEGER", () => {
    expect(() => parseTnd(String(Math.floor(MAX_MILLIMES / 1000) + 1))).toThrow(RangeError);
  });
});
