# Remediation Inputs — Issue 1244 (initial review)

Timestamp: 2026-11-30T14-47
Review-Verdict: REMEDIATION_REQUIRED
Remediation-Path: light
Remediation-Mode: light
Issue: 1244
Base: main
Merge-Base: 787593cf3b2d108d1781645ee1ee6dd35c748bd1
Reviewed-Head: 4ee7a17ac5320292c334526921f95449ac9e2079
Source review artifacts:
- `.dev/active/1244-runtime-tiered-test-cadence/policy-audit.2026-11-30T14-47.md`
- `.dev/active/1244-runtime-tiered-test-cadence/code-review.2026-11-30T14-47.md`
- `.dev/active/1244-runtime-tiered-test-cadence/feature-audit.2026-11-30T14-47.md`

## Disposition

All final gates pass with 0 failures, coverage holds or rises for every language and every changed file with a baseline figure, every new production file meets 85% line, 75% branch, and the 90% new-code line rule, no file reaches 700 logical lines, and every acceptance criterion that can be verified before the pull request exists is satisfied. One finding requires a fix before PR authoring: four new PowerShell files declare a Windows PowerShell 5.1 compatibility they do not have.

The path is light: one finding, autonomous and contained; the fix edits line 1 of four files already in the branch diff, their generated `.claude` copies, and their bundle mirrors; no spec acceptance criterion, public interface, validator contract, hook decision, or production logic beyond the named line changes; the cycle is opened by this review, and no prior cycle exists.

## Finding R1 (code review F-1)

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: the four source files, their generated copies, and their bundle mirrors are on this branch, the generator runs in the item worktree, and the required host version is stated by the repository PowerShell rule, so the fix needs no external dependency or owner input.
Finding-Scope: contained

- Location: line 1 of `.agents/skills/test-execution-policy/scripts/Invoke-TestCadence.ps1`, `TestCadenceTier.psm1`, `TestCadenceCoverage.psm1`, and `TestCadenceDiagnostic.psm1`, and of their copies under `.claude/skills/test-execution-policy/scripts/`, `extensions/drm-copilot/resources/claude-customizations/.claude/skills/test-execution-policy/scripts/`, and `extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/test-execution-policy/scripts/` (16 files).
- Observed: each file declares `#Requires -Version 5.1`, but `ConvertFrom-Json -AsHashtable` (`Invoke-TestCadence.ps1:97`, `TestCadenceTier.psm1:62`, `TestCadenceCoverage.psm1:78` and `:159`) exists only in PowerShell 6.0 and later. Under Windows PowerShell 5.1 the parameter-binding error is caught by the local `try`/`catch`, which returns `$null`, so the configuration or report reads as unparseable instead of the script stopping with a version error. Self-review row PA-70 states "no 7-only syntax in the scripts", which the code does not support.
- Required: line 1 of each file reads `#Requires -Version 7.0`, matching the repository rule (PowerShell 7+) and the test files. Edit the four `.agents` source files, regenerate the `.claude` copies with `scripts/harness-generation/Invoke-HarnessGeneration.ps1`, copy each source byte for byte to the codex-and-agents bundle, and confirm the claude-customizations bundle copy matches the generated `.claude` copy. Afterwards `grep -rn "Requires -Version 5.1" .agents/skills/test-execution-policy .claude/skills/test-execution-policy extensions/drm-copilot/resources/claude-customizations/.claude/skills/test-execution-policy extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/test-execution-policy` returns nothing, and `Invoke-HarnessGeneration.ps1 -Check` reports no drift. No ledger block or test quotes the line (0 matches in `0016-runtime-tiered-test-cadence.md` and `runtime-tier-ledger.json`).

## Light Fix Tasks

- [x] [P0-T1] Fix finding R1: change line 1 of `.agents/skills/test-execution-policy/scripts/Invoke-TestCadence.ps1`, `TestCadenceTier.psm1`, `TestCadenceCoverage.psm1`, and `TestCadenceDiagnostic.psm1` from `#Requires -Version 5.1` to `#Requires -Version 7.0`, regenerate the `.claude` copies, update both bundle copies byte for byte, then run the PowerShell static loop (format, analyze, leak scan, generator `-Check`) and the parallel Pester selection `tests/scripts/claude-skills/test-execution-policy/*.Tests.ps1` plus the five `tests/scripts/dev-tools/ProcessReduction*.Tests.ps1` ledger suites and `tests/scripts/claude-runtime/runtime-tier-ledger.Tests.ps1`, and record the results as a new artifact under `evidence/qa-gates/`.

## Non-remediation notes

- Minor (code review F-2): `packages/mcp-server/prepack.cjs` logic is outside every coverage population; pre-existing for the whole project; tested by `mcp-server-prepack.test.ts`. No change required in this item.
- Info: two user-story items are checked while the spec items they cite are pending CI (#1244 story criterion 5 with AC-14; #1247 story drift item with the spec drift-case item). Reconcile at S9.
- Info: the second main sync records targeted tests but no static re-run; the merged files are unchanged `main` files.
- Nit: a bare `git push` with an upstream of `main` is outside stage X of the direct leg; the specified refspec forms are covered.
- Pending-CI: the 19 unchecked criteria in the six AC sources are verified and checked off by the item's orchestrator at S9, as listed in `.dev/active/1247-bundled-ci-workflows-generated-and-exercised/evidence/qa-gates/pending-ci.2026-11-30T12-46.md`.
- These items do not gate the PR.

## Context Package

- Canonical primary context: `artifacts/pr_context.summary.txt` (generated at the reviewed head).
- Canonical baseline appendix: `artifacts/pr_context.appendix.txt`.
