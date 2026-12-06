# Task Check [P3-T1]

Timestamp: 2026-12-06T11-26
Command: sh SCRATCH/exec/issue-1256-tcprep.sh <worktree> SCRATCH/exec p3t1 (prettier --check on the changed files; eslint on the TS files; npm --prefix extensions/drm-harness run typecheck; launcher suite jest-extension over the selection below)
EXIT_CODE: 0
Output Summary:
- Changed files: `extensions/drm-harness/src/legacy-identity/legacy-identity-activation.ts` (new; `activateLegacyIdentity` returns `{ disposables, migration }` and always starts `runSettingsMigration`), `extensions/drm-harness/src/extension.ts` (one import; one call after `registerSubagentTreeCommand`; `void legacyIdentity.migration`; `...legacyIdentity.disposables` in the `context.subscriptions.push` call; 460 lines), `extensions/drm-harness/jest.legacy-identity-coverage.json` (entry `./src/legacy-identity/legacy-identity-activation.ts`), `extensions/drm-harness/test/legacy-identity/activation-test-doubles.ts` (new), `extensions/drm-harness/test/legacy-identity/legacy-identity-activation.test.ts` (new), `extensions/drm-harness/test/extension.legacy-identity-wiring.test.ts` (new), `extensions/drm-harness/test/extension-test-harness.ts` (contexts gain both mementos; the configuration mock gains `inspect` and `update`; `workspaceFile`, `ConfigurationTarget`, `executeCommand`, and a legacy-extension switch for `getExtension`; 551 lines), `extensions/drm-harness/test/extension.test.ts` (two AC-33 tests; 425 lines).
- First pass: eslint exit 1 (unused `_key` parameter in the harness `inspect` mock) and tsc exit 2 (TS2554 on the untyped wiring mock); both fixed and the check restarted from step 1. Second pass: prettier 0 ("All matched files use Prettier code style!"), eslint 0, tsc 0, jest-extension 0 (17 suites, 204 tests passed).
- The nine named tests pass: `runs the settings migration when the legacy extension is installed`, `runs the settings migration when the legacy extension is absent`, `returns one alias disposable per legacy command id when the legacy extension is absent`, `pushes the legacy alias disposables onto context.subscriptions`, `calls activateLegacyIdentity once when the legacy extension is present`, `registers every new command id before activateLegacyIdentity`, `activate returns while the migration promise is pending`, `activates with the legacy extension absent`, `activates with the legacy extension present`. Each asserts the rule it names: the installed-branch test fails without a migration `update` at `Global`; the push test fails when a sentinel is missing from `context.subscriptions`; the order test fails when any `registerCommand` invocation order exceeds that of `activateLegacyIdentity` (at least one registration is asserted); the pending test fails when `activate` returns a value (an awaiting `activate` returns a promise) or the sentinel migration settles.
- Deferred to [P3-T2] (ED-17): the nine `src/extension` importers with their own inline `vscode` factories (the [P3-T2] expected updated set) fail at activation until [P3-T2] updates them, as the plan states; they run in the [P3-T2] task check.

## Selection and Rule

Rule: the new and updated test files, the D-18 readers of `src/extension.ts` that go through the updated harness (the importers of `test/extension-test-harness.ts`, with support files replaced by their importers), the coverage-map tests (readers of `jest.legacy-identity-coverage.json`), and the map tests. The activation module is read only by its own test and the wiring test.

| Test file | Disposition |
|---|---|
| test/legacy-identity/legacy-identity-activation.test.ts | new |
| test/extension.legacy-identity-wiring.test.ts | new |
| test/extension.test.ts | updated (two tests) |
| test/legacy-identity/legacy-identity-coverage.test.ts | unchanged; reads the updated map |
| test/legacy-identity/legacy-identity-map.test.ts | unchanged |
| test/claude-worktree-session-command.test.ts | unchanged (harness importer) |
| test/codex-worktree-session-command.test.ts | unchanged (harness importer) |
| test/discovery-artifact-commands.test.ts | unchanged (harness importer) |
| test/extension.collect-commit-context-inprocess.test.ts | unchanged (harness importer) |
| test/extension.discovery-commands.test.ts | unchanged (harness importer) |
| test/extension.list-mcp-tools.test.ts | unchanged (harness importer) |
| test/extension.new-potential-bug-entry-inprocess.test.ts | unchanged (harness importer) |
| test/extension.resolve-policy-audit-template.test.ts | unchanged (harness importer) |
| test/extension.run-poshqc-commands.test.ts | unchanged (harness importer) |
| test/extension.run-poshqc-suite.test.ts | unchanged (harness importer) |
| test/extension.workflow-commands.test.ts | unchanged (harness importer) |
| test/lib/potential-to-issue/potential-to-issue-service-call.test.ts | unchanged (importer of a support file that imports `collect-commit-context-test-support.ts`) |

`test/extension.push-down-claude-customizations.test.ts` (harness importer) is pending-integration (nodes 5 to 11) and is excluded by file under ED-15.
