/**
 * Tests of the CI bundle sync entry point (issue #1247).
 *
 * `node:fs` is replaced by `jest.mock`, so no test reads or writes a file.
 */

import * as fs from "node:fs";
import { join, resolve } from "node:path";

import {
  isSyncScriptEntry,
  main,
  resolveSyncRoots,
} from "../../src/tools/sync-ci-workflow-bundle";
import { CI_DERIVED_BUNDLE_FILES } from "../../src/lib/push-down/push-down-ci-workflows";

jest.mock("node:fs", () => ({
  existsSync: jest.fn(),
  mkdirSync: jest.fn(),
  readFileSync: jest.fn(),
  writeFileSync: jest.fn(),
}));

const mockedFs = jest.mocked(fs);
const SCRIPT_DIRECTORY = resolve(
  "/synthetic-repo",
  "extensions",
  "drm-harness",
  "out",
  "tools",
);
const EXTENSION_ROOT = resolve("/synthetic-repo", "extensions", "drm-harness");
const REPO_ROOT = resolve("/synthetic-repo");

afterEach(() => {
  jest.resetAllMocks();
});

describe("resolveSyncRoots", () => {
  it("derives the repository and resources roots from out/tools", () => {
    expect(resolveSyncRoots(SCRIPT_DIRECTORY)).toEqual({
      repositoryRoot: REPO_ROOT,
      resourcesRoot: join(EXTENSION_ROOT, "resources"),
    });
  });
});

describe("isSyncScriptEntry", () => {
  it("is true only for the bundled script file name", () => {
    expect(
      isSyncScriptEntry(join(SCRIPT_DIRECTORY, "sync-ci-workflow-bundle.js")),
    ).toBe(true);
    expect(isSyncScriptEntry(join(SCRIPT_DIRECTORY, "other.js"))).toBe(false);
    expect(isSyncScriptEntry(undefined)).toBe(false);
  });
});

describe("main", () => {
  it("binds the seams to node:fs and writes every derived file", () => {
    // Arrange
    mockedFs.existsSync.mockReturnValue(true);
    mockedFs.readFileSync.mockReturnValue(Buffer.from("name: harness\r\n"));

    // Act
    const exitCode = main(SCRIPT_DIRECTORY, () => undefined);

    // Assert
    expect(exitCode).toBe(0);
    for (const file of CI_DERIVED_BUNDLE_FILES) {
      expect(mockedFs.readFileSync).toHaveBeenCalledWith(
        join(REPO_ROOT, ...file.sourcePath.split("/")),
      );
      expect(mockedFs.writeFileSync).toHaveBeenCalledWith(
        join(EXTENSION_ROOT, "resources", ...file.bundlePath.split("/")),
        new Uint8Array(Buffer.from("name: harness\r\n")),
      );
    }
    expect(mockedFs.mkdirSync).toHaveBeenCalledWith(
      join(EXTENSION_ROOT, "resources", "ci-workflows", "workflows"),
      { recursive: true },
    );
  });

  it("returns 1 and reports the missing source", () => {
    // Arrange
    mockedFs.existsSync.mockReturnValue(false);
    const messages: string[] = [];

    // Act
    const exitCode = main(SCRIPT_DIRECTORY, (message) =>
      messages.push(message),
    );

    // Assert
    expect(exitCode).toBe(1);
    expect(messages).toHaveLength(1);
    expect(messages[0]).toContain(".github/workflows/harness-python.yml");
    expect(mockedFs.writeFileSync).not.toHaveBeenCalled();
  });

  it("reports a non-Error failure as text", () => {
    // Arrange
    mockedFs.existsSync.mockReturnValue(true);
    mockedFs.readFileSync.mockImplementation(() => {
      throw "disk unavailable";
    });
    const messages: string[] = [];

    // Act
    const exitCode = main(SCRIPT_DIRECTORY, (message) =>
      messages.push(message),
    );

    // Assert
    expect(exitCode).toBe(1);
    expect(messages).toEqual(["disk unavailable"]);
  });

  it("prints the message through console.error by default", () => {
    // Arrange
    mockedFs.existsSync.mockReturnValue(false);
    const errorSpy = jest
      .spyOn(console, "error")
      .mockImplementation(() => undefined);

    // Act
    const exitCode = main(SCRIPT_DIRECTORY);

    // Assert
    expect(exitCode).toBe(1);
    expect(errorSpy).toHaveBeenCalledTimes(1);
    errorSpy.mockRestore();
  });

  it("sets a non-zero exit code when loaded as the bundled script entry", () => {
    // Arrange
    mockedFs.existsSync.mockReturnValue(false);
    const errorSpy = jest
      .spyOn(console, "error")
      .mockImplementation(() => undefined);
    const originalArgv = process.argv;
    const originalExitCode = process.exitCode;
    process.argv = [
      originalArgv[0] ?? "node",
      join(SCRIPT_DIRECTORY, "sync-ci-workflow-bundle.js"),
    ];

    // Act
    try {
      jest.isolateModules(() => {
        jest.requireActual("../../src/tools/sync-ci-workflow-bundle");
      });

      // Assert
      expect(process.exitCode).toBe(1);
    } finally {
      process.argv = originalArgv;
      process.exitCode = originalExitCode;
      errorSpy.mockRestore();
    }
  });
});
