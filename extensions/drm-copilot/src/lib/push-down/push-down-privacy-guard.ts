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
 *     - PD5 is skipped when the user name is empty, unset, or unreadable.
 */

import { type CommandRunner } from "../subprocess-runner";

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
    source: "/Users/[A-Za-z0-9][^/\\s]*/",
    flags: "",
  },
  {
    id: "PD3",
    kind: "regex",
    source: "/home/[A-Za-z0-9][^/\\s]*/",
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
 * Scan one text and return one finding per matching pattern, in pattern
 * order.
 *
 * @param text Text to scan.
 * @param relativePath Relative path recorded on each finding.
 * @param gitUserName Git user name for PD5; empty or unset skips PD5.
 * @returns The findings.
 */
export function findPrivacyFindings(
  text: string,
  relativePath: string,
  gitUserName?: string,
): PrivacyFinding[] {
  const name = (gitUserName ?? "").trim().toLowerCase();
  const findings: PrivacyFinding[] = [];
  for (const pattern of PRIVACY_PATTERNS) {
    const found =
      pattern.kind === "regex"
        ? regexFinds(pattern, text)
        : name.length > 0 && text.toLowerCase().includes(name);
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
