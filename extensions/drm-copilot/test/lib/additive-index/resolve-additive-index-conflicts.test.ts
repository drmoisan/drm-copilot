/**
 * Unit tests of the additive index resolver (issue #1248, AC-25 to AC-36,
 * AC-63, AC-64, and the named resolver rules of the plan).
 *
 * The git seam is a hand-written recording fake and the file system is in
 * memory; fixture roots are POSIX paths.
 */
import { describe, expect, it } from "@jest/globals";

import {
  resolveAdditiveIndexConflicts,
  resolveAdditiveIndexConflictsInWorkspace,
} from "../../../src/lib/additive-index/resolve-additive-index-conflicts";
import type { GitOperation } from "../../../src/lib/additive-index/additive-index-git";
import {
  blob,
  entriesFor,
  FakeAdditiveIndexGit,
  FakeCommandRunner,
  RecordingFileSystem,
  type EventLog,
} from "./additive-index-fakes";

const base = "# Memory Index\n\n- [a](a.md)\n";
const ours = `${base}- [o](o.md)\n`;
const theirs = `${base}- [t](t.md)\n`;
const union = `${base}- [o](o.md)\n- [t](t.md)\n`;

/** Standard blobs of one additive conflict. */
const additiveBlobs = { b1: blob(base), o1: blob(ours), t1: blob(theirs) };

/** Build a fake seam and file system that share one event log. */
function scenario(
  options: ConstructorParameters<typeof FakeAdditiveIndexGit>[0],
  files: Readonly<Record<string, string>> = {},
): {
  git: FakeAdditiveIndexGit;
  fileSystem: RecordingFileSystem;
  events: EventLog;
} {
  const events: EventLog = [];
  return {
    git: new FakeAdditiveIndexGit(options, events),
    fileSystem: new RecordingFileSystem({ files }, events),
    events,
  };
}

describe("resolveAdditiveIndexConflicts: classification", () => {
  it("AC-25: a conflicted path that matches no glob is untouched and never read, written, or staged", () => {
    // Arrange
    const { git, fileSystem } = scenario({
      entries: entriesFor("src/a.ts", { 1: "b1", 2: "o1", 3: "t1" }),
      blobs: additiveBlobs,
    });

    // Act
    const result = resolveAdditiveIndexConflicts({ git, fileSystem });

    // Assert
    expect(result.untouched).toEqual([
      { path: "src/a.ts", reason: "not_additive_index_path" },
    ]);
    expect(git.reads).toEqual([]);
    expect(git.staged).toEqual([]);
    expect(fileSystem.writes).toEqual([]);
  });

  it("default glob scope", () => {
    const { git, fileSystem } = scenario({
      entries: [
        ...entriesFor("MEMORY.md", { 1: "b1", 2: "o1", 3: "t1" }),
        ...entriesFor(".claude/agent-memory/x/MEMORY.md", {
          1: "b1",
          2: "o1",
          3: "t1",
        }),
        ...entriesFor("memory.md", { 1: "b1", 2: "o1", 3: "t1" }),
      ],
      blobs: additiveBlobs,
    });
    const result = resolveAdditiveIndexConflicts({ git, fileSystem });
    expect(result.resolved.map((entry) => entry.path)).toEqual([
      ".claude/agent-memory/x/MEMORY.md",
      "MEMORY.md",
    ]);
    expect(result.untouched).toEqual([
      { path: "memory.md", reason: "not_additive_index_path" },
    ]);
    expect(result.globs).toEqual(["**/MEMORY.md"]);
  });

  it.each([
    ["stages 1 and 2 only", { 1: "b1", 2: "o1" }],
    ["stages 1 and 3 only", { 1: "b1", 3: "t1" }],
  ] as const)(
    "AC-26: %s is refused with deleted_on_one_side",
    (_label, stages) => {
      const { git, fileSystem } = scenario({
        entries: entriesFor("MEMORY.md", stages),
        blobs: additiveBlobs,
      });
      const result = resolveAdditiveIndexConflicts({ git, fileSystem });
      expect(result.refused).toEqual([
        expect.objectContaining({
          path: "MEMORY.md",
          reason: "deleted_on_one_side",
        }),
      ]);
    },
  );

  it.each([
    ["stage 2 only", { 2: "o1" }],
    ["stage 3 only", { 3: "t1" }],
  ] as const)("single stage is refused (%s)", (_label, stages) => {
    const { git, fileSystem } = scenario({
      entries: entriesFor("MEMORY.md", stages),
      blobs: additiveBlobs,
    });
    const result = resolveAdditiveIndexConflicts({ git, fileSystem });
    expect(result.refused).toEqual([
      expect.objectContaining({
        path: "MEMORY.md",
        reason: "deleted_on_one_side",
      }),
    ]);
    expect(git.reads).toEqual([]);
    expect(git.staged).toEqual([]);
    expect(fileSystem.writes).toEqual([]);
  });

  it("AC-27: a mode other than 100644 or 100755, or differing modes, is refused with not_regular_file", () => {
    const { git, fileSystem } = scenario({
      entries: [
        ...entriesFor("a/MEMORY.md", { 1: "b1", 2: "o1", 3: "t1" }, "120000"),
        ...entriesFor("b/MEMORY.md", { 1: "b1", 2: "o1" }),
        { path: "b/MEMORY.md", stage: 3, mode: "100755", oid: "t1" },
      ],
      blobs: additiveBlobs,
    });
    const result = resolveAdditiveIndexConflicts({ git, fileSystem });
    expect(result.refused.map((entry) => [entry.path, entry.reason])).toEqual([
      ["a/MEMORY.md", "not_regular_file"],
      ["b/MEMORY.md", "not_regular_file"],
    ]);
    expect(git.reads).toEqual([]);
  });

  it("executable mode 100755 is accepted", () => {
    const { git, fileSystem } = scenario({
      entries: entriesFor("MEMORY.md", { 1: "b1", 2: "o1", 3: "t1" }, "100755"),
      blobs: additiveBlobs,
    });
    const result = resolveAdditiveIndexConflicts({ git, fileSystem });
    expect(result.resolved.map((entry) => entry.path)).toEqual(["MEMORY.md"]);
  });

  it("AC-28: a stage blob that is invalid UTF-8 is refused with not_utf8", () => {
    const { git, fileSystem } = scenario({
      entries: entriesFor("MEMORY.md", { 1: "b1", 2: "bad", 3: "t1" }),
      blobs: { ...additiveBlobs, bad: new Uint8Array([0x61, 0xff, 0x0a]) },
    });
    const result = resolveAdditiveIndexConflicts({ git, fileSystem });
    expect(result.refused).toEqual([
      {
        path: "MEMORY.md",
        reason: "not_utf8",
        detail: "stage 2 blob is not valid UTF-8",
      },
    ]);
  });
});

describe("resolveAdditiveIndexConflicts: write and stage", () => {
  it("AC-29 and AC-31: a refused path is neither written nor staged, and another path still resolves", () => {
    // Arrange
    const { git, fileSystem } = scenario({
      entries: [
        ...entriesFor("a/MEMORY.md", { 1: "b1", 2: "b1", 3: "cut" }),
        ...entriesFor("b/MEMORY.md", { 1: "b1", 2: "o1", 3: "t1" }),
      ],
      blobs: { ...additiveBlobs, cut: blob("# Memory Index\n") },
    });

    // Act
    const result = resolveAdditiveIndexConflicts({ git, fileSystem });

    // Assert
    expect(result.refused).toEqual([
      expect.objectContaining({
        path: "a/MEMORY.md",
        reason: "theirs_not_additive",
      }),
    ]);
    expect(result.resolved.map((entry) => entry.path)).toEqual(["b/MEMORY.md"]);
    expect(fileSystem.writes.map((write) => write.path)).toEqual([
      "/repo/b/MEMORY.md",
    ]);
    expect(git.staged).toEqual(["b/MEMORY.md"]);
  });

  it("AC-30: each resolved path is written and staged once, after every path is computed, with no commit", () => {
    // Arrange
    const { git, fileSystem, events } = scenario({
      entries: [
        ...entriesFor("b/MEMORY.md", { 1: "b1", 2: "o1", 3: "t1" }),
        ...entriesFor("a/MEMORY.md", { 2: "o1", 3: "t1" }),
      ],
      blobs: additiveBlobs,
    });

    // Act
    resolveAdditiveIndexConflicts({ git, fileSystem });

    // Assert
    const lastRead = events
      .map((event) => event.startsWith("read:"))
      .lastIndexOf(true);
    const firstWrite = events.findIndex((event) => event.startsWith("write:"));
    expect(lastRead).toBeLessThan(firstWrite);
    expect(events.slice(firstWrite)).toEqual([
      "write:/repo/a/MEMORY.md",
      "stage:a/MEMORY.md",
      "write:/repo/b/MEMORY.md",
      "stage:b/MEMORY.md",
    ]);
    expect(events.some((event) => event.includes("commit"))).toBe(false);
  });

  it("base absent stages are resolved", () => {
    const { git, fileSystem } = scenario({
      entries: entriesFor("MEMORY.md", { 2: "o1", 3: "t1" }),
      blobs: additiveBlobs,
    });
    const result = resolveAdditiveIndexConflicts({ git, fileSystem });
    expect(result.resolved).toEqual([
      {
        path: "MEMORY.md",
        base_present: false,
        added_from_ours: 1,
        added_from_theirs: 1,
        duplicates_dropped: 0,
      },
    ]);
    expect(fileSystem.files.get("/repo/MEMORY.md")).toBe(union);
  });

  it("written text matches the union", () => {
    // Arrange
    const withBom = scenario({
      entries: entriesFor("MEMORY.md", { 1: "b", 2: "o", 3: "t" }),
      blobs: {
        b: blob(base, true),
        o: blob(ours, true),
        t: blob(theirs, true),
      },
    });
    const without = scenario({
      entries: entriesFor("MEMORY.md", { 1: "b1", 2: "o1", 3: "t1" }),
      blobs: additiveBlobs,
    });

    // Act
    resolveAdditiveIndexConflicts(withBom);
    resolveAdditiveIndexConflicts(without);

    // Assert
    expect(withBom.fileSystem.files.get("/repo/MEMORY.md")).toBe(
      `\uFEFF${union}`,
    );
    expect(without.fileSystem.files.get("/repo/MEMORY.md")).toBe(union);
  });

  it("AC-36: a stage failure raises and paths staged before it stay staged", () => {
    const { git, fileSystem } = scenario({
      entries: [
        ...entriesFor("a/MEMORY.md", { 1: "b1", 2: "o1", 3: "t1" }),
        ...entriesFor("b/MEMORY.md", { 1: "b1", 2: "o1", 3: "t1" }),
      ],
      blobs: additiveBlobs,
      failStageFor: "b/MEMORY.md",
    });
    expect(() => resolveAdditiveIndexConflicts({ git, fileSystem })).toThrow(
      "git add -- b/MEMORY.md failed",
    );
    expect(git.staged).toEqual(["a/MEMORY.md"]);
  });

  it("AC-36: a write failure raises and paths staged before it stay staged", () => {
    const events: EventLog = [];
    const git = new FakeAdditiveIndexGit(
      {
        entries: [
          ...entriesFor("a/MEMORY.md", { 1: "b1", 2: "o1", 3: "t1" }),
          ...entriesFor("b/MEMORY.md", { 1: "b1", 2: "o1", 3: "t1" }),
        ],
        blobs: additiveBlobs,
      },
      events,
    );
    const fileSystem = new RecordingFileSystem(
      { failWriteFor: "/repo/b/MEMORY.md" },
      events,
    );
    expect(() => resolveAdditiveIndexConflicts({ git, fileSystem })).toThrow(
      "EACCES: /repo/b/MEMORY.md",
    );
    expect(git.staged).toEqual(["a/MEMORY.md"]);
  });

  it("logs each resolved path through the optional callback", () => {
    const { git, fileSystem } = scenario({
      entries: entriesFor("MEMORY.md", { 1: "b1", 2: "o1", 3: "t1" }),
      blobs: additiveBlobs,
    });
    const messages: string[] = [];
    resolveAdditiveIndexConflicts({
      git,
      fileSystem,
      log: (message) => messages.push(message),
    });
    expect(messages).toEqual(["resolved and staged MEMORY.md"]);
  });
});

describe("resolveAdditiveIndexConflicts: result", () => {
  it.each(["merge", "rebase", "cherry-pick"] as const)(
    "AC-32: operation %s is reported and the union text is identical across operations",
    (operation: GitOperation) => {
      const { git, fileSystem } = scenario({
        operation,
        entries: entriesFor("MEMORY.md", { 1: "b1", 2: "o1", 3: "t1" }),
        blobs: additiveBlobs,
      });
      const result = resolveAdditiveIndexConflicts({ git, fileSystem });
      expect(result.operation).toBe(operation);
      expect(fileSystem.files.get("/repo/MEMORY.md")).toBe(union);
    },
  );

  it("no operation head", () => {
    const { git, fileSystem } = scenario({
      operation: "none",
      entries: entriesFor("MEMORY.md", { 1: "b1", 2: "o1", 3: "t1" }),
      blobs: additiveBlobs,
    });
    const result = resolveAdditiveIndexConflicts({ git, fileSystem });
    expect(result.operation).toBe("none");
    expect(git.staged).toEqual(["MEMORY.md"]);
  });

  it("AC-33: a second run with no unmerged entries returns empty lists and re-reads the seam", () => {
    const { git, fileSystem } = scenario({ entries: [] });
    const first = resolveAdditiveIndexConflicts({ git, fileSystem });
    const second = resolveAdditiveIndexConflicts({ git, fileSystem });
    expect(second.resolved).toEqual([]);
    expect(second.refused).toEqual([]);
    expect(second.untouched).toEqual([]);
    expect(first).toEqual(second);
    expect(git.listCalls).toBe(2);
  });

  it("AC-34: the result and its entries carry exactly the spec keys", () => {
    // Arrange
    const { git, fileSystem } = scenario({
      entries: [
        ...entriesFor("a/MEMORY.md", { 1: "b1", 2: "o1", 3: "t1" }),
        ...entriesFor("b/MEMORY.md", { 1: "b1", 2: "o1" }),
        ...entriesFor("c.ts", { 1: "b1", 2: "o1", 3: "t1" }),
      ],
      blobs: additiveBlobs,
    });

    // Act
    const result = resolveAdditiveIndexConflicts({ git, fileSystem });

    // Assert
    expect(Object.keys(result).sort()).toEqual([
      "globs",
      "operation",
      "refused",
      "resolved",
      "untouched",
    ]);
    expect(Object.keys(result.resolved[0] ?? {}).sort()).toEqual([
      "added_from_ours",
      "added_from_theirs",
      "base_present",
      "duplicates_dropped",
      "path",
    ]);
    expect(Object.keys(result.refused[0] ?? {}).sort()).toEqual([
      "detail",
      "path",
      "reason",
    ]);
    expect(Object.keys(result.untouched[0] ?? {}).sort()).toEqual([
      "path",
      "reason",
    ]);
  });

  it("AC-35: result paths are repository-relative POSIX paths sorted in code-point order", () => {
    // Arrange
    const paths = [
      "z/MEMORY.md",
      "\uE000/MEMORY.md",
      "\u{1F600}/MEMORY.md",
      "A/MEMORY.md",
      "a\\b/MEMORY.md",
    ];
    const { git, fileSystem } = scenario({
      entries: paths.flatMap((path) =>
        entriesFor(path, { 1: "b1", 2: "o1", 3: "t1" }),
      ),
      blobs: additiveBlobs,
    });

    // Act
    const result = resolveAdditiveIndexConflicts({ git, fileSystem });

    // Assert
    const resolvedPaths = result.resolved.map((entry) => entry.path);
    expect(resolvedPaths).toEqual([
      "A/MEMORY.md",
      "a/b/MEMORY.md",
      "z/MEMORY.md",
      "\uE000/MEMORY.md",
      "\u{1F600}/MEMORY.md",
    ]);
    for (const path of resolvedPaths) {
      expect(path).not.toMatch(/^(?:[A-Za-z]:|\/)/);
      expect(path).not.toContain("\\");
    }
  });
});

describe("resolveAdditiveIndexConflicts: configuration", () => {
  const configured = JSON.stringify({
    additive_index_paths: ["docs/**/INDEX.md"],
  });

  it("AC-63: configured globs replace the default", () => {
    // Arrange
    const { git, fileSystem } = scenario(
      {
        entries: [
          ...entriesFor("docs/a/INDEX.md", { 1: "b1", 2: "o1", 3: "t1" }),
          ...entriesFor("MEMORY.md", { 1: "b1", 2: "o1", 3: "t1" }),
        ],
        blobs: additiveBlobs,
      },
      { "/repo/config/blast-radius.json": configured },
    );

    // Act
    const result = resolveAdditiveIndexConflicts({ git, fileSystem });

    // Assert
    expect(result.resolved.map((entry) => entry.path)).toEqual([
      "docs/a/INDEX.md",
    ]);
    expect(result.untouched).toEqual([
      { path: "MEMORY.md", reason: "not_additive_index_path" },
    ]);
    expect(result.globs).toEqual(["docs/**/INDEX.md"]);
  });

  it("configured glob is anchored at the repository root", () => {
    const { git, fileSystem } = scenario(
      {
        entries: entriesFor("x/docs/a/INDEX.md", { 1: "b1", 2: "o1", 3: "t1" }),
        blobs: additiveBlobs,
      },
      { "/repo/config/blast-radius.json": configured },
    );
    const result = resolveAdditiveIndexConflicts({ git, fileSystem });
    expect(result.untouched).toEqual([
      { path: "x/docs/a/INDEX.md", reason: "not_additive_index_path" },
    ]);
  });

  it("AC-63: config is read at the top level", () => {
    // Arrange
    const runner = new FakeCommandRunner((args) =>
      args[1] === "rev-parse" && args[2] === "--show-toplevel"
        ? { stdout: "/repo", stderr: "", code: 0 }
        : args[1] === "rev-parse"
          ? { stdout: "", stderr: "", code: 1 }
          : { stdout: "", stderr: "", code: 0 },
    );
    const fileSystem = new RecordingFileSystem({
      files: { "/repo/sub/config/blast-radius.json": configured },
      directories: ["/repo/sub"],
    });

    // Act
    const result = resolveAdditiveIndexConflictsInWorkspace("/repo/sub", {
      runner,
      fileSystem,
      readBlobBytes: () => new Uint8Array(),
    });

    // Assert
    expect(result.globs).toEqual(["**/MEMORY.md"]);
    expect(result.operation).toBe("none");
    expect(runner.calls[0]?.options).toEqual({ cwd: "/repo/sub" });
  });

  it("AC-64: invalid config fails before any git work", () => {
    // Arrange
    const { git, fileSystem } = scenario(
      {
        entries: entriesFor("MEMORY.md", { 1: "b1", 2: "o1", 3: "t1" }),
        blobs: additiveBlobs,
      },
      {
        "/repo/config/blast-radius.json": JSON.stringify({
          additive_index_paths: [],
        }),
      },
    );

    // Act and Assert
    expect(() => resolveAdditiveIndexConflicts({ git, fileSystem })).toThrow(
      /^ADDITIVE_INDEX_CONFIG_INVALID:/,
    );
    expect(git.reads).toEqual([]);
    expect(git.staged).toEqual([]);
    expect(fileSystem.writes).toEqual([]);
  });

  it("workspace root that is not a directory is rejected", () => {
    const runner = new FakeCommandRunner();
    expect(() =>
      resolveAdditiveIndexConflictsInWorkspace("/missing", {
        runner,
        fileSystem: new RecordingFileSystem(),
      }),
    ).toThrow("workspace_root is not a directory: /missing");
    expect(runner.calls).toEqual([]);
  });
});
