/**
 * Tests of the legacy product-name scanner (issue #1253, spec B3 to B6).
 *
 * Every old-name fixture is built from the compatibility module with
 * `toLegacyName` or `LEGACY_NAME_TOKENS`; no test holds an old-name literal.
 * Every destination is in memory.
 */

import {
  countFileLegacyTokens,
  countLegacyTokens,
  LEGACY_SCAN_CONFIGURATION_PATHS,
  LEGACY_SCAN_SKIPPED_PATHS,
  RENAMED_MCP_PACKAGE,
  scanLegacyNames,
} from "../../../src/lib/push-down-integration/integration-legacy-names";
import { type IntegrationReadFileSystem } from "../../../src/lib/push-down-integration/integration-ecosystems";
import {
  FROZEN_IDENTIFIER_EXEMPTIONS,
  LEGACY_RULESET_NAME,
  LEGACY_NAME_TOKENS,
  toLegacyName,
} from "../../../src/lib/push-down/legacy-name-mapping";
import {
  CI_CALLER_RELATIVE_PATH,
  CI_HARNESS_REPOSITORY,
  ciCopyRelativePath,
} from "../../../src/lib/push-down/push-down-ci-workflows";
import { type DestinationManifest } from "../../../src/lib/push-down/push-down-destination-manifest";
import { DEST, destination } from "./integration-test-helpers";

const TOOL_PREFIX = "mcp__drm-harness__";
const OLD_TOOL_PREFIX = toLegacyName(TOOL_PREFIX);
const OLD_KEY = toLegacyName("drm-harness");
const OLD_PACKAGE = toLegacyName(RENAMED_MCP_PACKAGE);
const LEGACY_CALLER = toLegacyName(CI_CALLER_RELATIVE_PATH);

/** Return the new token paired with an old token. */
function newTokenOf(old: string): string {
  return LEGACY_NAME_TOKENS.find((pair) => pair.old === old)?.new ?? "";
}

/** Build a manifest recording the given paths. */
function manifestWith(paths: ReadonlyArray<string>): DestinationManifest {
  return {
    schemaVersion: "1.0.0",
    payloadVersion: "1.0.0",
    selection: {},
    files: Object.fromEntries(
      paths.map((path) => [
        path,
        { layer: "shared", pack: "core", sha256: "x" },
      ]),
    ),
  };
}

/** Scan a destination built from relative files. */
function scan(
  files: Readonly<Record<string, string>>,
  manifest?: DestinationManifest,
  aliases?: ReadonlyArray<string>,
) {
  return scanLegacyNames({
    fs: destination(files),
    destinationRoot: DEST,
    manifest,
    source: "push-down",
    ...(aliases === undefined ? {} : { aliases }),
  });
}

/** Read-only seam that records every read path and can fail one read. */
class RecordingReadFileSystem implements IntegrationReadFileSystem {
  readonly reads: string[] = [];

  constructor(
    private readonly inner: IntegrationReadFileSystem,
    private readonly failingPath?: string,
  ) {}

  listFiles(root: string): string[] {
    return this.inner.listFiles(root);
  }

  isFile(path: string): boolean {
    return this.inner.isFile(path);
  }

  readTextFile(path: string): string {
    this.reads.push(path);
    if (path === this.failingPath) {
      throw new Error(`read failed: ${path}`);
    }
    return this.inner.readTextFile(path);
  }
}

describe("countLegacyTokens", () => {
  it("counts a prefixed tool name once under the prefix", () => {
    const counts = countLegacyTokens(`${OLD_TOOL_PREFIX}run_poshqc_test`);

    expect([...counts]).toEqual([[OLD_TOOL_PREFIX, 1]]);
  });

  it("counts the old package once under itself", () => {
    expect([...countLegacyTokens(`npx ${OLD_PACKAGE}`)]).toEqual([
      [OLD_PACKAGE, 1],
    ]);
  });

  it("does not match a case variant that is not in the table", () => {
    expect(countLegacyTokens("Drm-Copilot and drm-Copilot").size).toBe(0);
  });

  it("reports a workflow reference to the old repository name", () => {
    const text = `uses: ${toLegacyName(CI_HARNESS_REPOSITORY)}/x.yml`;

    expect([...countLegacyTokens(text)]).toEqual([[OLD_KEY, 1]]);
  });

  it("does not report a workflow reference to the current repository name", () => {
    const text = `uses: ${CI_HARNESS_REPOSITORY}/x.yml`;

    expect(countLegacyTokens(text).size).toBe(0);
  });

  it("consumes every frozen identifier and the legacy ruleset name without reporting them", () => {
    const text = [...FROZEN_IDENTIFIER_EXEMPTIONS, LEGACY_RULESET_NAME].join(
      "\n",
    );

    expect(countLegacyTokens(text).size).toBe(0);
  });

  it("counts repeated tokens", () => {
    const counts = countLegacyTokens(`${OLD_KEY} ${OLD_KEY} ${OLD_KEY}`);

    expect(counts.get(OLD_KEY)).toBe(3);
  });
});

describe("scanLegacyNames scan set", () => {
  it.each(LEGACY_SCAN_CONFIGURATION_PATHS)(
    "scans the configuration file %s when present",
    (path) => {
      const items = scan({ [path]: `"${OLD_TOOL_PREFIX}x"` });

      expect(items.map((item) => item.id)).toEqual([
        `legacy-name:${path}#${OLD_TOOL_PREFIX}`,
      ]);
    },
  );

  it("yields nothing for absent configuration files", () => {
    expect(scan({})).toEqual([]);
  });

  it("scans manifest-listed files and hook files, and skips unlisted files", () => {
    const items = scan(
      {
        "docs/listed.md": OLD_KEY,
        "docs/unlisted.md": OLD_KEY,
        ".claude/hooks/a.ps1": OLD_KEY,
        ".codex/hooks/b.ps1": OLD_KEY,
        ".github/hooks/c.json": OLD_KEY,
      },
      manifestWith(["docs/listed.md", "docs/missing.md"]),
    );

    expect(items.map((item) => item.path)).toEqual([
      ".claude/hooks/a.ps1",
      ".codex/hooks/b.ps1",
      ".github/hooks/c.json",
      "docs/listed.md",
    ]);
  });

  it("never reads the push-down state files", () => {
    const files: Record<string, string> = {};
    for (const path of LEGACY_SCAN_SKIPPED_PATHS) {
      files[path] = OLD_KEY;
    }
    const fs = new RecordingReadFileSystem(destination(files));

    const items = scanLegacyNames({
      fs,
      destinationRoot: DEST,
      manifest: manifestWith([...LEGACY_SCAN_SKIPPED_PATHS]),
      source: "push-down",
    });

    expect(items).toEqual([]);
    expect(fs.reads).toEqual([]);
  });

  it("propagates a read error on a present scan-set file", () => {
    const fs = new RecordingReadFileSystem(
      destination({ ".mcp.json": "{}" }),
      `${DEST}/.mcp.json`,
    );

    expect(() =>
      scanLegacyNames({
        fs,
        destinationRoot: DEST,
        manifest: undefined,
        source: "detect",
      }),
    ).toThrow("read failed");
  });
});

describe("scanLegacyNames items", () => {
  it("builds one legacy-name item per path and old token", () => {
    const text = [
      `"${OLD_TOOL_PREFIX}a"`,
      `"${OLD_TOOL_PREFIX}b"`,
      `"${OLD_KEY}"`,
    ].join("\n");

    const items = scan({ ".claude/settings.local.json": text });

    expect(items).toEqual([
      {
        detail: {
          new_token: newTokenOf(OLD_KEY),
          occurrences: 1,
          old_token: OLD_KEY,
        },
        id: `legacy-name:.claude/settings.local.json#${OLD_KEY}`,
        kind: "legacy-name",
        path: ".claude/settings.local.json",
        resolution_options: ["convert-to-new-name", "keep-legacy-name"],
        source: "push-down",
      },
      {
        detail: {
          new_token: TOOL_PREFIX,
          occurrences: 2,
          old_token: OLD_TOOL_PREFIX,
        },
        id: `legacy-name:.claude/settings.local.json#${OLD_TOOL_PREFIX}`,
        kind: "legacy-name",
        path: ".claude/settings.local.json",
        resolution_options: ["convert-to-new-name", "keep-legacy-name"],
        source: "push-down",
      },
    ]);
  });

  it("reports a present recorded legacy CI path as legacy-path only", () => {
    const items = scan(
      { [LEGACY_CALLER]: `name: CI\n# ${OLD_KEY}\n` },
      manifestWith([LEGACY_CALLER]),
    );

    expect(items).toEqual([
      {
        detail: { new_path: CI_CALLER_RELATIVE_PATH },
        id: `legacy-path:${LEGACY_CALLER}`,
        kind: "legacy-path",
        path: LEGACY_CALLER,
        resolution_options: ["remove-legacy-file", "keep-legacy-file"],
        source: "push-down",
      },
    ]);
  });

  it("reports no legacy-path item for an absent or unrecorded legacy path", () => {
    const legacyCopy = toLegacyName(ciCopyRelativePath("python"));

    expect(scan({}, manifestWith([LEGACY_CALLER]))).toEqual([]);
    expect(scan({ [legacyCopy]: "name: x\n" }, manifestWith([]))).toEqual([]);
  });
});

describe("scanLegacyNames MCP server-key aliases", () => {
  const mcpJson = (pkg: string): string =>
    `${JSON.stringify(
      {
        mcpServers: {
          [OLD_KEY]: { command: "npx", args: ["-y", pkg] },
        },
        notes: OLD_KEY,
      },
      null,
      2,
    )}\n`;
  const codexToml = (pkg: string): string =>
    [
      `[mcp_servers.${OLD_KEY}]`,
      'command = "npx"',
      `args = ["-y", "${pkg}"]`,
      "",
      "[other]",
      `note = "${OLD_KEY}"`,
      "",
    ].join("\n");

  it.each([
    ["empty alias list, renamed package", [], RENAMED_MCP_PACKAGE, 2],
    ["alias list, renamed package", [OLD_KEY], RENAMED_MCP_PACKAGE, 1],
    ["alias list, old package", [OLD_KEY], OLD_PACKAGE, 2],
  ] as const)("%s", (_label, aliases, pkg, expectedKeyOccurrences) => {
    for (const [path, text] of [
      [".mcp.json", mcpJson(pkg)],
      [".codex/config.toml", codexToml(pkg)],
    ] as const) {
      const items = scan({ [path]: text }, undefined, aliases);
      const keyItem = items.find(
        (item) => item.detail["old_token"] === OLD_KEY,
      );

      expect(keyItem?.detail["occurrences"]).toBe(expectedKeyOccurrences);
      expect(keyItem?.id).toBe(`legacy-name:${path}#${OLD_KEY}`);
    }
  });

  it("exempts a quoted TOML alias header naming the renamed package", () => {
    const text = [
      `[mcp_servers."${OLD_KEY}"]`,
      `args = ["${RENAMED_MCP_PACKAGE}"]`,
      "",
    ].join("\n");

    expect(scan({ ".codex/config.toml": text }, undefined, [OLD_KEY])).toEqual(
      [],
    );
  });

  it("keeps a sub-table of an exempt TOML server in the same section", () => {
    const text = [
      `[mcp_servers.${OLD_KEY}]`,
      'command = "npx"',
      `[mcp_servers.${OLD_KEY}.env]`,
      `PKG = "${RENAMED_MCP_PACKAGE}"`,
      "",
    ].join("\n");

    const counts = countFileLegacyTokens(".codex/config.toml", text, [OLD_KEY]);

    expect(counts.get(OLD_KEY)).toBe(1);
  });

  it("applies no exemption to an alias in another file", () => {
    const text = `{ "mcpServers": { "${OLD_KEY}": { "args": ["${RENAMED_MCP_PACKAGE}"] } } }`;

    expect(
      countFileLegacyTokens(".claude/settings.json", text, [OLD_KEY]).get(
        OLD_KEY,
      ),
    ).toBe(1);
  });

  it.each([
    ["a null document", "null"],
    ["no mcpServers object", `{ "other": "${OLD_KEY}" }`],
    ["a null mcpServers value", `{ "mcpServers": null, "x": "${OLD_KEY}" }`],
  ])("applies no exemption to .mcp.json with %s", (_label, text) => {
    const expected = countLegacyTokens(text).get(OLD_KEY);

    expect(
      countFileLegacyTokens(".mcp.json", text, [OLD_KEY]).get(OLD_KEY),
    ).toBe(expected);
  });

  it("ignores the alias list for an unparseable .mcp.json", () => {
    const items = scan({ ".mcp.json": `{ "${OLD_KEY}": ` }, undefined, [
      OLD_KEY,
    ]);

    expect(items).toHaveLength(1);
  });
});
