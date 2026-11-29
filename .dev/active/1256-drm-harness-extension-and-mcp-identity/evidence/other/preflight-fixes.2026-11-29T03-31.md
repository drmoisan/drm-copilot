# Preflight Fixes (round 2)

Timestamp: 2026-11-29T03-31
Plan: .dev/active/1256-drm-harness-extension-and-mcp-identity/plan.2026-11-28T21-25.md

## Fixes

1. [P3-T1]. Class: changed-existing-behavior disposition omitted (citation completeness; no assertion changed). The task edits `jest.config.cjs`, and two existing tests read that file: `test/discovery-coverage-contracts.test.ts` and `test/development-docs-migration-coverage-contracts.test.ts`. Both assert only their own map's entries, the absence of a `global` key, and the merge of their own keys, so a new map with distinct keys leaves them unaffected. Added both names with the disposition "unchanged" and stated that they are in the task's test selection.
2. [P4-T2]. Class: changed-existing-behavior disposition omitted (citation completeness; no assertion changed). [P4-T1] changes `test/extension-test-harness.ts` and `activate`. Twelve importers of the harness besides `extension.test.ts` and `extension.push-down-claude-customizations.test.ts` were not named. They use the harness `vscode` mock and context, so the harness update covers them. Added the twelve file names to the "Disposition unchanged" list with the reason "covered by the harness update".

## Validation

- Branch Python CLI `scripts/dev_tools/validate_orchestration_artifacts.py` `plan` subcommand: passed before the fixes. It is re-run after the fixes and the result is reported in the preflight return.
- `mcp__drm-copilot__validate_orchestration_artifacts` (`artifact_type: plan`): ok before the fixes; re-run after the fixes.
