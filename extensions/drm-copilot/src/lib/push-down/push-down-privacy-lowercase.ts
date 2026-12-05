/**
 * Pinned lowercase data of the PD5 privacy normalization (issue #1272).
 *
 * Purpose:
 *     Build, serialize, and parse the tracked data file
 *     `push-down-privacy-lowercase.json`, which maps each non-ASCII code point
 *     to its lowercase code point under a pinned Unicode version. The PD5
 *     normalization of both privacy guards reads that file instead of the
 *     case data of the running runtime, so the TypeScript guard and the
 *     PowerShell scanner lower every code point identically.
 *
 * Invariants / Constraints:
 *     - Scope: every code point above U+007F, surrogates excluded, whose
 *       lowercase is exactly one code point different from itself (the
 *       one-code-point rule). U+0130 lowers to two code points, so it is not
 *       in the data; the guards map it to U+0069 by an explicit override.
 *     - Keys and values are uppercase hexadecimal of 4 to 6 digits, and the
 *       serialized mappings are in ascending code-point order.
 *     - `parsePrivacyLowercaseData` applies the same checks as
 *       `ConvertFrom-PushDownPrivacyLowercaseData` in
 *       `scripts/ci/PushDownPrivacyScan.psm1` and throws on a violation.
 *     - Every function is pure; the generator entry point owns all I/O.
 *     - `PRIVACY_LOWERCASE_MAP` is the parsed committed data file, imported
 *       as JSON (bundled by esbuild), so no file is read at run time.
 */

import lowercaseData from "./push-down-privacy-lowercase.json";

/** Unicode version that the committed data file is generated from. */
export const PRIVACY_LOWERCASE_UNICODE_VERSION = "17.0";

/** Repository-relative path of the generator entry point. */
export const PRIVACY_LOWERCASE_GENERATOR =
  "extensions/drm-copilot/src/tools/generate-privacy-lowercase-data.ts";

/** Prefix of every parse error message. */
const ERROR_PREFIX = "push-down privacy lowercase data:";

/** Text of the `description` key of the data file. */
const PRIVACY_LOWERCASE_DESCRIPTION =
  "Generated file; do not edit by hand. Lowercase mapping of the PD5 privacy " +
  "normalization (issue #1272), pinned to Unicode 17.0. Regenerate it with " +
  "the generator named by the generator key, bundled with esbuild to " +
  "out/tools/ and run with node on a runtime whose Unicode version is 17.0. " +
  "Scope: every code point above U+007F, surrogates excluded, whose lowercase " +
  "is exactly one code point different from itself. U+0130 is outside that " +
  "rule and is lowered to U+0069 by the override in both guards.";

/** Shape of the data file. */
export interface PrivacyLowercaseData {
  readonly schema_version: number;
  readonly description: string;
  readonly unicode_version: string;
  readonly generator: string;
  /** Pairs of source and lowercase code points, ascending by source. */
  readonly mappings: ReadonlyArray<readonly [number, number]>;
}

/** Lowers the text of one code point; the default is `toLowerCase`. */
export type LowerCodePointText = (text: string) => string;

/** Format of a key or value: uppercase hexadecimal of 4 to 6 digits. */
const CODE_POINT_FORMAT = /^[0-9A-F]{4,6}$/;

/**
 * Return whether a number is a surrogate code point.
 *
 * @param codePoint Code point to test.
 * @returns `true` for U+D800 to U+DFFF.
 */
function isSurrogate(codePoint: number): boolean {
  return codePoint >= 0xd800 && codePoint <= 0xdfff;
}

/**
 * Format a code point as uppercase hexadecimal of at least 4 digits.
 *
 * @param codePoint Code point to format.
 * @returns The formatted code point.
 */
function formatCodePoint(codePoint: number): string {
  return codePoint.toString(16).toUpperCase().padStart(4, "0");
}

/**
 * Build the lowercase data from a lowering function.
 *
 * @param lower Lowers the text of one code point; defaults to
 *   `String.prototype.toLowerCase` of the running runtime.
 * @returns The data, with mappings ascending by source code point.
 */
export function buildPrivacyLowercaseData(
  lower: LowerCodePointText = (text) => text.toLowerCase(),
): PrivacyLowercaseData {
  const mappings: Array<readonly [number, number]> = [];
  for (let codePoint = 0x80; codePoint <= 0x10ffff; codePoint += 1) {
    if (isSurrogate(codePoint)) {
      continue;
    }
    const lowered = lower(String.fromCodePoint(codePoint));
    const target = Number(lowered.codePointAt(0));
    if (
      Array.from(lowered).length === 1 &&
      target !== codePoint &&
      !isSurrogate(target)
    ) {
      mappings.push([codePoint, target]);
    }
  }
  return {
    schema_version: 1,
    description: PRIVACY_LOWERCASE_DESCRIPTION,
    unicode_version: PRIVACY_LOWERCASE_UNICODE_VERSION,
    generator: PRIVACY_LOWERCASE_GENERATOR,
    mappings,
  };
}

/**
 * Serialize the data as two-space JSON with a final line feed.
 *
 * The mappings object is written in ascending code-point order; the text is
 * built explicitly because a JavaScript object orders integer-like keys such
 * as `10400` before other keys.
 *
 * @param data Data to serialize.
 * @returns The JSON text.
 */
export function serializePrivacyLowercaseData(
  data: PrivacyLowercaseData,
): string {
  const ordered = [...data.mappings].sort((left, right) => left[0] - right[0]);
  const lines = ordered.map(
    ([source, target]) =>
      `    "${formatCodePoint(source)}": "${formatCodePoint(target)}"`,
  );
  return [
    "{",
    `  "schema_version": ${JSON.stringify(data.schema_version)},`,
    `  "description": ${JSON.stringify(data.description)},`,
    `  "unicode_version": ${JSON.stringify(data.unicode_version)},`,
    `  "generator": ${JSON.stringify(data.generator)},`,
    lines.length === 0 ? '  "mappings": {}' : '  "mappings": {',
    ...(lines.length === 0 ? [] : [lines.join(",\n"), "  }"]),
    "}",
    "",
  ].join("\n");
}

/**
 * Parse one key or value of the mappings object.
 *
 * @param text Key or value text.
 * @param role `key` or `value`, used in the error message.
 * @returns The code point.
 * @throws Error when the text is not a code point in the required format.
 */
function parseCodePoint(text: unknown, role: string): number {
  if (typeof text !== "string" || !CODE_POINT_FORMAT.test(text)) {
    throw new Error(
      `${ERROR_PREFIX} a mapping ${role} is not 4 to 6 uppercase hexadecimal digits.`,
    );
  }
  const codePoint = Number.parseInt(text, 16);
  if (codePoint > 0x10ffff) {
    throw new Error(`${ERROR_PREFIX} a mapping ${role} is above U+10FFFF.`);
  }
  if (isSurrogate(codePoint)) {
    throw new Error(`${ERROR_PREFIX} a mapping ${role} is a surrogate.`);
  }
  return codePoint;
}

/**
 * Return whether a value is a non-empty string.
 *
 * @param value Value to test.
 * @returns `true` for a string with at least one character.
 */
function isNonEmptyString(value: unknown): value is string {
  return typeof value === "string" && value.length > 0;
}

/**
 * Validate the parsed data file and return its mappings.
 *
 * @param data Parsed JSON of the data file.
 * @returns A read-only map from source code point to lowercase code point.
 * @throws Error with a message beginning `push-down privacy lowercase data:`
 *   when the schema version is not 1, `unicode_version` or `generator` is
 *   empty, `mappings` is empty or not an object, a key or value is not 4 to 6
 *   uppercase hexadecimal digits or not a non-surrogate code point, a key is
 *   at or below U+007F, or a value equals its key.
 */
export function parsePrivacyLowercaseData(
  data: unknown,
): ReadonlyMap<number, number> {
  if (typeof data !== "object" || data === null || Array.isArray(data)) {
    throw new Error(`${ERROR_PREFIX} the document is not an object.`);
  }
  const document = data as Record<string, unknown>;
  if (document["schema_version"] !== 1) {
    throw new Error(`${ERROR_PREFIX} schema_version must be 1.`);
  }
  if (!isNonEmptyString(document["unicode_version"])) {
    throw new Error(`${ERROR_PREFIX} unicode_version must be non-empty.`);
  }
  if (!isNonEmptyString(document["generator"])) {
    throw new Error(`${ERROR_PREFIX} generator must be non-empty.`);
  }
  const mappings = document["mappings"];
  if (
    typeof mappings !== "object" ||
    mappings === null ||
    Array.isArray(mappings) ||
    Object.keys(mappings).length === 0
  ) {
    throw new Error(`${ERROR_PREFIX} mappings must be a non-empty object.`);
  }
  const result = new Map<number, number>();
  for (const [keyText, valueText] of Object.entries(mappings)) {
    const key = parseCodePoint(keyText, "key");
    const value = parseCodePoint(valueText, "value");
    if (key <= 0x7f) {
      throw new Error(`${ERROR_PREFIX} a mapping key is at or below U+007F.`);
    }
    if (value === key) {
      throw new Error(`${ERROR_PREFIX} a mapping value equals its key.`);
    }
    result.set(key, value);
  }
  return result;
}

/**
 * The pinned lowercase mapping of the PD5 normalization: the committed data
 * file `push-down-privacy-lowercase.json`, parsed and validated at import.
 */
export const PRIVACY_LOWERCASE_MAP: ReadonlyMap<number, number> =
  parsePrivacyLowercaseData(lowercaseData);
