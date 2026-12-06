import { type CommandOutput } from "./command-runtime";
import {
  runCollectCommitContext,
  type ScriptExecutionOptions,
} from "./repo-automation-service-support";
import { executeScriptServiceCall } from "./repo-automation-execute-script";
import { type RepoAutomationToolName } from "./repo-automation-tool-names";
import { buildPoshQcWorkflowArguments } from "./repo-automation-args";
import {
  type PushDownServiceDeps,
  runPushDownClaudeCustomizations,
  runPushDownCodexAndAgentsCustomizations,
  runPushDownCopilotCustomizations,
} from "./repo-automation-service-push-down";
import {
  buildTemplateRoot,
  resolvePolicyAuditTemplateAssetResult,
  type ResolvePromptServiceDeps,
  type RunCodexNativeConverterInput,
  runResolveAtomicPlanPrompt,
  runResolveExecuteHardLockPrompt,
} from "./repo-automation-service-workflows";
import { runCodexNativeConverterServiceCall } from "./lib/codex-native-converter/codex-native-converter-service-call";
import {
  type PolicyAuditTemplateAssetSelector,
  type PotentialPromotionType,
  type WorkModeOption,
} from "./workflow-command-arguments";
import { type FileSystem, RealFileSystem } from "./lib/file-system";
import { type CommandRunner, SubprocessRunner } from "./lib/subprocess-runner";
import { validateOrchestrationServiceCall } from "./lib/validate/validate-orchestration-service-call";
import { buildValidateOrchestrationServiceCallInput } from "./lib/validate/build-validate-orchestration-service-call-input";
import { resolvePortableHandoffAuthority } from "./lib/validate/orchestration-handoff-authority-service";
import {
  createGitCheckoutContext,
  type HandoffCheckoutContext,
} from "./lib/validate/orchestration-handoff-checkout-context";
import { type OrchestrationHandoffMaterializer } from "./lib/validate/orchestration-handoff-materializer";
import { createProductionHandoffMaterializer } from "./lib/validate/orchestration-handoff-materializer-production";
import { newPotentialBugEntryServiceCall } from "./lib/new-potential-bug-entry-service-call";
import {
  migrateDevelopmentDocsServiceCall,
  type MigrateDevelopmentDocsInput,
  type MigrateDevelopmentDocsResult,
} from "./lib/development-docs-migration/migrate-development-docs-service-call";
import { collectPrContextServiceCall } from "./lib/pr-context/pr-context-service-call";
import { potentialToIssueServiceCall } from "./lib/potential-to-issue/potential-to-issue-service-call";
import { newActiveFeatureFolderServiceCall } from "./lib/new-active-feature-folder/new-active-feature-folder-service-call";
import {
  type PushDownFileSystem,
  RealPushDownFileSystem,
} from "./lib/push-down/filesystem-adapter";
import {
  type RenderSubagentTreeServiceInput,
  renderSubagentTreeServiceCall,
} from "./repo-automation-service-subagent-tree";
import type {
  CollectPrContextInput,
  PushDownClaudeCustomizationsInput,
  PushDownCodexAndAgentsCustomizationsInput,
  PushDownCopilotCustomizationsInput,
  RepoAutomationExecutionResult,
  RepoAutomationService,
  WorkspaceExecutionInput,
} from "./repo-automation-service-contract";
import type {
  PortableHandoffAuthorityResult,
  ResolveOrchestrationTopologyRequest,
  ResolveProviderRoutingRequest,
  TransitionPreparedOrchestrationRequest,
  TransitionPreparedOrchestrationResult,
} from "./mcp-repo-automation-tool-definitions-handoff";
import {
  DiscoveryServiceBase,
  type DiscoveryServiceDeps,
} from "./repo-automation-service-discovery";
import type { DiscoveryProcessLauncher } from "./discovery-runtime";
import {
  createDefaultDocsDependencies,
  invokeDocsCommand,
  type DocsCommandOutcome,
  type DocsCommandRequest,
} from "./repo-automation-execute-docs";
import {
  detectPushDownIntegrationServiceCall,
  validatePushDownIntegrationServiceCall,
} from "./repo-automation-service-push-down-integration";
import type { DetectIntegrationResult } from "./lib/push-down-integration/integration-detect";
import type { ValidateIntegrationResult } from "./lib/push-down-integration/integration-validate";
import type { PushDownIntegrationToolInput } from "./mcp-tool-inputs-push-down-integration";
import {
  resolveAdditiveIndexConflictsInWorkspace,
  type AdditiveIndexResolution,
} from "./lib/additive-index/resolve-additive-index-conflicts";

export type {
  RepoAutomationExecutionResult,
  RepoAutomationService,
  WorkspaceExecutionInput,
  PushDownClaudeCustomizationsInput,
  PushDownCodexAndAgentsCustomizationsInput,
  PushDownCopilotCustomizationsInput,
} from "./repo-automation-service-contract";
import {
  DEFAULT_DEVELOPMENT_DOCS_ROOT,
  resolveDevelopmentDocsRoot,
} from "./lib/development-docs/root";

export interface RepoAutomationServiceOptions {
  readonly extensionRoot: string;
  readonly output: CommandOutput;
  /**
   * Optional filesystem injection. Tests supply an in-memory implementation to
   * keep `validateOrchestrationArtifacts` hermetic; production defaults to a
   * {@link RealFileSystem}.
   */
  readonly fileSystem?: FileSystem;
  /** Command-runner for the in-process `collectCommitContext` git calls; defaults to {@link SubprocessRunner}, faked in tests. */
  readonly runner?: CommandRunner;
  /** Optional prepared-orchestration transition injection for hermetic tests. */
  readonly handoffMaterializer?: Pick<
    OrchestrationHandoffMaterializer,
    "transition"
  >;
  /** Optional push-down filesystem (distinct from {@link FileSystem}); tests inject an in-memory fake, production defaults to {@link RealPushDownFileSystem}. */
  readonly pushDownFileSystem?: PushDownFileSystem;
  /** Optional discovery runtime/authority seams; production uses the Node defaults. */
  readonly discovery?: DiscoveryServiceDeps;
  /** Optional docs launcher and `pwsh` resolver seams; production uses the Node defaults. */
  readonly docs?: {
    readonly launcher?: DiscoveryProcessLauncher;
    readonly resolvePwsh?: () => string | undefined;
  };
}

class DefaultRepoAutomationService
  extends DiscoveryServiceBase
  implements RepoAutomationService
{
  private readonly extensionRoot: string;
  private readonly output: CommandOutput;
  private readonly templateRoot: string;
  private readonly fileSystem: FileSystem;
  private readonly runner: CommandRunner;
  private readonly handoffMaterializer: Pick<
    OrchestrationHandoffMaterializer,
    "transition"
  >;
  private readonly checkoutContext: HandoffCheckoutContext;
  private readonly resolvePromptDeps: ResolvePromptServiceDeps;
  private readonly pushDownDeps: PushDownServiceDeps;
  private readonly docsOptions: RepoAutomationServiceOptions["docs"];

  constructor(options: RepoAutomationServiceOptions) {
    super(options.output, options.discovery);
    this.docsOptions = options.docs;
    this.extensionRoot = options.extensionRoot;
    this.output = options.output;
    this.templateRoot = buildTemplateRoot(this.extensionRoot);
    this.fileSystem = options.fileSystem ?? new RealFileSystem();
    this.runner = options.runner ?? new SubprocessRunner();
    this.handoffMaterializer =
      options.handoffMaterializer ??
      createProductionHandoffMaterializer(this.fileSystem, this.runner);
    // Read-only checkout authority over the same injected local Git runner.
    this.checkoutContext = createGitCheckoutContext(this.runner);
    this.resolvePromptDeps = {
      fileSystem: this.fileSystem,
      extensionRoot: this.extensionRoot,
      log: (message) => this.output.appendLine(message),
    };
    this.pushDownDeps = {
      fs: options.pushDownFileSystem ?? new RealPushDownFileSystem(),
      extensionRoot: this.extensionRoot,
      log: (message) => this.output.appendLine(message),
      runner: this.runner,
    };
  }
  async collectCommitContext(
    input: WorkspaceExecutionInput,
  ): Promise<RepoAutomationExecutionResult> {
    // In-process TS port of collect_commit_context.py (F4): delegate to the
    // support helper instead of spawning the bundled Python script.
    return runCollectCommitContext({
      runner: this.runner,
      fileSystem: this.fileSystem,
      workspaceRoot: input.workspaceRoot,
      log: (message) => this.output.appendLine(message),
    });
  }
  async collectPrContext(
    input: CollectPrContextInput,
  ): Promise<RepoAutomationExecutionResult> {
    return collectPrContextServiceCall({
      runner: this.runner,
      fileSystem: this.fileSystem,
      workspaceRoot: input.workspaceRoot,
      base: input.base,
      ...(input.targetRef === undefined ? {} : { targetRef: input.targetRef }),
      log: (message) => this.output.appendLine(message),
    });
  }
  async runCodexNativeConverter(
    input: RunCodexNativeConverterInput,
  ): Promise<RepoAutomationExecutionResult> {
    // In-process TS port of codex_native_converter (F10): delegate to the
    // extracted helper instead of spawning the bundled Python script.
    return runCodexNativeConverterServiceCall({
      fileSystem: this.fileSystem,
      workspaceRoot: input.workspaceRoot,
      mode: input.mode,
      sourceEcosystem: input.sourceEcosystem,
      sourceRoot: input.sourceRoot,
      selectedPaths: input.selectedPaths,
      destinationRoot: input.destinationRoot,
      artifactRoot: input.artifactRoot,
      enableRepoPrompts: input.enableRepoPrompts,
      log: (message) => this.output.appendLine(message),
    });
  }
  async pushDownCopilotCustomizations(
    input: PushDownCopilotCustomizationsInput,
  ): Promise<RepoAutomationExecutionResult> {
    // In-process TS port (F3): the helper forwards packs and run options.
    return runPushDownCopilotCustomizations(input, this.pushDownDeps);
  }
  async pushDownCodexAndAgentsCustomizations(
    input: PushDownCodexAndAgentsCustomizationsInput,
  ): Promise<RepoAutomationExecutionResult> {
    return runPushDownCodexAndAgentsCustomizations(input, this.pushDownDeps);
  }
  async pushDownClaudeCustomizations(
    input: PushDownClaudeCustomizationsInput,
  ): Promise<RepoAutomationExecutionResult> {
    // In-process TS port (F3): the helper forwards optional pack/variant/memory.
    return runPushDownClaudeCustomizations(input, this.pushDownDeps);
  }
  async newPotentialBugEntry(
    input: WorkspaceExecutionInput & {
      readonly shortName: string;
      readonly author?: string;
    },
  ): Promise<RepoAutomationExecutionResult> {
    // In-process TS port of new_potential_bug_entry.py (F6): delegate to the
    // extracted helper instead of spawning the bundled Python script. The helper
    // passes a no-op editor launcher so no `code`/`code-insiders` subprocess runs.
    return newPotentialBugEntryServiceCall({
      fileSystem: this.fileSystem,
      runner: this.runner,
      workspaceRoot: input.workspaceRoot,
      shortName: input.shortName,
      templateRoot: this.templateRoot,
      ...(input.author === undefined ? {} : { author: input.author }),
      log: (message) => this.output.appendLine(message),
    });
  }
  async newPotentialEntry(
    input: WorkspaceExecutionInput & {
      readonly shortName: string;
      readonly author?: string;
    },
  ): Promise<RepoAutomationExecutionResult> {
    const args = [
      "-ShortName",
      input.shortName,
      "-TemplateRoot",
      this.templateRoot,
    ];
    // D-P4: pass the resolved root only when it differs from the default, so
    // the default argv stays byte-identical.
    const docsRoot = resolveDevelopmentDocsRoot(
      this.fileSystem,
      input.workspaceRoot,
    );
    if (docsRoot !== DEFAULT_DEVELOPMENT_DOCS_ROOT) {
      args.push("-DevelopmentDocsRoot", docsRoot);
    }
    // Issue #1270: pass -Author only for an override, so the default argv
    // stays byte-identical.
    if (input.author !== undefined) {
      args.push("-Author", input.author);
    }
    return this.executeScript({
      tool: "new_potential_entry",
      runtimeKind: "powershell",
      bundledRelativePath: "resources/templates/new-potential-entry.ps1",
      workspaceRoot: input.workspaceRoot,
      invocationId: input.invocationId ?? "new_potential_entry",
      args,
      summary: `Created a new potential entry for '${input.shortName}'.`,
      stdoutArtifactPattern: /^Created:\s*(.+)$/im,
    });
  }
  async linkParentChild(
    input: WorkspaceExecutionInput & {
      readonly parentIssueNumber: string;
      readonly childIssueNumber: string;
    },
  ): Promise<RepoAutomationExecutionResult> {
    return this.executeScript({
      tool: "link_parent_child",
      runtimeKind: "powershell",
      bundledRelativePath: "resources/templates/link-parent-child.ps1",
      workspaceRoot: input.workspaceRoot,
      invocationId: input.invocationId ?? "link_parent_child",
      args: [
        "-ParentIssueNumber",
        input.parentIssueNumber,
        "-ChildIssueNumber",
        input.childIssueNumber,
      ],
      summary: `Linked child issue #${input.childIssueNumber} to parent issue #${input.parentIssueNumber} using the bundled workflow.`,
    });
  }
  async potentialToIssue(
    input: WorkspaceExecutionInput & {
      readonly potentialPath: string;
      readonly promotionType: PotentialPromotionType;
      readonly workMode: WorkModeOption;
    },
  ): Promise<RepoAutomationExecutionResult> {
    // In-process TS port of potential_to_issue.py (F7): delegate to the extracted
    // helper instead of spawning the bundled Python script. The helper runs the
    // gh calls through the injected runner and preserves the return contract.
    return potentialToIssueServiceCall({
      runner: this.runner,
      workspaceRoot: input.workspaceRoot,
      potentialPath: input.potentialPath,
      promotionType: input.promotionType,
      workMode: input.workMode,
      log: (message) => this.output.appendLine(message),
    });
  }
  async newActiveFeatureFolder(
    input: WorkspaceExecutionInput & {
      readonly featureName: string;
      readonly type: PotentialPromotionType;
      readonly issueNumber?: string;
      readonly workMode: WorkModeOption;
    },
  ): Promise<RepoAutomationExecutionResult> {
    return newActiveFeatureFolderServiceCall({
      ...input,
      runner: this.runner,
      templateRoot: this.templateRoot,
      log: (message) => this.output.appendLine(message),
    });
  }
  async runPoshQCFormat(
    input: WorkspaceExecutionInput & {
      readonly scanFolders?: ReadonlyArray<string>;
    },
  ): Promise<RepoAutomationExecutionResult> {
    return this.runPoshQcWorkflow("run_poshqc_format", input);
  }
  async runPoshQCAnalyze(
    input: WorkspaceExecutionInput & {
      readonly scanFolders?: ReadonlyArray<string>;
    },
  ): Promise<RepoAutomationExecutionResult> {
    return this.runPoshQcWorkflow("run_poshqc_analyze", input);
  }
  async runPoshQCTest(
    input: WorkspaceExecutionInput & {
      readonly scanFolders?: ReadonlyArray<string>;
    },
  ): Promise<RepoAutomationExecutionResult> {
    return this.runPoshQcWorkflow("run_poshqc_test", input);
  }
  async runPoshQCAnalyzeAutofix(
    input: WorkspaceExecutionInput & {
      readonly scanFolders?: ReadonlyArray<string>;
    },
  ): Promise<RepoAutomationExecutionResult> {
    return this.runPoshQcWorkflow("run_poshqc_analyze_autofix", input);
  }
  async runPoshQCSuite(
    input: WorkspaceExecutionInput & {
      readonly scanFolders?: ReadonlyArray<string>;
    },
  ): Promise<RepoAutomationExecutionResult> {
    return this.runPoshQcWorkflow("run_poshqc_suite", input);
  }

  async resolvePolicyAuditTemplateAsset(
    input: WorkspaceExecutionInput & {
      readonly asset: PolicyAuditTemplateAssetSelector;
      readonly targetPath?: string;
    },
  ): Promise<RepoAutomationExecutionResult> {
    return resolvePolicyAuditTemplateAssetResult(this.extensionRoot, input);
  }

  async resolveExecuteHardLockPrompt(
    input: WorkspaceExecutionInput & {
      readonly target: string;
      readonly output?: string;
      readonly quiet?: boolean;
    },
  ): Promise<RepoAutomationExecutionResult> {
    // In-process TS port of resolve_hard_lock_prompt.py (F5).
    return runResolveExecuteHardLockPrompt(this.resolvePromptDeps, input);
  }

  async resolveAtomicPlanPrompt(
    input: WorkspaceExecutionInput & { readonly target: string },
  ): Promise<RepoAutomationExecutionResult> {
    // In-process TS port of the bundled resolve_file_prompt.py (F5).
    return runResolveAtomicPlanPrompt(this.resolvePromptDeps, input);
  }

  private async runPoshQcWorkflow(
    tool:
      | "run_poshqc_format"
      | "run_poshqc_analyze"
      | "run_poshqc_test"
      | "run_poshqc_analyze_autofix"
      | "run_poshqc_suite",
    input: WorkspaceExecutionInput & {
      readonly scanFolders?: ReadonlyArray<string>;
    },
  ): Promise<RepoAutomationExecutionResult> {
    const { args, bundledRelativePath, summary } = buildPoshQcWorkflowArguments(
      tool,
      input,
    );

    return this.executeScript({
      tool: tool as RepoAutomationToolName,
      runtimeKind: "powershell",
      bundledRelativePath,
      workspaceRoot: input.workspaceRoot,
      invocationId: input.invocationId ?? tool,
      args,
      summary,
    });
  }

  async validateOrchestrationArtifacts(
    input: WorkspaceExecutionInput & {
      readonly artifactType: string;
      readonly artifactPath: string;
      readonly requireComplete?: boolean;
      readonly requireModelRouting?: boolean;
      readonly requireCodexModelRouting?: boolean;
      readonly requireCodexTopology?: boolean;
      readonly requireReadyForExecution?: boolean;
    },
  ): Promise<RepoAutomationExecutionResult> {
    // Delegate to the extracted helper, which preserves the observable behavior.
    // Request shaping (optional-field omission) lives in the extracted builder.
    return validateOrchestrationServiceCall(
      buildValidateOrchestrationServiceCallInput(
        this.fileSystem,
        input,
        this.runner,
      ),
    );
  }

  async resolveOrchestrationTopology(
    input: ResolveOrchestrationTopologyRequest,
  ): Promise<PortableHandoffAuthorityResult> {
    return resolvePortableHandoffAuthority(
      this.fileSystem,
      input,
      "topology",
      undefined,
      this.checkoutContext,
    );
  }

  async resolveProviderRouting(
    input: ResolveProviderRoutingRequest,
  ): Promise<PortableHandoffAuthorityResult> {
    return resolvePortableHandoffAuthority(
      this.fileSystem,
      input,
      "provider_routing",
      undefined,
      this.checkoutContext,
    );
  }

  async transitionPreparedOrchestration(
    input: TransitionPreparedOrchestrationRequest,
  ): Promise<TransitionPreparedOrchestrationResult> {
    return this.handoffMaterializer.transition(input);
  }

  async renderSubagentTree(
    input: RenderSubagentTreeServiceInput,
  ): Promise<RepoAutomationExecutionResult> {
    return renderSubagentTreeServiceCall({
      ...input,
      fileSystem: this.fileSystem,
    });
  }

  async runDocsCommand(
    request: DocsCommandRequest,
  ): Promise<DocsCommandOutcome> {
    return invokeDocsCommand(
      request,
      createDefaultDocsDependencies({
        fileSystem: this.fileSystem,
        ...this.docsOptions,
      }),
    );
  }

  async detectPushDownIntegration(
    input: PushDownIntegrationToolInput,
  ): Promise<DetectIntegrationResult> {
    return detectPushDownIntegrationServiceCall(input, this.pushDownDeps);
  }

  async validatePushDownIntegration(
    input: PushDownIntegrationToolInput,
  ): Promise<ValidateIntegrationResult> {
    return validatePushDownIntegrationServiceCall(input, this.pushDownDeps);
  }

  async resolveAdditiveIndexConflicts(
    input: WorkspaceExecutionInput,
  ): Promise<AdditiveIndexResolution> {
    return resolveAdditiveIndexConflictsInWorkspace(input.workspaceRoot, {
      runner: this.runner,
      fileSystem: this.fileSystem,
    });
  }

  async migrateDevelopmentDocs(
    input: MigrateDevelopmentDocsInput,
  ): Promise<MigrateDevelopmentDocsResult> {
    return migrateDevelopmentDocsServiceCall({
      fileSystem: this.fileSystem,
      runner: this.runner,
      input,
    });
  }

  private async executeScript(
    options: ScriptExecutionOptions & { readonly tool: RepoAutomationToolName },
  ): Promise<RepoAutomationExecutionResult> {
    return executeScriptServiceCall(this.output, this.extensionRoot, options);
  }
}

export function createRepoAutomationService(
  options: RepoAutomationServiceOptions,
): RepoAutomationService {
  return new DefaultRepoAutomationService(options);
}
