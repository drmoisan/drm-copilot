/**
 * End-to-end conversion of a destination that received a push-down under the
 * old product name (issue #1253, spec B7, B8, B10, and B11).
 *
 * The old destination is built from a first push-down's in-memory output:
 * every path and text is mapped through `toLegacyName`, and the manifest
 * hashes are recomputed with `hashPayloadText`. No test holds an old-name
 * literal, and no test writes to disk.
 */

import { readCiBundleResource } from "./ci-bundle-resource.test-helpers";

import { CLAUDE_GITIGNORE_BEGIN_SENTINEL } from "../../../src/lib/push-down/claude-gitignore-merge";
import {
  LEGACY_NAME_TOKENS,
  toLegacyName,
} from "../../../src/lib/push-down/legacy-name-mapping";
import {
  CI_CALLER_RELATIVE_PATH,
  CI_COMMAND_RELATIVE_PATH,
  CI_DATA_FILE_RELATIVE_PATH,
} from "../../../src/lib/push-down/push-down-ci-workflows";
import {
  type DestinationManifestFileEntry,
  hashPayloadText,
  parseDestinationManifest,
  renderDestinationManifest,
} from "../../../src/lib/push-down/push-down-destination-manifest";
import {
  pushDownHarness,
  type PushDownHarnessOptions,
} from "../../../src/lib/push-down/push-down-harness";
import { detectPushDownIntegration } from "../../../src/lib/push-down-integration/integration-detect";
import { validatePushDownIntegration } from "../../../src/lib/push-down-integration/integration-validate";
import { type InMemoryPushDownFileSystem } from "./push-down.test-helpers";
import {
  SEED_EXTENSION_ROOT,
  seedThreeBundles,
  snapshotTree,
} from "./push-down-pipeline.test-helpers";

const RESOURCES = `${SEED_EXTENSION_ROOT}/resources`;
const DEST = "/dest";
const MANIFEST = ".push-down-manifest.json";
const INTEGRATION_FILE = ".push-down-integration-needed.json";
const AGENT = ".claude/agents/a.md";
const SETTINGS_LOCAL = ".claude/settings.local.json";
const PREFIX_PAIR = LEGACY_NAME_TOKENS.find((pair) =>
  pair.new.startsWith("mcp__"),
) ?? { old: "", new: "" };
const PACKAGE = "@danmoisan/drm-harness-mcp";
const MCP_TEXT = `${JSON.stringify(
  { mcpServers: { "drm-harness": { command: "npx", args: ["-y", PACKAGE] } } },
  null,
  2,
)}\n`;
const AGENT_TEXT = `Use ${PREFIX_PAIR.new}run_poshqc_test.\n`;
const ECOSYSTEMS: PushDownHarnessOptions["ecosystems"] = {
  claude: {},
  copilot: { packs: ["python"] },
};
const CI_BUNDLE_FILES = [
  "ci-workflows/caller/drm-harness-ci.template.yml",
  "ci-workflows/caller/jobs/python.yml",
  "ci-workflows/caller/jobs/powershell.yml",
  "ci-workflows/caller/jobs/typescript.yml",
  "ci-workflows/caller/jobs/dotnet.yml",
  "ci-workflows/ci-required-checks.json",
  "ci-workflows/Set-CiRequiredChecks.ps1",
  "ci-workflows/workflows/harness-python.yml",
  "ci-workflows/workflows/harness-powershell.yml",
  "ci-workflows/workflows/harness-typescript.yml",
  "ci-workflows/workflows/harness-dotnet.yml",
] as const;
const CI_BUNDLE_TEXT: ReadonlyMap<string, string> = new Map(
  CI_BUNDLE_FILES.map((path) => [path, readCiBundleResource(path)]),
);

/** Seed the bundles with payload text that names the renamed product. */
function seedBundles(): InMemoryPushDownFileSystem {
  const fs = seedThreeBundles();
  for (const [path, text] of CI_BUNDLE_TEXT) {
    fs.seedFile(`${RESOURCES}/${path}`, text);
  }
  fs.seedFile(`${RESOURCES}/claude-dir-customizations/.mcp.json`, MCP_TEXT);
  fs.seedFile(`${RESOURCES}/claude-customizations/${AGENT}`, AGENT_TEXT);
  return fs;
}

/** Run the harness against {@link DEST}. */
function run(
  fs: InMemoryPushDownFileSystem,
  extra: Partial<PushDownHarnessOptions> = {},
) {
  return pushDownHarness({
    extensionRoot: SEED_EXTENSION_ROOT,
    destinationRoot: DEST,
    fs,
    ecosystems: ECOSYSTEMS,
    listEntries: () => [],
    ...extra,
  });
}

/** Return the destination-relative text map of a destination. */
function destinationFiles(fs: InMemoryPushDownFileSystem): Map<string, string> {
  return new Map(
    Object.entries(snapshotTree(fs, DEST))
      .map(([path, text]) => [path.slice(DEST.length + 1), text] as const)
      .filter(([path]) => !path.startsWith("artifacts/")),
  );
}

/** Build a fresh adapter holding the bundles and the given destination. */
function withDestination(
  files: ReadonlyMap<string, string>,
): InMemoryPushDownFileSystem {
  const fs = seedBundles();
  for (const [path, text] of files) {
    fs.seedFile(`${DEST}/${path}`, text);
  }
  return fs;
}

/**
 * Build the old destination: the first push-down's output with every path
 * and text mapped to the old name and the manifest hashes recomputed; the
 * destination edits `.mcp.json` and owns `.claude/settings.local.json`.
 */
function oldDestination(): InMemoryPushDownFileSystem {
  const first = seedBundles();
  run(first, { ciWorkflows: "reference" });
  const delivered = destinationFiles(first);
  const manifest = parseDestinationManifest(delivered.get(MANIFEST) ?? "");
  const files = new Map<string, string>();
  for (const [path, text] of delivered) {
    if (path !== MANIFEST && path !== INTEGRATION_FILE) {
      files.set(toLegacyName(path), toLegacyName(text));
    }
  }
  const entries: Record<string, DestinationManifestFileEntry> = {};
  for (const [path, entry] of Object.entries(manifest.files)) {
    const legacyPath = toLegacyName(path);
    entries[legacyPath] = {
      ...entry,
      sha256: hashPayloadText(files.get(legacyPath) ?? ""),
    };
  }
  files.set(
    MANIFEST,
    renderDestinationManifest({ ...manifest, files: entries }),
  );
  files.set(".mcp.json", `${files.get(".mcp.json") ?? ""}\n`);
  files.set(
    SETTINGS_LOCAL,
    `{ "permissions": { "allow": ["${PREFIX_PAIR.old}a", "${PREFIX_PAIR.old}b"] } }\n`,
  );
  return withDestination(files);
}

/** Return the report action of a path. */
function action(result: ReturnType<typeof run>, path: string) {
  return result.report.files.find((file) => file.path === path)?.action;
}

/** Return the integration item ids of a run. */
function itemIds(result: ReturnType<typeof run>): string[] {
  return (result.report.integration_needed?.items ?? []).map((item) => item.id);
}

/** Return whether a text holds any old token. */
function holdsOldToken(text: string): boolean {
  return LEGACY_NAME_TOKENS.some((pair) => text.includes(pair.old));
}

const LEGACY_CALLER = toLegacyName(CI_CALLER_RELATIVE_PATH);
const LEGACY_DATA = toLegacyName(CI_DATA_FILE_RELATIVE_PATH);
const LEGACY_COMMAND = toLegacyName(CI_COMMAND_RELATIVE_PATH);

describe("push-down conversion of an old destination", () => {
  it("builds an old destination that differs from the renamed one", () => {
    const fs = oldDestination();

    expect(fs.isFile(`${DEST}/${LEGACY_CALLER}`)).toBe(true);
    expect(holdsOldToken(fs.readTextFile(`${DEST}/${AGENT}`))).toBe(true);
  });

  it("rewrites manifest-owned unchanged files through the update action", () => {
    const fs = oldDestination();

    const result = run(fs);

    expect(action(result, AGENT)).toBe("update");
    expect(fs.readTextFile(`${DEST}/${AGENT}`)).toBe(AGENT_TEXT);
    expect(holdsOldToken(fs.readTextFile(`${DEST}/${AGENT}`))).toBe(false);
  });

  it("keeps the destination-edited-file item of an edited file and adds legacy-name items", () => {
    const fs = oldDestination();
    const before = fs.readTextFile(`${DEST}/.mcp.json`);

    const result = run(fs);

    expect(action(result, ".mcp.json")).toBe("conflict");
    expect(fs.readTextFile(`${DEST}/.mcp.json`)).toBe(before);
    expect(itemIds(result)).toEqual(
      expect.arrayContaining([
        "destination-edited-file:.mcp.json",
        `legacy-name:.mcp.json#${toLegacyName("drm-harness")}`,
        `legacy-name:.mcp.json#${toLegacyName(PACKAGE)}`,
      ]),
    );
  });

  it("reports a destination-owned file and does not write it", () => {
    const fs = oldDestination();
    const before = fs.readTextFile(`${DEST}/${SETTINGS_LOCAL}`);

    const result = run(fs);

    expect(fs.readTextFile(`${DEST}/${SETTINGS_LOCAL}`)).toBe(before);
    expect(fs.writtenPaths).not.toContain(`${DEST}/${SETTINGS_LOCAL}`);
    expect(
      result.report.integration_needed?.items.find(
        (item) =>
          item.id === `legacy-name:${SETTINGS_LOCAL}#${PREFIX_PAIR.old}`,
      )?.detail,
    ).toEqual({
      new_token: PREFIX_PAIR.new,
      occurrences: 2,
      old_token: PREFIX_PAIR.old,
    });
  });

  it("infers the CI mode from legacy entries, writes the new caller, and raises legacy-path items", () => {
    const fs = oldDestination();

    const result = run(fs);

    expect(action(result, CI_CALLER_RELATIVE_PATH)).toBe("create");
    expect(fs.isFile(`${DEST}/${CI_CALLER_RELATIVE_PATH}`)).toBe(true);
    expect(fs.isFile(`${DEST}/${LEGACY_CALLER}`)).toBe(true);
    expect(itemIds(result)).toEqual(
      expect.arrayContaining([
        `legacy-path:${LEGACY_CALLER}`,
        `legacy-path:${LEGACY_DATA}`,
        `legacy-path:${LEGACY_COMMAND}`,
      ]),
    );
    expect(itemIds(result)).not.toContain(
      `workflow-name-collision:${LEGACY_CALLER}`,
    );
  });

  it("replaces the legacy .gitignore block in place", () => {
    const fs = oldDestination();

    run(fs);

    const text = fs.readTextFile(`${DEST}/.gitignore`);
    expect(text).toContain(CLAUDE_GITIGNORE_BEGIN_SENTINEL);
    expect(text).not.toContain(toLegacyName(CLAUDE_GITIGNORE_BEGIN_SENTINEL));
  });

  it("drops the legacy manifest entries after the simulated resolution and passes V5", () => {
    const fs = oldDestination();
    run(fs);
    const resolved = new Map<string, string>();
    for (const [path, text] of destinationFiles(fs)) {
      if (![LEGACY_CALLER, LEGACY_DATA, LEGACY_COMMAND].includes(path)) {
        resolved.set(path, text);
      }
    }
    resolved.set(".mcp.json", MCP_TEXT);
    resolved.set(
      SETTINGS_LOCAL,
      (resolved.get(SETTINGS_LOCAL) ?? "")
        .split(PREFIX_PAIR.old)
        .join(PREFIX_PAIR.new),
    );
    const next = withDestination(resolved);

    const result = run(next);

    const manifest = parseDestinationManifest(
      next.readTextFile(`${DEST}/${MANIFEST}`),
    );
    for (const legacy of [LEGACY_CALLER, LEGACY_DATA, LEGACY_COMMAND]) {
      expect(manifest.files[legacy]).toBeUndefined();
    }
    expect(itemIds(result).filter((id) => id.startsWith("legacy-"))).toEqual(
      [],
    );
    const v5 = validatePushDownIntegration({
      fs: next,
      destinationRoot: DEST,
    }).rules.find((rule) => rule.rule === "V5-manifest-hash");
    expect(v5?.status).toBe("pass");
  });

  it("leaves an already-converted destination unchanged with no legacy item and no integration file", () => {
    // Two runs bring the seeded routing delivery to its merge fixed point, so
    // the destination is converted and settled before the measured run.
    const fs = seedBundles();
    run(fs, { ciWorkflows: "reference" });
    run(fs);
    const before = destinationFiles(fs);
    const hadFile = fs.isFile(`${DEST}/${INTEGRATION_FILE}`);

    const result = run(fs);

    expect(destinationFiles(fs)).toEqual(before);
    expect(itemIds(result).filter((id) => id.startsWith("legacy-"))).toEqual(
      [],
    );
    expect(hadFile).toBe(false);
    expect(fs.isFile(`${DEST}/${INTEGRATION_FILE}`)).toBe(false);
  });

  it("returns equal item lists for a dry run and an apply run", () => {
    const dryRun = run(oldDestination(), { dryRun: true });
    const apply = run(oldDestination());

    expect(itemIds(dryRun)).toEqual(itemIds(apply));
    expect(itemIds(apply).length).toBeGreaterThan(0);
  });

  it("detect returns the same legacy item ids with source detect", () => {
    const fs = oldDestination();
    const result = run(fs);

    const detected = detectPushDownIntegration({
      fs,
      destinationRoot: DEST,
      extensionRoot: SEED_EXTENSION_ROOT,
    }).conflicts.filter((item) => item.kind.startsWith("legacy-"));

    expect(detected.map((item) => item.id)).toEqual(
      itemIds(result).filter((id) => id.startsWith("legacy-")),
    );
    expect(detected.every((item) => item.source === "detect")).toBe(true);
  });
});
