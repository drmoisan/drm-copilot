/**
 * Unit tests of the additive index line model (issue #1248, AC-15 to AC-17).
 *
 * Every blob is a byte buffer built in code; no file is read or written.
 */
import { describe, expect, it } from "@jest/globals";

import {
  decodeIndexBlob,
  extractLinkTarget,
  joinIndexLines,
  splitIndexLines,
} from "../../../src/lib/additive-index/additive-index-lines";

/** Encode text as UTF-8 bytes. */
function utf8(text: string): Uint8Array {
  return new TextEncoder().encode(text);
}

describe("decodeIndexBlob", () => {
  it("AC-15: a BOM-prefixed blob decodes with hasBom true and no U+FEFF in the text", () => {
    // Arrange
    const bytes = new Uint8Array([0xef, 0xbb, 0xbf, ...utf8("# Index\n")]);

    // Act
    const decoded = decodeIndexBlob(bytes);

    // Assert
    expect(decoded).toEqual({ text: "# Index\n", hasBom: true });
  });

  it("AC-15: a blob without a BOM decodes with hasBom false", () => {
    expect(decodeIndexBlob(utf8("- [a](a.md) — é\n"))).toEqual({
      text: "- [a](a.md) — é\n",
      hasBom: false,
    });
  });

  it("AC-15: invalid UTF-8 decodes to null", () => {
    expect(
      decodeIndexBlob(new Uint8Array([0x61, 0xff, 0xfe, 0x0a])),
    ).toBeNull();
  });

  it("AC-15: a truncated multi-byte sequence decodes to null", () => {
    expect(decodeIndexBlob(new Uint8Array([0x61, 0xe2, 0x82]))).toBeNull();
  });

  it("AC-15: an empty blob decodes to empty text without a BOM", () => {
    expect(decodeIndexBlob(new Uint8Array([]))).toEqual({
      text: "",
      hasBom: false,
    });
  });
});

describe("splitIndexLines", () => {
  it("AC-16: keeps LF, CRLF, CR, and an unterminated final line as distinct terminators", () => {
    // Arrange
    const text = "a\nb\r\nc\rd";

    // Act
    const lines = splitIndexLines(text);

    // Assert
    expect(lines).toEqual([
      { content: "a", terminator: "\n" },
      { content: "b", terminator: "\r\n" },
      { content: "c", terminator: "\r" },
      { content: "d", terminator: "" },
    ]);
    expect(joinIndexLines(lines)).toBe(text);
  });

  it("AC-16: blank lines and a terminated final line round-trip exactly", () => {
    const text = "\n\r\n\r\rx\n";
    const lines = splitIndexLines(text);
    expect(lines.map((line) => line.terminator)).toEqual([
      "\n",
      "\r\n",
      "\r",
      "\r",
      "\n",
    ]);
    expect(joinIndexLines(lines)).toBe(text);
  });

  it("AC-16: an empty text yields no lines", () => {
    expect(splitIndexLines("")).toEqual([]);
  });
});

describe("extractLinkTarget", () => {
  it.each([
    ["- [Title](file.md) — hook", "file.md"],
    ["* [Title](file.md)", "file.md"],
    ["+ [Title](file.md)", "file.md"],
    ["- [Ti\\]tle](file.md)", "file.md"],
    ["- [Title](<file.md>)", "file.md"],
    ['- [Title](file.md "quoted title")', "file.md"],
    ["- [Title](./file.md)", "file.md"],
    ["- [Title](dir\\file.md)", "dir/file.md"],
    ["- [Title](.\\dir\\file.md)", "dir/file.md"],
    ["- [Title](file.md#section)", "file.md#section"],
  ])("AC-17: %s has target %s", (content, target) => {
    expect(extractLinkTarget(content)).toBe(target);
  });

  it.each([
    ["# Memory Index"],
    [""],
    ["   "],
    ["---"],
    ["name: memory"],
    ["Plain prose that mentions [a](b.md) inline."],
  ])("AC-17: %j is not a pointer line", (content) => {
    expect(extractLinkTarget(content)).toBeNull();
  });

  it("an indented pointer line is a pointer", () => {
    expect(extractLinkTarget("   - [Nested](nested.md)")).toBe("nested.md");
  });

  it("a marker without a following space is not a pointer", () => {
    expect(extractLinkTarget("-[Title](file.md)")).toBeNull();
  });
});
