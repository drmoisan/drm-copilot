/**
 * Tests of the pinned lowercase data module of the PD5 normalization
 * (issue #1272).
 *
 * Building is checked through a stub lowering seam, so no case asserts a
 * mapping entry produced by the case data of the running Node.js runtime; a
 * case that uses the default seam asserts structure only. The pin case reads
 * the committed data file and asserts facts of that file only, so it holds on
 * every Node.js release. No test creates a file.
 */

import * as nodePath from "node:path";

import { describe, expect, it } from "@jest/globals";

import { RealPushDownFileSystem } from "../../../src/lib/push-down/filesystem-adapter";
import {
  buildPrivacyLowercaseData,
  parsePrivacyLowercaseData,
  PRIVACY_LOWERCASE_GENERATOR,
  PRIVACY_LOWERCASE_MAP,
  PRIVACY_LOWERCASE_UNICODE_VERSION,
  type PrivacyLowercaseData,
  serializePrivacyLowercaseData,
} from "../../../src/lib/push-down/push-down-privacy-lowercase";

const ERROR_PREFIX = "push-down privacy lowercase data:";
const EXTENSION_ROOT = nodePath
  .resolve(__dirname, "../../..")
  .replace(/\\/g, "/");
const COMMITTED_TEXT = new RealPushDownFileSystem().readTextFile(
  `${EXTENSION_ROOT}/src/lib/push-down/push-down-privacy-lowercase.json`,
);
const COMMITTED = JSON.parse(COMMITTED_TEXT) as {
  readonly unicode_version: string;
  readonly mappings: Readonly<Record<string, string>>;
};
const HEX_CODE_POINT = /^[0-9A-F]{4,6}$/;

/** Return whether hexadecimal text names exactly one code point. */
function isSingleCodePoint(text: string): boolean {
  return (
    HEX_CODE_POINT.test(text) &&
    Array.from(String.fromCodePoint(Number.parseInt(text, 16))).length === 1
  );
}

/** A valid parsed document with one mapping, for the parse cases. */
function validDocument(
  overrides: Record<string, unknown> = {},
): Record<string, unknown> {
  return {
    schema_version: 1,
    description: "synthetic",
    unicode_version: "17.0",
    generator: "synthetic-generator.ts",
    mappings: { "00C0": "00E0" },
    ...overrides,
  };
}

describe("buildPrivacyLowercaseData", () => {
  it("keeps only one-code-point results that differ from the source and are not surrogates", () => {
    // Arrange: a stub seam that lowers a few code points in each category.
    let lowestSeen = Number.POSITIVE_INFINITY;
    let surrogateSeen = false;
    const results = new Map<number, string>([
      [0x00c0, String.fromCodePoint(0x00e0)],
      [0x0100, String.fromCodePoint(0x0100)],
      [0x0130, String.fromCodePoint(0x0069, 0x0307)],
      [0x1e9e, ""],
      [0x2000, String.fromCharCode(0xd800)],
      [0x10400, String.fromCodePoint(0x10428)],
    ]);
    const stub = (text: string): string => {
      const codePoint = Number(text.codePointAt(0));
      lowestSeen = Math.min(lowestSeen, codePoint);
      surrogateSeen ||= codePoint >= 0xd800 && codePoint <= 0xdfff;
      return results.get(codePoint) ?? text;
    };

    // Act
    const data = buildPrivacyLowercaseData(stub);

    // Assert
    expect(data.mappings).toEqual([
      [0x00c0, 0x00e0],
      [0x10400, 0x10428],
    ]);
    expect(lowestSeen).toBe(0x80);
    expect(surrogateSeen).toBe(false);
    expect(data.schema_version).toBe(1);
    expect(data.unicode_version).toBe(PRIVACY_LOWERCASE_UNICODE_VERSION);
    expect(data.generator).toBe(PRIVACY_LOWERCASE_GENERATOR);
    expect(data.description).toContain("U+0130");
  });

  it("returns ascending non-ASCII, non-surrogate mappings with the default seam", () => {
    // Act
    const data = buildPrivacyLowercaseData();

    // Assert: structure only, never a literal entry of the runtime case data.
    expect(data.mappings.length).toBeGreaterThan(0);
    let previous = 0x7f;
    for (const [source, target] of data.mappings) {
      expect(source).toBeGreaterThan(previous);
      expect(target).not.toBe(source);
      expect(source >= 0xd800 && source <= 0xdfff).toBe(false);
      expect(target >= 0xd800 && target <= 0xdfff).toBe(false);
      previous = source;
    }
    expect(data.mappings.some(([source]) => source === 0x0130)).toBe(false);
  });
});

describe("serializePrivacyLowercaseData", () => {
  const fixed: PrivacyLowercaseData = {
    schema_version: 1,
    description: "synthetic description",
    unicode_version: "17.0",
    generator: "synthetic-generator.ts",
    mappings: [
      [0x10400, 0x10428],
      [0x00c0, 0x00e0],
    ],
  };

  it("writes two-space JSON with ascending keys and a final line feed", () => {
    expect(serializePrivacyLowercaseData(fixed)).toBe(
      [
        "{",
        '  "schema_version": 1,',
        '  "description": "synthetic description",',
        '  "unicode_version": "17.0",',
        '  "generator": "synthetic-generator.ts",',
        '  "mappings": {',
        '    "00C0": "00E0",',
        '    "10400": "10428"',
        "  }",
        "}",
        "",
      ].join("\n"),
    );
  });

  it("is stable for a fixed input and parses back to the same mappings", () => {
    // Act
    const first = serializePrivacyLowercaseData(fixed);
    const second = serializePrivacyLowercaseData(fixed);
    const parsed = parsePrivacyLowercaseData(JSON.parse(first));

    // Assert
    expect(second).toBe(first);
    expect([...parsed.entries()].sort((a, b) => a[0] - b[0])).toEqual([
      [0x00c0, 0x00e0],
      [0x10400, 0x10428],
    ]);
  });

  it("writes an empty mappings object on one line", () => {
    const text = serializePrivacyLowercaseData({ ...fixed, mappings: [] });
    expect(text).toContain('  "mappings": {}\n}\n');
    expect(JSON.parse(text)).toEqual({
      schema_version: 1,
      description: "synthetic description",
      unicode_version: "17.0",
      generator: "synthetic-generator.ts",
      mappings: {},
    });
  });
});

describe("parsePrivacyLowercaseData", () => {
  it("returns a map of numbers for a valid document", () => {
    const parsed = parsePrivacyLowercaseData(
      validDocument({ mappings: { "00C0": "00E0", "10400": "10428" } }),
    );
    expect(parsed.get(0x00c0)).toBe(0x00e0);
    expect(parsed.get(0x10400)).toBe(0x10428);
    expect(parsed.size).toBe(2);
  });

  const violations: ReadonlyArray<readonly [string, unknown]> = [
    ["a null document", null],
    ["an array document", []],
    ["a string document", "text"],
    ["schema_version 2", validDocument({ schema_version: 2 })],
    ["an empty unicode_version", validDocument({ unicode_version: "" })],
    ["a missing generator", validDocument({ generator: undefined })],
    ["a missing mappings object", validDocument({ mappings: undefined })],
    ["a null mappings object", validDocument({ mappings: null })],
    ["an array mappings value", validDocument({ mappings: [] })],
    ["an empty mappings object", validDocument({ mappings: {} })],
    ["a lowercase key", validDocument({ mappings: { "00c0": "00E0" } })],
    ["a three-digit key", validDocument({ mappings: { "0C0": "00E0" } })],
    ["a seven-digit key", validDocument({ mappings: { "00000C0": "00E0" } })],
    ["a non-string value", validDocument({ mappings: { "00C0": 224 } })],
    ["a key above U+10FFFF", validDocument({ mappings: { "110000": "00E0" } })],
    ["a surrogate key", validDocument({ mappings: { D800: "00E0" } })],
    ["a surrogate value", validDocument({ mappings: { "00C0": "DC00" } })],
    ["a key at U+007F", validDocument({ mappings: { "007F": "00E0" } })],
    [
      "a value equal to its key",
      validDocument({ mappings: { "00C0": "00C0" } }),
    ],
    [
      "a key with a trailing line feed",
      validDocument({ mappings: { "00C0\n": "00E0" } }),
    ],
  ];

  it.each(violations)("throws for %s", (_label, document) => {
    expect(() => parsePrivacyLowercaseData(document)).toThrow(
      new RegExp(`^${ERROR_PREFIX}`),
    );
  });
});

describe("committed data file", () => {
  it("pins the committed data file facts", () => {
    // Arrange
    const entries = Object.entries(COMMITTED.mappings);

    // Assert: facts of the committed file only, never of the running runtime.
    expect(COMMITTED.unicode_version).toBe("17.0");
    expect(COMMITTED.mappings["1C89"]).toBe("1C8A");
    expect(COMMITTED.mappings["10D50"]).toBe("10D70");
    expect(entries.length).toBeGreaterThan(0);
    expect(entries.filter(([key]) => Number.parseInt(key, 16) <= 0x7f)).toEqual(
      [],
    );
    expect(Object.keys(COMMITTED.mappings)).not.toContain("0130");
    expect(
      entries.filter(
        ([key, value]) => !isSingleCodePoint(key) || !isSingleCodePoint(value),
      ),
    ).toEqual([]);
    expect(PRIVACY_LOWERCASE_MAP.size).toBe(entries.length);
    expect(PRIVACY_LOWERCASE_MAP.get(0x10d50)).toBe(0x10d70);
  });

  const whenRuntimeMatches =
    process.versions["unicode"] === COMMITTED.unicode_version ? it : it.skip;

  whenRuntimeMatches(
    "matches the committed data file to the Node case data when the Node Unicode version equals the data file version",
    () => {
      expect(serializePrivacyLowercaseData(buildPrivacyLowercaseData())).toBe(
        COMMITTED_TEXT,
      );
    },
  );
});
