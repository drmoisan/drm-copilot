/**
 * Thin handler of the `resolve_additive_index_conflicts` MCP tool (issue
 * #1248).
 *
 * It resolves the input with the rules of the push-down integration tools
 * (only a non-empty `workspace_root` string), calls the optional service
 * method, and returns the MCP result carrying `additive_index`. A completed
 * run is `ok: true` whatever its verdicts; input errors, a host without the
 * method, and resolver failures are thrown to the dispatcher's failure path.
 */

import type { RepoAutomationMcpToolResult } from "../mcp-tools";
import { ADDITIVE_INDEX_TOOL_NAME } from "../mcp-additive-index-tool-definitions";
import { resolvePushDownIntegrationToolInput } from "../mcp-tool-inputs-push-down-integration";
import type { RepoAutomationService } from "../repo-automation-service-contract";

/** Code that prefixes the error of a host without the service method. */
export const ADDITIVE_INDEX_UNAVAILABLE = "ADDITIVE_INDEX_UNAVAILABLE";

/**
 * Run one `resolve_additive_index_conflicts` call.
 *
 * @param rawInput The raw MCP arguments.
 * @param service The shared repo-automation service.
 * @returns The MCP result carrying `additive_index`.
 * @throws Error For invalid input, a host without the service method, or a
 *   resolver failure.
 */
export async function handleResolveAdditiveIndexConflicts(
  rawInput: unknown,
  service: RepoAutomationService,
): Promise<RepoAutomationMcpToolResult> {
  const input = resolvePushDownIntegrationToolInput(rawInput);
  if (service.resolveAdditiveIndexConflicts === undefined) {
    throw new Error(
      `${ADDITIVE_INDEX_UNAVAILABLE}: this host does not provide ${ADDITIVE_INDEX_TOOL_NAME}.`,
    );
  }
  const additiveIndex = await service.resolveAdditiveIndexConflicts(input);
  return {
    ok: true,
    tool: ADDITIVE_INDEX_TOOL_NAME,
    workspace_root: input.workspaceRoot,
    summary: `Resolved ${String(additiveIndex.resolved.length)}, refused ${String(additiveIndex.refused.length)}, untouched ${String(additiveIndex.untouched.length)} conflicted path(s) (operation ${additiveIndex.operation}).`,
    additive_index: additiveIndex,
  };
}
