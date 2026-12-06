/**
 * Context key that reports unmerged paths in any Git repository (issue #1248,
 * OD-1248-3).
 *
 * The tracker computes `drmHarness.additiveIndexConflictsPresent` from a seam
 * over the built-in Git extension API and publishes it only when the value
 * changes. The module has no `vscode` import; the adapter in
 * `src/additive-index-scm-context.ts` supplies the seam.
 */

/** Name of the context key read by the `scm/title` menu entry. */
export const ADDITIVE_INDEX_CONFLICTS_CONTEXT_KEY =
  "drmHarness.additiveIndexConflictsPresent";

/** A subscription that can be released. */
export interface AdditiveIndexDisposable {
  dispose(): void;
}

/** An event source: register a listener and receive its subscription. */
export type AdditiveIndexEvent<T> = (
  listener: (value: T) => void,
) => AdditiveIndexDisposable;

/** One repository, as the tracker reads it. */
export interface AdditiveIndexScmRepositorySeam {
  /** Number of unmerged paths (`state.mergeChanges.length`). */
  mergeChangeCount(): number;
  /** Fires when the repository state changes. */
  readonly onDidChangeState: AdditiveIndexEvent<void>;
}

/** The Git extension API, as the tracker reads it. */
export interface AdditiveIndexGitApiSeam {
  readonly repositories: ReadonlyArray<AdditiveIndexScmRepositorySeam>;
  readonly onDidOpenRepository: AdditiveIndexEvent<AdditiveIndexScmRepositorySeam>;
  readonly onDidCloseRepository: AdditiveIndexEvent<AdditiveIndexScmRepositorySeam>;
}

/** Options of {@link createAdditiveIndexConflictContextTracker}. */
export interface AdditiveIndexConflictContextTrackerOptions {
  /** The Git API seam, or `undefined` when no Git API is available. */
  readonly gitApi: AdditiveIndexGitApiSeam | undefined;
  /** Publishes a changed value of the context key. */
  readonly setContext: (value: boolean) => void;
}

/** A running tracker. */
export interface AdditiveIndexConflictContextTracker {
  /** The last published value. */
  current(): boolean;
  /** Releases every subscription. */
  dispose(): void;
}

/**
 * Track whether any repository has merge changes.
 *
 * The published value starts `false`; `setContext` is called only when the
 * computed value differs from the last published value, and never when
 * `gitApi` is `undefined`.
 *
 * @param options Git API seam and publisher.
 * @returns The tracker.
 */
export function createAdditiveIndexConflictContextTracker(
  options: AdditiveIndexConflictContextTrackerOptions,
): AdditiveIndexConflictContextTracker {
  let published = false;
  const { gitApi } = options;
  if (gitApi === undefined) {
    return { current: () => published, dispose: () => undefined };
  }

  const tracked = new Map<
    AdditiveIndexScmRepositorySeam,
    AdditiveIndexDisposable
  >();
  const recompute = (): void => {
    const value = [...tracked.keys()].some(
      (repository) => repository.mergeChangeCount() > 0,
    );
    if (value !== published) {
      published = value;
      options.setContext(value);
    }
  };
  const track = (repository: AdditiveIndexScmRepositorySeam): void => {
    if (!tracked.has(repository)) {
      tracked.set(repository, repository.onDidChangeState(recompute));
    }
  };

  for (const repository of gitApi.repositories) {
    track(repository);
  }
  const openSubscription = gitApi.onDidOpenRepository((repository) => {
    track(repository);
    recompute();
  });
  const closeSubscription = gitApi.onDidCloseRepository((repository) => {
    tracked.get(repository)?.dispose();
    tracked.delete(repository);
    recompute();
  });
  recompute();

  return {
    current: () => published,
    dispose: () => {
      openSubscription.dispose();
      closeSubscription.dispose();
      for (const subscription of tracked.values()) {
        subscription.dispose();
      }
      tracked.clear();
    },
  };
}
