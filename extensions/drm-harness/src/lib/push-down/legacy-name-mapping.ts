/**
 * Legacy product-name compatibility data of the push-down (issue #1253).
 *
 * Purpose:
 *     Hold the old-to-new product name pairs of the drm-harness rename, so the
 *     push-down can recognize destinations that received a push-down under the
 *     old name. Legacy paths and sentinels are derived from the renamed
 *     constants with {@link toLegacyName}; no other module holds an old-name
 *     literal.
 *
 * Invariants / Constraints:
 *     - Pure data and pure helpers; no I/O and no imports.
 *     - {@link LEGACY_NAME_TOKENS} equals the rename tool's mapping table
 *       (`scripts/product-rename/rename-mapping.json`) pair for pair and in
 *       order, which a Jest parity test pins.
 *     - This file is a permanent exclusion of the rename tool and its guard.
 */

/** One old-to-new product name pair. */
export interface LegacyNameToken {
  readonly old: string;
  readonly new: string;
}

/** Old-to-new pairs, longest `old` first, in the rename tool's table order. */
export const LEGACY_NAME_TOKENS: ReadonlyArray<LegacyNameToken> = [
  { old: "@danmoisan/drm-copilot-mcp", new: "@danmoisan/drm-harness-mcp" },
  { old: "DanMoisan.drm-copilot", new: "DanMoisan.drm-harness" },
  { old: "danmoisan.drm-copilot", new: "danmoisan.drm-harness" },
  { old: "drmCopilotExtension", new: "drmHarnessExtension" },
  { old: "drmcopilotextension", new: "drmharnessextension" },
  { old: "mcp__drm-copilot__", new: "mcp__drm-harness__" },
  { old: "mcp_drmcopilotext_", new: "mcp_drmharnessext_" },
  { old: "drmcopilotshell", new: "drmharnessshell" },
  { old: "drmcopilotext", new: "drmharnessext" },
  { old: "DRM Copilot", new: "DRM Harness" },
  { old: "DRM-COPILOT", new: "DRM-HARNESS" },
  { old: "DRM_COPILOT", new: "DRM_HARNESS" },
  { old: "drm-copilot", new: "drm-harness" },
  { old: "drm_copilot", new: "drm_harness" },
  { old: "DrmCopilot", new: "DrmHarness" },
  { old: "drmCopilot", new: "drmHarness" },
  { old: "drmcopilot", new: "drmharness" },
];

/**
 * Old MCP server keys accepted as already handled (decision PD3). Empty for
 * the hard cutover recorded by the extension-identity child (epic row X-7).
 */
export const MCP_SERVER_KEY_ALIASES: ReadonlyArray<string> = [];

/** External references that keep the old name until the repository rename. */
export const EXTERNAL_REFERENCE_EXEMPTIONS: ReadonlyArray<string> = [
  "drmoisan/drm-copilot",
];

/**
 * Frozen persisted identifiers that keep the old name on purpose (epic row
 * X-1): the unqualified literal protected spans of the rename tool's mapping
 * table, in table order, so the scanner never reports them.
 */
export const FROZEN_IDENTIFIER_EXEMPTIONS: ReadonlyArray<string> = [
  "urn:drm-copilot:",
  "https://drm-copilot.dev/schemas/",
  "drm-copilot.dev/schemas/",
  "semantic-tool:drm-copilot.",
  "drm-copilot/discovery",
  "drm-copilot\\discovery",
  "'drm-copilot', 'discovery'",
  '"drm-copilot", "discovery"',
  "drm-copilot/test-execution",
  "drm-copilot\\test-execution",
  "'drm-copilot', 'test-execution'",
  '"drm-copilot", "test-execution"',
  "drm-copilot.generation",
  "drm-copilot.migration-v1",
  "drmoisan/drm-copilot",
];

/**
 * Legacy CI ruleset name that `Set-CiRequiredChecks.ps1` recognizes (decision
 * PD5a, epic row X-5a); a pushed copy of that script holds it on purpose.
 */
export const LEGACY_RULESET_NAME = "drm-copilot CI Required Gate";

/** Every literal the scanner consumes without reporting it. */
export const LEGACY_SCAN_EXEMPTIONS: ReadonlyArray<string> = [
  ...EXTERNAL_REFERENCE_EXEMPTIONS,
  ...FROZEN_IDENTIFIER_EXEMPTIONS,
  LEGACY_RULESET_NAME,
];

/** Escape a literal for use inside a regular expression. */
function escapeRegExp(text: string): string {
  return text.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
}

/** Return the tokens ordered longest first; equal lengths keep their order. */
function longestFirst(tokens: ReadonlyArray<string>): string[] {
  return tokens
    .map((token, index) => ({ token, index }))
    .sort((a, b) => b.token.length - a.token.length || a.index - b.index)
    .map(({ token }) => token);
}

const NEW_TO_OLD: ReadonlyMap<string, string> = new Map(
  LEGACY_NAME_TOKENS.map((pair) => [pair.new, pair.old] as const),
);

const NEW_TOKEN_PATTERN = new RegExp(
  longestFirst(LEGACY_NAME_TOKENS.map((pair) => pair.new))
    .map(escapeRegExp)
    .join("|"),
  "g",
);

/**
 * Map renamed text back to its legacy form.
 *
 * @param text Text that holds renamed tokens.
 * @returns The text with each renamed token replaced by its old token, longest
 *   token first and case-sensitive; every character is mapped at most once.
 */
export function toLegacyName(text: string): string {
  return text.replace(
    NEW_TOKEN_PATTERN,
    (token) => NEW_TO_OLD.get(token) ?? token,
  );
}

/**
 * Return the token pattern of the scanner: the exemptions of
 * {@link LEGACY_SCAN_EXEMPTIONS} and the old tokens, longest first across the
 * combined list, case-sensitive and global.
 *
 * @returns A new global regular expression.
 */
export function legacyTokenPattern(): RegExp {
  return new RegExp(
    longestFirst([
      ...LEGACY_SCAN_EXEMPTIONS,
      ...LEGACY_NAME_TOKENS.map((pair) => pair.old),
    ])
      .map(escapeRegExp)
      .join("|"),
    "g",
  );
}

/**
 * Return whether a mapping table equals {@link LEGACY_NAME_TOKENS}.
 *
 * @param entries The `entries` of the rename tool's mapping table.
 * @returns True when every pair is equal and in the same order.
 */
export function matchesRenameMapping(
  entries: ReadonlyArray<{ readonly from: string; readonly to: string }>,
): boolean {
  return (
    entries.length === LEGACY_NAME_TOKENS.length &&
    entries.every(
      (entry, index) =>
        entry.from === LEGACY_NAME_TOKENS[index]?.old &&
        entry.to === LEGACY_NAME_TOKENS[index]?.new,
    )
  );
}
