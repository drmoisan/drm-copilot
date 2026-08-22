# poshqc-bundled-settings-drift (Issue #303)

- Date captured: 2026-07-04
- Author: Dan Moisan
- Status: Promoted -> docs/features/active/poshqc-bundled-settings-drift/ (Issue #303)

> Automation note: Keep the section headings below unchanged; the promotion tooling maps each of them into the GitHub bug issue template.

- Issue: #303
- Issue URL: https://github.com/drmoisan/drm-copilot/issues/303
- Last Updated: 2026-07-04
## Summary

Two independent, non-synchronized copies of the PoshQC module and its `pester.runsettings.psd1` settings file exist in this repository. The extension's "Scan entire workspace" command and the `mcp__drm-copilot__run_poshqc_test`/`run_poshqc_analyze`/`run_poshqc_format` MCP tools read the bundled copy under `extensions/drm-copilot/resources/powershell/PoshQC/`, while the native VS Code task ("PoshQC: 4 test (Pester)" in `.vscode/tasks.json`) reads the live workspace copy under `scripts/powershell/PoshQC/`. Nothing keeps `CodeCoverage.Path` (or the rest of the settings file) synchronized between the two, so coverage numbers reported by the extension/MCP path can silently omit files that were only added to the workspace copy, producing an inflated, misleading coverage percentage.

## Environment

- OS/version: Windows, Git Bash shell
- Python version: n/a (PowerShell/TypeScript issue)
- Command/flags used: VS Code extension command "drm-copilot: Run PoshQC Suite" ("Scan entire workspace") vs. VS Code task "PoshQC: 4 test (Pester)" vs. `mcp__drm-copilot__run_poshqc_test`
- Data source or fixture: `scripts/powershell/PoshQC/settings/pester.runsettings.psd1` vs. `extensions/drm-copilot/resources/powershell/PoshQC/settings/pester.runsettings.psd1`

## Steps to Reproduce

1. On branch `bug/pester-completion-consistency-301` (issue #301), a remediation cycle added four new `CodeCoverage.Path` entries to `scripts/powershell/PoshQC/settings/pester.runsettings.psd1` only (`.claude/hooks/enforce-completion-consistency.ps1`, `.claude/hooks/enforce-completion-helpers.ps1`, `.codex/hooks/enforce-completion-consistency.ps1`, `.codex/hooks/enforce-completion-helpers.ps1`).
2. Run the VS Code extension command that triggers "Scan entire workspace" (backed by `mcp__drm-copilot__run_poshqc_test`, which invokes `extensions/drm-copilot/resources/templates/run-poshqc-test.ps1`).
3. Run the native VS Code task "PoshQC: 4 test (Pester)" (`.vscode/tasks.json`, `Import-Module '${workspaceFolder}/scripts/powershell/PoshQC'; Invoke-PoshQCTest -Root '${workspaceFolder}'`).
4. Compare the two coverage reports and the file lists in `artifacts/pester/powershell-coverage.xml`.

## Expected Behavior

Both invocation paths should measure the same `CodeCoverage.Path` file set and report consistent coverage numbers, since they are nominally running "the same" PoshQC test suite against the same workspace.

## Actual Behavior

- "Scan entire workspace" (extension/MCP path, bundled copy) reports 92.9% coverage and is missing several files entirely (the four files added in step 1 above never appear in its coverage report).
- Native task "PoshQC: 4 test (Pester)" (workspace copy) reports 89% coverage, correctly including the four new files — two of which (`.codex/hooks/enforce-completion-consistency.ps1` at 52.85%, `.codex/hooks/enforce-completion-helpers.ps1` at 76.74%) are below the repository's 85%/75% line/branch coverage floor.

Root cause, verified by direct source inspection (not inferred):

- `extensions/drm-copilot/resources/templates/run-poshqc-test.ps1` line 22: `$poshQcModulePath = Join-Path -Path $PSScriptRoot -ChildPath "..\powershell\PoshQC\PoshQC.psd1"` — the extension/MCP path always imports the **bundled** copy of the PoshQC module (`extensions/drm-copilot/resources/powershell/PoshQC/`), never the live workspace copy.
- `scripts/powershell/PoshQC/PoshQC.psm1`: `$script:PesterSettings = Join-Path $ModuleRoot 'settings/pester.runsettings.psd1'` — the settings file path is resolved relative to wherever the module itself was imported from (`$ModuleRoot`), **not** relative to the `-Root`/`-WorkspaceRoot` parameter passed to `Invoke-PoshQCTest`. Each copy of the module therefore reads its own adjacent settings file regardless of which workspace root you point it at.
- `git log --oneline -- extensions/drm-copilot/resources/powershell/PoshQC/settings/pester.runsettings.psd1` shows the bundled copy's last touching commit predates the #301 remediation commit that updated the workspace copy (`git log --oneline -- scripts/powershell/PoshQC/settings/pester.runsettings.psd1`), confirming the bundled copy was never synced.
- Diffing the two files also shows the bundled copy has an `ExcludedPath` block (~15 entries) that the workspace copy lacks entirely. A grep across `scripts/powershell/PoshQC/*.psm1` found zero references to `ExcludedPath` in code, so this field is currently inert/unused — a separate, smaller sign of drift, not itself a cause of the coverage discrepancy.
- Unlike `.claude/` and `.codex/` (which have dedicated push-down commands: `pushDownClaudeCustomizations`, `pushDownCodexAndAgentsCustomizations`, `pushDownCopilotCustomizations`), there is no equivalent sync/push-down mechanism for `scripts/powershell/PoshQC` -> `extensions/drm-copilot/resources/powershell/PoshQC`. The two trees are two independently-maintained copies with no automated reconciliation, so any edit to one silently drifts from the other unless a human remembers to update both by hand.

## Logs / Screenshots

- [x] Attached minimal logs or screenshot
- Snippet:
  ```
  scripts/powershell/PoshQC/settings/pester.runsettings.psd1 (workspace, current):
    CodeCoverage.Path includes 20 entries, including:
      '.claude/hooks/enforce-completion-consistency.ps1'
      '.claude/hooks/enforce-completion-helpers.ps1'
      '.codex/hooks/enforce-completion-consistency.ps1'
      '.codex/hooks/enforce-completion-helpers.ps1'

  extensions/drm-copilot/resources/powershell/PoshQC/settings/pester.runsettings.psd1 (bundled, stale):
    CodeCoverage.Path includes 16 entries -- missing the 4 above.
    Also carries an unused ExcludedPath block (15 entries) not present in the workspace copy.
  ```

## Impact / Severity

- [ ] Blocker
- [x] High
- [ ] Medium
- [ ] Low

Rationale for High: this silently produces a false-positive, inflated coverage signal through the extension's own primary user-facing "Scan entire workspace" command and through the `mcp__drm-copilot__run_poshqc_test` MCP tool that `atomic-executor` and `feature-review` rely on during orchestration. A developer or reviewer trusting that surface would believe coverage is higher and more complete than it actually is, and would not see newly-added low-coverage files at all. This directly undermined verification of issue #301's remediation work.

## Suspected Cause / Notes

See "Actual Behavior" above for the fully-traced root cause (two independent PoshQC module/settings copies, no sync mechanism, module resolves settings relative to its own location rather than the workspace root). Related files to inspect when fixing:

- `scripts/powershell/PoshQC/settings/pester.runsettings.psd1` (workspace source of truth)
- `extensions/drm-copilot/resources/powershell/PoshQC/settings/pester.runsettings.psd1` (bundled, stale copy)
- `scripts/powershell/PoshQC/PoshQC.psm1` (`$script:PesterSettings` resolution)
- `extensions/drm-copilot/resources/templates/run-poshqc-test.ps1`, `run-poshqc-format.ps1`, `run-poshqc-analyze.ps1`, `run-poshqc-analyze-autofix.ps1`, `run-poshqc-suite.ps1` (all import the bundled module the same way)
- `extensions/drm-copilot/src/repo-automation-service.ts` (`runPoshQcWorkflow`, `bundledRelativePath`)
- Precedent for existing push-down/sync commands: `extensions/drm-copilot/src/*` implementations of `pushDownClaudeCustomizations`, `pushDownCodexAndAgentsCustomizations`, `pushDownCopilotCustomizations`

## Proposed Fix / Validation Ideas

- [ ] Immediate fix: sync `extensions/drm-copilot/resources/powershell/PoshQC/settings/pester.runsettings.psd1`'s `CodeCoverage.Path` (and reconcile the `ExcludedPath` divergence) with the current workspace copy, so both report the same file set.
- [ ] Structural fix: design and add a sync/push-down mechanism (or a CI/local check) that keeps `scripts/powershell/PoshQC` and `extensions/drm-copilot/resources/powershell/PoshQC` from drifting again — either an automated copy step (mirroring the existing `pushDown*` command pattern) or a validator that fails when the two trees diverge.
- [ ] Unit coverage areas: any new sync script/command needs its own test coverage per `.claude/rules/powershell.md` / `.claude/rules/typescript.md`.
- [ ] Integration scenario to retest: after the fix, re-run both "Scan entire workspace" (extension/MCP path) and the native "PoshQC: 4 test (Pester)" task and confirm they report the same `CodeCoverage.Path` file set and the same (or reconcilable) coverage percentage.
- [ ] Manual verification notes: this bug was discovered while manually verifying issue #301's coverage remediation; re-verify #301's coverage claims once this is fixed, since the extension's own coverage surface currently misrepresents that work.

## Next Step

- [ ] Promote to GitHub issue (bug-report template)
- [ ] Move to active fix folder / branch
