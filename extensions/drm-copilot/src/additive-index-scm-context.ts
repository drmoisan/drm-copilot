/**
 * Source Control adapter of the additive index resolver (issue #1248,
 * OD-1248-3).
 *
 * It reads the built-in Git extension API (`vscode.git`, `getAPI(1)`) through
 * a minimal local interface, maintains the context key
 * `drmCopilot.additiveIndexConflictsPresent` through the pure tracker, and
 * maps Git repositories to the command-target seam. No `git.d.ts` is vendored
 * and no extension dependency is declared, so a missing or disabled Git
 * extension only leaves the key `false`.
 */

import * as vscode from "vscode";

import type { AdditiveIndexCommandTargetSeam } from "./lib/additive-index/additive-index-command-target";
import {
  ADDITIVE_INDEX_CONFLICTS_CONTEXT_KEY,
  createAdditiveIndexConflictContextTracker,
  type AdditiveIndexConflictContextTracker,
  type AdditiveIndexGitApiSeam,
  type AdditiveIndexScmRepositorySeam,
} from "./lib/additive-index/additive-index-scm-context-key";

/** A subscription returned by a Git API event. */
interface GitDisposableLike {
  dispose(): unknown;
}

/** The part of a Git extension repository the adapter reads. */
export interface GitRepositoryLike {
  readonly rootUri: { readonly fsPath: string };
  readonly state: {
    readonly mergeChanges: ReadonlyArray<unknown>;
    readonly onDidChange: (listener: () => unknown) => GitDisposableLike;
  };
  readonly ui?: { readonly selected: boolean };
}

/** The part of the Git extension API (version 1) the adapter reads. */
export interface GitApiLike {
  readonly repositories: ReadonlyArray<GitRepositoryLike>;
  readonly onDidOpenRepository: (
    listener: (repository: GitRepositoryLike) => unknown,
  ) => GitDisposableLike;
  readonly onDidCloseRepository: (
    listener: (repository: GitRepositoryLike) => unknown,
  ) => GitDisposableLike;
  getRepository(uri: vscode.Uri): GitRepositoryLike | null;
}

/** The exports of the built-in Git extension. */
interface GitExtensionExportsLike {
  getAPI(version: 1): GitApiLike;
}

/** Output sink of the adapter. */
interface OutputLike {
  appendLine(line: string): void;
}

/** Outcome of loading the Git API. */
interface GitApiLoad {
  readonly api: GitApiLike | undefined;
  readonly error?: unknown;
}

/**
 * Load the Git API, reporting an activation rejection or a `getAPI` throw.
 *
 * @returns The API, or `undefined` with the error that prevented it.
 */
async function loadBuiltInGitApi(): Promise<GitApiLoad> {
  try {
    const extensions = (
      vscode as unknown as { readonly extensions?: typeof vscode.extensions }
    ).extensions;
    const extension =
      extensions?.getExtension<GitExtensionExportsLike>("vscode.git");
    if (extension === undefined) {
      return { api: undefined };
    }
    const exports = extension.isActive
      ? extension.exports
      : await extension.activate();
    return { api: exports.getAPI(1) };
  } catch (error: unknown) {
    return { api: undefined, error };
  }
}

/**
 * Return the built-in Git extension API, or `undefined` when the
 * `vscode.extensions` namespace or the extension is absent, its activation
 * rejects, or `getAPI(1)` throws.
 *
 * @returns The Git API, or `undefined`.
 */
export async function getBuiltInGitApi(): Promise<GitApiLike | undefined> {
  return (await loadBuiltInGitApi()).api;
}

/**
 * Adapt the Git API to the tracker seam. Each Git repository maps to one seam
 * object, so a close event finds the tracked entry.
 *
 * @param api The Git API.
 * @returns The tracker seam.
 */
function toTrackerSeam(api: GitApiLike): AdditiveIndexGitApiSeam {
  const seams = new Map<GitRepositoryLike, AdditiveIndexScmRepositorySeam>();
  const seamFor = (
    repository: GitRepositoryLike,
  ): AdditiveIndexScmRepositorySeam => {
    const existing = seams.get(repository);
    if (existing !== undefined) {
      return existing;
    }
    const seam: AdditiveIndexScmRepositorySeam = {
      mergeChangeCount: () => repository.state.mergeChanges.length,
      onDidChangeState: (listener) =>
        repository.state.onDidChange(() => listener()),
    };
    seams.set(repository, seam);
    return seam;
  };
  return {
    repositories: api.repositories.map(seamFor),
    onDidOpenRepository: (listener) =>
      api.onDidOpenRepository((repository) => listener(seamFor(repository))),
    onDidCloseRepository: (listener) =>
      api.onDidCloseRepository((repository) => {
        const seam = seamFor(repository);
        seams.delete(repository);
        listener(seam);
      }),
  };
}

/**
 * Format an error for the output channel.
 *
 * @param error Any thrown value.
 * @returns Its message.
 */
function describeError(error: unknown): string {
  return error instanceof Error ? error.message : String(error);
}

/**
 * Maintain the context key from the built-in Git extension API.
 *
 * Initialization never throws: without a Git API the key stays `false` and
 * no `setContext` call is made; an activation rejection or `getAPI` throw is
 * written to `output`.
 *
 * @param output Output channel.
 * @returns A disposable that releases the tracker; when it is disposed
 *   before the Git API resolves, no tracker is created on resolution.
 */
export function registerAdditiveIndexScmContext(
  output: OutputLike,
): vscode.Disposable {
  let disposed = false;
  let tracker: AdditiveIndexConflictContextTracker | undefined;
  void loadBuiltInGitApi().then((load) => {
    if (load.error !== undefined) {
      output.appendLine(
        `[additive-index] Git extension API unavailable: ${describeError(load.error)}`,
      );
    }
    if (load.api === undefined || disposed) {
      return;
    }
    tracker = createAdditiveIndexConflictContextTracker({
      gitApi: toTrackerSeam(load.api),
      setContext: (value) => {
        void Promise.resolve(
          vscode.commands.executeCommand(
            "setContext",
            ADDITIVE_INDEX_CONFLICTS_CONTEXT_KEY,
            value,
          ),
        ).catch((error: unknown) => {
          output.appendLine(
            `[additive-index] setContext failed: ${describeError(error)}`,
          );
        });
      },
    });
  });
  return {
    dispose: () => {
      disposed = true;
      tracker?.dispose();
    },
  };
}

/**
 * Map the Git API to the command-target seam.
 *
 * @param gitApi The Git API, or `undefined` when none is available.
 * @param workspaceRoot Returns the workspace root.
 * @returns The seam.
 */
export function createGitCommandTargetSeam(
  gitApi: GitApiLike | undefined,
  workspaceRoot: () => string,
): AdditiveIndexCommandTargetSeam {
  return {
    repositoryRootFor: (fsPath) =>
      gitApi?.getRepository(vscode.Uri.file(fsPath))?.rootUri.fsPath,
    selectedRepositoryRoot: () => {
      const selected = (gitApi?.repositories ?? []).filter(
        (repository) => repository.ui?.selected === true,
      );
      return selected.length === 1 ? selected[0]?.rootUri.fsPath : undefined;
    },
    workspaceRoot,
  };
}
