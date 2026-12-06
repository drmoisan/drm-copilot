/**
 * Coverage-threshold contract for the legacy-identity production modules
 * (issue #1256). The per-file thresholds live in
 * `jest.legacy-identity-coverage.json` and are merged into the
 * `coverageThreshold` map of `jest.config.cjs`.
 */

import * as fs from "node:fs";
import { createRequire } from "node:module";
import * as path from "node:path";

import { describe, expect, it } from "@jest/globals";

const EXTENSION_ROOT = path.resolve(__dirname, "..", "..");
const MODULE_DIRECTORY = path.join(EXTENSION_ROOT, "src", "legacy-identity");
const THRESHOLD_MAP_PATH = path.join(
  EXTENSION_ROOT,
  "jest.legacy-identity-coverage.json",
);

interface ThresholdEntry {
  readonly lines: number;
  readonly branches: number;
}

function loadThresholdMap(): Record<string, ThresholdEntry> {
  return JSON.parse(fs.readFileSync(THRESHOLD_MAP_PATH, "utf8")) as Record<
    string,
    ThresholdEntry
  >;
}

function listModuleKeys(): string[] {
  return fs
    .readdirSync(MODULE_DIRECTORY)
    .filter((name) => name.endsWith(".ts") && !name.endsWith(".d.ts"))
    .map((name) => `./src/legacy-identity/${name}`)
    .sort();
}

function loadJestCoverageThreshold(): Record<string, unknown> {
  // The Jest configuration is a CommonJS module, loaded through createRequire.
  const loadCommonJs = createRequire(__filename);
  const config = loadCommonJs(path.join(EXTENSION_ROOT, "jest.config.cjs")) as {
    coverageThreshold: Record<string, unknown>;
  };
  return config.coverageThreshold;
}

describe("legacy-identity coverage threshold map", () => {
  it("coverage map keys equal the src/legacy-identity module set", () => {
    // Arrange
    const modules = listModuleKeys();
    const map = loadThresholdMap();

    // Assert
    expect(modules.length).toBeGreaterThan(0);
    expect(map).not.toHaveProperty("global");
    expect(Object.keys(map).sort()).toEqual(modules);
    for (const [modulePath, entry] of Object.entries(map)) {
      expect(entry).toEqual({ lines: 85, branches: 75 });
      expect(fs.existsSync(path.join(EXTENSION_ROOT, modulePath))).toBe(true);
    }
  });

  it("coverage map is merged into the jest coverageThreshold map", () => {
    // Arrange
    const entries = Object.entries(loadThresholdMap());
    const merged = loadJestCoverageThreshold();

    // Assert
    expect(entries.length).toBeGreaterThan(0);
    for (const [modulePath, entry] of entries) {
      expect(merged[modulePath]).toEqual(entry);
    }
  });
});
