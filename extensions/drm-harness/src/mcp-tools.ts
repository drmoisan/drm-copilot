import { getStderrExcerpt } from "./command-runtime";
import {
  REPO_AUTOMATION_TOOL_DEFINITIONS,
  type ToolDefinition,
} from "./mcp-repo-automation-tool-definitions";
import {
  type RepoAutomationExecutionResult,
  type RepoAutomationService,
} from "./repo-automation-service";
import {
  REPO_AUTOMATION_TOOLS,
  type RepoAutomationToolName,
} from "./repo-automation-tool-names";
import {
  resolveLinkParentChildToolInput,
  resolveResolveAtomicPlanPromptToolInput,
} from "./mcp-tool-inputs";
import {
  handleCollectCommitContext,
  handleCollectPrContext,
} from "./mcp-handlers/collect-context-handlers";
import { handleRunCodexNativeConverter } from "./mcp-handlers/codex-native-converter-handlers";
import {
  handleNewActiveFeatureFolder,
  handleNewPotentialBugEntry,
  handleNewPotentialEntry,
  handlePotentialToIssue,
} from "./mcp-handlers/feature-entry-handlers";
import {
  handleRunPoshQCAnalyze,
  handleRunPoshQCAnalyzeAutofix,
  handleRunPoshQCFormat,
  handleRunPoshQCSuite,
  handleRunPoshQCTest,
} from "./mcp-handlers/poshqc-handlers";
import {
  handlePushDownClaudeCustomizations,
  handlePushDownCodexAndAgentsCustomizations,
  handlePushDownCopilotCustomizations,
} from "./mcp-handlers/push-down-handlers";
import { handleResolveExecuteHardLockPrompt } from "./mcp-handlers/resolve-execute-hard-lock-prompt-handler";
import {
  handleConfigureDiscoveryWorkspace,
  handleCreateDiscoveryArtifact,
  handleDiscoveryCapabilitySentinel,
  handleFinalizeDiscoveryAgent,
  handleImportDiscoveryInventory,
  handleLinkDiscoveryEvidence,
  handleMigrateDiscoveryArtifacts,
  handlePrepareDiscoveryAgent,
  handleReadDiscoverySource,
  handleRunDiscoveryDoctor,
  handleRunDiscoveryDotnetAnalyzer,
  handleRunDiscoveryInit,
  handleRunDiscoveryReport,
  handleRunDiscoveryRepoInventory,
  handleRunDiscoveryScenarioGeneration,
  handleRunDiscoveryVstoAnalyzer,
  handleTransferDiscoverySnapshot,
  handleUpdateDiscoveryArtifact,
  handleValidateDiscoveryArtifacts,
} from "./mcp-handlers/discovery-handlers";
import type {
  DiscoveryServiceResult,
  FinalizedReceiptSummary,
  PreparedInvocationSummary,
  SentinelObservationSummary,
} from "./repo-automation-service-discovery-types";
import { handleRenderSubagentTree } from "./mcp-handlers/render-subagent-tree-handler";
import {
  handleResolvePolicyAuditTemplateAsset,
  handleValidateOrchestrationArtifacts,
} from "./mcp-handlers/template-validation-handlers";
import { normalizeWorkspaceRoot } from "./workflow-command-arguments";
import { handlePortableHandoffTool } from "./mcp-handlers/orchestration-handoff-handlers";
import { handleDocsTool } from "./mcp-handlers/docs-handlers";
import { handleMigrateDevelopmentDocs } from "./mcp-handlers/development-docs-migration-handler";
import type { DocsCommandEnvelope } from "./docs-command-envelope";
import type { PushDownReport } from "./lib/push-down/push-down-report";
import { handlePushDownIntegrationTool } from "./mcp-handlers/push-down-integration-handlers";
import type { DetectIntegrationResult } from "./lib/push-down-integration/integration-detect";
import type { ValidateIntegrationResult } from "./lib/push-down-integration/integration-validate";
import { handleResolveAdditiveIndexConflicts } from "./mcp-handlers/additive-index-handlers";
import type { AdditiveIndexResolution } from "./lib/additive-index/resolve-additive-index-conflicts";

export { DEFAULT_HARD_LOCK_PROMPT_OUTPUT_PATH } from "./mcp-handlers/resolve-execute-hard-lock-prompt-handler";

export interface RepoAutomationMcpToolResult extends Record<string, unknown> {
  readonly ok: boolean;
  readonly tool: RepoAutomationToolName;
  readonly workspace_root: string;
  readonly artifacts?: ReadonlyArray<string>;
  readonly asset_id?: string;
  readonly bundled_source_path?: string;
  readonly destination_path?: string;
  readonly rendered_tree?: string;
  readonly summary: string;
  readonly stderr_excerpt?: string;
  readonly target_repository?: string;
  readonly target_resolution?: "explicit" | "session-fallback";
  readonly resolved_head_ref?: string | null;
  readonly resolved_head_sha?: string | null;
  readonly warnings?: ReadonlyArray<string>;
  readonly status?: "validated" | "materialized" | "blocked";
  readonly handoff_id?: string | null;
  readonly source_checkpoint_sha256?: string;
  readonly handoff_envelope_sha256?: string;
  readonly handoff_history_sha256?: string | null;
  readonly requested_transition?: string | null;
  readonly destination_checkpoint_path?: string | null;
  readonly destination_checkpoint_sha256?: string | null;
  readonly primary_failure_code?: string | null;
  readonly affected_paths?: ReadonlyArray<string>;
  readonly unsupported_capabilities?: ReadonlyArray<string>;
  readonly failure_cause?: string;
  readonly resolution?: Readonly<Record<string, unknown>> | null;
  readonly discovery?: DiscoveryServiceResult;
  readonly invocation?: PreparedInvocationSummary;
  readonly receipt?: FinalizedReceiptSummary;
  readonly sentinel?: SentinelObservationSummary;
  readonly docs?: DocsCommandEnvelope;
  readonly push_down_report?: PushDownReport;
  /** Detect facts or validate verdict of the push-down integration tools. */
  readonly integration?: DetectIntegrationResult | ValidateIntegrationResult;
  /** Result of the additive index resolver (issue #1248). */
  readonly additive_index?: AdditiveIndexResolution;
}

function inferWorkspaceRoot(rawInput: unknown): string {
  if (
    typeof rawInput !== "object" ||
    rawInput === null ||
    Array.isArray(rawInput)
  ) {
    return process.cwd();
  }

  const workspaceRoot = (rawInput as Readonly<Record<string, unknown>>)[
    "workspace_root"
  ];
  // The envelope root must not throw: an invalid value is reported by the
  // tool's own input check inside the dispatcher's failure envelope (#1248).
  try {
    return normalizeWorkspaceRoot(workspaceRoot, process.cwd());
  } catch {
    return process.cwd();
  }
}

function toMcpToolResult(
  result: RepoAutomationExecutionResult,
): RepoAutomationMcpToolResult {
  return {
    ok: true,
    tool: result.tool,
    workspace_root: result.workspaceRoot,
    summary: result.summary,
    ...(result.artifacts === undefined ? {} : { artifacts: result.artifacts }),
    ...(result.assetId === undefined ? {} : { asset_id: result.assetId }),
    ...(result.bundledSourcePath === undefined
      ? {}
      : { bundled_source_path: result.bundledSourcePath }),
    ...(result.destinationPath === undefined
      ? {}
      : { destination_path: result.destinationPath }),
    ...(result.renderedTree === undefined
      ? {}
      : { rendered_tree: result.renderedTree }),
    ...(result.targetRepository === undefined
      ? {}
      : { target_repository: result.targetRepository }),
    ...(result.targetResolution === undefined
      ? {}
      : { target_resolution: result.targetResolution }),
    ...(result.resolvedHeadRef === undefined
      ? {}
      : { resolved_head_ref: result.resolvedHeadRef }),
    ...(result.resolvedHeadSha === undefined
      ? {}
      : { resolved_head_sha: result.resolvedHeadSha }),
    ...(result.warnings === undefined ? {} : { warnings: result.warnings }),
    ...(result.discovery === undefined ? {} : { discovery: result.discovery }),
    ...(result.invocation === undefined
      ? {}
      : { invocation: result.invocation }),
    ...(result.receipt === undefined ? {} : { receipt: result.receipt }),
    ...(result.sentinel === undefined ? {} : { sentinel: result.sentinel }),
    ...(result.pushDownReport === undefined
      ? {}
      : { push_down_report: result.pushDownReport }),
  };
}

function toFailureToolResult(
  tool: RepoAutomationToolName,
  workspaceRoot: string,
  error: unknown,
): RepoAutomationMcpToolResult {
  const stderrExcerpt = getStderrExcerpt(error);
  return {
    ok: false,
    tool,
    workspace_root: workspaceRoot,
    summary: error instanceof Error ? error.message : String(error),
    ...(stderrExcerpt === undefined ? {} : { stderr_excerpt: stderrExcerpt }),
  };
}

/**
 * Lists the semantic repo-automation tools exposed through the MCP bridge.
 *
 * @returns Stable tool definitions advertised to MCP clients.
 */
export function listRepoAutomationTools(): ReadonlyArray<ToolDefinition> {
  return REPO_AUTOMATION_TOOL_DEFINITIONS;
}

/**
 * Dispatches a semantic repo-automation tool call through the shared service layer.
 *
 * @param toolName The semantic snake_case tool name.
 * @param rawInput The raw MCP tool arguments.
 * @param service The shared repo-automation service.
 * @returns A structured result that can be surfaced to Codex.
 */
export async function dispatchRepoAutomationTool(
  toolName: RepoAutomationToolName,
  rawInput: unknown,
  service: RepoAutomationService,
): Promise<RepoAutomationMcpToolResult> {
  const workspaceRoot = inferWorkspaceRoot(rawInput);

  try {
    switch (toolName) {
      case "collect_commit_context": {
        return toMcpToolResult(
          await handleCollectCommitContext(rawInput, service),
        );
      }

      case "collect_pr_context": {
        return toMcpToolResult(await handleCollectPrContext(rawInput, service));
      }

      case "run_codex_native_converter": {
        return toMcpToolResult(
          await handleRunCodexNativeConverter(rawInput, service),
        );
      }

      case "push_down_copilot_customizations": {
        return toMcpToolResult(
          await handlePushDownCopilotCustomizations(rawInput, service),
        );
      }

      case "push_down_codex_and_agents_customizations": {
        return toMcpToolResult(
          await handlePushDownCodexAndAgentsCustomizations(rawInput, service),
        );
      }

      case "push_down_claude_customizations": {
        return toMcpToolResult(
          await handlePushDownClaudeCustomizations(rawInput, service),
        );
      }

      case "new_potential_bug_entry": {
        return toMcpToolResult(
          await handleNewPotentialBugEntry(rawInput, service),
        );
      }

      case "new_potential_entry": {
        return toMcpToolResult(
          await handleNewPotentialEntry(rawInput, service),
        );
      }

      case "potential_to_issue": {
        return toMcpToolResult(await handlePotentialToIssue(rawInput, service));
      }

      case "new_active_feature_folder": {
        return toMcpToolResult(
          await handleNewActiveFeatureFolder(rawInput, service),
        );
      }

      case "run_poshqc_format": {
        return toMcpToolResult(await handleRunPoshQCFormat(rawInput, service));
      }

      case "run_poshqc_analyze": {
        return toMcpToolResult(await handleRunPoshQCAnalyze(rawInput, service));
      }

      case "run_poshqc_test": {
        return toMcpToolResult(await handleRunPoshQCTest(rawInput, service));
      }

      case "run_poshqc_analyze_autofix": {
        return toMcpToolResult(
          await handleRunPoshQCAnalyzeAutofix(rawInput, service),
        );
      }

      case "run_poshqc_suite": {
        return toMcpToolResult(await handleRunPoshQCSuite(rawInput, service));
      }

      case "resolve_policy_audit_template_asset": {
        return toMcpToolResult(
          await handleResolvePolicyAuditTemplateAsset(rawInput, service),
        );
      }

      case "resolve_execute_hard_lock_prompt": {
        return toMcpToolResult(
          await handleResolveExecuteHardLockPrompt(rawInput, service),
        );
      }

      case "resolve_atomic_plan_prompt": {
        const input = resolveResolveAtomicPlanPromptToolInput(rawInput);
        return toMcpToolResult(await service.resolveAtomicPlanPrompt(input));
      }

      case "link_parent_child": {
        const input = resolveLinkParentChildToolInput(rawInput);
        return toMcpToolResult(await service.linkParentChild(input));
      }

      case "validate_orchestration_artifacts": {
        return toMcpToolResult(
          await handleValidateOrchestrationArtifacts(rawInput, service),
        );
      }

      case "resolve_orchestration_topology":
      case "resolve_provider_routing":
      case "transition_prepared_orchestration": {
        const result = await handlePortableHandoffTool(
          toolName,
          rawInput,
          service,
        );
        return result;
      }

      case "render_subagent_tree": {
        return toMcpToolResult(
          await handleRenderSubagentTree(rawInput, service),
        );
      }

      case "migrate_development_docs": {
        return toMcpToolResult(
          await handleMigrateDevelopmentDocs(rawInput, service),
        );
      }

      case "run_docs_check":
      case "run_docs_inventory":
      case "run_docs_coverage":
      case "update_docs_ledger":
      case "generate_docs_reference":
      case "validate_docs_artifacts": {
        return await handleDocsTool(toolName, rawInput, service);
      }

      case "detect_push_down_integration":
      case "validate_push_down_integration": {
        return await handlePushDownIntegrationTool(toolName, rawInput, service);
      }

      case "resolve_additive_index_conflicts": {
        return await handleResolveAdditiveIndexConflicts(rawInput, service);
      }

      case "validate_discovery_artifacts": {
        return toMcpToolResult(
          await handleValidateDiscoveryArtifacts(rawInput, service),
        );
      }

      case "run_discovery_init": {
        return toMcpToolResult(await handleRunDiscoveryInit(rawInput, service));
      }

      case "run_discovery_repo_inventory": {
        return toMcpToolResult(
          await handleRunDiscoveryRepoInventory(rawInput, service),
        );
      }

      case "run_discovery_dotnet_analyzer": {
        return toMcpToolResult(
          await handleRunDiscoveryDotnetAnalyzer(rawInput, service),
        );
      }

      case "run_discovery_vsto_analyzer": {
        return toMcpToolResult(
          await handleRunDiscoveryVstoAnalyzer(rawInput, service),
        );
      }

      case "run_discovery_scenario_generation": {
        return toMcpToolResult(
          await handleRunDiscoveryScenarioGeneration(rawInput, service),
        );
      }

      case "run_discovery_report": {
        return toMcpToolResult(
          await handleRunDiscoveryReport(rawInput, service),
        );
      }

      case "configure_discovery_workspace": {
        return toMcpToolResult(
          await handleConfigureDiscoveryWorkspace(rawInput, service),
        );
      }

      case "create_discovery_artifact": {
        return toMcpToolResult(
          await handleCreateDiscoveryArtifact(rawInput, service),
        );
      }

      case "update_discovery_artifact": {
        return toMcpToolResult(
          await handleUpdateDiscoveryArtifact(rawInput, service),
        );
      }

      case "link_discovery_evidence": {
        return toMcpToolResult(
          await handleLinkDiscoveryEvidence(rawInput, service),
        );
      }

      case "transfer_discovery_snapshot": {
        return toMcpToolResult(
          await handleTransferDiscoverySnapshot(rawInput, service),
        );
      }

      case "import_discovery_inventory": {
        return toMcpToolResult(
          await handleImportDiscoveryInventory(rawInput, service),
        );
      }

      case "migrate_discovery_artifacts": {
        return toMcpToolResult(
          await handleMigrateDiscoveryArtifacts(rawInput, service),
        );
      }

      case "run_discovery_doctor": {
        return toMcpToolResult(
          await handleRunDiscoveryDoctor(rawInput, service),
        );
      }

      case "read_discovery_source": {
        return toMcpToolResult(
          await handleReadDiscoverySource(rawInput, service),
        );
      }

      case "prepare_discovery_agent": {
        return toMcpToolResult(
          await handlePrepareDiscoveryAgent(rawInput, service),
        );
      }

      case "finalize_discovery_agent": {
        return toMcpToolResult(
          await handleFinalizeDiscoveryAgent(rawInput, service),
        );
      }

      case "discovery_capability_sentinel": {
        return toMcpToolResult(
          await handleDiscoveryCapabilitySentinel(rawInput, service),
        );
      }
    }
  } catch (error: unknown) {
    return toFailureToolResult(toolName, workspaceRoot, error);
  }
}

/**
 * Checks whether a tool name is one of the semantic repo-automation MCP tools.
 *
 * @param name The tool name to inspect.
 * @returns True when the supplied name is a supported semantic tool.
 */
export function isRepoAutomationToolName(
  name: string,
): name is RepoAutomationToolName {
  return REPO_AUTOMATION_TOOLS.includes(name as RepoAutomationToolName);
}
