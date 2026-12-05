/**
 * Privacy guard for the push-down payload (issue #1270).
 *
 * Purpose:
 *     Stop a push-down before any write when a payload file carries personal
 *     data: an absolute user-home path (PD1 to PD3), an email address that is
 *     not a noreply address (PD4), or the local git user name (PD5).
 *
 * Invariants / Constraints:
 *     - The pattern constants equal `config/push-down-privacy-patterns.json`;
 *       a Jest test pins them to that file.
 *     - A finding carries the relative path and the pattern id only; no error
 *       text repeats a matched value.
 *     - PD5 is skipped when the user name is empty, unset, unreadable, or
 *       normalizes to an empty string.
 *     - PD5 compares the user name and the text after
 *       `normalizePrivacyComparableText`, which the PowerShell scanner
 *       `ConvertTo-PushDownPrivacyComparableText` implements identically, so
 *       both guards report the same PD5 result (issue #1272).
 *     - NFC is skipped for text that holds an unpaired surrogate, U+FFFE, or
 *       a code point of the pinned skip set `push-down-privacy-nfc-skip.json`
 *       (`PRIVACY_NFC_SKIP_RANGES`), so both guards compose identically on
 *       every runtime whose normalization data is at the baseline Unicode
 *       version of that file or later. Lowering reads the pinned data file
 *       `push-down-privacy-lowercase.json` through `PRIVACY_LOWERCASE_MAP`,
 *       never the case data of the running runtime, so both guards lower
 *       every code point identically on every runtime.
 *     - The PD2 and PD3 name segment excludes an explicit whitespace class
 *       equal to the PD5 trim set instead of `\s`, whose members differ
 *       between JavaScript and .NET; every pattern has empty flags.
 */

import { type CommandRunner } from "../subprocess-runner";
import { PRIVACY_LOWERCASE_MAP } from "./push-down-privacy-lowercase";
import {
  holdsNfcSkipCodePoint,
  PRIVACY_NFC_SKIP_RANGES,
} from "./push-down-privacy-nfc-skip";

/** One privacy pattern; PD5 (`git-user-name`) has no regular expression. */
export interface PrivacyPatternDefinition {
  readonly id: string;
  readonly kind: "regex" | "git-user-name";
  readonly source?: string;
  readonly flags?: string;
}

/** Privacy patterns PD1 to PD5, in reporting order. */
export const PRIVACY_PATTERNS: ReadonlyArray<PrivacyPatternDefinition> = [
  {
    id: "PD1",
    kind: "regex",
    source: "[A-Za-z]:[\\\\/]+[Uu][Ss][Ee][Rr][Ss][\\\\/]+[A-Za-z0-9]",
    flags: "",
  },
  {
    id: "PD2",
    kind: "regex",
    source:
      "/Users/[A-Za-z0-9][^/\\t\\n\\v\\f\\r \\u0085\\u00A0\\u1680\\u2000-\\u200A\\u2028\\u2029\\u202F\\u205F\\u3000\\uFEFF]*/",
    flags: "",
  },
  {
    id: "PD3",
    kind: "regex",
    source:
      "/home/[A-Za-z0-9][^/\\t\\n\\v\\f\\r \\u0085\\u00A0\\u1680\\u2000-\\u200A\\u2028\\u2029\\u202F\\u205F\\u3000\\uFEFF]*/",
    flags: "",
  },
  {
    id: "PD4",
    kind: "regex",
    source: "[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}",
    flags: "",
  },
  { id: "PD5", kind: "git-user-name" },
];

/** Allow rules: a PD4 match containing `noreply` is not a finding. */
export const PRIVACY_ALLOW_RULES: ReadonlyArray<{
  readonly patternId: string;
  readonly rule: "noreply";
}> = [{ patternId: "PD4", rule: "noreply" }];

/** One privacy finding: the relative path and the pattern id, never text. */
export interface PrivacyFinding {
  readonly relativePath: string;
  readonly patternId: string;
}

/** One text to scan with the relative path reported for its findings. */
export interface PrivacyScanEntry {
  readonly relativePath: string;
  readonly text: string;
}

/**
 * Return true when a PD4 match is allowed by the noreply rule.
 *
 * @param patternId Pattern id of the match.
 * @param matched Matched address text.
 * @returns Whether the match is allowed.
 */
function isAllowed(patternId: string, matched: string): boolean {
  return PRIVACY_ALLOW_RULES.some(
    (rule) => rule.patternId === patternId && /noreply/i.test(matched),
  );
}

/**
 * Return true when the pattern matches the text and no allow rule covers
 * every match.
 *
 * @param pattern Regex pattern definition.
 * @param text Text to scan.
 * @returns Whether the text holds a finding for the pattern.
 */
function regexFinds(pattern: PrivacyPatternDefinition, text: string): boolean {
  const regex = new RegExp(pattern.source ?? "", `${pattern.flags ?? ""}g`);
  for (const match of text.matchAll(regex)) {
    if (!isAllowed(pattern.id, match[0])) {
      return true;
    }
  }
  return false;
}

/**
 * Code points stripped from both ends by `normalizePrivacyComparableText`.
 * The set is explicit so that neither `String.prototype.trim` nor the .NET
 * `String.Trim()` decides it.
 */
const PRIVACY_TRIM_CODE_POINTS: ReadonlySet<number> = new Set([
  0x0009, 0x000a, 0x000b, 0x000c, 0x000d, 0x0020, 0x0085, 0x00a0, 0x1680,
  0x2000, 0x2001, 0x2002, 0x2003, 0x2004, 0x2005, 0x2006, 0x2007, 0x2008,
  0x2009, 0x200a, 0x2028, 0x2029, 0x202f, 0x205f, 0x3000, 0xfeff,
]);

/**
 * Matches text for which NFC is skipped by structure: an unpaired surrogate
 * code unit (paired surrogates are code points under the u flag) or U+FFFE,
 * which the .NET `String.Normalize` rejects. Text holding a code point of
 * `PRIVACY_NFC_SKIP_RANGES` is also skipped (see
 * `normalizePrivacyComparableText`).
 */
const NFC_SKIPPED = /[\p{Cs}\uFFFE]/u;

/**
 * Lower one code point without runtime case data: U+0130 maps to U+0069,
 * `A` to `Z` map to `a` to `z`, and every other code point maps through the
 * pinned data file `push-down-privacy-lowercase.json` and is kept when the
 * file does not list it. An unpaired surrogate is not listed and so passes
 * through.
 *
 * @param char One code point (or one unpaired surrogate code unit).
 * @returns The lowered code point.
 */
function lowerPrivacyCodePoint(char: string): string {
  const codePoint = Number(char.codePointAt(0));
  if (codePoint === 0x0130) {
    return "i";
  }
  if (codePoint >= 0x0041 && codePoint <= 0x005a) {
    return String.fromCharCode(codePoint + 0x0020);
  }
  const mapped = PRIVACY_LOWERCASE_MAP.get(codePoint);
  return mapped === undefined ? char : String.fromCodePoint(mapped);
}

/**
 * Normalize a text for the PD5 git-user-name comparison (issue #1272).
 *
 * Three steps, identical to `ConvertTo-PushDownPrivacyComparableText` in
 * `scripts/ci/PushDownPrivacyScan.psm1`: (1) strip leading and trailing code
 * points of the explicit trim set; (2) Unicode NFC, skipped when the text
 * holds an unpaired surrogate, U+FFFE, or a code point of the pinned skip
 * set `push-down-privacy-nfc-skip.json` (code points unassigned in Unicode
 * 17.0, and code points newer than its baseline Unicode version whose
 * decomposition, composition, or combining class could differ between
 * runtimes); (3) per-code-point lowering that
 * reads no runtime case data: U+0130 maps to U+0069, `A` to `Z` map to `a`
 * to `z`, and every other code point maps through the pinned Unicode 17.0
 * data file `push-down-privacy-lowercase.json` and is otherwise kept. No full
 * case folding is applied: U+00DF is not expanded, U+0131 stays distinct from
 * `i`, and internal whitespace is not collapsed. Cost is linear in the text
 * length.
 *
 * @param text Text to normalize.
 * @returns The normalized text.
 */
export function normalizePrivacyComparableText(text: string): string {
  let start = 0;
  let end = text.length;
  while (start < end && PRIVACY_TRIM_CODE_POINTS.has(text.charCodeAt(start))) {
    start += 1;
  }
  while (
    end > start &&
    PRIVACY_TRIM_CODE_POINTS.has(text.charCodeAt(end - 1))
  ) {
    end -= 1;
  }
  const trimmed = text.slice(start, end);
  const composed =
    NFC_SKIPPED.test(trimmed) ||
    holdsNfcSkipCodePoint(trimmed, PRIVACY_NFC_SKIP_RANGES)
      ? trimmed
      : trimmed.normalize("NFC");
  let lowered = "";
  for (const char of composed) {
    lowered += lowerPrivacyCodePoint(char);
  }
  return lowered;
}

/**
 * Scan one text and return one finding per matching pattern, in pattern
 * order.
 *
 * @param text Text to scan.
 * @param relativePath Relative path recorded on each finding.
 * @param gitUserName Git user name for PD5; a value that normalizes to an
 *   empty string, or no value, skips PD5. The name and the text are compared
 *   by ordinal containment after `normalizePrivacyComparableText`.
 * @returns The findings.
 */
export function findPrivacyFindings(
  text: string,
  relativePath: string,
  gitUserName?: string,
): PrivacyFinding[] {
  const name = normalizePrivacyComparableText(gitUserName ?? "");
  const findings: PrivacyFinding[] = [];
  for (const pattern of PRIVACY_PATTERNS) {
    const found =
      pattern.kind === "regex"
        ? regexFinds(pattern, text)
        : name.length > 0 &&
          normalizePrivacyComparableText(text).includes(name);
    if (found) {
      findings.push({ relativePath, patternId: pattern.id });
    }
  }
  return findings;
}

/**
 * Throw one error listing every finding across the entries.
 *
 * @param entries Texts with their relative paths.
 * @param gitUserName Git user name for PD5; empty or unset skips PD5.
 * @throws Error listing each finding as `<relative path> (<pattern id>)`.
 */
export function assertNoPrivacyFindings(
  entries: ReadonlyArray<PrivacyScanEntry>,
  gitUserName?: string,
): void {
  const findings = entries.flatMap((entry) =>
    findPrivacyFindings(entry.text, entry.relativePath, gitUserName),
  );
  if (findings.length === 0) {
    return;
  }
  const listed = findings
    .map((finding) => `${finding.relativePath} (${finding.patternId})`)
    .join(", ");
  throw new Error(
    `Push-down privacy guard: the payload holds personal data; no file was written. Findings: ${listed}`,
  );
}

/**
 * Read the trimmed `git config user.name` value through a command runner.
 *
 * @param runner Command runner.
 * @param cwd Optional working directory of the git call.
 * @returns The trimmed value, or `undefined` on a non-zero exit, an empty
 *   value, or a runner error.
 */
export function readGitUserName(
  runner: CommandRunner,
  cwd?: string,
): string | undefined {
  try {
    const result = runner.run(["git", "config", "user.name"], {
      allowError: true,
      ...(cwd === undefined ? {} : { cwd }),
    });
    const value = result.stdout.trim();
    return result.code === 0 && value.length > 0 ? value : undefined;
  } catch {
    return undefined;
  }
}

/**
 * Call an optional user-name provider, treating a throwing provider as unset.
 *
 * @param provider Optional provider of the git user name.
 * @returns The provider value, or `undefined` when absent or failing.
 */
export function resolveGitUserName(
  provider?: () => string | undefined,
): string | undefined {
  if (provider === undefined) {
    return undefined;
  }
  try {
    return provider();
  } catch {
    return undefined;
  }
}
