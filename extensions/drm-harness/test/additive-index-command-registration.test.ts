/**
 * Tests of the resolver command (issue #1248, AC-42 to AC-44, AC-71). The
 * `vscode` mock and the mock of the Source Control adapter are scoped to this
 * file; the adapter's own behavior is tested in
 * `additive-index-scm-context.test.ts`.
 */
import { beforeEach, describe, expect, it, jest } from "@jest/globals";
import { readFileSync } from "node:fs";
import { join } from "node:path";

jest.mock(
  "vscode",
  () => ({
    commands: {
      registerCommand: jest.fn((id: string, handler: unknown) => ({
        id,
        handler,
        dispose: jest.fn(),
      })),
    },
    window: {
      showInformationMessage: jest.fn(),
      showWarningMessage: jest.fn(),
      showErrorMessage: jest.fn(),
    },
    workspace: { workspaceFolders: [{ uri: { fsPath: "/workspace" } }] },
  }),
  { virtual: true },
);

jest.mock("../src/additive-index-scm-context", () => ({
  getBuiltInGitApi: jest.fn(() => Promise.resolve({ fake: true })),
  createGitCommandTargetSeam: jest.fn(
    (_api: unknown, workspaceRoot: () => string) => ({
      repositoryRootFor: (fsPath: string) =>
        fsPath.startsWith("/repos/one/") ? "/repos/one" : undefined,
      selectedRepositoryRoot: () => undefined,
      workspaceRoot,
    }),
  ),
  registerAdditiveIndexScmContext: jest.fn(() => ({
    id: "context-key",
    dispose: jest.fn(),
  })),
}));

import * as vscode from "vscode";

import {
  RESOLVE_ADDITIVE_INDEX_CONFLICTS_COMMAND_ID,
  registerResolveAdditiveIndexConflictsCommand,
} from "../src/additive-index-command-registration";
import * as scmContext from "../src/additive-index-scm-context";
import type { AdditiveIndexResolution } from "../src/lib/additive-index/resolve-additive-index-conflicts";
import { registerRepoAutomationCommands } from "../src/repo-automation-command-registration";
import type { RepoAutomationCommandRegistrationOptions } from "../src/repo-automation-command-registration-types";
import type { RepoAutomationService } from "../src/repo-automation-service";

const registerCommandMock = vscode.commands
  .registerCommand as unknown as jest.Mock;
const infoMock = vscode.window.showInformationMessage as unknown as jest.Mock;
const warningMock = vscode.window.showWarningMessage as unknown as jest.Mock;
const errorMock = vscode.window.showErrorMessage as unknown as jest.Mock;
const getBuiltInGitApiMock =
  scmContext.getBuiltInGitApi as unknown as jest.Mock;

const CLEAN: AdditiveIndexResolution = {
  operation: "merge",
  globs: ["**/MEMORY.md"],
  resolved: [
    {
      path: "MEMORY.md",
      base_present: true,
      added_from_ours: 1,
      added_from_theirs: 1,
      duplicates_dropped: 0,
    },
  ],
  refused: [],
  untouched: [],
};

const REFUSED: AdditiveIndexResolution = {
  ...CLEAN,
  resolved: [],
  refused: [{ path: "MEMORY.md", reason: "bom_changed", detail: "differ" }],
};

/** Registration options over a service whose resolver returns `result`. */
function optionsFor(
  resolve: RepoAutomationService["resolveAdditiveIndexConflicts"],
): RepoAutomationCommandRegistrationOptions & {
  lines: string[];
  roots: string[];
} {
  const lines: string[] = [];
  const roots: string[] = [];
  const service = {
    resolveAdditiveIndexConflicts:
      resolve === undefined
        ? undefined
        : (input: { workspaceRoot: string }) => {
            roots.push(input.workspaceRoot);
            return resolve(input);
          },
  } as unknown as RepoAutomationService;
  return {
    lines,
    roots,
    context: {} as RepoAutomationCommandRegistrationOptions["context"],
    output: {
      appendLine: (line: string) => lines.push(line),
    } as unknown as RepoAutomationCommandRegistrationOptions["output"],
    service,
  };
}

/** Register the command and return its handler. */
function handlerFor(
  options: RepoAutomationCommandRegistrationOptions,
): (...args: unknown[]) => Promise<void> {
  registerResolveAdditiveIndexConflictsCommand(options);
  const call = registerCommandMock.mock.calls.find(
    (entry) => entry[0] === RESOLVE_ADDITIVE_INDEX_CONFLICTS_COMMAND_ID,
  );
  return call?.[1] as (...args: unknown[]) => Promise<void>;
}

beforeEach(() => {
  registerCommandMock.mockClear();
  infoMock.mockClear();
  warningMock.mockClear();
  errorMock.mockClear();
  getBuiltInGitApiMock.mockClear();
});

describe("registerResolveAdditiveIndexConflictsCommand", () => {
  it("AC-42: the manifest declares the command with its title, and registerRepoAutomationCommands registers it", () => {
    // Arrange
    const manifest = JSON.parse(
      readFileSync(join(__dirname, "..", "package.json"), "utf8"),
    ) as {
      contributes: { commands: Array<{ command: string; title: string }> };
    };

    // Act
    registerRepoAutomationCommands(optionsFor(() => Promise.resolve(CLEAN)));

    // Assert
    expect(
      manifest.contributes.commands.filter(
        (entry) =>
          entry.command === RESOLVE_ADDITIVE_INDEX_CONFLICTS_COMMAND_ID,
      ),
    ).toEqual([
      expect.objectContaining({
        title: "drm-harness: Resolve Additive Index Conflicts",
      }),
    ]);
    expect(registerCommandMock.mock.calls.map((call) => call[0])).toContain(
      RESOLVE_ADDITIVE_INDEX_CONFLICTS_COMMAND_ID,
    );
  });

  it("AC-43: no arguments run in the workspace root, write pretty JSON to the output, and show an information message", async () => {
    // Arrange
    const options = optionsFor(() => Promise.resolve(CLEAN));

    // Act
    await handlerFor(options)();

    // Assert
    expect(options.roots).toEqual(["/workspace"]);
    expect(getBuiltInGitApiMock).not.toHaveBeenCalled();
    expect(options.lines).toEqual([JSON.stringify(CLEAN, null, 2)]);
    expect(infoMock).toHaveBeenCalledWith(JSON.stringify(CLEAN));
    expect(warningMock).not.toHaveBeenCalled();
  });

  it("AC-43: a non-empty refused list shows a warning message", async () => {
    const options = optionsFor(() => Promise.resolve(REFUSED));
    await handlerFor(options)();
    expect(warningMock).toHaveBeenCalledWith(JSON.stringify(REFUSED));
    expect(infoMock).not.toHaveBeenCalled();
  });

  it("AC-44: a service failure shows an error message and the handler resolves", async () => {
    const options = optionsFor(() => Promise.reject(new Error("git failed")));
    await expect(handlerFor(options)()).resolves.toBeUndefined();
    expect(errorMock).toHaveBeenCalledWith(
      "Resolve Additive Index Conflicts failed: git failed",
    );
  });

  it("AC-44: a host without the resolver shows an error message", async () => {
    const options = optionsFor(undefined);
    await expect(handlerFor(options)()).resolves.toBeUndefined();
    expect(errorMock).toHaveBeenCalledWith(
      expect.stringContaining("ADDITIVE_INDEX_UNAVAILABLE"),
    );
  });

  it("AC-44: a non-Error rejection is reported as text", async () => {
    const options = optionsFor(() => Promise.reject("plain failure"));
    await handlerFor(options)();
    expect(errorMock).toHaveBeenCalledWith(
      "Resolve Additive Index Conflicts failed: plain failure",
    );
  });

  it("AC-71: a SourceControl-shaped argument runs in its repository root", async () => {
    const options = optionsFor(() => Promise.resolve(CLEAN));
    await handlerFor(options)({ rootUri: { fsPath: "/repos/two" } });
    expect(options.roots).toEqual(["/repos/two"]);
    expect(getBuiltInGitApiMock).toHaveBeenCalledTimes(1);
    expect(options.lines).toEqual([JSON.stringify(CLEAN, null, 2)]);
    expect(infoMock).toHaveBeenCalledWith(JSON.stringify(CLEAN));
  });

  it("AC-71: a resource-group argument runs in the root of its first resource's repository", async () => {
    const options = optionsFor(() => Promise.resolve(REFUSED));
    await handlerFor(options)({
      id: "merge",
      resourceStates: [{ resourceUri: { fsPath: "/repos/one/MEMORY.md" } }],
    });
    expect(options.roots).toEqual(["/repos/one"]);
    expect(options.lines).toEqual([JSON.stringify(REFUSED, null, 2)]);
    expect(warningMock).toHaveBeenCalledWith(JSON.stringify(REFUSED));
  });

  it("AC-71: the registration returns the command disposable and the context-key disposable", () => {
    const disposables = registerResolveAdditiveIndexConflictsCommand(
      optionsFor(() => Promise.resolve(CLEAN)),
    );
    expect(disposables).toHaveLength(2);
    expect(disposables[0]).toMatchObject({
      id: RESOLVE_ADDITIVE_INDEX_CONFLICTS_COMMAND_ID,
    });
    expect(disposables[1]).toMatchObject({ id: "context-key" });
    expect(scmContext.registerAdditiveIndexScmContext).toHaveBeenCalled();
  });
});
