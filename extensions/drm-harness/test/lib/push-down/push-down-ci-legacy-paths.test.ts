/**
 * Legacy CI path recognition of the push-down (issue #1253, spec B6).
 *
 * Every legacy path is derived from the renamed constants through
 * `toLegacyName`; no test holds an old-name literal. Every case uses an
 * in-memory destination.
 */

import { toLegacyName } from "../../../src/lib/push-down/legacy-name-mapping";
import { findCiWorkflowNameCollisions } from "../../../src/lib/push-down/push-down-ci-layer";
import {
  CI_CALLER_RELATIVE_PATH,
  CI_COMMAND_RELATIVE_PATH,
  CI_DATA_FILE_RELATIVE_PATH,
  CI_STEMS,
  ciCopyRelativePath,
  inferCiWorkflowsMode,
  isLegacyCiPath,
  legacyCiPathPairs,
  renamedCiPath,
} from "../../../src/lib/push-down/push-down-ci-workflows";
import { type DestinationManifest } from "../../../src/lib/push-down/push-down-destination-manifest";
import { buildInMemoryFileSystem } from "./push-down.test-helpers";

const LEGACY_CALLER = toLegacyName(CI_CALLER_RELATIVE_PATH);
const LEGACY_DATA = toLegacyName(CI_DATA_FILE_RELATIVE_PATH);
const LEGACY_COPY = toLegacyName(ciCopyRelativePath("python"));

/** Build a manifest that records the given paths. */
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

describe("legacy CI path set", () => {
  it("derives a legacy form that differs from each renamed path", () => {
    expect(LEGACY_CALLER).not.toBe(CI_CALLER_RELATIVE_PATH);
    expect(LEGACY_DATA).not.toBe(CI_DATA_FILE_RELATIVE_PATH);
  });

  it("pairs every legacy path with its renamed path", () => {
    const expected = [
      CI_CALLER_RELATIVE_PATH,
      CI_DATA_FILE_RELATIVE_PATH,
      CI_COMMAND_RELATIVE_PATH,
      ...CI_STEMS.map(ciCopyRelativePath),
    ].map((renamed) => [toLegacyName(renamed), renamed]);

    expect(legacyCiPathPairs()).toEqual(expected);
  });

  it("recognizes legacy paths and maps them to the renamed paths", () => {
    expect(isLegacyCiPath(LEGACY_COPY)).toBe(true);
    expect(renamedCiPath(LEGACY_COPY)).toBe(ciCopyRelativePath("python"));
  });

  it("does not treat a renamed or unrelated path as legacy", () => {
    expect(isLegacyCiPath(CI_CALLER_RELATIVE_PATH)).toBe(false);
    expect(isLegacyCiPath(".github/workflows/ci.yml")).toBe(false);
    expect(renamedCiPath(".github/workflows/ci.yml")).toBeUndefined();
  });
});

describe("inferCiWorkflowsMode with legacy entries", () => {
  it("infers reference from a legacy data-file entry", () => {
    expect(
      inferCiWorkflowsMode(manifestWith([LEGACY_DATA, LEGACY_CALLER])),
    ).toBe("reference");
  });

  it("infers copy from a legacy data file plus a legacy copy", () => {
    expect(inferCiWorkflowsMode(manifestWith([LEGACY_DATA, LEGACY_COPY]))).toBe(
      "copy",
    );
  });

  it("infers copy from the renamed data file plus a legacy copy", () => {
    expect(
      inferCiWorkflowsMode(
        manifestWith([CI_DATA_FILE_RELATIVE_PATH, LEGACY_COPY]),
      ),
    ).toBe("copy");
  });

  it("infers off without any data-file entry", () => {
    expect(inferCiWorkflowsMode(manifestWith([LEGACY_CALLER]))).toBe("off");
  });
});

describe("findCiWorkflowNameCollisions with a legacy caller", () => {
  it("raises no collision for a legacy caller named CI", () => {
    const fs = buildInMemoryFileSystem({
      [`/dest/${LEGACY_CALLER}`]: "name: CI\n",
    });

    expect(findCiWorkflowNameCollisions(fs, "/dest")).toEqual([]);
  });

  it("still raises a collision for another workflow named CI", () => {
    const fs = buildInMemoryFileSystem({
      [`/dest/${LEGACY_CALLER}`]: "name: CI\n",
      "/dest/.github/workflows/ci.yml": "name: CI\n",
    });

    const lines = findCiWorkflowNameCollisions(fs, "/dest");

    expect(lines).toHaveLength(1);
    expect(lines[0]).toContain(".github/workflows/ci.yml");
  });
});
