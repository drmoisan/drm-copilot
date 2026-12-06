/**
 * Tests of the `resolve_additive_index_conflicts` handler through
 * `dispatchRepoAutomationTool` (issue #1248, AC-38, AC-39). The service is a
 * hand-built stub; no module of the resolver is mocked.
 */
import { describe, expect, it, jest } from "@jest/globals";

jest.mock("vscode", () => ({}), { virtual: true });

import type { AdditiveIndexResolution } from "../../src/lib/additive-index/resolve-additive-index-conflicts";
import {
  ADDITIVE_INDEX_UNAVAILABLE,
  handleResolveAdditiveIndexConflicts,
} from "../../src/mcp-handlers/additive-index-handlers";
import { dispatchRepoAutomationTool } from "../../src/mcp-tools";
import type { RepoAutomationService } from "../../src/repo-automation-service-contract";
import { createMockService } from "../mcp-server-test-service";

const NAME = "resolve_additive_index_conflicts";

const RESOLUTION: AdditiveIndexResolution = {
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
  untouched: [{ path: "src/a.ts", reason: "not_additive_index_path" }],
};

/** A service stub whose resolver method records its inputs. */
function serviceWith(resolution: AdditiveIndexResolution): {
  service: RepoAutomationService;
  inputs: string[];
} {
  const inputs: string[] = [];
  return {
    inputs,
    service: {
      ...createMockService(),
      resolveAdditiveIndexConflicts: (input) => {
        inputs.push(input.workspaceRoot);
        return Promise.resolve(resolution);
      },
    },
  };
}

describe("handleResolveAdditiveIndexConflicts", () => {
  it.each([
    ["a missing workspace_root", {}, "workspace_root"],
    [
      "an empty workspace_root",
      { workspace_root: "" },
      "Field 'workspace_root' is required.",
    ],
    [
      "a non-string workspace_root",
      { workspace_root: 7 },
      "Field 'workspace_root' must be a string.",
    ],
    [
      "an extra property",
      { workspace_root: "/repo", extra: true },
      "Unexpected input properties: extra.",
    ],
  ])(
    "AC-38: %s gives ok false before the service is called",
    async (_label, input, message) => {
      // Arrange
      const { service, inputs } = serviceWith(RESOLUTION);

      // Act
      const result = await dispatchRepoAutomationTool(NAME, input, service);

      // Assert
      expect(result.ok).toBe(false);
      expect(result.tool).toBe(NAME);
      expect(result.summary).toContain(message);
      expect(inputs).toEqual([]);
      await expect(
        handleResolveAdditiveIndexConflicts(input, service),
      ).rejects.toThrow(message);
    },
  );

  it("AC-38: a service without the optional method gives an error naming ADDITIVE_INDEX_UNAVAILABLE", async () => {
    const result = await dispatchRepoAutomationTool(
      NAME,
      { workspace_root: "/repo" },
      createMockService(),
    );
    expect(result.ok).toBe(false);
    expect(result.summary).toBe(
      `${ADDITIVE_INDEX_UNAVAILABLE}: this host does not provide ${NAME}.`,
    );
  });

  it("AC-39: a successful call returns ok, the tool, the root, a summary, and additive_index", async () => {
    // Arrange
    const { service, inputs } = serviceWith(RESOLUTION);

    // Act
    const result = await dispatchRepoAutomationTool(
      NAME,
      { workspace_root: "/repo" },
      service,
    );

    // Assert
    expect(result).toMatchObject({
      ok: true,
      tool: NAME,
      workspace_root: "/repo",
    });
    expect(result.summary).toBe(
      "Resolved 1, refused 0, untouched 1 conflicted path(s) (operation merge).",
    );
    expect(result["additive_index"]).toEqual(RESOLUTION);
    expect(inputs).toEqual(["/repo"]);
  });

  it("AC-39: a run with refused paths is still ok true", async () => {
    const refused: AdditiveIndexResolution = {
      ...RESOLUTION,
      resolved: [],
      refused: [
        {
          path: "x/MEMORY.md",
          reason: "theirs_not_additive",
          detail: "base line 4 is absent from stage 3",
        },
      ],
    };
    const { service } = serviceWith(refused);
    const result = await dispatchRepoAutomationTool(
      NAME,
      { workspace_root: "/repo" },
      service,
    );
    expect(result.ok).toBe(true);
    expect(result["additive_index"]).toEqual(refused);
  });

  it("a resolver error produces an ok false result", async () => {
    const service: RepoAutomationService = {
      ...createMockService(),
      resolveAdditiveIndexConflicts: () =>
        Promise.reject(
          new Error(
            "ADDITIVE_INDEX_CONFIG_INVALID: additive_index_paths is empty.",
          ),
        ),
    };
    const result = await dispatchRepoAutomationTool(
      NAME,
      { workspace_root: "/repo" },
      service,
    );
    expect(result.ok).toBe(false);
    expect(result.summary).toBe(
      "ADDITIVE_INDEX_CONFIG_INVALID: additive_index_paths is empty.",
    );
  });
});
