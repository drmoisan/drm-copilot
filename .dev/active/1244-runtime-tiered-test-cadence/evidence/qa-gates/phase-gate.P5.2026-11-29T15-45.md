# Phase Gate: Phase 5 (P5-T5)

Timestamp: 2026-11-29T15-45
Command: sh SCRATCH/issue-1244-gate-static2.sh (stages 1 to 3 and 6); sh SCRATCH/issue-1244-p5t5-unit.sh (launcher pester -TestPath over the Phase 5 Pester union and the five ledger tests; launcher pytest over the Phase 5 pytest union)
ExpectedExitCode: 1
EXIT_CODE: 1
Output Summary:
- Stage 1 format: PowerShell non-writing format 0 Formatted: lines (1951 already formatted); Black --check 1071 files unchanged; extension and root Prettier checks clean.
- Stage 2 lint: Invoke-ScriptAnalyzer whole root 1941 files, 0 findings; Invoke-PoshQCLeakScan 943 files, 0 failures; Ruff clean; extension and root ESLint exit 0.
- Stage 3 type check: Pyright 0 errors; extension typecheck exit 0.
- Stage 4 architecture-boundary tests: not configured in this repository; not applicable.
- Stage 6 contract checks: harness generation -Check no drift; Codex generator --check exit 0.
- Stage 5 unit, union rule: the union of the P5-T1 to P5-T4 task-check selections (every non-lane Pester suite that reads an epic-orchestrate, epic-run, or epic-plan skill copy, the epic template, or the orchestrator-state rule; the named suites `fast-mode-skill-contract.Tests.ps1`, `child-ci-opt-out-skill-contract.Tests.ps1`, `concurrent-review-skill-contract.Tests.ps1`, `regeneration-path-skill-contract.Tests.ps1`, `test-cadence-wording.Tests.ps1`, `parallel-gate-wording.Tests.ps1`, `early-start-skill-contract.Tests.ps1`, `cross-epic-skill-contract.Tests.ps1`, `codex-epic-runtime-contracts.Tests.ps1`, `HarnessGeneration.RepoGate.Tests.ps1`; every pytest file that reads those surfaces or the pinned-hash file plus the named contract files) and the five ledger tests. No Jest file is in the union ("no selected tests").
- Results: Pester 30 files, 1169 tests, 3 failures; pytest 268 passed (exit 0).
- The 3 failures are the CD-2 expected chain failures until P6-T1: PRC-LEDGER-CHAIN-HOLDS, PRC-LEDGER-SUBCHAIN-HOLDS, PRC-LEDGER-NO-EXCEPTIONS. Every path their errors name is in the P6-T1 block-key set: the 14 #1244 LK keys of phase-gate.P4, plus the #1246-edited non-derived paths `.claude/skills/epic-orchestrate/SKILL.md`, `.agents/skills/epic-orchestrate/SKILL.md` (stored-patch hunks of entry 0010, see task-check.P5-T2), and `tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py` (the 0015 digest region).
- The phase gate measures no coverage.
