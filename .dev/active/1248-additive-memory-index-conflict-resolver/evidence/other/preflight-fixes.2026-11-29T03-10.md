# Preflight Fixes (round 3, final)

Timestamp: 2026-11-29T03-10
Plan: .dev/active/1248-additive-memory-index-conflict-resolver/plan.2026-11-28T19-59.md
Pre-edit snapshot: SCRATCH/issue-1248-plan-snapshot-preflight3.md
Prior records: .dev/active/1248-additive-memory-index-conflict-resolver/evidence/other/preflight-fixes.2026-11-29T01-57.md and .dev/active/1248-additive-memory-index-conflict-resolver/evidence/other/preflight-fixes.2026-11-29T02-25.md (both unchanged)

## Fixes

1. [P2-T5] | Changed-behavior test dispositions | Added two Pester suites that read the real `extensions/drm-copilot/package.json` with their disposition (unchanged): `tests/scripts/claude-runtime/copilot-layer-retirement.Tests.ps1` (asserts the absence of a retired writer command id) and `tests/scripts/dev-tools/publish-sideloaded-extension.Tests.ps1` (reads `name` and `displayName`). The acceptance count changed from four suites to six.
2. [P2-T6] | Changed-behavior test dispositions | Added `test/discovery-coverage-contracts.test.ts` and `test/development-docs-migration-coverage-contracts.test.ts`, which load `jest.config.cjs`, with their disposition (unchanged: each checks only its own map entries and the absence of a `global` key), and added both to the acceptance.
3. [P2-T2] | Changed-behavior test dispositions | Added the disposition of `test/mcp-discovery-tool-definitions.test.ts` for its last-19 discovery slice (holds because the new definitions are spread before `...DISCOVERY_TOOL_DEFINITIONS`), and named the seven further importers of the two definition lists (`test/push-down-wrapper-compatibility.test.ts`, `test/mcp-tools.push-down-claude.test.ts`, `test/mcp-tool-inputs.push-down-ci-workflows.test.ts`, `test/mcp-tool-inputs.push-down-planning.test.ts`, `test/mcp-plan-gate-warning-projection.test.ts`, `test/mcp-parallel-validation-definitions.test.ts`, `test/mcp-epic-validation-definitions.test.ts`) as unchanged because they look definitions up by name or prefix; the acceptance names them.
4. [P2-T8] | Test-selection derivation | The union was a fixed list narrower than the task-selection rule of `## Test Cadence (Mandatory)`. It is now stated as derived by that rule, includes at least the named files and the dependents of P2-T6, and its Pester stage runs the two manifest-reading suites of fix 1 through the launcher `pester` suite instead of recording "no selected tests". No assertion changed.

## Checks that found no defect

- Source Control seam: `vscode.extensions.getExtension` is called by no existing test; the shared harness returns `undefined` for `vscode.git`; the nine own-mock activation suites define no `extensions` namespace; no suite asserts a `registerCommand` count or a `context.subscriptions` length after activation.
- `contributes.menus` is absent from the manifest, `extensionDependencies` is absent, and `activationEvents` is `onStartupFinished`.
- `getWorkspaceRoot` is exported by `extensions/drm-copilot/src/command-runtime.ts`; `registerRepoAutomationCommands` returns a spread array; `resolvePushDownIntegrationToolInput` rejects extra properties.
- Ledger fences 0002, 0003, 0011, and 0015 do not span the insertion points in the orchestrate skill, `jest.config.cjs`, or the brief.
- The four hand-edited wiring files and the four brief copies are byte-identical to their bundle copies before the change.
