# Phase Gate: Phase 4 (P4-T6)

Timestamp: 2026-11-29T15-13
Command: sh SCRATCH/issue-1244-gate-static2.sh (stages 1 to 3 and 6); sh SCRATCH/issue-1244-p4t6-unit.sh (launcher pester -TestPath over the Phase 4 Pester union and the five ledger tests; launcher pytest over the Phase 4 pytest union; launcher jest-extension over the Phase 4 Jest union)
ExpectedExitCode: 1
EXIT_CODE: 1
Output Summary:
- First pass: static stages clean; the unit stage reported, besides the three CD-2 chain failures, a chain error `0015-epic-child-ci-opt-out.md: tests/scripts/dev_tools/test_validate_orchestrator_state_completion.py: Current text of revert block ... was not found.` Cause: P4-T1 inserted the four fast-mode corpus constants inside the second 0015 `Current` fence of that test file, which `## Standing Constraints` prohibits. Fix: the constants were moved below the fence (after the `CI_GATE_SHAPE_ERROR` block); the gate restarted from stage 1.
- Stage 1 format (restart pass): PowerShell non-writing format 0 Formatted: lines (1950 already formatted); Black --check 1071 files unchanged; extension and root Prettier checks clean.
- Stage 2 lint: Invoke-ScriptAnalyzer whole root 1940 files, 0 findings; Invoke-PoshQCLeakScan 942 files, 0 failures; Ruff clean; extension and root ESLint exit 0.
- Stage 3 type check: Pyright 0 errors; extension typecheck exit 0.
- Stage 4 architecture-boundary tests: not configured in this repository; not applicable.
- Stage 6 contract checks: harness generation -Check no drift; Codex generator --check exit 0.
- Stage 5 unit, union rule: the union of the P4-T1 to P4-T5 task-check selections plus the five ledger tests. Pester: every Pester suite that names `OrchestratorStateCompletion.psm1`, `OrchestratorStateCompletionChecks.psm1`, `OrchestratorStateRoutingContract.psm1`, or `OrchestratorStateFastMode`, and every non-lane suite that names `enforce-completion-helpers`, `enforce-completion-consistency`, `hook-epic-fan-in`, or `Get-EpicMergedFeatureRoots`, plus `legacy-codex-hook-contracts.Tests.ps1` and the five ledger tests (58 files). Pytest: the 41 files that import a changed validator module plus the Claude pack-manifest completeness, dependency-closure, and both push-down resource contract tests. Jest: the 32 test paths that import `orchestrator-state-core`, `-completion`, `-routing`, or `-fast-mode` (31 suites).
- Results (restart pass): Pester 58 files, 2520 tests, 3 failures; pytest 1126 passed (exit 0); Jest 31 suites, 964 tests passed (exit 0). OrchestratorStateFastMode 19/19, OrchestratorStateChildCi 27/27, enforce-completion-consistency 59/59, hook-epic-fan-in 309/309, epic-fan-in preimplementation (Codex) 18/18.
- The 3 failures are the CD-2 expected chain failures until P6-T1: PRC-LEDGER-CHAIN-HOLDS, PRC-LEDGER-SUBCHAIN-HOLDS, PRC-LEDGER-NO-EXCEPTIONS. Every path their errors name is a #1244 LK key edited in Phase 1 and recorded by a P6-T1 0016 block (the same 14 paths as phase-gate.P3); no error names a #1246 path.
- The phase gate measures no coverage.
