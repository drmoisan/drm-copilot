/**
 * Git seam of the additive index resolver (issue #1248).
 *
 * Every call except the raw blob read goes through the injected
 * {@link CommandRunner} at the worktree top level. Blobs are read as raw
 * bytes, because the runner decodes lossily and strips trailing newlines.
 * State changes are limited to `git add -- <path>`; the seam issues no
 * commit, ref, or configuration command.
 */

import { spawnSync } from "node:child_process";

import type { CommandRunner } from "../subprocess-runner";

/** Buffer limit of the unmerged listing: 256 MiB. */
export const ADDITIVE_INDEX_LIST_MAX_BUFFER = 256 * 1024 * 1024;

/** Buffer limit of one blob read: 64 MiB. */
export const ADDITIVE_INDEX_BLOB_MAX_BUFFER = 64 * 1024 * 1024;

/** One unmerged index entry of `git ls-files -u -z`. */
export interface UnmergedEntry {
  readonly path: string;
  readonly stage: 1 | 2 | 3;
  readonly mode: string;
  readonly oid: string;
}

/** The in-progress operation named by the first resolving operation head. */
export type GitOperation =
  "merge" | "rebase" | "cherry-pick" | "revert" | "none";

/** Git operations the resolver needs. */
export interface AdditiveIndexGit {
  /** `git rev-parse --show-toplevel`. */
  topLevel(): string;
  /** First of `REBASE_HEAD`, `CHERRY_PICK_HEAD`, `MERGE_HEAD`, `REVERT_HEAD` that resolves. */
  operation(): GitOperation;
  /** `git ls-files -u -z`, parsed. */
  listUnmerged(): ReadonlyArray<UnmergedEntry>;
  /** `git cat-file blob <oid>`, as raw bytes. */
  readBlob(oid: string): Uint8Array;
  /** `git add -- <path>`; throws when git exits non-zero. */
  stage(path: string): void;
}

/** Reader of one blob's raw bytes, run at the top level. */
export type ReadBlobBytes = (cwd: string, oid: string) => Uint8Array;

/** Operation heads in detection order. */
const OPERATION_HEADS: ReadonlyArray<readonly [string, GitOperation]> = [
  ["REBASE_HEAD", "rebase"],
  ["CHERRY_PICK_HEAD", "cherry-pick"],
  ["MERGE_HEAD", "merge"],
  ["REVERT_HEAD", "revert"],
];

/**
 * Parse the NUL-terminated output of `git ls-files -u -z`.
 *
 * Each record is `<mode> <oid> <stage>` followed by a TAB and the path; the
 * record is split on its first TAB, so a path may contain spaces, TABs, and
 * non-ASCII characters.
 *
 * @param stdout Raw stdout.
 * @returns The entries in output order.
 * @throws Error When a record is malformed.
 */
export function parseUnmergedEntries(
  stdout: string,
): ReadonlyArray<UnmergedEntry> {
  const entries: UnmergedEntry[] = [];
  for (const record of stdout.split("\0")) {
    if (record === "") {
      continue;
    }
    const tab = record.indexOf("\t");
    const fields = tab < 0 ? [] : record.slice(0, tab).split(" ");
    const [mode, oid, stageText] = fields;
    const stage = Number(stageText);
    if (
      fields.length !== 3 ||
      mode === undefined ||
      oid === undefined ||
      (stage !== 1 && stage !== 2 && stage !== 3)
    ) {
      throw new Error(`Unexpected git ls-files -u record: ${record}`);
    }
    entries.push({ path: record.slice(tab + 1), stage, mode, oid });
  }
  return entries;
}

/**
 * Read one blob's raw bytes with `git cat-file blob`, without a shell.
 *
 * @param cwd Working directory (the top level).
 * @param oid Blob id.
 * @returns The raw bytes.
 * @throws Error When git exits non-zero or with a null status.
 */
export function readGitBlobBytes(cwd: string, oid: string): Uint8Array {
  const completed = spawnSync("git", ["cat-file", "blob", oid], {
    cwd,
    shell: false,
    maxBuffer: ADDITIVE_INDEX_BLOB_MAX_BUFFER,
  });
  if (completed.status !== 0) {
    const stderr =
      completed.stderr instanceof Buffer
        ? completed.stderr.toString("utf8").trim()
        : "";
    throw new Error(
      `git cat-file blob ${oid} failed (${String(completed.status)}): ${stderr}`,
    );
  }
  return new Uint8Array(completed.stdout);
}

/**
 * Create the production seam over a command runner.
 *
 * @param runner Command runner; the real one spawns `git`.
 * @param cwd Directory from which the top level is derived.
 * @param readBlobBytes Raw blob reader; defaults to {@link readGitBlobBytes}.
 * @returns An {@link AdditiveIndexGit} bound to the top level of `cwd`.
 */
export function createAdditiveIndexGit(
  runner: CommandRunner,
  cwd: string,
  readBlobBytes: ReadBlobBytes = readGitBlobBytes,
): AdditiveIndexGit {
  let resolvedTopLevel: string | undefined;
  const topLevel = (): string => {
    resolvedTopLevel ??= runner
      .run(["git", "rev-parse", "--show-toplevel"], { cwd })
      .stdout.trim();
    return resolvedTopLevel;
  };
  return {
    topLevel,
    operation: () => {
      for (const [head, operation] of OPERATION_HEADS) {
        const result = runner.run(
          ["git", "rev-parse", "-q", "--verify", head],
          {
            cwd: topLevel(),
            allowError: true,
          },
        );
        if (result.code === 0) {
          return operation;
        }
      }
      return "none";
    },
    listUnmerged: () =>
      parseUnmergedEntries(
        runner.run(["git", "ls-files", "-u", "-z"], {
          cwd: topLevel(),
          maxBuffer: ADDITIVE_INDEX_LIST_MAX_BUFFER,
        }).stdout,
      ),
    readBlob: (oid) => readBlobBytes(topLevel(), oid),
    stage: (path) => {
      runner.run(["git", "add", "--", path], { cwd: topLevel() });
    },
  };
}
