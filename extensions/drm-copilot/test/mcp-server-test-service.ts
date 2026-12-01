import { jest } from "@jest/globals";
import * as path from "node:path";

import type { RepoAutomationService } from "../src/repo-automation-service";

/**
 * Absolute workspace root shared by every MCP fixture, derived at run time
 * rather than written as a drive-letter literal. A drive-letter literal is
 * absolute on Windows and relative on POSIX, so the handoff handler's
 * `path.isAbsolute` guards reject it on Linux. Resolving a relative virtual
 * name yields a root that is absolute on both platforms.
 */
export const VIRTUAL_WORKSPACE_ROOT = path
  .resolve("virtual-workspace")
  .replaceAll("\\", "/");

/**
 * Joins a repository-relative path onto {@link VIRTUAL_WORKSPACE_ROOT} with a
 * single forward slash, producing the same absolute path the production
 * modules derive for that repository-relative input.
 */
export function workspacePath(repositoryPath: string): string {
  return `${VIRTUAL_WORKSPACE_ROOT}/${repositoryPath}`;
}

/**
 * Artifact path reported by the Codex-and-agents push-down fixture. It is
 * named here so the long composite literal lives in this module rather than in
 * `mcp-server.test.ts`, which has little line headroom.
 */
export const PUSH_DOWN_CODEX_ARTIFACT_PATH = workspacePath(
  "artifacts/codex-and-agents-customizations/push-down-20260405T174500Z.json",
);

/**
 * The 53 repo-automation tool names in union order, written out literally so
 * the server registration test fails on any added, removed or reordered name.
 * It lives here because `mcp-server.test.ts` has little line headroom.
 */
export const EXPECTED_REPO_AUTOMATION_TOOL_NAMES: ReadonlyArray<string> = [
  "collect_commit_context",
  "collect_pr_context",
  "run_codex_native_converter",
  "push_down_copilot_customizations",
  "push_down_codex_and_agents_customizations",
  "push_down_claude_customizations",
  "new_potential_bug_entry",
  "new_potential_entry",
  "link_parent_child",
  "potential_to_issue",
  "new_active_feature_folder",
  "run_poshqc_format",
  "run_poshqc_analyze",
  "run_poshqc_test",
  "run_poshqc_analyze_autofix",
  "run_poshqc_suite",
  "resolve_policy_audit_template_asset",
  "resolve_execute_hard_lock_prompt",
  "resolve_atomic_plan_prompt",
  "validate_orchestration_artifacts",
  "resolve_orchestration_topology",
  "resolve_provider_routing",
  "transition_prepared_orchestration",
  "render_subagent_tree",
  "migrate_development_docs",
  "run_docs_check",
  "run_docs_inventory",
  "run_docs_coverage",
  "update_docs_ledger",
  "generate_docs_reference",
  "validate_docs_artifacts",
  "detect_push_down_integration",
  "validate_push_down_integration",
  "resolve_additive_index_conflicts",
  "validate_discovery_artifacts",
  "run_discovery_init",
  "run_discovery_repo_inventory",
  "run_discovery_dotnet_analyzer",
  "run_discovery_vsto_analyzer",
  "run_discovery_scenario_generation",
  "run_discovery_report",
  "create_discovery_artifact",
  "update_discovery_artifact",
  "link_discovery_evidence",
  "configure_discovery_workspace",
  "transfer_discovery_snapshot",
  "import_discovery_inventory",
  "migrate_discovery_artifacts",
  "run_discovery_doctor",
  "read_discovery_source",
  "prepare_discovery_agent",
  "finalize_discovery_agent",
  "discovery_capability_sentinel",
];

/**
 * MCP service mock. The optional `transitionPreparedOrchestration` seam is
 * narrowed to a typed mock so a test can program its resolved value.
 */
export type MockService = jest.Mocked<RepoAutomationService> & {
  transitionPreparedOrchestration?: jest.MockedFunction<
    NonNullable<RepoAutomationService["transitionPreparedOrchestration"]>
  >;
  consumeDiscoveryToolAuthorization?: jest.MockedFunction<
    NonNullable<RepoAutomationService["consumeDiscoveryToolAuthorization"]>
  >;
  consumeDiscoveryRootGrant?: jest.MockedFunction<
    NonNullable<RepoAutomationService["consumeDiscoveryRootGrant"]>
  >;
  discoveryCapabilitySentinel?: jest.MockedFunction<
    NonNullable<RepoAutomationService["discoveryCapabilitySentinel"]>
  >;
  runDocsCommand?: jest.MockedFunction<
    NonNullable<RepoAutomationService["runDocsCommand"]>
  >;
};

/** Root grant reference the mock seam hands to every controlled root call. */
export const MOCK_ROOT_GRANT_REF = "grant-0123456789abcdef0123";

/** Create a fully mocked MCP service while retaining optional handoff seams. */
export function createMockService(): MockService {
  return {
    collectCommitContext: jest.fn(),
    collectPrContext: jest.fn(),
    runCodexNativeConverter: jest.fn(),
    pushDownCopilotCustomizations: jest.fn(),
    pushDownCodexAndAgentsCustomizations: jest.fn(),
    pushDownClaudeCustomizations: jest.fn(),
    newPotentialBugEntry: jest.fn(),
    newPotentialEntry: jest.fn(),
    linkParentChild: jest.fn(),
    potentialToIssue: jest.fn(),
    newActiveFeatureFolder: jest.fn(),
    runPoshQCFormat: jest.fn(),
    runPoshQCAnalyze: jest.fn(),
    runPoshQCTest: jest.fn(),
    runPoshQCAnalyzeAutofix: jest.fn(),
    runPoshQCSuite: jest.fn(),
    resolvePolicyAuditTemplateAsset: jest.fn(),
    resolveExecuteHardLockPrompt: jest.fn(),
    resolveAtomicPlanPrompt: jest.fn(),
    validateOrchestrationArtifacts: jest.fn(),
    transitionPreparedOrchestration:
      jest.fn<
        NonNullable<RepoAutomationService["transitionPreparedOrchestration"]>
      >(),
    renderSubagentTree: jest.fn(),
    validateDiscoveryArtifacts: jest.fn(),
    runDiscoveryInit: jest.fn(),
    runDiscoveryRepoInventory: jest.fn(),
    runDiscoveryDotnetAnalyzer: jest.fn(),
    runDiscoveryVstoAnalyzer: jest.fn(),
    runDiscoveryScenarioGeneration: jest.fn(),
    runDiscoveryReport: jest.fn(),
    configureDiscoveryWorkspace: jest.fn(),
    createDiscoveryArtifact: jest.fn(),
    updateDiscoveryArtifact: jest.fn(),
    linkDiscoveryEvidence: jest.fn(),
    transferDiscoverySnapshot: jest.fn(),
    importDiscoveryInventory: jest.fn(),
    migrateDiscoveryArtifacts: jest.fn(),
    runDiscoveryDoctor: jest.fn(),
    readDiscoverySource: jest.fn(),
    prepareDiscoveryAgent: jest.fn(),
    finalizeDiscoveryAgent: jest.fn(),
    consumeDiscoveryToolAuthorization:
      jest.fn<
        NonNullable<RepoAutomationService["consumeDiscoveryToolAuthorization"]>
      >(),
    // A controlled root call consumes a root grant; the mock issues one by default.
    consumeDiscoveryRootGrant: jest
      .fn<NonNullable<RepoAutomationService["consumeDiscoveryRootGrant"]>>()
      .mockReturnValue(MOCK_ROOT_GRANT_REF),
    discoveryCapabilitySentinel:
      jest.fn<
        NonNullable<RepoAutomationService["discoveryCapabilitySentinel"]>
      >(),
    runDocsCommand:
      jest.fn<NonNullable<RepoAutomationService["runDocsCommand"]>>(),
  };
}

/** Return one exact portable transition request/result mapping for MCP tests. */
export function createPreparedTransitionCase() {
  const sourceSha256 = "a".repeat(64);
  const envelopeSha256 = "b".repeat(64);
  const destinationSha256 = "c".repeat(64);
  const request = {
    workspaceRoot: VIRTUAL_WORKSPACE_ROOT,
    sourceCheckpointPath: "artifacts/orchestration/orchestrator-state.json",
    expectedSourceCheckpointSha256: sourceSha256,
    handoffEnvelopePath: "artifacts/orchestration/handoffs/handoff.json",
    expectedHandoffEnvelopeSha256: envelopeSha256,
    destinationProvider: "codex",
    mode: "materialize",
  } as const;
  return {
    arguments: {
      workspace_root: request.workspaceRoot,
      source_checkpoint_path: request.sourceCheckpointPath,
      expected_source_checkpoint_sha256: sourceSha256,
      handoff_envelope_path: request.handoffEnvelopePath,
      expected_handoff_envelope_sha256: envelopeSha256,
      destination_provider: request.destinationProvider,
      mode: request.mode,
    },
    request,
    result: {
      status: "materialized",
      handoffId: "handoff-614",
      sourceCheckpointSha256: sourceSha256,
      handoffEnvelopeSha256: envelopeSha256,
      handoffHistorySha256: "d".repeat(64),
      requestedTransition: "prepared_to_atomic_execution",
      destinationCheckpointPath: request.sourceCheckpointPath,
      destinationCheckpointSha256: destinationSha256,
      primaryFailureCode: null,
      affectedPaths: [],
      unsupportedCapabilities: [],
    } as const,
    expectedMcpResult: {
      ok: true,
      tool: "transition_prepared_orchestration",
      status: "materialized",
      source_checkpoint_sha256: sourceSha256,
      destination_checkpoint_sha256: destinationSha256,
      primary_failure_code: null,
    },
  };
}
