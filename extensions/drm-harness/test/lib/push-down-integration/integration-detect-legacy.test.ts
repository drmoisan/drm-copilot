/**
 * Legacy CI paths in the shared conflict core (issue #1253, spec B6 and B11).
 *
 * Every legacy path is derived from the renamed constants through
 * `toLegacyName`; no test holds an old-name literal. Every destination is in
 * memory, and the bundled harness workflows are read read-only.
 */

import {
  detectPushDownIntegration,
  evaluateDestinationConflicts,
} from "../../../src/lib/push-down-integration/integration-detect";
import { toLegacyName } from "../../../src/lib/push-down/legacy-name-mapping";
import {
  CI_CALLER_RELATIVE_PATH,
  CI_DATA_FILE_RELATIVE_PATH,
  ciCopyRelativePath,
} from "../../../src/lib/push-down/push-down-ci-workflows";
import { hashPayloadText } from "../../../src/lib/push-down/push-down-destination-manifest";
import {
  CALLER_TEXT,
  DATA_FILE_TEXT,
  DEST,
  destination,
  EXT,
  manifestText,
  type RecordingIntegrationFileSystem,
  seedHarnessWorkflows,
} from "./integration-test-helpers";

const LEGACY_CALLER = toLegacyName(CI_CALLER_RELATIVE_PATH);
const LEGACY_PYTHON_COPY = toLegacyName(ciCopyRelativePath("python"));
const LEGACY_TYPESCRIPT_COPY = toLegacyName(ciCopyRelativePath("typescript"));

/** A copy workflow whose job pins a version other than the harness one. */
const COPY_TEXT = [
  "name: CI",
  "on: workflow_call",
  "jobs:",
  "  python:",
  "    name: Python",
  "    steps:",
  "      - with:",
  "          node-version: 14",
  "",
].join("\n");

/** Build an old destination: data file, recorded legacy caller and copies. */
function legacyDestination(): RecordingIntegrationFileSystem {
  const entry = (text: string) => ({
    layer: "shared",
    pack: "core",
    sha256: hashPayloadText(text),
  });
  const fs = destination({
    [CI_DATA_FILE_RELATIVE_PATH]: DATA_FILE_TEXT,
    [LEGACY_CALLER]: CALLER_TEXT,
    [LEGACY_PYTHON_COPY]: COPY_TEXT,
    [LEGACY_TYPESCRIPT_COPY]: COPY_TEXT,
    ".push-down-manifest.json": manifestText(
      { claude: { packs: ["core", "python", "typescript"] } },
      {
        [LEGACY_CALLER]: entry(CALLER_TEXT),
        [LEGACY_PYTHON_COPY]: entry(COPY_TEXT),
        [LEGACY_TYPESCRIPT_COPY]: entry(COPY_TEXT),
      },
    ),
  });
  seedHarnessWorkflows(fs);
  return fs;
}

describe("legacy CI paths in the conflict core", () => {
  it("raises legacy-path items with source detect and no collision, overlap or version item for them", () => {
    const result = detectPushDownIntegration({
      fs: legacyDestination(),
      destinationRoot: DEST,
      extensionRoot: EXT,
    });

    const legacy = new Set([
      LEGACY_CALLER,
      LEGACY_PYTHON_COPY,
      LEGACY_TYPESCRIPT_COPY,
    ]);
    const forLegacy = result.conflicts.filter((item) => legacy.has(item.path));

    expect(forLegacy.map((item) => [item.kind, item.source])).toEqual([
      ["legacy-path", "detect"],
      ["legacy-path", "detect"],
      ["legacy-path", "detect"],
    ]);
    expect(forLegacy.map((item) => item.id).sort()).toEqual(
      [...legacy].map((path) => `legacy-path:${path}`).sort(),
    );
  });

  it("still raises a collision and a version item for a non-pushed workflow", () => {
    const fs = legacyDestination();
    fs.seed(`${DEST}/.github/workflows/other.yml`, COPY_TEXT);

    const kinds = detectPushDownIntegration({
      fs,
      destinationRoot: DEST,
      extensionRoot: EXT,
    })
      .conflicts.filter((item) => item.path === ".github/workflows/other.yml")
      .map((item) => item.kind);

    expect(kinds).toEqual(
      expect.arrayContaining([
        "workflow-name-collision",
        "version-matrix-difference",
      ]),
    );
  });

  it("raises no legacy item when the kinds exclude both legacy kinds", () => {
    const items = evaluateDestinationConflicts({
      fs: legacyDestination(),
      destinationRoot: DEST,
      extensionRoot: EXT,
      source: "push-down",
      kinds: ["workflow-name-collision", "version-matrix-difference"],
    });

    expect(items.filter((item) => item.kind.startsWith("legacy-"))).toEqual([]);
  });

  it("raises legacy-path items with source push-down when the kinds include them", () => {
    const items = evaluateDestinationConflicts({
      fs: legacyDestination(),
      destinationRoot: DEST,
      extensionRoot: EXT,
      source: "push-down",
      kinds: ["legacy-path"],
    });

    expect(items.map((item) => [item.kind, item.source])).toEqual([
      ["legacy-path", "push-down"],
      ["legacy-path", "push-down"],
      ["legacy-path", "push-down"],
    ]);
  });
});
