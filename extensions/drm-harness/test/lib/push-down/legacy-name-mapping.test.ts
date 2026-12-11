/**
 * Tests of the legacy product-name compatibility data (issue #1253, spec B2).
 *
 * The parity test reads the tracked rename-tool mapping table read-only; every
 * other case uses in-memory values. No test writes to disk.
 */

import * as fs from "node:fs";
import * as path from "node:path";

import {
  FROZEN_IDENTIFIER_EXEMPTIONS,
  LEGACY_NAME_TOKENS,
  LEGACY_RULESET_NAME,
  LEGACY_SCAN_EXEMPTIONS,
  legacyTokenPattern,
  matchesRenameMapping,
  MCP_SERVER_KEY_ALIASES,
  toLegacyName,
} from "../../../src/lib/push-down/legacy-name-mapping";

/** Repository-relative path of the rename tool's mapping table. */
const TABLE_PATH = path.resolve(
  __dirname,
  "../../../../../scripts/product-rename/rename-mapping.json",
);

interface MappingEntry {
  readonly from: string;
  readonly to: string;
}

/** Read the tracked mapping table entries, read-only. */
function readTableEntries(): MappingEntry[] {
  const loaded = JSON.parse(fs.readFileSync(TABLE_PATH, "utf8")) as {
    entries: MappingEntry[];
  };
  return loaded.entries;
}

describe("LEGACY_NAME_TOKENS parity with the rename tool", () => {
  it("equals the mapping table pair for pair and in order", () => {
    const entries = readTableEntries();

    expect(
      LEGACY_NAME_TOKENS.map((pair) => ({ from: pair.old, to: pair.new })),
    ).toEqual(entries);
    expect(matchesRenameMapping(entries)).toBe(true);
  });

  it("reports a copy with two pairs swapped as unequal", () => {
    const entries = readTableEntries();
    const swapped = [entries[1], entries[0], ...entries.slice(2)].filter(
      (entry): entry is MappingEntry => entry !== undefined,
    );

    expect(matchesRenameMapping(swapped)).toBe(false);
  });

  it("reports a copy with one pair changed as unequal", () => {
    const entries = readTableEntries();
    const changed = entries.map((entry, index) =>
      index === 3 ? { from: entry.from, to: `${entry.to}x` } : entry,
    );

    expect(matchesRenameMapping(changed)).toBe(false);
  });

  it("reports a copy with one pair missing as unequal", () => {
    expect(matchesRenameMapping(readTableEntries().slice(1))).toBe(false);
  });

  it("orders the pairs longest old token first", () => {
    const lengths = LEGACY_NAME_TOKENS.map((pair) => pair.old.length);

    expect(lengths).toEqual([...lengths].sort((a, b) => b - a));
  });
});

describe("toLegacyName", () => {
  const prefix = LEGACY_NAME_TOKENS.find((pair) =>
    pair.new.startsWith("mcp__"),
  );

  it("maps a prefixed tool name through the longest pair once", () => {
    expect(prefix).toBeDefined();
    const renamed = `${prefix?.new ?? ""}run_poshqc_test`;

    expect(toLegacyName(renamed)).toBe(`${prefix?.old ?? ""}run_poshqc_test`);
  });

  it("maps every new token to its old token", () => {
    for (const pair of LEGACY_NAME_TOKENS) {
      expect(toLegacyName(`a ${pair.new} b`)).toBe(`a ${pair.old} b`);
    }
  });

  it("leaves text without a renamed token unchanged", () => {
    expect(toLegacyName(".github/workflows/ci.yml")).toBe(
      ".github/workflows/ci.yml",
    );
  });

  it("leaves a case variant that is not in the table unchanged", () => {
    expect(toLegacyName("Drm-Harness")).toBe("Drm-Harness");
  });
});

interface ProtectedSpan {
  readonly kind: string;
  readonly value: string;
  readonly paths?: ReadonlyArray<string>;
}

/** Read the tracked protected spans of the mapping table, read-only. */
function readProtectedSpans(): ProtectedSpan[] {
  const loaded = JSON.parse(fs.readFileSync(TABLE_PATH, "utf8")) as {
    protected_spans: ProtectedSpan[];
  };
  return loaded.protected_spans;
}

describe("scan exemptions parity with the rename tool (issue #1253)", () => {
  it("lists every unqualified protected span in table order", () => {
    const unqualified = readProtectedSpans()
      .filter((span) => span.paths === undefined)
      .map((span) => span.value);

    expect(FROZEN_IDENTIFIER_EXEMPTIONS).toEqual(unqualified);
  });

  it("names the protected ruleset span of Set-CiRequiredChecks.ps1", () => {
    const ruleset = readProtectedSpans().find((span) =>
      (span.paths ?? []).includes("scripts/ci/Set-CiRequiredChecks.ps1"),
    );

    expect(ruleset?.value).toBe(LEGACY_RULESET_NAME);
    expect(LEGACY_RULESET_NAME).toBe(
      toLegacyName("drm-harness CI Required Gate"),
    );
  });

  it("combines the frozen and ruleset exemptions", () => {
    expect(LEGACY_SCAN_EXEMPTIONS).toEqual([
      ...FROZEN_IDENTIFIER_EXEMPTIONS,
      LEGACY_RULESET_NAME,
    ]);
  });
});

describe("compatibility constants", () => {
  it("keeps the hard server-key cutover", () => {
    expect(MCP_SERVER_KEY_ALIASES).toEqual([]);
  });

  it("matches the exemption before its embedded token", () => {
    const matches = [
      ..."see urn:drm-copilot:x here".matchAll(legacyTokenPattern()),
    ].map((match) => match[0]);

    expect(matches).toEqual(["urn:drm-copilot:"]);
  });

  it("matches the product token inside the old repository name", () => {
    const matches = [
      ..."see drmoisan/drm-copilot here".matchAll(legacyTokenPattern()),
    ].map((match) => match[0]);

    expect(matches).toEqual(["drm-copilot"]);
  });
});
