/**
 * Unit tests of the optional `resolveAdditiveIndexConflicts` service method
 * (issue #1248): it delegates to the shared resolver with the service's
 * command runner and file system, and rejects a root that is not a directory.
 */
import { describe, expect, it, jest } from "@jest/globals";

jest.mock("vscode", () => ({}), { virtual: true });

import { createRepoAutomationService } from "../src/repo-automation-service";
import {
  FakeCommandRunner,
  RecordingFileSystem,
} from "./lib/additive-index/additive-index-fakes";

/** A runner whose top level is `/repo` and whose index holds one non-index conflict. */
function conflictRunner(): FakeCommandRunner {
  return new FakeCommandRunner((args) => {
    if (args[1] === "rev-parse" && args[2] === "--show-toplevel") {
      return { stdout: "/repo", stderr: "", code: 0 };
    }
    if (args[1] === "rev-parse") {
      return {
        stdout: "",
        stderr: "",
        code: args[4] === "MERGE_HEAD" ? 0 : 1,
      };
    }
    if (args[1] === "ls-files") {
      return {
        stdout: "100644 abc 2\tsrc/a.ts\u0000100644 def 3\tsrc/a.ts\u0000",
        stderr: "",
        code: 0,
      };
    }
    return { stdout: "", stderr: "", code: 0 };
  });
}

describe("DefaultRepoAutomationService.resolveAdditiveIndexConflicts", () => {
  it("delegates to the shared resolver with the service runner and file system", async () => {
    // Arrange
    const runner = conflictRunner();
    const service = createRepoAutomationService({
      extensionRoot: "/extension",
      output: { appendLine: () => undefined },
      runner,
      fileSystem: new RecordingFileSystem({ directories: ["/repo"] }),
    });

    // Act
    const result = await service.resolveAdditiveIndexConflicts?.({
      workspaceRoot: "/repo",
    });

    // Assert
    expect(result).toEqual({
      operation: "merge",
      globs: ["**/MEMORY.md"],
      resolved: [],
      refused: [],
      untouched: [{ path: "src/a.ts", reason: "not_additive_index_path" }],
    });
    expect(runner.calls.map((call) => call.args[1])).toContain("ls-files");
  });

  it("rejects a workspace root that is not a directory", async () => {
    const runner = new FakeCommandRunner();
    const service = createRepoAutomationService({
      extensionRoot: "/extension",
      output: { appendLine: () => undefined },
      runner,
      fileSystem: new RecordingFileSystem(),
    });
    await expect(
      service.resolveAdditiveIndexConflicts?.({ workspaceRoot: "/missing" }),
    ).rejects.toThrow("workspace_root is not a directory: /missing");
    expect(runner.calls).toEqual([]);
  });
});
