# Jest selection: tests that read extensions/drm-harness/resources/ (remediation cycle 1, code-review Warning)

Timestamp: 2026-12-06T17-14
Command: sh SCRATCH/issue-1252-cycle1-jest.sh (from the worktree root: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension <55 selected test paths>`; Jest uses its normal parallel workers; no coverage)
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: 55 suites (52 passed, 3 failed), 633 tests (627 passed, 6 failed). All six failures are in test files owned by the push-down surface (resolved with Get-ProductRenameSurfaceMap) and assert pre-rename `drm-copilot` tokens; none is owned by the harness surface. They are listed in the pending-integration addendum of this cycle. Two cases (two files) fail on tokens that the harness sweep renamed in harness-owned resources; four cases (one file) fail on the `drmCopilotExtension.` command id that the extension surface turned into a forwarding alias, independent of this child.

## Preparation

`extensions/drm-harness/node_modules` was absent in this worktree, so `npm --prefix <worktree>/extensions/drm-harness ci --no-audit --no-fund` installed the locked dependencies (435 packages); no tracked file changed.

## Selection

Rule: every `*.test.ts` file under `extensions/drm-harness/test/` whose text contains the token `resources` (58 files), minus the three integration-lane files (`test/extension.collect-commit-context.integration.test.ts`, `test/extension.integration.test.ts`, `test/lib/push-down/codex-bundle-publish.integration.test.ts`), which the launcher excludes from local runs and CI runs. 55 files ran. This child changed no file under `extensions/drm-harness/src`, `extensions/drm-harness/test`, or the extension root since the merge base; only `extensions/drm-harness/resources/` changed.

## Failures

| Test file | Case | Owning surface (test file) | Cause | Token |
| --- | --- | --- | --- | --- |
| extensions/drm-harness/test/lib/push-down/push-down-ci-contract.test.ts | destination CI contract › every brief copy names the CI data file after the refresh rule | push-down | the harness-owned brief copies (`.claude/skills/execution-environment/SKILL.md` and its three copies) now name the renamed data file | `.github/drm-copilot/ci-required-checks.json` versus `.github/drm-harness/ci-required-checks.json` |
| extensions/drm-harness/test/packaging/push-down-integration-exposure.test.ts | push-down integration host exposure › S55 positive: the bundled Codex config enables both tools after validate_orchestration_artifacts with no approval table | push-down | the harness-owned bundled `.codex/config.toml` now uses the renamed MCP server table, so the test's `[mcp_servers.drm-copilot]` lookup returns no tools | `[mcp_servers.drm-copilot]` versus `[mcp_servers.drm-harness]` |
| extensions/drm-harness/test/extension.push-down-claude-customizations.test.ts | drm-copilot pushDownClaudeCustomizations command › maps pack and memory selections through to the in-process port | push-down | the extension surface (`src/legacy-identity/`, `src/repo-automation-command-registration-admin.ts`, surface extension) registers the command as `drmHarnessExtension.pushDownClaudeCustomizations`; the old id is an alias that forwards through `executeCommand`, which the test harness mocks, so the handler never runs. The test mocks `node:fs` completely and reads no bundled resource, and none of its inputs changed on this branch, so this child does not cause it. | `drmCopilotExtension.pushDownClaudeCustomizations` versus `drmHarnessExtension.pushDownClaudeCustomizations` |
| same file | drm-copilot pushDownClaudeCustomizations command › skips the C# variant prompt when C# is not selected | push-down | same | same |
| same file | drm-copilot pushDownClaudeCustomizations command › prompts for the C# variant when C# is selected | push-down | same | same |
| same file | drm-copilot pushDownClaudeCustomizations command › aborts without publishing when the pack selection is cancelled | push-down | same | same |

Harness-owned defects found: none.
