/**
 * Legacy identity map for the drm-harness rename (issue #1256).
 *
 * The extension was previously published as `DanMoisan.drm-copilot` with
 * command ids and settings keys under the prefix `drmCopilotExtension.`. This
 * module holds the single source of the old identifiers and derives every
 * old-to-new pair from one suffix list, so an alias or a migrated key can never
 * drift from its new counterpart. The folder is a permanent exclusion of the
 * product-rename tool, so the old literals here are kept on purpose.
 */

/** Marketplace id of the previous extension. */
export const LEGACY_EXTENSION_ID = "DanMoisan.drm-copilot";

/** Prefix of the previous command ids and settings keys. */
export const LEGACY_COMMAND_PREFIX = "drmCopilotExtension.";

/** Prefix of the current command ids and settings keys. */
export const CURRENT_COMMAND_PREFIX = "drmHarnessExtension.";

/** Run-once marker key of the settings migration in both mementos. */
export const SETTINGS_MIGRATION_MARKER_KEY =
  "drmHarnessExtension.settingsMigration.v1";

/** One old identifier and the current identifier it maps to. */
export interface LegacyIdentityPair {
  readonly oldId: string;
  readonly newId: string;
}

/** Suffixes of every command id the extension contributes. */
export const LEGACY_COMMAND_SUFFIXES: readonly string[] = [
  "helloPython",
  "helloPowerShell",
  "collectCommitContext",
  "collectPrContext",
  "newActiveFeatureFolder",
  "potentialToIssue",
  "newPotentialBugEntry",
  "newPotentialEntry",
  "linkParentChild",
  "pushDownCopilotCustomizations",
  "pushDownCodexAndAgentsCustomizations",
  "pushDownClaudeCustomizations",
  "runCodexNativeConverter",
  "runPoshQCSuite",
  "listMcpTools",
  "runPoshQCFormat",
  "runPoshQCAnalyze",
  "runPoshQCTest",
  "runPoshQCAnalyzeAutofix",
  "resolvePolicyAuditTemplateAsset",
  "resolveExecuteHardLockPrompt",
  "resolveAtomicPlanPrompt",
  "newClaudeWorktreeSession",
  "newCodexWorktreeSession",
  "removeSecondaryWorktrees",
  "showSubagentTree",
  "resolveAdditiveIndexConflicts",
  "validateDiscoveryArtifacts",
  "runDiscoveryInit",
  "runDiscoveryRepoInventory",
  "runDiscoveryDotnetAnalyzer",
  "runDiscoveryVstoAnalyzer",
  "runDiscoveryScenarioGeneration",
  "runDiscoveryReport",
  "runDiscoveryDoctor",
  "configureDiscoveryWorkspace",
  "transferDiscoverySnapshot",
  "migrateDiscoveryArtifacts",
  "createDiscoveryArtifact",
  "linkDiscoveryEvidence",
];

/** Suffixes of every settings key the extension declares. */
export const LEGACY_SETTINGS_SUFFIXES: readonly string[] = [
  "newClaudeWorktreeSession.preClaudeScriptPath",
  "newCodexWorktreeSession.postCodexScriptPath",
  "newCodexWorktreeSession.codexExecutablePath",
];

/**
 * Builds the old-to-new pairs for a suffix list.
 *
 * @param suffixes The shared suffixes.
 * @returns One pair per suffix, old prefix to current prefix.
 */
export function buildLegacyIdentityPairs(
  suffixes: readonly string[],
): readonly LegacyIdentityPair[] {
  return suffixes.map((suffix) => ({
    oldId: `${LEGACY_COMMAND_PREFIX}${suffix}`,
    newId: `${CURRENT_COMMAND_PREFIX}${suffix}`,
  }));
}

/** Old and new id of every contributed command. */
export const LEGACY_COMMAND_IDS: readonly LegacyIdentityPair[] =
  buildLegacyIdentityPairs(LEGACY_COMMAND_SUFFIXES);

/** Old and new key of every declared setting. */
export const LEGACY_SETTINGS_KEYS: readonly LegacyIdentityPair[] =
  buildLegacyIdentityPairs(LEGACY_SETTINGS_SUFFIXES);
