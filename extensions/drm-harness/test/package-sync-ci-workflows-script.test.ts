import { readFileSync } from "node:fs";
import * as path from "node:path";

import { describe, expect, it } from "@jest/globals";

/**
 * Contract tables K (extension package scripts) and G (packaging-exclusion
 * lines) of issue #1247. Each row is written literally; each table carries a
 * completeness check in both directions over its stated scope, with an
 * in-memory negative case. The committed files are read read-only.
 */

const EXTENSION_ROOT = path.resolve(__dirname, "..");

/** Return true when `value` is a non-null, non-array object. */
function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === "object" && value !== null && !Array.isArray(value);
}

/** Return the string scripts of a package manifest text. */
function scriptsOf(manifestText: string): Record<string, string> {
  const manifest: unknown = JSON.parse(manifestText);
  if (!isRecord(manifest) || !isRecord(manifest["scripts"])) {
    throw new Error("package.json has no scripts object");
  }
  const scripts: Record<string, string> = {};
  for (const [name, value] of Object.entries(manifest["scripts"])) {
    if (typeof value === "string") {
      scripts[name] = value;
    }
  }
  return scripts;
}

/** One row of table K. */
interface ScriptRow {
  readonly id: string;
  readonly script: string;
  readonly holds: (value: string) => boolean;
}

/** Table K, written literally. */
const TABLE_K: ReadonlyArray<ScriptRow> = [
  {
    id: "K01",
    script: "compile",
    holds: (value) => value.startsWith("npm run sync:ci-workflows && "),
  },
  {
    id: "K02",
    script: "build",
    holds: (value) => value.startsWith("npm run sync:ci-workflows && "),
  },
  {
    id: "K03",
    script: "vscode:prepublish",
    holds: (value) => value === "npm run sync:ci-workflows",
  },
  {
    id: "K04",
    script: "sync:ci-workflows",
    holds: (value) =>
      value.includes("src/tools/sync-ci-workflow-bundle.ts") &&
      value.includes("esbuild") &&
      value.includes("--outfile=out/tools/sync-ci-workflow-bundle.js") &&
      value.endsWith("node out/tools/sync-ci-workflow-bundle.js"),
  },
];

/**
 * Compare the table K scripts with every script in scope (a value naming
 * `sync:ci-workflows` or `sync-ci-workflow-bundle`).
 *
 * @returns The extra script names (in scope, not in the table) and the removed rows (in the table, absent).
 */
function compareScriptScope(scripts: Record<string, string>): {
  extra: string[];
  removed: string[];
} {
  const inScope = Object.entries(scripts)
    .filter(
      ([, value]) =>
        value.includes("sync:ci-workflows") ||
        value.includes("sync-ci-workflow-bundle"),
    )
    .map(([name]) => name);
  const tableNames = TABLE_K.map((row) => row.script);
  return {
    extra: inScope.filter((name) => !tableNames.includes(name)),
    removed: tableNames.filter((name) => !(name in scripts)),
  };
}

/** One row of table G. */
interface IgnoreRow {
  readonly id: string;
  /** Path of the ignore file, relative to the repository root. */
  readonly file: string;
  readonly line: string;
}

const VSCODEIGNORE = "extensions/drm-harness/.vscodeignore";
const GITIGNORE = ".gitignore";
const REPO_ROOT = path.resolve(EXTENSION_ROOT, "..", "..");

/** Table G, written literally. */
const TABLE_G: ReadonlyArray<IgnoreRow> = [
  { id: "G01", file: VSCODEIGNORE, line: "out/tools/**" },
  {
    id: "G02",
    file: GITIGNORE,
    line: "/extensions/drm-harness/resources/ci-workflows/workflows/",
  },
  { id: "G03", file: GITIGNORE, line: "/tests/fixtures/harness-ci/**/bin/" },
  { id: "G04", file: GITIGNORE, line: "/tests/fixtures/harness-ci/**/obj/" },
  {
    id: "G05",
    file: GITIGNORE,
    line: "/tests/fixtures/harness-ci/**/artifacts/",
  },
];

/** Return the lines of a text file without line terminators. */
function linesOf(text: string): string[] {
  return text.split(/\r?\n/);
}

/**
 * Compare the table G lines of one file with every line in its scope.
 *
 * @returns The extra lines (in scope, not in the table) and the removed lines (in the table, absent).
 */
function compareIgnoreScope(
  lines: ReadonlyArray<string>,
  rows: ReadonlyArray<IgnoreRow>,
  inScope: (line: string) => boolean,
): { extra: string[]; removed: string[] } {
  const expected = rows.map((row) => row.line);
  return {
    extra: lines.filter((line) => inScope(line) && !expected.includes(line)),
    removed: expected.filter((line) => !lines.includes(line)),
  };
}

/** Scope of `.vscodeignore`: every line whose first path segment is `out`. */
const vscodeIgnoreScope = (line: string): boolean =>
  line.split("/")[0] === "out";

/** Scope of `.gitignore`: every line containing `resources/ci-workflows` or `harness-ci`. */
const gitIgnoreScope = (line: string): boolean =>
  line.includes("resources/ci-workflows") || line.includes("harness-ci");

const SCRIPTS = scriptsOf(
  readFileSync(path.join(EXTENSION_ROOT, "package.json"), "utf8"),
);

describe("extension package scripts (table K)", () => {
  it.each(TABLE_K)("package script $id matches table K", (row) => {
    const value = SCRIPTS[row.script];
    expect(value).toBeDefined();
    expect(row.holds(value ?? "")).toBe(true);
  });

  it("names every in-scope script in table K and no other", () => {
    expect(compareScriptScope(SCRIPTS)).toEqual({ extra: [], removed: [] });
  });

  it("reports an extra and a removed script in an in-memory package.json", () => {
    const changed: Record<string, string> = Object.fromEntries(
      Object.entries(SCRIPTS).filter(([name]) => name !== "vscode:prepublish"),
    );
    changed["sync:extra"] = "node out/tools/sync-ci-workflow-bundle.js";

    expect(compareScriptScope(changed)).toEqual({
      extra: ["sync:extra"],
      removed: ["vscode:prepublish"],
    });
  });
});

describe("packaging-exclusion lines (table G)", () => {
  const files = new Map<string, string[]>(
    [...new Set(TABLE_G.map((row) => row.file))].map((file) => [
      file,
      linesOf(readFileSync(path.join(REPO_ROOT, ...file.split("/")), "utf8")),
    ]),
  );

  it.each(TABLE_G)("ignore line $id is present exactly once", (row) => {
    const lines = files.get(row.file) ?? [];
    expect(lines.filter((line) => line === row.line)).toHaveLength(1);
  });

  it("names every in-scope .vscodeignore line in table G and no other", () => {
    const rows = TABLE_G.filter((row) => row.file === VSCODEIGNORE);
    expect(
      compareIgnoreScope(
        files.get(VSCODEIGNORE) ?? [],
        rows,
        vscodeIgnoreScope,
      ),
    ).toEqual({
      extra: [],
      removed: [],
    });
  });

  it("names every in-scope .gitignore line in table G and no other", () => {
    const rows = TABLE_G.filter((row) => row.file === GITIGNORE);
    expect(
      compareIgnoreScope(files.get(GITIGNORE) ?? [], rows, gitIgnoreScope),
    ).toEqual({ extra: [], removed: [] });
  });

  it("reports an extra and a removed line in an in-memory .gitignore", () => {
    const rows = TABLE_G.filter((row) => row.file === GITIGNORE);
    const changed = [
      "/extensions/drm-harness/resources/ci-workflows/workflows/",
      "/tests/fixtures/harness-ci/**/bin/",
      "/tests/fixtures/harness-ci/**/obj/",
      "/tests/fixtures/harness-ci/**/coverage/",
    ];

    expect(compareIgnoreScope(changed, rows, gitIgnoreScope)).toEqual({
      extra: ["/tests/fixtures/harness-ci/**/coverage/"],
      removed: ["/tests/fixtures/harness-ci/**/artifacts/"],
    });
  });

  it("reports an extra and a removed line in an in-memory .vscodeignore", () => {
    const rows = TABLE_G.filter((row) => row.file === VSCODEIGNORE);
    const changed = ["out/other/**", "src/**"];

    expect(compareIgnoreScope(changed, rows, vscodeIgnoreScope)).toEqual({
      extra: ["out/other/**"],
      removed: ["out/tools/**"],
    });
  });
});
