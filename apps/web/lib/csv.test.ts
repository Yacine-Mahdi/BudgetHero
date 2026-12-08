import { describe, expect, it } from "vitest";
import { csvCell, toCsv } from "./csv";

describe("csvCell", () => {
  it("neutralises formulas (CSV injection)", () => {
    expect(csvCell('=HYPERLINK("http://evil")')).toBe('"\'=HYPERLINK(""http://evil"")"');
    expect(csvCell("+216 99")).toBe("'+216 99");
    expect(csvCell("-5")).toBe("'-5");
    expect(csvCell("@SUM(A1)")).toBe("'@SUM(A1)");
  });

  it("quotes separators, quotes and line breaks", () => {
    expect(csvCell("a;b")).toBe('"a;b"');
    expect(csvCell('dit "oui"')).toBe('"dit ""oui"""');
    expect(csvCell("ligne\nsuivante")).toBe('"ligne\nsuivante"');
  });

  it("leaves plain values alone", () => {
    expect(csvCell("Monoprix")).toBe("Monoprix");
    expect(csvCell(12)).toBe("12");
    expect(csvCell(null)).toBe("");
  });
});

describe("toCsv", () => {
  it("starts with a UTF-8 BOM and uses ; and CRLF", () => {
    expect(toCsv(["a", "b"], [[1, "é"]])).toBe("﻿a;b\r\n1;é\r\n");
  });
});
