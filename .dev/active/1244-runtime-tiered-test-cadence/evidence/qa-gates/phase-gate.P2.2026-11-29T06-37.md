# Phase Gate: Phase 2 (P2-T6)

Timestamp: 2026-11-29T06-37
Command: sh SCRATCH/issue-1244-gate-static.sh (stages 1 to 3 and 6); sh SCRATCH/issue-1244-retry.sh <out> pester -TestPath <the four Phase 2 test files and the five ledger tests>
ExpectedExitCode: 1
EXIT_CODE: 1
Output Summary:
- Stage 1 format: PowerShell non-writing format over the whole root: 0 Formatted: lines (1940 already formatted); Black --check: 1071 files unchanged; extension and root Prettier checks clean (the new data JSON files included).
- Stage 2 lint: Invoke-ScriptAnalyzer whole root 0 findings; Invoke-PoshQCLeakScan: 938 files, 0 failures; Ruff clean; extension and root ESLint exit 0.
- Stage 3 type check: Pyright 0 errors; extension typecheck exit 0.
- Stage 4 architecture-boundary tests: not configured in this repository; not applicable.
- Stage 6 contract checks: harness generation -Check no drift; Codex generator --check exit 0.
- Stage 5 unit, union rule: the union of the P2-T1 to P2-T5 selections (TestCadenceTier.Tests.ps1, TestCadenceDiagnostic.Tests.ps1, TestCadenceCoverage.Tests.ps1, Invoke-TestCadence.Tests.ps1; P2-T5 selects none) plus the five ledger tests (ProcessReductionChain.Ledger.Tests.ps1, ProcessReductionChain.Tests.ps1, ProcessReductionLedger.Tests.ps1, ProcessReductionLedger.Index.Tests.ps1, ProcessReductionLedger.Replay.Tests.ps1). No pytest or Jest file is in the union ("no selected tests").
- Pester (one Invoke-PoshQCParallelTest run, 9 files): 744 tests, 741 passed, 3 failed. TestCadenceTier 444/444, TestCadenceDiagnostic 25/25, TestCadenceCoverage 24/24, Invoke-TestCadence 102/102, ProcessReductionChain 56/56, ProcessReductionLedger 69/69, ProcessReductionLedger.Index 15/15, ProcessReductionLedger.Replay 4/4, ProcessReductionChain.Ledger 2/5.
- The 3 failures are the CD-2 expected chain failures until P6-T1 (PRC-LEDGER-CHAIN-HOLDS, PRC-LEDGER-SUBCHAIN-HOLDS, PRC-LEDGER-NO-EXCEPTIONS); their errors name only P6-T1 block keys (the LK keys listed in phase-gate.P1.2026-11-29T05-35.md: .agents and .claude atomic-plan-contract, .agents/skills/general-code-change/SKILL.md, .claude/rules/general-code-change.md, .claude/agents/atomic-planner.md, .codex/agents/atomic-planner.toml, the atomic-planner source, .claude/skills/execution-environment/SKILL.md, AGENTS.md).
- The phase gate measures no coverage.
