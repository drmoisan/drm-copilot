/**
 * Contract test of the extension surface guard marker (issue #1256, AC-15).
 * The marker carries no `exclude` key: the legacy-identity folders and the
 * README note are protected by the committed rename data instead (D-5).
 */

import * as fs from "node:fs";
import * as path from "node:path";

import { describe, expect, it } from "@jest/globals";

const REPOSITORY_ROOT = path.resolve(__dirname, "..", "..", "..", "..");
const MARKER_PATH = path.join(
  REPOSITORY_ROOT,
  "scripts",
  "product-rename",
  "enforced",
  "extension.json",
);

describe("extension guard marker", () => {
  it("extension guard marker holds only schema_version and surface", () => {
    // Arrange
    const marker = JSON.parse(fs.readFileSync(MARKER_PATH, "utf8")) as Record<
      string,
      unknown
    >;

    // Assert
    expect(Object.keys(marker).sort()).toEqual(["schema_version", "surface"]);
    expect(marker["schema_version"]).toBe(1);
    expect(marker["surface"]).toBe("extension");
  });
});
