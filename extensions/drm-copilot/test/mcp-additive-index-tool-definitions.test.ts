/**
 * Tests of the `resolve_additive_index_conflicts` tool definition and its
 * position on both definition surfaces (issue #1248, AC-37).
 */
import { describe, expect, it, jest } from "@jest/globals";

jest.mock("vscode", () => ({}), { virtual: true });

import { ADDITIVE_INDEX_TOOL_DEFINITIONS } from "../src/mcp-additive-index-tool-definitions";
import { REPO_AUTOMATION_TOOL_DEFINITIONS } from "../src/mcp-repo-automation-tool-definitions";
import { toolDefinitions } from "../src/mcp-tool-definitions";

const NAME = "resolve_additive_index_conflicts";

/** Names of a definition list. */
function names(list: ReadonlyArray<{ readonly name: string }>): string[] {
  return list.map((entry) => entry.name);
}

describe("ADDITIVE_INDEX_TOOL_DEFINITIONS", () => {
  it("AC-37: one definition with workspace_root only, required, closed schema, and the four annotations", () => {
    // Arrange
    const [definition, ...rest] = ADDITIVE_INDEX_TOOL_DEFINITIONS;

    // Assert
    expect(rest).toEqual([]);
    expect(definition?.name).toBe(NAME);
    expect(Object.keys(definition?.inputSchema.properties ?? {})).toEqual([
      "workspace_root",
    ]);
    expect(definition?.inputSchema.required).toEqual(["workspace_root"]);
    expect(definition?.inputSchema.additionalProperties).toBe(false);
    expect(definition?.annotations).toEqual({
      readOnlyHint: false,
      destructiveHint: false,
      idempotentHint: true,
      openWorldHint: false,
    });
    expect(definition?.description).not.toBe("");
  });

  it.each([
    ["REPO_AUTOMATION_TOOL_DEFINITIONS", REPO_AUTOMATION_TOOL_DEFINITIONS],
    ["toolDefinitions", toolDefinitions],
  ])("AC-37: %s holds the definition exactly once", (_label, list) => {
    const matching = list.filter((entry) => entry.name === NAME);
    expect(matching).toEqual([...ADDITIVE_INDEX_TOOL_DEFINITIONS]);
  });

  it.each([
    ["REPO_AUTOMATION_TOOL_DEFINITIONS", REPO_AUTOMATION_TOOL_DEFINITIONS],
    ["toolDefinitions", toolDefinitions],
  ])(
    "definition follows validate_push_down_integration in both lists (%s)",
    (_label, list) => {
      const listed = names(list);
      expect(listed.indexOf(NAME)).toBe(
        listed.indexOf("validate_push_down_integration") + 1,
      );
    },
  );
});
