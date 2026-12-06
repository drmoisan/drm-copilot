/**
 * Unit tests of the additive index git seam (issue #1248, AC-18 to AC-21).
 *
 * Git calls go through a recording fake runner; the raw blob reader runs
 * against a `spawnSync` mock that exists in this file only.
 */
import { beforeEach, describe, expect, it, jest } from "@jest/globals";

import { spawnSync } from "node:child_process";

jest.mock("node:child_process", () => ({ spawnSync: jest.fn() }));

import {
  ADDITIVE_INDEX_BLOB_MAX_BUFFER,
  ADDITIVE_INDEX_LIST_MAX_BUFFER,
  createAdditiveIndexGit,
  parseUnmergedEntries,
  readGitBlobBytes,
} from "../../../src/lib/additive-index/additive-index-git";
import type {
  CommandResult,
  CommandRunOptions,
  CommandRunner,
} from "../../../src/lib/subprocess-runner";

const spawnSyncMock = spawnSync as jest.MockedFunction<typeof spawnSync>;

/** Build a `spawnSync` result holding only the fields the reader reads. */
function spawnResult(
  status: number | null,
  stdout: Buffer,
  stderr: Buffer,
): ReturnType<typeof spawnSync> {
  return {
    status,
    stdout,
    stderr,
    pid: 1,
    output: [null, stdout, stderr],
    signal: null,
  } as ReturnType<typeof spawnSync>;
}

/** Recording fake runner: records argv and options, returns a scripted result. */
class FakeCommandRunner implements CommandRunner {
  readonly calls: Array<{
    readonly args: ReadonlyArray<string>;
    readonly options: CommandRunOptions | undefined;
  }> = [];

  constructor(
    private readonly respond: (args: ReadonlyArray<string>) => CommandResult,
  ) {}

  run(args: readonly string[], options?: CommandRunOptions): CommandResult {
    this.calls.push({ args: [...args], options });
    return this.respond(args);
  }
}

/** Respond to `rev-parse --show-toplevel` with `/repo` and to the given heads. */
function runnerFor(
  resolvingHeads: ReadonlyArray<string>,
  unmerged = "",
): FakeCommandRunner {
  return new FakeCommandRunner((args) => {
    if (args[1] === "rev-parse" && args[2] === "--show-toplevel") {
      return { stdout: "/repo\n", stderr: "", code: 0 };
    }
    if (args[1] === "rev-parse") {
      const head = args[4] ?? "";
      return resolvingHeads.includes(head)
        ? { stdout: "abc", stderr: "", code: 0 }
        : { stdout: "", stderr: "", code: 1 };
    }
    if (args[1] === "ls-files") {
      return { stdout: unmerged, stderr: "", code: 0 };
    }
    return { stdout: "", stderr: "", code: 0 };
  });
}

beforeEach(() => {
  spawnSyncMock.mockReset();
});

describe("parseUnmergedEntries", () => {
  it("AC-18: parses -z records into path, stage, mode, and blob id, splitting on the first TAB", () => {
    // Arrange
    const stdout =
      "100644 aaa 1\tdir/MEMORY.md\0" +
      "100644 bbb 2\tdir/MEMORY.md\0" +
      "100755 ccc 3\tname with spaces\tand tab.md\0" +
      "100644 ddd 2\tnotes/é ü.md\0";

    // Act
    const entries = parseUnmergedEntries(stdout);

    // Assert
    expect(entries).toEqual([
      { path: "dir/MEMORY.md", stage: 1, mode: "100644", oid: "aaa" },
      { path: "dir/MEMORY.md", stage: 2, mode: "100644", oid: "bbb" },
      {
        path: "name with spaces\tand tab.md",
        stage: 3,
        mode: "100755",
        oid: "ccc",
      },
      { path: "notes/é ü.md", stage: 2, mode: "100644", oid: "ddd" },
    ]);
  });

  it("AC-18: empty output yields no entries", () => {
    expect(parseUnmergedEntries("")).toEqual([]);
  });

  it.each([
    ["no tab", "100644 aaa 1 MEMORY.md\0"],
    ["missing field", "100644 1\tMEMORY.md\0"],
    ["stage zero", "100644 aaa 0\tMEMORY.md\0"],
  ])("AC-18: a malformed record (%s) throws", (_label, stdout) => {
    expect(() => parseUnmergedEntries(stdout)).toThrow(
      "Unexpected git ls-files -u record",
    );
  });
});

describe("createAdditiveIndexGit", () => {
  it("AC-19: issues rev-parse, ls-files -u -z, and add -- <path> with the top level as cwd", () => {
    // Arrange
    const runner = runnerFor([], "100644 bbb 2\tMEMORY.md\0");
    const git = createAdditiveIndexGit(
      runner,
      "/repo/sub",
      () => new Uint8Array(),
    );

    // Act
    const top = git.topLevel();
    const entries = git.listUnmerged();
    git.stage("MEMORY.md");

    // Assert
    expect(top).toBe("/repo");
    expect(entries).toHaveLength(1);
    expect(runner.calls).toEqual([
      {
        args: ["git", "rev-parse", "--show-toplevel"],
        options: { cwd: "/repo/sub" },
      },
      {
        args: ["git", "ls-files", "-u", "-z"],
        options: { cwd: "/repo", maxBuffer: ADDITIVE_INDEX_LIST_MAX_BUFFER },
      },
      { args: ["git", "add", "--", "MEMORY.md"], options: { cwd: "/repo" } },
    ]);
  });

  it("AC-19: readBlob reads through the injected reader at the top level", () => {
    const runner = runnerFor([]);
    const reads: Array<[string, string]> = [];
    const git = createAdditiveIndexGit(runner, "/repo/sub", (cwd, oid) => {
      reads.push([cwd, oid]);
      return new Uint8Array([1, 2]);
    });
    expect(git.readBlob("abc")).toEqual(new Uint8Array([1, 2]));
    expect(reads).toEqual([["/repo", "abc"]]);
  });

  it.each([
    [["REBASE_HEAD", "CHERRY_PICK_HEAD", "MERGE_HEAD"], "rebase"],
    [["CHERRY_PICK_HEAD", "MERGE_HEAD"], "cherry-pick"],
    [["MERGE_HEAD", "REVERT_HEAD"], "merge"],
    [["REVERT_HEAD"], "revert"],
    [[], "none"],
  ])("AC-20: heads %j give operation %s", (heads, expected) => {
    const runner = runnerFor(heads);
    const git = createAdditiveIndexGit(runner, "/repo", () => new Uint8Array());
    expect(git.operation()).toBe(expected);
  });

  it("AC-20: operation heads are checked in the order REBASE_HEAD, CHERRY_PICK_HEAD, MERGE_HEAD, REVERT_HEAD", () => {
    const runner = runnerFor([]);
    createAdditiveIndexGit(runner, "/repo", () => new Uint8Array()).operation();
    expect(
      runner.calls
        .filter((call) => call.args[2] === "-q")
        .map((call) => [call.args[4], call.options]),
    ).toEqual([
      ["REBASE_HEAD", { cwd: "/repo", allowError: true }],
      ["CHERRY_PICK_HEAD", { cwd: "/repo", allowError: true }],
      ["MERGE_HEAD", { cwd: "/repo", allowError: true }],
      ["REVERT_HEAD", { cwd: "/repo", allowError: true }],
    ]);
  });

  it("the seam issues only rev-parse, ls-files, and add commands", () => {
    // Arrange
    const runner = runnerFor(
      ["MERGE_HEAD"],
      "100644 a 2\tMEMORY.md\u0000100644 b 3\tMEMORY.md\u0000",
    );
    const git = createAdditiveIndexGit(runner, "/repo", () => new Uint8Array());

    // Act
    git.topLevel();
    git.operation();
    git.listUnmerged();
    git.readBlob("a");
    git.stage("MEMORY.md");

    // Assert
    const subcommands = new Set(runner.calls.map((call) => call.args[1]));
    expect([...subcommands].sort()).toEqual(["add", "ls-files", "rev-parse"]);
    expect(runner.calls.every((call) => call.args[0] === "git")).toBe(true);
  });

  it("AC-21: default blob reader runs git cat-file blob without a shell", () => {
    // Arrange
    spawnSyncMock.mockReturnValue(
      spawnResult(0, Buffer.from([0x61, 0x0a]), Buffer.from([])),
    );
    const git = createAdditiveIndexGit(runnerFor([]), "/repo/sub");

    // Act
    const bytes = git.readBlob("abc");

    // Assert
    expect(Array.from(bytes)).toEqual([0x61, 0x0a]);
    expect(spawnSyncMock).toHaveBeenCalledWith(
      "git",
      ["cat-file", "blob", "abc"],
      {
        cwd: "/repo",
        shell: false,
        maxBuffer: ADDITIVE_INDEX_BLOB_MAX_BUFFER,
      },
    );
  });

  it("AC-21: default blob reader keeps a final newline and non-UTF-8 bytes unchanged", () => {
    spawnSyncMock.mockReturnValue(
      spawnResult(
        0,
        Buffer.from([0xff, 0xfe, 0x61, 0x0a, 0x0a]),
        Buffer.from([]),
      ),
    );
    expect(Array.from(readGitBlobBytes("/repo", "abc"))).toEqual([
      0xff, 0xfe, 0x61, 0x0a, 0x0a,
    ]);
  });

  it("AC-21: default blob reader throws on a non-zero status", () => {
    spawnSyncMock.mockReturnValue(
      spawnResult(128, Buffer.from([]), Buffer.from("fatal: bad object")),
    );
    expect(() => readGitBlobBytes("/repo", "abc")).toThrow(
      "git cat-file blob abc failed (128): fatal: bad object",
    );
  });

  it("AC-21: default blob reader throws on a null status", () => {
    spawnSyncMock.mockReturnValue({
      status: null,
      stdout: null,
      stderr: null,
    } as unknown as ReturnType<typeof spawnSync>);
    expect(() => readGitBlobBytes("/repo", "abc")).toThrow(
      "git cat-file blob abc failed (null): ",
    );
  });
});
