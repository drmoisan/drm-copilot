# Phase Gate: Phase 3 (P3-T5)

Timestamp: 2026-11-29T14-24
Command: sh SCRATCH/issue-1244-gate-static2.sh (stages 1 to 3 and 6); sh SCRATCH/issue-1244-p3t5-unit.sh (launcher pester -TestPath over the Phase 3 union and the five ledger tests, then the launcher pytest suite over the union's pytest files)
ExpectedExitCode: 1
EXIT_CODE: 1
Output Summary:
- First static pass (SCRATCH/issue-1244-gate-static.sh): the whole-root analyzer loop stopped on the intermittent PSScriptAnalyzer engine exception `Object reference not set to an instance of an object.` (ANALYZE_EXIT=1, 0 findings before the stop). Cause: the loop had no per-file retry. Fix: SCRATCH/issue-1244-gate-ps2.ps1 retries that exception per file, as Invoke-PoshQCAnalyze does; the gate restarted from stage 1.
- Stage 1 format (restart pass): PowerShell non-writing format over the whole root 0 Formatted: lines (1947 already formatted); Black --check 1071 files unchanged; extension and root Prettier checks clean.
- Stage 2 lint: Invoke-ScriptAnalyzer whole root 1937 files, 0 findings, 0 retries needed; Invoke-PoshQCLeakScan 941 files, 0 failures; Ruff clean; extension and root ESLint exit 0.
- Stage 3 type check: Pyright 0 errors; extension typecheck exit 0.
- Stage 4 architecture-boundary tests: not configured in this repository; not applicable.
- Stage 6 contract checks: harness generation -Check no drift; Codex generator --check exit 0.
- Stage 5 unit, union rule: the union of the P3-T1 to P3-T4 task-check selections (both direct suites; the parity suite; every claude-hooks and codex-hooks suite that names either merge gate; the isolation, discovery, dependency, dispatch, cross-epic, and legacy Codex contract suites; the pytest pack-manifest closure, both completeness tests, and both push-down resource contract tests) plus the five ledger tests. No Jest file is in the union ("no selected tests").
- Pester (one Invoke-PoshQCParallelTest run, 54 files): 4226 tests, 3 failures. Claude direct suite 252/252, Codex direct suite 252/252 (every one of the 236 entries in each), parity 15/15, ProcessReductionChain 56/56, ProcessReductionLedger 69/69, ProcessReductionLedger.Index 15/15, ProcessReductionLedger.Replay 4/4, ProcessReductionChain.Ledger 2/5. Pytest 45 passed (exit 0).
- No P3-T1 expected failure remains.
- The 3 failures are the CD-2 expected chain failures until P6-T1: PRC-LEDGER-CHAIN-HOLDS, PRC-LEDGER-SUBCHAIN-HOLDS, PRC-LEDGER-NO-EXCEPTIONS (PRC-LEDGER-END-STATE-RECORDED passed). Every path their errors name is a #1244 LK key edited in Phase 1 and recorded by a P6-T1 0016 block: .agents and .claude atomic-plan-contract, .agents and .claude evidence-and-timestamp-conventions, .agents/skills/general-code-change/SKILL.md, .claude/rules/general-code-change.md, .claude/agents/atomic-executor.md, .claude/agents/atomic-planner.md, .codex/agents/atomic-executor.toml, .codex/agents/atomic-planner.toml, .claude/skills/execution-environment/SKILL.md, AGENTS.md, scripts/harness-generation/sources/agents/atomic-planner.md, scripts/harness-generation/sources/rules/general-code-change.md. No error names a #1246 path.
- The phase gate measures no coverage.
