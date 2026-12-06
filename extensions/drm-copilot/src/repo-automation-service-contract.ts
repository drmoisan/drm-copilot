import { type RepoAutomationToolName } from "./repo-automation-tool-names";
import type {
  MigrateDevelopmentDocsInput,
  MigrateDevelopmentDocsResult,
} from "./lib/development-docs-migration/migrate-development-docs-service-call";
import { type RunCodexNativeConverterInput } from "./repo-automation-service-workflows";
import {
  type PolicyAuditTemplateAssetSelector,
  type PotentialPromotionType,
  type WorkModeOption,
} from "./workflow-command-arguments";
import { type RenderSubagentTreeServiceInput } from "./repo-automation-service-subagent-tree";
import {
  type RunDiscoveryAnalyzerInput,
  type RunDiscoveryInitInput,
  type RunDiscoveryReportInput,
  type RunDiscoveryScenarioGenerationInput,
  type ValidateDiscoveryArtifactsInput,
} from "./repo-automation-execute-discovery";
import type {
  PortableHandoffAuthorityResult,
  ResolveOrchestrationTopologyRequest,
  ResolveProviderRoutingRequest,
  TransitionPreparedOrchestrationRequest,
  TransitionPreparedOrchestrationResult,
} from "./mcp-repo-automation-tool-definitions-handoff";
import type { DiscoveryServiceResult } from "./discovery-service-types";
import type { PushDownReport } from "./lib/push-down/push-down-report";
import type { DetectIntegrationResult } from "./lib/push-down-integration/integration-detect";
import type { ValidateIntegrationResult } from "./lib/push-down-integration/integration-validate";
import type { AdditiveIndexResolution } from "./lib/additive-index/resolve-additive-index-conflicts";
import type { PushDownIntegrationToolInput } from "./mcp-tool-inputs-push-down-integration";
import type {
  DocsCommandOutcome,
  DocsCommandRequest,
} from "./repo-automation-execute-docs";
import type {
  ConfigureDiscoveryWorkspaceInput,
  ConsumeDiscoveryRootGrantInput,
  ConsumeDiscoveryToolAuthorizationInput,
  DiscoveryCapabilitySentinelInput,
  CreateDiscoveryArtifactInput,
  FinalizeDiscoveryAgentInput,
  FinalizedReceiptSummary,
  ImportDiscoveryInventoryInput,
  LinkDiscoveryEvidenceInput,
  MigrateDiscoveryArtifactsInput,
  PrepareDiscoveryAgentInput,
  PreparedInvocationSummary,
  ReadDiscoverySourceInput,
  RunDiscoveryDoctorInput,
  SentinelObservationSummary,
  TransferDiscoverySnapshotInput,
  UpdateDiscoveryArtifactInput,
} from "./repo-automation-service-discovery-types";

/**
 * Service contract declarations for {@link RepoAutomationService}.
 *
 * Extracted from `repo-automation-service.ts` to keep that implementation file
 * under the 500-line cap; every moved symbol is re-exported from
 * `repo-automation-service.ts` so existing imports remain valid.
 */

export interface RepoAutomationExecutionResult {
  readonly tool: RepoAutomationToolName;
  readonly workspaceRoot: string;
  readonly summary: string;
  readonly artifacts?: ReadonlyArray<string>;
  readonly assetId?: string;
  readonly bundledSourcePath?: string;
  readonly destinationPath?: string;
  readonly renderedTree?: string;
  readonly warnings?: ReadonlyArray<string>;
  /**
   * `owner/name` slug of the repository a tool targeted, when the tool resolves
   * one. Present for the potential-to-issue promotion; absent for tools that
   * perform no repository-scoped GitHub operation.
   */
  readonly targetRepository?: string;
  /**
   * `"explicit"` when the caller supplied `targetRef`, `"session-fallback"`
   * when the invoking session's HEAD was used instead. Present only on
   * `collectPrContext` results.
   */
  readonly targetResolution?: "explicit" | "session-fallback";
  /** The head ref the collector actually used, or `null` when unresolved. */
  readonly resolvedHeadRef?: string | null;
  /** The head SHA the collector actually used, or `null` when unresolved. */
  readonly resolvedHeadSha?: string | null;
  /**
   * The validated v2 discovery service result. Present only on discovery tool
   * results; it is the authoritative structured outcome and never a grant.
   */
  readonly discovery?: DiscoveryServiceResult;
  /** Launchable deployment summary; present only on prepare_discovery_agent. */
  readonly invocation?: PreparedInvocationSummary;
  /** Protected receipt summary; present only on finalize_discovery_agent. */
  readonly receipt?: FinalizedReceiptSummary;
  /** Sentinel tool observation; evidence for the capability probe only. */
  readonly sentinel?: SentinelObservationSummary;
  /** Dry-run or apply report; present only on the push-down tools (#1029). */
  readonly pushDownReport?: PushDownReport;
}

export interface WorkspaceExecutionInput {
  readonly workspaceRoot: string;
  readonly invocationId?: string;
}

export interface CollectPrContextInput extends WorkspaceExecutionInput {
  readonly base: string;
  readonly targetRef?: string;
}

/** Optional push-down run options shared by the three tools (#1029). */
export interface PushDownRunOptions {
  /** Plan and report only; write nothing. */
  readonly dryRun?: boolean;
  /** Overwrite `unmanaged-conflict` files (O-4 opt-in). */
  readonly overwriteUnmanaged?: boolean;
  /** Destination CI mode (#1050); omitted reuses the recorded mode. */
  readonly ciWorkflows?: "off" | "reference" | "copy";
}

export interface PushDownCopilotCustomizationsInput
  extends WorkspaceExecutionInput, PushDownRunOptions {
  readonly packs?: ReadonlyArray<string>;
}

export interface PushDownClaudeCustomizationsInput
  extends WorkspaceExecutionInput, PushDownRunOptions {
  readonly packs?: ReadonlyArray<string>;
  readonly csharpVariant?: "modern" | "legacy";
  readonly memoryMode?: "overwrite" | "merge" | "skip";
}

export interface PushDownCodexAndAgentsCustomizationsInput
  extends WorkspaceExecutionInput, PushDownRunOptions {
  readonly packs?: ReadonlyArray<string>;
  readonly csharpVariant?: "modern" | "legacy";
  readonly memoryMode?: "overwrite" | "merge" | "skip";
}

export interface RepoAutomationService {
  collectCommitContext(
    input: WorkspaceExecutionInput,
  ): Promise<RepoAutomationExecutionResult>;
  collectPrContext(
    input: CollectPrContextInput,
  ): Promise<RepoAutomationExecutionResult>;
  runCodexNativeConverter(
    input: RunCodexNativeConverterInput,
  ): Promise<RepoAutomationExecutionResult>;
  pushDownCopilotCustomizations(
    input: PushDownCopilotCustomizationsInput,
  ): Promise<RepoAutomationExecutionResult>;
  pushDownCodexAndAgentsCustomizations(
    input: PushDownCodexAndAgentsCustomizationsInput,
  ): Promise<RepoAutomationExecutionResult>;
  pushDownClaudeCustomizations(
    input: PushDownClaudeCustomizationsInput,
  ): Promise<RepoAutomationExecutionResult>;
  newPotentialBugEntry(
    input: WorkspaceExecutionInput & {
      readonly shortName: string;
      /** Optional author override (issue #1270). */
      readonly author?: string;
    },
  ): Promise<RepoAutomationExecutionResult>;
  newPotentialEntry(
    input: WorkspaceExecutionInput & {
      readonly shortName: string;
      /** Optional author override (issue #1270). */
      readonly author?: string;
    },
  ): Promise<RepoAutomationExecutionResult>;
  linkParentChild(
    input: WorkspaceExecutionInput & {
      readonly parentIssueNumber: string;
      readonly childIssueNumber: string;
    },
  ): Promise<RepoAutomationExecutionResult>;
  potentialToIssue(
    input: WorkspaceExecutionInput & {
      readonly potentialPath: string;
      readonly promotionType: PotentialPromotionType;
      readonly workMode: WorkModeOption;
    },
  ): Promise<RepoAutomationExecutionResult>;
  newActiveFeatureFolder(
    input: WorkspaceExecutionInput & {
      readonly featureName: string;
      readonly type: PotentialPromotionType;
      readonly issueNumber?: string;
      readonly workMode: WorkModeOption;
    },
  ): Promise<RepoAutomationExecutionResult>;
  runPoshQCFormat(
    input: WorkspaceExecutionInput & {
      readonly scanFolders?: ReadonlyArray<string>;
    },
  ): Promise<RepoAutomationExecutionResult>;
  runPoshQCAnalyze(
    input: WorkspaceExecutionInput & {
      readonly scanFolders?: ReadonlyArray<string>;
    },
  ): Promise<RepoAutomationExecutionResult>;
  runPoshQCTest(
    input: WorkspaceExecutionInput & {
      readonly scanFolders?: ReadonlyArray<string>;
    },
  ): Promise<RepoAutomationExecutionResult>;
  runPoshQCAnalyzeAutofix(
    input: WorkspaceExecutionInput & {
      readonly scanFolders?: ReadonlyArray<string>;
    },
  ): Promise<RepoAutomationExecutionResult>;
  runPoshQCSuite(
    input: WorkspaceExecutionInput & {
      readonly scanFolders?: ReadonlyArray<string>;
    },
  ): Promise<RepoAutomationExecutionResult>;
  resolvePolicyAuditTemplateAsset(
    input: WorkspaceExecutionInput & {
      readonly asset: PolicyAuditTemplateAssetSelector;
      readonly targetPath?: string;
    },
  ): Promise<RepoAutomationExecutionResult>;
  resolveExecuteHardLockPrompt(
    input: WorkspaceExecutionInput & {
      readonly target: string;
      readonly output?: string;
      readonly quiet?: boolean;
    },
  ): Promise<RepoAutomationExecutionResult>;
  resolveAtomicPlanPrompt(
    input: WorkspaceExecutionInput & { readonly target: string },
  ): Promise<RepoAutomationExecutionResult>;
  validateOrchestrationArtifacts(
    input: WorkspaceExecutionInput & {
      readonly artifactType: string;
      readonly artifactPath: string;
      readonly requireComplete?: boolean;
      readonly requireModelRouting?: boolean;
      readonly requireCodexModelRouting?: boolean;
      readonly requireCodexTopology?: boolean;
      readonly requireReadyForExecution?: boolean;
    },
  ): Promise<RepoAutomationExecutionResult>;
  resolveOrchestrationTopology?(
    input: ResolveOrchestrationTopologyRequest,
  ): Promise<PortableHandoffAuthorityResult>;
  resolveProviderRouting?(
    input: ResolveProviderRoutingRequest,
  ): Promise<PortableHandoffAuthorityResult>;
  transitionPreparedOrchestration?(
    input: TransitionPreparedOrchestrationRequest,
  ): Promise<TransitionPreparedOrchestrationResult>;
  /** Issue #1016: optional, so existing full service fakes keep type-checking. */
  migrateDevelopmentDocs?(
    input: MigrateDevelopmentDocsInput,
  ): Promise<MigrateDevelopmentDocsResult>;
  renderSubagentTree(
    input: RenderSubagentTreeServiceInput,
  ): Promise<RepoAutomationExecutionResult>;
  validateDiscoveryArtifacts(
    input: ValidateDiscoveryArtifactsInput,
  ): Promise<RepoAutomationExecutionResult>;
  runDiscoveryInit(
    input: RunDiscoveryInitInput,
  ): Promise<RepoAutomationExecutionResult>;
  runDiscoveryRepoInventory(
    input: RunDiscoveryAnalyzerInput,
  ): Promise<RepoAutomationExecutionResult>;
  runDiscoveryDotnetAnalyzer(
    input: RunDiscoveryAnalyzerInput,
  ): Promise<RepoAutomationExecutionResult>;
  runDiscoveryVstoAnalyzer(
    input: RunDiscoveryAnalyzerInput,
  ): Promise<RepoAutomationExecutionResult>;
  runDiscoveryScenarioGeneration(
    input: RunDiscoveryScenarioGenerationInput,
  ): Promise<RepoAutomationExecutionResult>;
  runDiscoveryReport(
    input: RunDiscoveryReportInput,
  ): Promise<RepoAutomationExecutionResult>;
  configureDiscoveryWorkspace(
    input: ConfigureDiscoveryWorkspaceInput,
  ): Promise<RepoAutomationExecutionResult>;
  createDiscoveryArtifact(
    input: CreateDiscoveryArtifactInput,
  ): Promise<RepoAutomationExecutionResult>;
  updateDiscoveryArtifact(
    input: UpdateDiscoveryArtifactInput,
  ): Promise<RepoAutomationExecutionResult>;
  linkDiscoveryEvidence(
    input: LinkDiscoveryEvidenceInput,
  ): Promise<RepoAutomationExecutionResult>;
  transferDiscoverySnapshot(
    input: TransferDiscoverySnapshotInput,
  ): Promise<RepoAutomationExecutionResult>;
  importDiscoveryInventory(
    input: ImportDiscoveryInventoryInput,
  ): Promise<RepoAutomationExecutionResult>;
  migrateDiscoveryArtifacts(
    input: MigrateDiscoveryArtifactsInput,
  ): Promise<RepoAutomationExecutionResult>;
  runDiscoveryDoctor(
    input: RunDiscoveryDoctorInput,
  ): Promise<RepoAutomationExecutionResult>;
  readDiscoverySource(
    input: ReadDiscoverySourceInput,
  ): Promise<RepoAutomationExecutionResult>;
  prepareDiscoveryAgent(
    input: PrepareDiscoveryAgentInput,
  ): Promise<RepoAutomationExecutionResult>;
  finalizeDiscoveryAgent(
    input: FinalizeDiscoveryAgentInput,
  ): Promise<RepoAutomationExecutionResult>;
  /**
   * Consume the one-use native authorization bound to the started invocation a
   * controlled tool call names through `invocation_ref`; returns its reference.
   * Only the MCP gate calls it, and only for a call carrying `invocation_ref`.
   */
  consumeDiscoveryToolAuthorization?(
    input: ConsumeDiscoveryToolAuthorizationInput,
  ): string;
  /**
   * Consume the one-use root grant the native host gate issued for a root call
   * (no `invocation_ref`) of a controlled tool; returns its reference. Only the
   * MCP gate calls it.
   */
  consumeDiscoveryRootGrant?(input: ConsumeDiscoveryRootGrantInput): string;
  /**
   * Consume the one-use sentinel grant the native host gate recorded for a
   * capability sentinel call and report what the host observed.
   */
  discoveryCapabilitySentinel?(
    input: DiscoveryCapabilitySentinelInput,
  ): Promise<RepoAutomationExecutionResult>;
  /**
   * Run one validated docs subcommand through the workspace's
   * `Invoke-DocsCommand.ps1` and return the parsed envelope (issue #1036).
   */
  runDocsCommand?(request: DocsCommandRequest): Promise<DocsCommandOutcome>;
  /** Detect a push-down destination's integration facts (issue #1051). */
  detectPushDownIntegration?(
    input: PushDownIntegrationToolInput,
  ): Promise<DetectIntegrationResult>;
  /** Validate an integrated push-down destination (issue #1051). */
  validatePushDownIntegration?(
    input: PushDownIntegrationToolInput,
  ): Promise<ValidateIntegrationResult>;
  /** Resolve purely additive index conflicts and stage them (issue #1248). */
  resolveAdditiveIndexConflicts?(
    input: WorkspaceExecutionInput,
  ): Promise<AdditiveIndexResolution>;
}
