/**
 * Unit tests of the optional `additive_index_paths` reader (issue #1248,
 * AC-22 and AC-23), against an in-memory file system.
 */
import { describe, expect, it } from "@jest/globals";

import {
  DEFAULT_ADDITIVE_INDEX_GLOBS,
  readAdditiveIndexGlobs,
} from "../../../src/lib/additive-index/additive-index-config";
import type { FileSystem } from "../../../src/lib/file-system";

/** Minimal in-memory file system holding the given files. */
function fileSystemWith(files: Readonly<Record<string, string>>): FileSystem {
  const read = (path: string): string => {
    const content = files[path];
    if (content === undefined) {
      throw new Error(`ENOENT: ${path}`);
    }
    return content;
  };
  return {
    glob: () => [],
    isFile: (path) => files[path] !== undefined,
    exists: (path) => files[path] !== undefined,
    isDirectory: () => false,
    listDirectory: () => [],
    readTextFile: read,
    writeTextFile: () => {
      throw new Error("unexpected write");
    },
    ensureDir: () => undefined,
  };
}

const configPath = "/repo/config/blast-radius.json";

describe("readAdditiveIndexGlobs", () => {
  it("AC-22: an absent config file yields the default globs", () => {
    expect(readAdditiveIndexGlobs(fileSystemWith({}), "/repo")).toEqual([
      "**/MEMORY.md",
    ]);
    expect(DEFAULT_ADDITIVE_INDEX_GLOBS).toEqual(["**/MEMORY.md"]);
  });

  it("AC-22: a config file without the key yields the default globs", () => {
    const fileSystem = fileSystemWith({
      [configPath]: JSON.stringify({ version: 1, mergeable_paths: [] }),
    });
    expect(readAdditiveIndexGlobs(fileSystem, "/repo")).toEqual([
      "**/MEMORY.md",
    ]);
  });

  it("AC-22: a valid key yields its value, read at the top level with a trailing slash", () => {
    const fileSystem = fileSystemWith({
      [configPath]: JSON.stringify({
        additive_index_paths: ["docs/**/INDEX.md", ".claude/**/MEMORY.md"],
      }),
    });
    expect(readAdditiveIndexGlobs(fileSystem, "/repo/")).toEqual([
      "docs/**/INDEX.md",
      ".claude/**/MEMORY.md",
    ]);
  });

  it.each([
    ["not an array", "**/MEMORY.md", "additive_index_paths is not an array."],
    ["an empty array", [], "additive_index_paths is empty."],
    ["a non-string member", [3], "additive_index_paths[0] is not a string."],
    ["an empty string", ["a", ""], "additive_index_paths[1] is empty."],
    [
      "a backslash",
      ["docs\\MEMORY.md"],
      "additive_index_paths[0] contains a backslash.",
    ],
    [
      "a leading slash",
      ["/MEMORY.md"],
      'additive_index_paths[0] starts with "/".',
    ],
    [
      "a dot segment",
      ["./MEMORY.md"],
      'additive_index_paths[0] contains a "." or ".." segment.',
    ],
    [
      "a dot-dot segment",
      ["docs/../MEMORY.md"],
      'additive_index_paths[0] contains a "." or ".." segment.',
    ],
  ])(
    "AC-23: %s fails with ADDITIVE_INDEX_CONFIG_INVALID",
    (_label, value, detail) => {
      const fileSystem = fileSystemWith({
        [configPath]: JSON.stringify({ additive_index_paths: value }),
      });
      expect(() => readAdditiveIndexGlobs(fileSystem, "/repo")).toThrow(
        `ADDITIVE_INDEX_CONFIG_INVALID: ${detail}`,
      );
    },
  );

  it.each([["[1, 2]"], ["null"], ['"text"'], ["7"]])(
    "AC-23: a file that is not a JSON object (%s) fails with ADDITIVE_INDEX_CONFIG_INVALID",
    (content) => {
      const fileSystem = fileSystemWith({ [configPath]: content });
      expect(() => readAdditiveIndexGlobs(fileSystem, "/repo")).toThrow(
        "ADDITIVE_INDEX_CONFIG_INVALID: config/blast-radius.json is not a JSON object.",
      );
    },
  );

  it("unparseable JSON fails", () => {
    const fileSystem = fileSystemWith({ [configPath]: "{ not json" });
    expect(() => readAdditiveIndexGlobs(fileSystem, "/repo")).toThrow(
      /^ADDITIVE_INDEX_CONFIG_INVALID: config\/blast-radius\.json is not valid JSON: /,
    );
  });
});
