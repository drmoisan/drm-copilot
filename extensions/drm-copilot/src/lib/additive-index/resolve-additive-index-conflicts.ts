/**
 * Resolver of purely additive index conflicts (issue #1248).
 *
 * It lists the unmerged index entries, classifies each conflicted path
 * against the configured globs, computes the union of every matching path,
 * and only then writes and stages each resolved path. A refused or untouched
 * path is neither written nor staged. No commit is created. The module has no
 * `vscode` import, so the MCP server bundle can include it.
 */

import { compileGlob, toPosixPath, type FileSystem } from "../file-system";
import { compareCodePoint } from "../string-ordering";
import type { CommandRunner } from "../subprocess-runner";
import { readAdditiveIndexGlobs } from "./additive-index-config";
import {
  createAdditiveIndexGit,
  type AdditiveIndexGit,
  type GitOperation,
  type ReadBlobBytes,
  type UnmergedEntry,
} from "./additive-index-git";
import { decodeIndexBlob, type DecodedIndexBlob } from "./additive-index-lines";
import {
  mergeAdditiveIndex,
  type RefusalReason,
  type ResolvedOutcome,
} from "./additive-index-union";

/** A resolved path. */
export interface AdditiveIndexResolvedEntry {
  readonly path: string;
  readonly base_present: boolean;
  readonly added_from_ours: number;
  readonly added_from_theirs: number;
  readonly duplicates_dropped: number;
}

/** A refused path; it stays conflicted. */
export interface AdditiveIndexRefusedEntry {
  readonly path: string;
  readonly reason: RefusalReason;
  readonly detail: string;
}

/** A conflicted path outside the configured globs. */
export interface AdditiveIndexUntouchedEntry {
  readonly path: string;
  readonly reason: "not_additive_index_path";
}

/** Result of one resolver run. */
export interface AdditiveIndexResolution {
  readonly operation: GitOperation;
  readonly globs: ReadonlyArray<string>;
  readonly resolved: ReadonlyArray<AdditiveIndexResolvedEntry>;
  readonly refused: ReadonlyArray<AdditiveIndexRefusedEntry>;
  readonly untouched: ReadonlyArray<AdditiveIndexUntouchedEntry>;
}

/** Input of {@link resolveAdditiveIndexConflicts}. */
export interface ResolveAdditiveIndexConflictsInput {
  readonly git: AdditiveIndexGit;
  readonly fileSystem: FileSystem;
  readonly log?: (message: string) => void;
}

/** Dependencies of {@link resolveAdditiveIndexConflictsInWorkspace}. */
export interface ResolveAdditiveIndexWorkspaceDeps {
  readonly runner: CommandRunner;
  readonly fileSystem: FileSystem;
  readonly readBlobBytes?: ReadBlobBytes;
}

/** Stage modes of a regular file. */
const REGULAR_FILE_MODES: ReadonlySet<string> = new Set(["100644", "100755"]);

/** A computed resolution waiting to be written and staged. */
interface PlannedWrite {
  readonly path: string;
  readonly outcome: ResolvedOutcome;
}

/** Per-path verdict before any write. */
type PathVerdict =
  | { readonly kind: "resolved"; readonly outcome: ResolvedOutcome }
  | {
      readonly kind: "refused";
      readonly reason: RefusalReason;
      readonly detail: string;
    };

/**
 * Group unmerged entries by path, keyed by stage.
 *
 * @param entries Unmerged entries.
 * @returns Path to stage to entry.
 */
function groupByPath(
  entries: ReadonlyArray<UnmergedEntry>,
): Map<string, Map<1 | 2 | 3, UnmergedEntry>> {
  const groups = new Map<string, Map<1 | 2 | 3, UnmergedEntry>>();
  for (const entry of entries) {
    const path = toPosixPath(entry.path);
    const stages = groups.get(path) ?? new Map<1 | 2 | 3, UnmergedEntry>();
    stages.set(entry.stage, entry);
    groups.set(path, stages);
  }
  return groups;
}

/**
 * Compute the verdict of one matching path without writing anything.
 *
 * @param stages The path's unmerged entries by stage.
 * @param git Git seam.
 * @returns The verdict.
 */
function computeVerdict(
  stages: ReadonlyMap<1 | 2 | 3, UnmergedEntry>,
  git: AdditiveIndexGit,
): PathVerdict {
  const ours = stages.get(2);
  const theirs = stages.get(3);
  if (ours === undefined || theirs === undefined) {
    return {
      kind: "refused",
      reason: "deleted_on_one_side",
      detail: `stages present: ${[...stages.keys()].sort().join(", ")}`,
    };
  }
  const base = stages.get(1);
  const present = [base, ours, theirs].filter(
    (entry): entry is UnmergedEntry => entry !== undefined,
  );
  const modes = new Set(present.map((entry) => entry.mode));
  if (
    modes.size !== 1 ||
    present.some((entry) => !REGULAR_FILE_MODES.has(entry.mode))
  ) {
    return {
      kind: "refused",
      reason: "not_regular_file",
      detail: `stage modes: ${present.map((entry) => entry.mode).join(", ")}`,
    };
  }
  const decoded = new Map<number, DecodedIndexBlob>();
  for (const entry of present) {
    const blob = decodeIndexBlob(git.readBlob(entry.oid));
    if (blob === null) {
      return {
        kind: "refused",
        reason: "not_utf8",
        detail: `stage ${String(entry.stage)} blob is not valid UTF-8`,
      };
    }
    decoded.set(entry.stage, blob);
  }
  const outcome = mergeAdditiveIndex({
    base: decoded.get(1) ?? null,
    ours: decoded.get(2) as DecodedIndexBlob,
    theirs: decoded.get(3) as DecodedIndexBlob,
  });
  return outcome.kind === "resolved"
    ? { kind: "resolved", outcome }
    : { kind: "refused", reason: outcome.reason, detail: outcome.detail };
}

/**
 * Order entries by path in code-point order.
 *
 * @param entries Entries with a `path`.
 * @returns A sorted copy.
 */
function byPath<T extends { readonly path: string }>(
  entries: ReadonlyArray<T>,
): T[] {
  return [...entries].sort((left, right) =>
    compareCodePoint(left.path, right.path),
  );
}

/**
 * Resolve every purely additive conflict of the configured index paths.
 *
 * All paths are computed before any write; each resolved path is then
 * written (with its BOM restored) and staged.
 *
 * @param input Git seam, file system, and optional log callback.
 * @returns The resolution result.
 * @throws Error For an invalid configuration (before any blob read) and for a
 *   git, write, or stage failure.
 */
export function resolveAdditiveIndexConflicts(
  input: ResolveAdditiveIndexConflictsInput,
): AdditiveIndexResolution {
  const { git, fileSystem } = input;
  const log = input.log ?? ((): void => undefined);
  const topLevel = toPosixPath(git.topLevel()).replace(/\/+$/, "");
  const globs = readAdditiveIndexGlobs(fileSystem, topLevel);
  const matchers = globs.map((glob) => compileGlob(glob));
  const operation = git.operation();

  const resolved: AdditiveIndexResolvedEntry[] = [];
  const refused: AdditiveIndexRefusedEntry[] = [];
  const untouched: AdditiveIndexUntouchedEntry[] = [];
  const planned: PlannedWrite[] = [];
  for (const [path, stages] of groupByPath(git.listUnmerged())) {
    if (!matchers.some((matcher) => matcher.test(path))) {
      untouched.push({ path, reason: "not_additive_index_path" });
      continue;
    }
    const verdict = computeVerdict(stages, git);
    if (verdict.kind === "refused") {
      refused.push({ path, reason: verdict.reason, detail: verdict.detail });
      continue;
    }
    planned.push({ path, outcome: verdict.outcome });
    resolved.push({
      path,
      base_present: stages.has(1),
      added_from_ours: verdict.outcome.addedFromOurs,
      added_from_theirs: verdict.outcome.addedFromTheirs,
      duplicates_dropped: verdict.outcome.duplicatesDropped,
    });
  }

  for (const write of byPath(planned)) {
    const prefix = write.outcome.hasBom ? "\uFEFF" : "";
    fileSystem.writeTextFile(
      `${topLevel}/${write.path}`,
      prefix + write.outcome.text,
    );
    git.stage(write.path);
    log(`resolved and staged ${write.path}`);
  }

  return {
    operation,
    globs: [...globs],
    resolved: byPath(resolved),
    refused: byPath(refused),
    untouched: byPath(untouched),
  };
}

/**
 * Resolve the conflicts of the worktree that contains `workspaceRoot`.
 *
 * @param workspaceRoot A directory inside the worktree.
 * @param deps Command runner, file system, and optional blob reader.
 * @returns The resolution result.
 * @throws Error When `workspaceRoot` is not a directory, and as
 *   {@link resolveAdditiveIndexConflicts} does.
 */
export function resolveAdditiveIndexConflictsInWorkspace(
  workspaceRoot: string,
  deps: ResolveAdditiveIndexWorkspaceDeps,
): AdditiveIndexResolution {
  if (!deps.fileSystem.isDirectory(workspaceRoot)) {
    throw new Error(`workspace_root is not a directory: ${workspaceRoot}`);
  }
  const git = createAdditiveIndexGit(
    deps.runner,
    workspaceRoot,
    deps.readBlobBytes,
  );
  return resolveAdditiveIndexConflicts({ git, fileSystem: deps.fileSystem });
}
