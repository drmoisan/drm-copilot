/**
 * Tests of the Source Control adapter (issue #1248, AC-69, and the named
 * adapter rules of the plan). The `vscode` mock is scoped to this file; the
 * Git extension API is a hand-written fake.
 */
import { beforeEach, describe, expect, it, jest } from "@jest/globals";

jest.mock(
  "vscode",
  () => ({
    extensions: undefined,
    commands: { executeCommand: jest.fn() },
    Uri: { file: (fsPath: string) => ({ fsPath }) },
  }),
  { virtual: true },
);

import {
  createGitCommandTargetSeam,
  getBuiltInGitApi,
  registerAdditiveIndexScmContext,
  type GitApiLike,
  type GitRepositoryLike,
} from "../src/additive-index-scm-context";

/** The mutable `vscode` mock of this file. */
interface VscodeMock {
  extensions: { getExtension: jest.Mock } | undefined;
  commands: { executeCommand: jest.Mock };
}

const vscodeMock = jest.requireMock("vscode") as VscodeMock;

/** A fake event source that records live listeners. */
class FakeEvent<T> {
  readonly listeners = new Set<(value: T) => unknown>();

  readonly event = (listener: (value: T) => unknown): { dispose(): void } => {
    this.listeners.add(listener);
    return { dispose: () => this.listeners.delete(listener) };
  };

  fire(value: T): void {
    for (const listener of [...this.listeners]) {
      listener(value);
    }
  }
}

/** A fake Git repository. */
class FakeRepository implements GitRepositoryLike {
  readonly changed = new FakeEvent<void>();
  readonly state: {
    mergeChanges: unknown[];
    readonly onDidChange: GitRepositoryLike["state"]["onDidChange"];
  };

  constructor(
    readonly rootUri: { readonly fsPath: string },
    conflicts = 0,
    readonly ui: { readonly selected: boolean } = { selected: false },
  ) {
    this.state = {
      mergeChanges: Array.from({ length: conflicts }, () => ({})),
      onDidChange: this.changed.event,
    };
  }
}

/** A fake Git API. */
class FakeGitApi implements GitApiLike {
  readonly opened = new FakeEvent<GitRepositoryLike>();
  readonly closed = new FakeEvent<GitRepositoryLike>();
  readonly onDidOpenRepository = this.opened.event;
  readonly onDidCloseRepository = this.closed.event;
  readonly lookups: string[] = [];

  constructor(readonly repositories: GitRepositoryLike[] = []) {}

  getRepository(uri: { readonly fsPath: string }): GitRepositoryLike | null {
    this.lookups.push(uri.fsPath);
    return (
      this.repositories.find((repository) =>
        uri.fsPath.startsWith(`${repository.rootUri.fsPath}/`),
      ) ?? null
    );
  }
}

/** Install a Git extension whose `activate` resolves to the given API. */
function installGitExtension(options: {
  readonly isActive?: boolean;
  readonly activate?: () => Promise<unknown>;
  readonly getAPI?: () => GitApiLike;
}): { activate: jest.Mock; getExtension: jest.Mock } {
  const exports = { getAPI: options.getAPI ?? (() => new FakeGitApi()) };
  const activate = jest.fn(
    options.activate ?? (() => Promise.resolve(exports)),
  );
  const getExtension = jest.fn((id: unknown) =>
    id === "vscode.git"
      ? { isActive: options.isActive ?? false, exports, activate }
      : undefined,
  );
  vscodeMock.extensions = { getExtension };
  return { activate, getExtension };
}

/** Let pending promise callbacks run. */
async function flush(): Promise<void> {
  for (let index = 0; index < 10; index += 1) {
    await Promise.resolve();
  }
}

/** A recording output channel. */
function output(): { lines: string[]; appendLine(line: string): void } {
  const lines: string[] = [];
  return { lines, appendLine: (line) => lines.push(line) };
}

beforeEach(() => {
  vscodeMock.extensions = undefined;
  vscodeMock.commands.executeCommand.mockReset();
  vscodeMock.commands.executeCommand.mockImplementation(() =>
    Promise.resolve(undefined),
  );
});

describe("registerAdditiveIndexScmContext without a Git API", () => {
  it("AC-69: getExtension returning undefined keeps the key false with no setContext call and no output", async () => {
    vscodeMock.extensions = { getExtension: jest.fn(() => undefined) };
    const sink = output();
    expect(() => registerAdditiveIndexScmContext(sink)).not.toThrow();
    await flush();
    expect(vscodeMock.commands.executeCommand).not.toHaveBeenCalled();
    expect(sink.lines).toEqual([]);
  });

  it("AC-69: an absent vscode.extensions namespace keeps the key false with no output", async () => {
    const sink = output();
    registerAdditiveIndexScmContext(sink);
    await flush();
    expect(vscodeMock.commands.executeCommand).not.toHaveBeenCalled();
    expect(sink.lines).toEqual([]);
  });

  it("AC-69: a rejected activation writes one output line and makes no setContext call", async () => {
    installGitExtension({
      activate: () => Promise.reject(new Error("activation failed")),
    });
    const sink = output();
    registerAdditiveIndexScmContext(sink);
    await flush();
    expect(vscodeMock.commands.executeCommand).not.toHaveBeenCalled();
    expect(sink.lines).toEqual([
      "[additive-index] Git extension API unavailable: activation failed",
    ]);
  });

  it("AC-69: a throwing getAPI(1) writes one output line and makes no setContext call", async () => {
    installGitExtension({
      getAPI: () => {
        throw "git disabled";
      },
    });
    const sink = output();
    registerAdditiveIndexScmContext(sink);
    await flush();
    expect(vscodeMock.commands.executeCommand).not.toHaveBeenCalled();
    expect(sink.lines).toEqual([
      "[additive-index] Git extension API unavailable: git disabled",
    ]);
  });
});

describe("registerAdditiveIndexScmContext with a Git API", () => {
  it("AC-69: maps state.mergeChanges.length and publishes through setContext", async () => {
    // Arrange
    const repository = new FakeRepository({ fsPath: "/repos/one" }, 2);
    installGitExtension({ getAPI: () => new FakeGitApi([repository]) });

    // Act
    const disposable = registerAdditiveIndexScmContext(output());
    await flush();
    repository.state.mergeChanges = [];
    repository.changed.fire(undefined);

    // Assert
    expect(vscodeMock.commands.executeCommand.mock.calls).toEqual([
      ["setContext", "drmHarness.additiveIndexConflictsPresent", true],
      ["setContext", "drmHarness.additiveIndexConflictsPresent", false],
    ]);
    disposable.dispose();
    expect(repository.changed.listeners.size).toBe(0);
  });

  it("AC-69: opened and closed repositories update the key", async () => {
    const api = new FakeGitApi();
    installGitExtension({ getAPI: () => api });
    registerAdditiveIndexScmContext(output());
    await flush();
    const repository = new FakeRepository({ fsPath: "/repos/two" }, 1);
    api.opened.fire(repository);
    api.closed.fire(repository);
    expect(
      vscodeMock.commands.executeCommand.mock.calls.map((call) => call[2]),
    ).toEqual([true, false]);
    expect(repository.changed.listeners.size).toBe(0);
  });

  it("a rejected setContext writes one output line", async () => {
    vscodeMock.commands.executeCommand.mockImplementation(() =>
      Promise.reject(new Error("no context")),
    );
    installGitExtension({
      getAPI: () => new FakeGitApi([new FakeRepository({ fsPath: "/r" }, 1)]),
    });
    const sink = output();
    registerAdditiveIndexScmContext(sink);
    await flush();
    expect(sink.lines).toEqual([
      "[additive-index] setContext failed: no context",
    ]);
  });

  it("an active Git extension is not activated again", async () => {
    const { activate } = installGitExtension({ isActive: true });
    expect(await getBuiltInGitApi()).toBeInstanceOf(FakeGitApi);
    expect(activate).not.toHaveBeenCalled();
  });

  it("an inactive Git extension is activated once", async () => {
    const { activate } = installGitExtension({});
    expect(await getBuiltInGitApi()).toBeInstanceOf(FakeGitApi);
    expect(activate).toHaveBeenCalledTimes(1);
  });

  it("dispose before the Git API resolves disposes the tracker on resolution", async () => {
    // Arrange
    const api = new FakeGitApi([new FakeRepository({ fsPath: "/r" }, 1)]);
    let release: (value: unknown) => void = () => undefined;
    installGitExtension({
      activate: () =>
        new Promise((resolve) => {
          release = resolve;
        }),
    });

    // Act
    const disposable = registerAdditiveIndexScmContext(output());
    disposable.dispose();
    release({ getAPI: () => api });
    await flush();

    // Assert
    expect(vscodeMock.commands.executeCommand).not.toHaveBeenCalled();
    expect(api.opened.listeners.size).toBe(0);
    expect(api.closed.listeners.size).toBe(0);
  });
});

describe("createGitCommandTargetSeam", () => {
  it("repository root for a path uses getRepository", () => {
    const api = new FakeGitApi([new FakeRepository({ fsPath: "/repos/one" })]);
    const seam = createGitCommandTargetSeam(api, () => "/workspace");
    expect(seam.repositoryRootFor("/repos/one/MEMORY.md")).toBe("/repos/one");
    expect(api.lookups).toEqual(["/repos/one/MEMORY.md"]);
    expect(seam.workspaceRoot()).toBe("/workspace");
  });

  it("a path outside every repository has no root", () => {
    const api = new FakeGitApi([new FakeRepository({ fsPath: "/repos/one" })]);
    expect(
      createGitCommandTargetSeam(api, () => "/w").repositoryRootFor(
        "/elsewhere/x.md",
      ),
    ).toBeUndefined();
    expect(
      createGitCommandTargetSeam(undefined, () => "/w").repositoryRootFor(
        "/repos/one/x.md",
      ),
    ).toBeUndefined();
  });

  it("selected repository root requires exactly one selected repository", () => {
    const selectedOne = new FakeRepository({ fsPath: "/repos/one" }, 0, {
      selected: true,
    });
    const selectedTwo = new FakeRepository({ fsPath: "/repos/two" }, 0, {
      selected: true,
    });
    const unselected = new FakeRepository({ fsPath: "/repos/three" });
    const rootFor = (repositories: GitRepositoryLike[]): string | undefined =>
      createGitCommandTargetSeam(
        new FakeGitApi(repositories),
        () => "/w",
      ).selectedRepositoryRoot();
    expect(rootFor([selectedOne, unselected])).toBe("/repos/one");
    expect(rootFor([unselected])).toBeUndefined();
    expect(rootFor([selectedOne, selectedTwo])).toBeUndefined();
    expect(
      createGitCommandTargetSeam(
        undefined,
        () => "/w",
      ).selectedRepositoryRoot(),
    ).toBeUndefined();
  });
});
