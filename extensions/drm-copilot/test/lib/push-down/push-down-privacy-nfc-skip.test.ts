/**
 * Tests of the pinned NFC skip data module of the PD5 normalization
 * (issue #1272).
 *
 * Building is checked through stub seams for the Cn test and the NFD
 * normalizer, so no case asserts a value produced by the normalization or
 * category data of the running Node.js runtime; a case that uses the default
 * seams asserts structure only. The pin case reads the committed data file
 * and asserts facts of that file only. No test creates a file. All values are
 * synthetic.
 */

import * as nodePath from "node:path";

import { describe, expect, it } from "@jest/globals";

import { RealPushDownFileSystem } from "../../../src/lib/push-down/filesystem-adapter";
import {
  buildPrivacyNfcSkipData,
  compareUnicodeVersion,
  type DerivedAgeEntry,
  findAgeSourceRuntimeMismatch,
  holdsNfcSkipCodePoint,
  parseDerivedAge,
  parsePrivacyNfcSkipData,
  PRIVACY_NFC_BASELINE_UNICODE_VERSION,
  PRIVACY_NFC_SKIP_AGE_SOURCE,
  PRIVACY_NFC_SKIP_GENERATOR,
  PRIVACY_NFC_SKIP_RANGES,
  PRIVACY_NFC_SKIP_UNICODE_VERSION,
  type PrivacyNfcSkipData,
  serializePrivacyNfcSkipData,
} from "../../../src/lib/push-down/push-down-privacy-nfc-skip";

const EXTENSION_ROOT = nodePath
  .resolve(__dirname, "../../..")
  .replace(/\\/g, "/");

const ERROR_PREFIX = "push-down privacy NFC skip data:";
const SHA256 = "0123456789abcdef".repeat(4);
const COMBINING_DOT_ABOVE = String.fromCharCode(0x0307);
const LOWEST_CLASS_MARK = String.fromCharCode(0x0334);

/** Return the text of one code point. */
function char(codePoint: number): string {
  return String.fromCodePoint(codePoint);
}

/** A valid parsed document, for the parse cases. */
function validDocument(
  overrides: Record<string, unknown> = {},
): Record<string, unknown> {
  return {
    schema_version: 1,
    description: "synthetic",
    unicode_version: "17.0",
    baseline_unicode_version: "14.0",
    generator: "synthetic-generator.ts",
    age_source: "synthetic-age.txt",
    age_source_sha256: SHA256,
    ranges: ["0378-0379", "105C9-105D2"],
    ...overrides,
  };
}

describe("compareUnicodeVersion", () => {
  it.each([
    ["16.0", "14.0", 1],
    ["14.0", "14.0", 0],
    ["9.0", "14.0", -1],
    ["15.1", "15.0", 1],
  ] as const)("compares %s with %s numerically", (left, right, sign) => {
    expect(Math.sign(compareUnicodeVersion(left, right))).toBe(sign);
  });
});

describe("parseDerivedAge", () => {
  it("returns one entry per data line and skips comments and blank lines", () => {
    // Arrange: CRLF and LF lines, a single code point, a range, and comments.
    const text = [
      `# ${PRIVACY_NFC_SKIP_AGE_SOURCE}\r`,
      "# a comment line",
      "",
      "0041..005A    ; 1.1 #  [26] synthetic letters\r",
      "105C9         ; 16.0 # synthetic letter",
      "   ",
    ].join("\n");

    // Act
    const entries = parseDerivedAge(text);

    // Assert
    expect(entries).toEqual([
      { first: 0x41, last: 0x5a, age: "1.1" },
      { first: 0x105c9, last: 0x105c9, age: "16.0" },
    ]);
  });

  it.each([
    ["a wrong header", "# DerivedAge-16.0.0.txt\n0041 ; 1.1\n"],
    ["an empty text", ""],
    ["a header that is not the first line", "\n# DerivedAge-17.0.0.txt\n"],
  ])("rejects %s", (_label, text) => {
    expect(() => parseDerivedAge(text)).toThrow(
      new RegExp(`^${ERROR_PREFIX} the age source does not start`),
    );
  });

  it("rejects a malformed data line", () => {
    const text = `# ${PRIVACY_NFC_SKIP_AGE_SOURCE}\n0041-005A ; 1.1\n`;
    expect(() => parseDerivedAge(text)).toThrow(
      new RegExp(`^${ERROR_PREFIX} an age source line is malformed`),
    );
  });
});

describe("findAgeSourceRuntimeMismatch", () => {
  it("reports code points listed but unassigned and assigned but unlisted, ignoring noncharacters", () => {
    // Arrange: the stub runtime assigns 0041 to 0043; the age source lists
    // 0041, 0042, 0044, and the noncharacters FDD0 and FFFE.
    const entries: ReadonlyArray<DerivedAgeEntry> = [
      { first: 0x41, last: 0x42, age: "1.1" },
      { first: 0x44, last: 0x44, age: "1.1" },
      { first: 0xfdd0, last: 0xfdd0, age: "3.1" },
      { first: 0xfffe, last: 0xfffe, age: "1.1" },
    ];
    const assigned = new Set([0x41, 0x42, 0x43]);

    // Act
    const mismatch = findAgeSourceRuntimeMismatch(
      entries,
      (codePoint) => !assigned.has(codePoint),
    );

    // Assert
    expect(mismatch).toEqual([0x43, 0x44]);
  });

  it("returns no mismatch when the lists agree", () => {
    const entries = [{ first: 0x41, last: 0x43, age: "1.1" }];
    expect(
      findAgeSourceRuntimeMismatch(
        entries,
        (codePoint) => codePoint < 0x41 || codePoint > 0x43,
      ),
    ).toEqual([]);
  });

  it("uses the runtime Cn data by default (structure only)", () => {
    const mismatch = findAgeSourceRuntimeMismatch([]);
    expect(Array.isArray(mismatch)).toBe(true);
    expect(mismatch.length).toBeGreaterThan(0);
  });
});

describe("buildPrivacyNfcSkipData", () => {
  // Stub runtime: 0378, 0379, 037A, and FFFE are unassigned; 105C9 decomposes
  // to 105D2 and U+0307; 0897 and 0898 have a non-zero combining class;
  // 1F00 (Age 14.0, the baseline) decomposes.
  const unassigned = new Set([0x0378, 0x0379, 0x037a, 0xfffe]);
  const decompositions = new Map<string, string>([
    [char(0x105c9), char(0x105d2) + COMBINING_DOT_ABOVE],
    [char(0x1f00), char(0x03b1) + COMBINING_DOT_ABOVE],
  ]);
  const marks = new Set([char(0x0897), char(0x0898)]);
  const stubNfd = (text: string): string => {
    const decomposed = decompositions.get(text);
    if (decomposed !== undefined) {
      return decomposed;
    }
    const last = text.slice(-1);
    if (marks.has(text.slice(0, -1)) && last === LOWEST_CLASS_MARK) {
      return last + text.slice(0, -1);
    }
    return text;
  };
  const entries: ReadonlyArray<DerivedAgeEntry> = [
    { first: 0x0041, last: 0x0041, age: "1.1" },
    { first: 0x0307, last: 0x0307, age: "1.1" },
    { first: 0x03b1, last: 0x03b1, age: "1.1" },
    { first: 0x0897, last: 0x0897, age: "16.0" },
    { first: 0x0898, last: 0x0898, age: "14.0" },
    { first: 0x1f00, last: 0x1f00, age: "14.0" },
    { first: 0x105c9, last: 0x105c9, age: "16.0" },
    { first: 0x105d2, last: 0x105d3, age: "16.0" },
  ];

  it("builds the RD1 set from the stub seams as merged ranges", () => {
    // Act
    const data = buildPrivacyNfcSkipData(entries, SHA256, {
      isUnassigned: (codePoint) => unassigned.has(codePoint),
      normalizeToNfd: stubNfd,
    });

    // Assert: part (a) 0378 to 037A merged and FFFE; part (b) 0897 (class),
    // 105C9 (decomposition), and 105D2 (component); 105D3 has none of the
    // three properties; 0898 and 1F00 have Age 14.0, the baseline, and 0307 and
    // 03B1 are components of Age 1.1, so all four are excluded.
    expect(data.ranges).toEqual([
      [0x0378, 0x037a],
      [0x0897, 0x0897],
      [0xfffe, 0xfffe],
      [0x105c9, 0x105c9],
      [0x105d2, 0x105d2],
    ]);
    expect(data.schema_version).toBe(1);
    expect(data.unicode_version).toBe(PRIVACY_NFC_SKIP_UNICODE_VERSION);
    expect(data.baseline_unicode_version).toBe(
      PRIVACY_NFC_BASELINE_UNICODE_VERSION,
    );
    expect(data.generator).toBe(PRIVACY_NFC_SKIP_GENERATOR);
    expect(data.age_source).toBe(PRIVACY_NFC_SKIP_AGE_SOURCE);
    expect(data.age_source_sha256).toBe(SHA256);
    expect(data.description).toContain(PRIVACY_NFC_BASELINE_UNICODE_VERSION);
  });

  it("merges adjacent code points across both parts into one range", () => {
    // Arrange: 0897 is unassigned in this stub, beside the mark 0898 of Age 16.0.
    const data = buildPrivacyNfcSkipData(
      [{ first: 0x0898, last: 0x0898, age: "16.0" }],
      SHA256,
      {
        isUnassigned: (codePoint) => codePoint === 0x0897,
        normalizeToNfd: stubNfd,
      },
    );

    // Assert
    expect(data.ranges).toEqual([[0x0897, 0x0898]]);
  });

  it("uses the runtime seams by default (structure only)", () => {
    // Act
    const data = buildPrivacyNfcSkipData([], SHA256);

    // Assert: structure only, never a literal range of the runtime data.
    expect(data.ranges.length).toBeGreaterThan(0);
    let previousEnd = -2;
    for (const [start, end] of data.ranges) {
      expect(start).toBeGreaterThan(previousEnd + 1);
      expect(end).toBeGreaterThanOrEqual(start);
      expect(start <= 0xdfff && end >= 0xd800).toBe(false);
      previousEnd = end;
    }
  });
});

describe("serializePrivacyNfcSkipData", () => {
  const fixed: PrivacyNfcSkipData = {
    schema_version: 1,
    description: "synthetic description",
    unicode_version: "17.0",
    baseline_unicode_version: "14.0",
    generator: "synthetic-generator.ts",
    age_source: "synthetic-age.txt",
    age_source_sha256: SHA256,
    ranges: [
      [0x0378, 0x0379],
      [0x105c9, 0x105c9],
    ],
  };

  it("writes two-space JSON with XXXX-YYYY ranges and a final line feed", () => {
    expect(serializePrivacyNfcSkipData(fixed)).toBe(
      [
        "{",
        '  "schema_version": 1,',
        '  "description": "synthetic description",',
        '  "unicode_version": "17.0",',
        '  "baseline_unicode_version": "14.0",',
        '  "generator": "synthetic-generator.ts",',
        '  "age_source": "synthetic-age.txt",',
        `  "age_source_sha256": "${SHA256}",`,
        '  "ranges": [',
        '    "0378-0379",',
        '    "105C9-105C9"',
        "  ]",
        "}",
        "",
      ].join("\n"),
    );
  });

  it("is stable for a fixed input and parses back to the same ranges", () => {
    const first = serializePrivacyNfcSkipData(fixed);
    expect(serializePrivacyNfcSkipData(fixed)).toBe(first);
    expect(parsePrivacyNfcSkipData(JSON.parse(first))).toEqual(fixed.ranges);
  });
});

describe("parsePrivacyNfcSkipData", () => {
  it("returns the ranges for a valid document", () => {
    expect(parsePrivacyNfcSkipData(validDocument())).toEqual([
      [0x0378, 0x0379],
      [0x105c9, 0x105d2],
    ]);
  });

  const violations: ReadonlyArray<readonly [string, unknown]> = [
    ["a non-object document", [1]],
    ["schema_version 2", validDocument({ schema_version: 2 })],
    ["an empty description", validDocument({ description: "" })],
    ["an empty unicode_version", validDocument({ unicode_version: "" })],
    [
      "a malformed baseline_unicode_version",
      validDocument({ baseline_unicode_version: "14" }),
    ],
    ["an empty generator", validDocument({ generator: "" })],
    ["an empty age_source", validDocument({ age_source: "" })],
    [
      "an uppercase age_source_sha256",
      validDocument({ age_source_sha256: SHA256.toUpperCase() }),
    ],
    [
      "a short age_source_sha256",
      validDocument({ age_source_sha256: SHA256.slice(1) }),
    ],
    ["an empty ranges array", validDocument({ ranges: [] })],
    ["a non-string range", validDocument({ ranges: [888] })],
    ["a lowercase range", validDocument({ ranges: ["0378-037a"] })],
    ["a three-digit range", validDocument({ ranges: ["378-0379"] })],
    [
      "a range with a trailing line feed",
      validDocument({ ranges: ["0378-0379\n"] }),
    ],
    ["a range start above its end", validDocument({ ranges: ["0379-0378"] })],
    [
      "a range end above U+10FFFF",
      validDocument({ ranges: ["10FFFF-110000"] }),
    ],
    [
      "a range touching the surrogates",
      validDocument({ ranges: ["D7FF-D800"] }),
    ],
    [
      "ranges out of order",
      validDocument({ ranges: ["105C9-105D2", "0378-0379"] }),
    ],
    [
      "adjacent ranges left unmerged",
      validDocument({ ranges: ["0378-0379", "037A-037A"] }),
    ],
  ];

  it.each(violations)("throws for %s", (_label, document) => {
    expect(() => parsePrivacyNfcSkipData(document)).toThrow(
      new RegExp(`^${ERROR_PREFIX}`),
    );
  });
});

describe("holdsNfcSkipCodePoint", () => {
  const ranges: ReadonlyArray<readonly [number, number]> = [
    [0x0010, 0x0020],
    [0x0030, 0x0030],
    [0x10000, 0x10005],
  ];

  it.each([
    [0x000f, false],
    [0x0010, true],
    [0x0020, true],
    [0x0021, false],
    [0x002f, false],
    [0x0030, true],
    [0x0031, false],
    [0xffff, false],
    [0x10000, true],
    [0x10005, true],
    [0x10006, false],
  ] as const)(
    "finds code point %d at the range boundary: %s",
    (codePoint, held) => {
      expect(holdsNfcSkipCodePoint(char(codePoint), ranges)).toBe(held);
    },
  );

  it("finds a held code point after ordinary text", () => {
    expect(holdsNfcSkipCodePoint(`abc${char(0x10003)}`, ranges)).toBe(true);
  });

  it("is false for empty text, an unpaired surrogate, and empty ranges", () => {
    expect(holdsNfcSkipCodePoint("", ranges)).toBe(false);
    expect(holdsNfcSkipCodePoint(String.fromCharCode(0xd800), ranges)).toBe(
      false,
    );
    expect(holdsNfcSkipCodePoint(char(0x0010), [])).toBe(false);
  });
});

describe("committed data file", () => {
  it("pins the committed NFC skip data facts", () => {
    // Arrange
    const text = new RealPushDownFileSystem().readTextFile(
      `${EXTENSION_ROOT}/src/lib/push-down/push-down-privacy-nfc-skip.json`,
    );
    const committed = JSON.parse(text) as {
      readonly unicode_version: string;
      readonly baseline_unicode_version: string;
    };
    const ranges = parsePrivacyNfcSkipData(JSON.parse(text));
    const held = (codePoint: number): boolean =>
      holdsNfcSkipCodePoint(char(codePoint), ranges);

    // Assert: facts of the committed file only, never of the running runtime.
    expect(committed.unicode_version).toBe("17.0");
    expect(committed.baseline_unicode_version).toBe(
      PRIVACY_NFC_BASELINE_UNICODE_VERSION,
    );
    expect(
      [0x105c9, 0x105d2, 0x16d67, 0x16d68, 0x0897, 0x0378, 0xfffe].filter(
        (codePoint) => !held(codePoint),
      ),
    ).toEqual([]);
    expect(
      [0x0041, 0x0061, 0x00e4, 0x0308, 0x0323].filter((codePoint) =>
        held(codePoint),
      ),
    ).toEqual([]);
    expect(PRIVACY_NFC_SKIP_RANGES).toHaveLength(ranges.length);
    expect(PRIVACY_NFC_SKIP_RANGES).toEqual(ranges);
  });
});
