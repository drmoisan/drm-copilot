# Phase Gate: Phase 1 (P1-T14)

Timestamp: 2026-11-29T05-35
Command: sh SCRATCH/issue-1244-gate-static.sh (stages 1 to 3 and 6); sh SCRATCH/issue-1244-retry.sh <out> pester -TestPath <52 Phase 1 union files>; sh SCRATCH/issue-1244-retry.sh <out> pytest <40 Phase 1 union files> -q --tb=line; sh SCRATCH/issue-1244-retry.sh <out> jest-extension test/lib/push-down/push-down-ci-contract.test.ts
ExpectedExitCode: 1
EXIT_CODE: 1
Output Summary:
- Stage 1 format: PowerShell non-writing Invoke-PoshQCFormat over the whole root: 0 Formatted: lines, 1936 Already formatted; Black --check: 1071 files would be left unchanged; extension Prettier check and root format:check: "All matched files use Prettier code style!".
- Stage 2 lint: Invoke-ScriptAnalyzer (PoshQC settings) over the whole root: 0 findings; Invoke-PoshQCLeakScan: 934 files, 0 failures; Ruff: All checks passed!; extension and root ESLint: exit 0.
- Stage 3 type check: Pyright 0 errors, 0 warnings, 0 informations; extension typecheck (tsc ./ and tsconfig.jest.json): exit 0.
- Stage 4 architecture-boundary tests: not configured in this repository (no dependency-cruiser configuration or architecture-test project); recorded as not applicable.
- Stage 6 contract checks: Invoke-HarnessGeneration.ps1 -Check "harness-generation: no drift"; Codex generator --check exit 0.
- Stage 5 unit, union rule: the union of the test selections of P1-T1 to P1-T13 (the #1244 member rows A to J, the P1-T9 and P1-T12 named lists, the P1-T13 contract tests) plus the five ledger tests (ProcessReductionChain.Ledger.Tests.ps1, ProcessReductionChain.Tests.ps1, ProcessReductionLedger.Tests.ps1, ProcessReductionLedger.Index.Tests.ps1, ProcessReductionLedger.Replay.Tests.ps1). Queue timeouts (exit 75) on earlier launcher attempts were re-run and are not failures.
- Pester (one Invoke-PoshQCParallelTest run, 8 workers, 52 files): 1934 tests, 1931 passed, 3 failed. The failures are the CD-2 expected chain failures until P6-T1: PRC-LEDGER-CHAIN-HOLDS, PRC-LEDGER-SUBCHAIN-HOLDS, PRC-LEDGER-NO-EXCEPTIONS (PRC-LEDGER-END-STATE-RECORDED passed). Every chain error names a P6-T1 block key: .agents/skills/atomic-plan-contract/SKILL.md, .claude/skills/atomic-plan-contract/SKILL.md, .agents/skills/general-code-change/SKILL.md, .claude/rules/general-code-change.md, .claude/agents/atomic-planner.md, .codex/agents/atomic-planner.toml, scripts/harness-generation/sources/agents/atomic-planner.md, .claude/skills/execution-environment/SKILL.md, AGENTS.md (LK-02, LK-01, LK-07, LK-06, LK-20, LK-22, LK-19, LK-26, LK-11).
- Every derivation-window test passed: HarnessGeneration.RepoGate.Tests.ps1, the two push-down resource contract tests, both pack-manifest completeness tests, test_push_down_pack_manifest_dependency_closure.py, test_brief_copies_are_byte_identical, and every TCW-BUNDLE-* case.
- pytest (one pytest -n auto run, 40 files): 742 passed, 0 failed.
- Jest (normal workers): push-down-ci-contract.test.ts 8 passed, 0 failed.
- The phase gate measures no coverage.
