/**
 * Unit tests of the unmerged-path context-key tracker (issue #1248, AC-68).
 *
 * The Git API seam is a hand-written fake whose events are fired by the test.
 */
import { describe, expect, it } from "@jest/globals";

import {
  ADDITIVE_INDEX_CONFLICTS_CONTEXT_KEY,
  createAdditiveIndexConflictContextTracker,
  type AdditiveIndexDisposable,
  type AdditiveIndexEvent,
  type AdditiveIndexGitApiSeam,
  type AdditiveIndexScmRepositorySeam,
} from "../../../src/lib/additive-index/additive-index-scm-context-key";

/** A fake event source that records live subscriptions. */
class FakeEvent<T> {
  readonly listeners = new Set<(value: T) => void>();

  readonly event: AdditiveIndexEvent<T> = (listener) => {
    this.listeners.add(listener);
    const subscription: AdditiveIndexDisposable = {
      dispose: () => {
        this.listeners.delete(listener);
      },
    };
    return subscription;
  };

  fire(value: T): void {
    for (const listener of [...this.listeners]) {
      listener(value);
    }
  }
}

/** A fake repository with a settable merge-change count. */
class FakeRepository implements AdditiveIndexScmRepositorySeam {
  readonly changed = new FakeEvent<void>();
  readonly onDidChangeState = this.changed.event;

  constructor(public count = 0) {}

  mergeChangeCount(): number {
    return this.count;
  }

  setCount(count: number): void {
    this.count = count;
    this.changed.fire(undefined);
  }
}

/** A fake Git API seam. */
class FakeGitApi implements AdditiveIndexGitApiSeam {
  readonly opened = new FakeEvent<AdditiveIndexScmRepositorySeam>();
  readonly closed = new FakeEvent<AdditiveIndexScmRepositorySeam>();
  readonly onDidOpenRepository = this.opened.event;
  readonly onDidCloseRepository = this.closed.event;

  constructor(readonly repositories: AdditiveIndexScmRepositorySeam[] = []) {}
}

/** Create a tracker and record every published value. */
function track(gitApi: AdditiveIndexGitApiSeam | undefined): {
  published: boolean[];
  tracker: ReturnType<typeof createAdditiveIndexConflictContextTracker>;
} {
  const published: boolean[] = [];
  const tracker = createAdditiveIndexConflictContextTracker({
    gitApi,
    setContext: (value) => published.push(value),
  });
  return { published, tracker };
}

describe("createAdditiveIndexConflictContextTracker", () => {
  it("AC-68: the key name is drmCopilot.additiveIndexConflictsPresent", () => {
    expect(ADDITIVE_INDEX_CONFLICTS_CONTEXT_KEY).toBe(
      "drmCopilot.additiveIndexConflictsPresent",
    );
  });

  it("AC-68: no repository yields false with no setContext call", () => {
    const { published, tracker } = track(new FakeGitApi());
    expect(tracker.current()).toBe(false);
    expect(published).toEqual([]);
  });

  it("AC-68: a merge-change count that becomes non-zero yields true, and returning to zero yields false", () => {
    // Arrange
    const repository = new FakeRepository(0);
    const { published, tracker } = track(new FakeGitApi([repository]));

    // Act and Assert
    repository.setCount(2);
    expect(tracker.current()).toBe(true);
    repository.setCount(3);
    repository.setCount(0);
    expect(tracker.current()).toBe(false);
    repository.setCount(0);
    expect(published).toEqual([true, false]);
  });

  it("AC-68: a repository opened with a non-zero count yields true, and closing it yields false and disposes its subscription", () => {
    // Arrange
    const gitApi = new FakeGitApi();
    const { published, tracker } = track(gitApi);
    const repository = new FakeRepository(1);

    // Act
    gitApi.opened.fire(repository);
    const afterOpen = tracker.current();
    gitApi.closed.fire(repository);

    // Assert
    expect(afterOpen).toBe(true);
    expect(tracker.current()).toBe(false);
    expect(repository.changed.listeners.size).toBe(0);
    expect(published).toEqual([true, false]);
  });

  it("AC-68: a repository present at creation with a non-zero count publishes true once", () => {
    const { published, tracker } = track(
      new FakeGitApi([new FakeRepository(1)]),
    );
    expect(tracker.current()).toBe(true);
    expect(published).toEqual([true]);
  });

  it("AC-68: reopening a tracked repository does not subscribe twice", () => {
    const repository = new FakeRepository(0);
    const gitApi = new FakeGitApi([repository]);
    track(gitApi);
    gitApi.opened.fire(repository);
    expect(repository.changed.listeners.size).toBe(1);
  });

  it("AC-68: closing an untracked repository changes nothing", () => {
    const gitApi = new FakeGitApi();
    const { published } = track(gitApi);
    gitApi.closed.fire(new FakeRepository(1));
    expect(published).toEqual([]);
  });

  it("AC-68: with gitApi undefined the value is false and setContext is never called", () => {
    const { published, tracker } = track(undefined);
    tracker.dispose();
    expect(tracker.current()).toBe(false);
    expect(published).toEqual([]);
  });

  it("AC-68: dispose() removes every subscription", () => {
    // Arrange
    const first = new FakeRepository(0);
    const second = new FakeRepository(0);
    const gitApi = new FakeGitApi([first]);
    const { published, tracker } = track(gitApi);
    gitApi.opened.fire(second);

    // Act
    tracker.dispose();
    first.setCount(1);

    // Assert
    expect(first.changed.listeners.size).toBe(0);
    expect(second.changed.listeners.size).toBe(0);
    expect(gitApi.opened.listeners.size).toBe(0);
    expect(gitApi.closed.listeners.size).toBe(0);
    expect(published).toEqual([]);
  });

  it("any repository with merge changes sets the key", () => {
    const clean = new FakeRepository(0);
    const conflicted = new FakeRepository(0);
    const { published, tracker } = track(new FakeGitApi([clean, conflicted]));
    conflicted.setCount(1);
    clean.setCount(0);
    expect(tracker.current()).toBe(true);
    expect(published).toEqual([true]);
  });
});
