# Activation Callers ([P3-T2])

Timestamp: 2026-12-06T11-28
Command: grep -rln "activate(" extensions/drm-harness/test; grep -rln "extension-test-harness" extensions/drm-harness/test (on the tree after [P3-T1], before the [P3-T2] edits)
EXIT_CODE: 0
Output Summary:
- Search 1 (`activate(`): 14 files, non-empty. Search 2 (importers of `test/extension-test-harness.ts`): 15 files, non-empty.
- Every expected updated file and every expected unchanged file was found; no derived file is missing from the expected sets. Files found beyond the plan's lists are files [P3-T1] created or updated, recorded below with their reason.
- The nine expected updated files were updated in this task; each inline `vscode` factory gained `getConfiguration` (an `inspect`-capable double), `workspaceFile`, `ConfigurationTarget`, `extensions.getExtension`, and `commands.executeCommand`, and each activation context gained both in-memory mementos, all from `test/legacy-identity/activation-test-doubles.ts`.

## Search 1: `activate(`

| File | Set | Disposition |
|---|---|---|
| test/extension.resolve-hard-lock-prompt.test.ts | expected updated | updated |
| test/extension.resolve-atomic-plan-prompt.test.ts | expected updated | updated |
| test/extension.potential-to-issue.test.ts | expected updated | updated |
| test/extension.new-active-feature-folder.test.ts | expected updated | updated |
| test/extension.new-active-feature-folder-inprocess.test.ts | expected updated | updated |
| test/extension.collect-pr-context.test.ts | expected updated | updated |
| test/extension.collect-pr-context-gh-resolution.test.ts | expected updated | updated |
| test/extension.integration.test.ts | expected updated (integration lane) | updated; type-checked locally, run in CI |
| test/extension.collect-commit-context.integration.test.ts | expected updated (integration lane) | updated; type-checked locally, run in CI |
| test/extension.push-down-claude-customizations.test.ts | expected unchanged | unchanged (harness update; pending-integration nodes 5 to 11) |
| test/discovery-authority.test.ts | expected unchanged | unchanged (calls `store.activate`, not the extension) |
| test/extension.test.ts | harness importer | updated in [P3-T1] (two AC-33 tests) |
| test/extension-test-harness.ts | the harness | updated in [P3-T1] |
| test/legacy-identity/legacy-identity-activation.test.ts | created in [P3-T1] | its local helper `activate` calls `activateLegacyIdentity`, not the extension |

## Search 2: importers of `test/extension-test-harness.ts`

| File | Set | Disposition |
|---|---|---|
| test/claude-worktree-session-command.test.ts | expected unchanged | unchanged |
| test/codex-worktree-session-command.test.ts | expected unchanged | unchanged |
| test/collect-commit-context-test-support.ts | expected unchanged | unchanged (support file) |
| test/discovery-artifact-commands.test.ts | expected unchanged | unchanged |
| test/extension.collect-commit-context-inprocess.test.ts | expected unchanged | unchanged |
| test/extension.discovery-commands.test.ts | expected unchanged | unchanged |
| test/extension.list-mcp-tools.test.ts | expected unchanged | unchanged |
| test/extension.new-potential-bug-entry-inprocess.test.ts | expected unchanged | unchanged |
| test/extension.push-down-claude-customizations.test.ts | expected unchanged | unchanged |
| test/extension.resolve-policy-audit-template.test.ts | expected unchanged | unchanged |
| test/extension.run-poshqc-commands.test.ts | expected unchanged | unchanged |
| test/extension.run-poshqc-suite.test.ts | expected unchanged | unchanged |
| test/extension.workflow-commands.test.ts | expected unchanged | unchanged |
| test/extension.test.ts | harness importer | updated in [P3-T1] |
| test/extension.legacy-identity-wiring.test.ts | created in [P3-T1] | new |

All paths are relative to `extensions/drm-harness/`. No expected file was missing from the search results.
