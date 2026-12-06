/**
 * Pinned NFC skip set of the PD5 privacy normalization (issue #1272).
 *
 * Purpose:
 *     Build, serialize, parse, and query the tracked data file
 *     `push-down-privacy-nfc-skip.json`. Both privacy guards skip Unicode NFC
 *     for a text that holds a code point of that file, so the TypeScript guard
 *     and the PowerShell scanner compose identically on every runtime whose
 *     normalization data is at the baseline Unicode version or later.
 *
 * Invariants / Constraints:
 *     - The skip set S is the union of (a) every code point whose
 *       General_Category is Cn (unassigned, noncharacters included) in
 *       Unicode 17.0 and (b) every code point whose Age is later than
 *       `PRIVACY_NFC_BASELINE_UNICODE_VERSION` and that has a canonical
 *       decomposition, has a non-zero canonical combining class, or occurs in
 *       the canonical decomposition of any code point. Under the Unicode
 *       normalization stability policies, a runtime whose data is at the
 *       baseline or later returns the same NFC for text holding no code point
 *       of S.
 *     - The ranges are uppercase hexadecimal `XXXX-YYYY` strings of 4 to 6
 *       digits, ascending and merged, and never touch U+D800 to U+DFFF.
 *     - `parsePrivacyNfcSkipData` applies the same checks as
 *       `ConvertFrom-PushDownPrivacyNfcSkipData` in
 *       `scripts/ci/PushDownPrivacyScan.psm1` and throws on a violation.
 *     - Every function is pure; the generator entry point owns all I/O, and
 *       the runtime data is reached only through the injected seams.
 *     - `PRIVACY_NFC_SKIP_RANGES` is the parsed committed data file, imported
 *       as JSON (bundled by esbuild), so no file is read at run time.
 */

import nfcSkipData from "./push-down-privacy-nfc-skip.json";

/** Unicode version that the committed data file is generated from. */
export const PRIVACY_NFC_SKIP_UNICODE_VERSION = "17.0";

/**
 * Baseline Unicode version B: the lowest normalization-data version of the
 * runtimes that run a guard or its tests, capped at 14.0 (issue #1272).
 */
export const PRIVACY_NFC_BASELINE_UNICODE_VERSION = "14.0";

/** File name of the Unicode Character Database age source. */
export const PRIVACY_NFC_SKIP_AGE_SOURCE = "DerivedAge-17.0.0.txt";

/** Repository-relative path of the generator entry point. */
export const PRIVACY_NFC_SKIP_GENERATOR =
  "extensions/drm-harness/src/tools/generate-privacy-lowercase-data.ts";

/** Prefix of every parse and build error message. */
const ERROR_PREFIX = "push-down privacy NFC skip data:";

/** Header line that the age source must start with. */
const AGE_SOURCE_HEADER = `# ${PRIVACY_NFC_SKIP_AGE_SOURCE}`;

/** Text of the `description` key of the data file. */
const PRIVACY_NFC_SKIP_DESCRIPTION =
  "Generated file; do not edit by hand. NFC skip set of the PD5 privacy " +
  "normalization (issue #1272): both guards skip Unicode NFC for a text that " +
  "holds a code point of these ranges. The set is every code point whose " +
  "General_Category is Cn in Unicode 17.0, and every code point whose Age is " +
  `later than the baseline Unicode version ${PRIVACY_NFC_BASELINE_UNICODE_VERSION} ` +
  "and that has a canonical decomposition, has a non-zero canonical combining " +
  "class, or occurs in the canonical decomposition of any code point. " +
  "Regenerate it with the generator named by the generator key, bundled with " +
  "esbuild to out/tools/ and run with node on a runtime whose Unicode version " +
  `is 17.0, passing the age source ${PRIVACY_NFC_SKIP_AGE_SOURCE} as the first argument.`;

/** One line of the age source: a code point range and its Age. */
export interface DerivedAgeEntry {
  readonly first: number;
  readonly last: number;
  readonly age: string;
}

/** A closed code point range, `[start, end]`. */
export type CodePointRange = readonly [number, number];

/** Shape of the data file. */
export interface PrivacyNfcSkipData {
  readonly schema_version: number;
  readonly description: string;
  readonly unicode_version: string;
  readonly baseline_unicode_version: string;
  readonly generator: string;
  readonly age_source: string;
  readonly age_source_sha256: string;
  /** Merged ranges, ascending by start. */
  readonly ranges: ReadonlyArray<CodePointRange>;
}

/** Returns whether a code point is unassigned (General_Category Cn). */
export type IsUnassignedCodePoint = (codePoint: number) => boolean;

/** Normalizes a text to NFD. */
export type NormalizeToNfd = (text: string) => string;

/** Runtime seams of `buildPrivacyNfcSkipData`. */
export interface PrivacyNfcSkipSeams {
  readonly isUnassigned?: IsUnassignedCodePoint;
  readonly normalizeToNfd?: NormalizeToNfd;
}

/** Format of one range: two code points of 4 to 6 uppercase hex digits. */
const RANGE_FORMAT = /^([0-9A-F]{4,6})-([0-9A-F]{4,6})$/;

/** Format of the age source SHA-256: 64 lowercase hexadecimal digits. */
const SHA256_FORMAT = /^[0-9a-f]{64}$/;

/** Format of a Unicode version such as `14.0`. */
const VERSION_FORMAT = /^[0-9]+\.[0-9]+$/;

/** Format of one data line of the age source after its comment is removed. */
const AGE_LINE_FORMAT =
  /^([0-9A-F]{4,6})(?:\.\.([0-9A-F]{4,6}))?\s*;\s*([0-9]+\.[0-9]+)$/;

/** Lowest and highest code points of a combining class: U+0334 and U+0345. */
const LOWEST_CLASS_MARK = String.fromCharCode(0x0334);
const HIGHEST_CLASS_MARK = String.fromCharCode(0x0345);

/** Default Cn test: the General_Category data of the running runtime. */
function isUnassignedByRuntime(codePoint: number): boolean {
  return /^\p{Cn}$/u.test(String.fromCodePoint(codePoint));
}

/** Return whether a number is a surrogate code point (U+D800 to U+DFFF). */
function isSurrogate(codePoint: number): boolean {
  return codePoint >= 0xd800 && codePoint <= 0xdfff;
}

/** Return whether a code point is a noncharacter (U+FDD0 to U+FDEF, xFFFE, xFFFF). */
function isNoncharacter(codePoint: number): boolean {
  return (
    (codePoint >= 0xfdd0 && codePoint <= 0xfdef) ||
    (codePoint & 0xfffe) === 0xfffe
  );
}

/**
 * Compare two Unicode versions of the form `major.minor`.
 *
 * @param left First version.
 * @param right Second version.
 * @returns A negative number, zero, or a positive number.
 */
export function compareUnicodeVersion(left: string, right: string): number {
  const [leftMajor = 0, leftMinor = 0] = left.split(".").map(Number);
  const [rightMajor = 0, rightMinor = 0] = right.split(".").map(Number);
  return leftMajor - rightMajor || leftMinor - rightMinor;
}

/** Format a code point as uppercase hexadecimal of at least 4 digits. */
function formatCodePoint(codePoint: number): string {
  return codePoint.toString(16).toUpperCase().padStart(4, "0");
}

/**
 * Parse the age source `DerivedAge.txt` of Unicode 17.0.0.
 *
 * @param text Text of the age source.
 * @returns One entry per data line, in file order.
 * @throws Error when the first line is not `# DerivedAge-17.0.0.txt` or a
 *   data line is malformed.
 */
export function parseDerivedAge(text: string): ReadonlyArray<DerivedAgeEntry> {
  const lines = text.split("\n").map((line) => line.replace(/\r$/, ""));
  if (lines[0] !== AGE_SOURCE_HEADER) {
    throw new Error(
      `${ERROR_PREFIX} the age source does not start with the line ${AGE_SOURCE_HEADER}.`,
    );
  }
  const entries: DerivedAgeEntry[] = [];
  for (const line of lines) {
    const data = line.replace(/#.*$/, "").trim();
    if (data.length === 0) {
      continue;
    }
    const match = AGE_LINE_FORMAT.exec(data);
    if (match === null) {
      throw new Error(`${ERROR_PREFIX} an age source line is malformed.`);
    }
    const first = Number.parseInt(String(match[1]), 16);
    const last = match[2] === undefined ? first : Number.parseInt(match[2], 16);
    entries.push({ first, last, age: String(match[3]) });
  }
  return entries;
}

/**
 * Return the code points on which the age source and the runtime disagree:
 * listed in the age source but unassigned at run time, or assigned at run
 * time but not listed. Noncharacters are listed but Cn, so they are ignored.
 *
 * @param entries Parsed age source.
 * @param isUnassigned Cn test; defaults to the runtime `\p{Cn}`.
 * @returns The disagreeing code points, ascending.
 */
export function findAgeSourceRuntimeMismatch(
  entries: ReadonlyArray<DerivedAgeEntry>,
  isUnassigned: IsUnassignedCodePoint = isUnassignedByRuntime,
): ReadonlyArray<number> {
  const listed = new Set<number>();
  for (const entry of entries) {
    for (let codePoint = entry.first; codePoint <= entry.last; codePoint += 1) {
      listed.add(codePoint);
    }
  }
  const mismatch: number[] = [];
  for (let codePoint = 0; codePoint <= 0x10ffff; codePoint += 1) {
    if (
      !isNoncharacter(codePoint) &&
      listed.has(codePoint) === isUnassigned(codePoint)
    ) {
      mismatch.push(codePoint);
    }
  }
  return mismatch;
}

/**
 * Return whether a code point has a non-zero canonical combining class,
 * observed through canonical reordering against U+0334 (class 1) and U+0345
 * (class 240).
 *
 * @param text Text of one code point.
 * @param normalizeToNfd NFD seam.
 * @returns `true` when either probe is reordered.
 */
function hasNonZeroCombiningClass(
  text: string,
  normalizeToNfd: NormalizeToNfd,
): boolean {
  const afterMark = text + LOWEST_CLASS_MARK;
  const beforeMark = HIGHEST_CLASS_MARK + text;
  return (
    normalizeToNfd(afterMark) !== afterMark ||
    normalizeToNfd(beforeMark) !== beforeMark
  );
}

/** Merge ascending code points without duplicates into closed ranges. */
function mergeRanges(
  codePoints: ReadonlyArray<number>,
): ReadonlyArray<CodePointRange> {
  const ranges: Array<[number, number]> = [];
  for (const codePoint of codePoints) {
    const last = ranges[ranges.length - 1];
    if (last !== undefined && last[1] + 1 === codePoint) {
      last[1] = codePoint;
    } else {
      ranges.push([codePoint, codePoint]);
    }
  }
  return ranges;
}

/**
 * Build the NFC skip data from the parsed age source.
 *
 * @param entries Parsed age source.
 * @param ageSourceSha256 Lowercase hexadecimal SHA-256 of the age source.
 * @param seams Cn test and NFD seams; default to the running runtime.
 * @returns The data with merged ranges.
 */
export function buildPrivacyNfcSkipData(
  entries: ReadonlyArray<DerivedAgeEntry>,
  ageSourceSha256: string,
  seams: PrivacyNfcSkipSeams = {},
): PrivacyNfcSkipData {
  const isUnassigned = seams.isUnassigned ?? isUnassignedByRuntime;
  const normalizeToNfd =
    seams.normalizeToNfd ?? ((text: string): string => text.normalize("NFD"));
  const skipped = new Set<number>();
  const components = new Set<number>();
  for (let codePoint = 0; codePoint <= 0x10ffff; codePoint += 1) {
    if (isSurrogate(codePoint)) {
      continue;
    }
    if (isUnassigned(codePoint)) {
      skipped.add(codePoint);
      continue;
    }
    const text = String.fromCodePoint(codePoint);
    const decomposed = normalizeToNfd(text);
    if (decomposed !== text) {
      for (const part of decomposed) {
        components.add(Number(part.codePointAt(0)));
      }
    }
  }
  for (const entry of entries) {
    if (
      compareUnicodeVersion(entry.age, PRIVACY_NFC_BASELINE_UNICODE_VERSION) <=
      0
    ) {
      continue;
    }
    for (let codePoint = entry.first; codePoint <= entry.last; codePoint += 1) {
      if (isSurrogate(codePoint)) {
        continue;
      }
      const text = String.fromCodePoint(codePoint);
      if (
        components.has(codePoint) ||
        normalizeToNfd(text) !== text ||
        hasNonZeroCombiningClass(text, normalizeToNfd)
      ) {
        skipped.add(codePoint);
      }
    }
  }
  return {
    schema_version: 1,
    description: PRIVACY_NFC_SKIP_DESCRIPTION,
    unicode_version: PRIVACY_NFC_SKIP_UNICODE_VERSION,
    baseline_unicode_version: PRIVACY_NFC_BASELINE_UNICODE_VERSION,
    generator: PRIVACY_NFC_SKIP_GENERATOR,
    age_source: PRIVACY_NFC_SKIP_AGE_SOURCE,
    age_source_sha256: ageSourceSha256,
    ranges: mergeRanges([...skipped].sort((left, right) => left - right)),
  };
}

/**
 * Serialize the data as two-space JSON with a final line feed.
 *
 * @param data Data to serialize.
 * @returns The JSON text.
 */
export function serializePrivacyNfcSkipData(data: PrivacyNfcSkipData): string {
  const document = {
    schema_version: data.schema_version,
    description: data.description,
    unicode_version: data.unicode_version,
    baseline_unicode_version: data.baseline_unicode_version,
    generator: data.generator,
    age_source: data.age_source,
    age_source_sha256: data.age_source_sha256,
    ranges: data.ranges.map(
      ([start, end]) => `${formatCodePoint(start)}-${formatCodePoint(end)}`,
    ),
  };
  return `${JSON.stringify(document, null, 2)}\n`;
}

/** Return whether a value is a string with at least one character. */
function isNonEmptyString(value: unknown): value is string {
  return typeof value === "string" && value.length > 0;
}

/**
 * Parse one range string.
 *
 * @param text Range text.
 * @param previousEnd End of the previous range, or `-2` for the first.
 * @returns The range.
 * @throws Error when the range is malformed, reversed, above U+10FFFF,
 *   touches the surrogates, or is not ascending and merged.
 */
function parseRange(text: unknown, previousEnd: number): CodePointRange {
  const match = typeof text === "string" ? RANGE_FORMAT.exec(text) : null;
  if (match === null) {
    throw new Error(
      `${ERROR_PREFIX} a range is not two code points of 4 to 6 uppercase hexadecimal digits.`,
    );
  }
  const start = Number.parseInt(String(match[1]), 16);
  const end = Number.parseInt(String(match[2]), 16);
  if (start > end) {
    throw new Error(`${ERROR_PREFIX} a range start is above its end.`);
  }
  if (end > 0x10ffff) {
    throw new Error(`${ERROR_PREFIX} a range end is above U+10FFFF.`);
  }
  if (start <= 0xdfff && end >= 0xd800) {
    throw new Error(`${ERROR_PREFIX} a range touches the surrogates.`);
  }
  if (start <= previousEnd + 1) {
    throw new Error(`${ERROR_PREFIX} the ranges are not ascending and merged.`);
  }
  return [start, end];
}

/**
 * Validate the parsed data file and return its ranges.
 *
 * @param data Parsed JSON of the data file.
 * @returns The ranges, ascending and merged.
 * @throws Error with a message beginning `push-down privacy NFC skip data:`
 *   when the schema version is not 1, a text key is empty, the baseline
 *   version is not `major.minor`, the SHA-256 is not 64 lowercase hexadecimal
 *   digits, `ranges` is not a non-empty array, or a range is invalid.
 */
export function parsePrivacyNfcSkipData(
  data: unknown,
): ReadonlyArray<CodePointRange> {
  if (typeof data !== "object" || data === null || Array.isArray(data)) {
    throw new Error(`${ERROR_PREFIX} the document is not an object.`);
  }
  const document = data as Record<string, unknown>;
  if (document["schema_version"] !== 1) {
    throw new Error(`${ERROR_PREFIX} schema_version must be 1.`);
  }
  for (const key of [
    "description",
    "unicode_version",
    "generator",
    "age_source",
  ]) {
    if (!isNonEmptyString(document[key])) {
      throw new Error(`${ERROR_PREFIX} ${key} must be non-empty.`);
    }
  }
  const baseline = document["baseline_unicode_version"];
  if (typeof baseline !== "string" || !VERSION_FORMAT.test(baseline)) {
    throw new Error(
      `${ERROR_PREFIX} baseline_unicode_version must be a major.minor version.`,
    );
  }
  const sha256 = document["age_source_sha256"];
  if (typeof sha256 !== "string" || !SHA256_FORMAT.test(sha256)) {
    throw new Error(
      `${ERROR_PREFIX} age_source_sha256 must be 64 lowercase hexadecimal digits.`,
    );
  }
  const ranges = document["ranges"];
  if (!Array.isArray(ranges) || ranges.length === 0) {
    throw new Error(`${ERROR_PREFIX} ranges must be a non-empty array.`);
  }
  const result: CodePointRange[] = [];
  let previousEnd = -2;
  for (const text of ranges) {
    const range = parseRange(text, previousEnd);
    result.push(range);
    previousEnd = range[1];
  }
  return result;
}

/**
 * The pinned NFC skip set of the PD5 normalization: the committed data file
 * `push-down-privacy-nfc-skip.json`, parsed and validated at import.
 */
export const PRIVACY_NFC_SKIP_RANGES: ReadonlyArray<CodePointRange> =
  parsePrivacyNfcSkipData(nfcSkipData);

/** Return whether a range of the ascending, merged ranges holds a code point (binary search). */
function rangesContain(
  ranges: ReadonlyArray<CodePointRange>,
  codePoint: number,
): boolean {
  let low = 0;
  let high = ranges.length - 1;
  while (low <= high) {
    const middle = (low + high) >> 1;
    const [start, end] = ranges[middle] as CodePointRange;
    if (codePoint < start) {
      high = middle - 1;
    } else if (codePoint > end) {
      low = middle + 1;
    } else {
      return true;
    }
  }
  return false;
}

/**
 * Return whether a text holds a code point of the ranges. An unpaired
 * surrogate is never in the ranges.
 *
 * @param text Text to inspect.
 * @param ranges Ranges, ascending and merged.
 * @returns `true` when any code point of the text lies in a range.
 */
export function holdsNfcSkipCodePoint(
  text: string,
  ranges: ReadonlyArray<CodePointRange>,
): boolean {
  for (const char of text) {
    if (rangesContain(ranges, Number(char.codePointAt(0)))) {
      return true;
    }
  }
  return false;
}
