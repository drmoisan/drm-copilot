# Task Check [P3-T1]

Timestamp: 2026-12-06T07-11
Command: see the command list below
EXIT_CODE: 0
Output Summary: format 0 differing files and analyzer 0 findings on the changed PowerShell files; actionlint 0 findings on ci.yml and the new workflow; Pester selection 106 passed, 0 failed, with the new files staged.

Changed files:
- .github/workflows/_product-rename-guard.yml (new)
- tests/scripts/workflows/ProductRenameGuardWorkflow.Tests.ps1 (new)
- .github/workflows/ci.yml (caller job `product-rename-guard`; added to the `ci-required-gate` `needs:` list)
- tests/scripts/workflows/CiRequiredGateWorkflow.Tests.ps1 (WG02 count)
- .github/workflows/README.md (`## Per-Stage Dispatch` row; the job in the `needs` enumeration and the docs-only row of `## CI Required Gate (Issue #1074)`; the always-run sentence of `## Change-Scope Decision (Issue #962)`)

Selection and rule: the four workflow test files that read `ci.yml` or the new workflow (`ProductRenameGuardWorkflow.Tests.ps1`, `CiRequiredGateWorkflow.Tests.ps1` with WG01 to WG05, `CiWorkflow.Tests.ps1` with its call-graph test, `CiChangeScopeWorkflow.Tests.ps1` with its per-caller lists) plus `ProductRename.RepoGate.Tests.ps1`, which reads the tracked list that now holds the new tool-surface files.

Deviation (TG-D28, autonomous mode, recommended option): WG02 now expects 13 jobs besides the gate with the message "thirteen", not 12 and "twelve". The plan and spec AC-16 were written when `ci.yml` had eleven jobs besides the gate; issue #1247 later added `harness-self-test` on the base, so the count before this change was already 12 and the guard job makes it 13. The assertion still pins the exact count after this change.

Commands:
1. git add -- the five changed paths (the repository gate reads `git ls-files`).
2. sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <the five files> (first run): EXIT_CODE 1; one failure in the new trigger case (an unenumerated array compared as one element); the assertion was rewritten to compare the joined keys.
3. The same command (re-run after the fix): EXIT_CODE 0; 106 passed, 0 failed. WG01, WG03, WG04, WG05, the call-graph test of `CiWorkflow.Tests.ps1`, and `CiChangeScopeWorkflow.Tests.ps1` pass unchanged; `scripts/ci/CiRequiredGate.psm1` and its tests are unchanged.
4. sh SCRATCH/issue-1250-actionlint.sh (scripts/dev-tools/run-actionlint.ps1 .github/workflows/ci.yml .github/workflows/_product-rename-guard.yml): EXIT_CODE 0; 0 findings.
5. sh SCRATCH/issue-1250-static-each.sh over the two changed PowerShell test files: EXIT_CODE 0; 0 differing files; 0 findings.
