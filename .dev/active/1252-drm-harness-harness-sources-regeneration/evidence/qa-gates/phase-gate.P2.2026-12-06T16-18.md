# Phase Gate P2

Timestamp: 2026-12-06T16-06
Command: sh SCRATCH/issue-1252-gate.sh p2g2 (stages 1 to 3 and 6 through SCRATCH/issue-1252-static.sh; unit stage through two `run-test-suite.sh pester -TestPath ...` launcher runs); hand-edit check git diff --name-only 3e5fb2d532708cd84b6d5ac7220fb29f79315c0f plus git status --porcelain; guard re-run pwsh -NoProfile -File scripts/product-rename/Invoke-ProductRenameGuard.ps1
EXIT_CODE: 0
Output Summary: clean pass after one restart. The first pass (p2g, 2026-12-06T15-24) failed one case, enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1 AC-4 for the new matcher file (baseline mocks not in the outermost BeforeAll); the file was restructured inside this item (decision D11) and the gate restarted from step 1. Restarted pass: PowerShell format 0 and analyzer 0 findings; Black, Ruff, Pyright 0; shfmt 0 and ShellCheck 0; harness generation "no drift" and Codex variants --check exit 0; stage 4 no architecture-boundary tool configured. Unit stage: Pester run 1 (tests/scripts/claude-hooks, including tests/scripts/claude-hooks/mcp-tool-name-matchers.Tests.ps1) 12745 tests, 0 failures; run 2 (tests/scripts/codex-hooks, tests/scripts/claude-lib/discovery-validation, and the guard's own tests tests/scripts/product-rename and tests/scripts/workflows/ProductRenameGuardWorkflow.Tests.ps1) 5714 tests, 0 failures. pytest: no selected tests. Jest: no selected tests. No pending-integration node fell in this union. Guard re-run on the final tree: exit 0, "PRODUCT_RENAME_GUARD_PASS: enforced=extension,harness; full=false". No coverage is measured at a phase gate.

| Stage | Command | Exit code | Findings or result |
| --- | --- | --- | --- |
| 1 Format | Invoke-Formatter check, black --check ., shfmt -d .github/codex/*.sh | 0 / 0 / 0 | 0 / 0 / 0 |
| 2 Lint | Invoke-PoshQCAnalyze, ruff check ., shellcheck .github/codex/*.sh | 0 / 0 / 0 | 0 / 0 / 0 |
| 3 Type check | pyright | 0 | 0 errors |
| 4 Architecture boundary | none defined | n/a | no tool configured |
| 5 Unit (Pester run 1) | run-test-suite.sh pester -TestPath tests/scripts/claude-hooks | 0 | 12745 tests, 0 failed |
| 5 Unit (Pester run 2) | run-test-suite.sh pester -TestPath tests/scripts/codex-hooks tests/scripts/claude-lib/discovery-validation tests/scripts/product-rename tests/scripts/workflows/ProductRenameGuardWorkflow.Tests.ps1 | 0 | 5714 tests, 0 failed |
| 5 Unit (pytest) | none selected | n/a | no selected tests |
| 5 Unit (Jest) | none selected | n/a | no selected tests |
| 6 Contracts | Invoke-HarnessGeneration.ps1 -Check; generate_codex_agent_variants --check | 0 / 0 | no drift / no drift |

Union and rule: the union of the Phase 2 task selections: the new matcher test file (P2-T1, P2-T2), the folders tests/scripts/claude-hooks, tests/scripts/codex-hooks, and tests/scripts/claude-lib/discovery-validation (readers of the hooks the new file exercises), and the guard's own tests named by the tool-and-guard child (P2-T3).

## Hand-Edit Check

`git diff --name-only 3e5fb2d532708cd84b6d5ac7220fb29f79315c0f` (the P1-T6 Head) to the working tree, together with `git status --porcelain`, lists outside the feature folder `.dev/active/1252-drm-harness-harness-sources-regeneration/` exactly:

- `tests/scripts/claude-hooks/mcp-tool-name-matchers.Tests.ps1` (new test file, staged)
- `scripts/product-rename/enforced/harness.json` (guard marker, staged)

Result: PASS.

