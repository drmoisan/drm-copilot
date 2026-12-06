/**
 * MCP tool definition of `resolve_additive_index_conflicts` (issue #1248).
 *
 * The tool takes only `workspace_root` and rejects any other property. It
 * writes and stages resolved index files, so it is not read-only; it never
 * deletes content and a second run changes nothing, so it is non-destructive
 * and idempotent. One constant is spread into both definition surfaces.
 */

import { type ToolDefinition } from "./mcp-repo-automation-tool-definitions";
import { workspaceRootProperty } from "./mcp-push-down-schema-properties";

/** Name of the additive index resolver tool. */
export const ADDITIVE_INDEX_TOOL_NAME = "resolve_additive_index_conflicts";

/** The additive index resolver tool definition. */
export const ADDITIVE_INDEX_TOOL_DEFINITIONS: ReadonlyArray<ToolDefinition> = [
  {
    name: ADDITIVE_INDEX_TOOL_NAME,
    description:
      "Resolve purely additive merge conflicts in index files (default glob **/MEMORY.md, configurable through additive_index_paths in config/blast-radius.json) by a positional union of the base, ours, and theirs lines. Each resolved path is written and staged with git add; refused and non-matching paths stay conflicted. No commit is created. Returns the operation, the globs in effect, and the resolved, refused, and untouched paths.",
    inputSchema: {
      type: "object",
      properties: { workspace_root: workspaceRootProperty },
      required: ["workspace_root"],
      additionalProperties: false,
    },
    annotations: {
      readOnlyHint: false,
      destructiveHint: false,
      idempotentHint: true,
      openWorldHint: false,
    },
  },
];
