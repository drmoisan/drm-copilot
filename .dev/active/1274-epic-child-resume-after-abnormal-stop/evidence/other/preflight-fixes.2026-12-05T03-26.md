# Preflight Fixes

Timestamp: 2026-12-05T03-26
Plan: .dev/active/1274-epic-child-resume-after-abnormal-stop/plan.2026-12-04T21-25.md

## Fixes

1. [P6-T3] | non-canonical evidence path | `<FEATURE>/evidence/coverage/pester-coverage-comparison.<timestamp>.md` replaced with `<FEATURE>/evidence/qa-gates/pester-coverage-comparison.<timestamp>.md` (`coverage/` is not a canonical evidence kind).
2. [P1-T1] | test-harness dependency citation | BeforeAll now dot-sources `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` before `.claude/hooks/hook-epic-bound-child.ps1`, so the call-time dependencies of the bound-child helper are defined. The expect-fail outcome is unchanged: the explicit dot-source of the absent file still fails every row.
3. [P1-T3] | test-harness dependency citation | BeforeAll now dot-sources the gate file (which loads the epic-scope file, `Get-OrchestrationGateStagedIndex`, and the command parser), then `hook-epic-bound-child.ps1`, then the leg file. Without this, `Mock Get-OrchestrationGateStagedIndex` has no command to mock. The expect-fail outcome is unchanged.
4. [P1-T8] | expect-fail wording | Acceptance now states that 'CASE-LABELS-DISTINCT' and the brief byte-identity row pass before [P5-T3], because the four brief copies are byte-identical at BASE. Every other row fails, and the privacy row fails because the new files are absent.
5. [P5-T2] | placement anchor | The section and its Claude target-list id move to directly before `release-commit-allowance-scope`. A position after or before `epic-fast-mode-issue-1246` fails PRC-LEDGER-CHAIN-HOLDS, because it breaks the ledger 0017 revert blocks for the source md, the source json, and `.claude/rules/orchestrator-state.md`. The new placement was verified by an in-memory chain probe: valid, 0 errors. The spec pins no position. Acceptance now names `tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1`.
6. [P5-T3] | placement anchor | The contract-test line is placed directly after the `test_quality_checks_workflow_contracts.py` line. The end of the list and the position after the fast-mode line break ledger entries 0016, 0014, 0011, 0001, and 0017. The new placement was verified by the chain probe: valid. Acceptance now names the ledger chain test.
7. [P5-T5] | missing asserting-test disposition | Acceptance now names `tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1`. The append was verified as ledger-safe by the probe.
8. [P5-T6] | missing asserting-test disposition | Acceptance now names `tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1`. The append was verified as ledger-safe by the probe.
9. [P5-T7] | missing asserting-test disposition | Acceptance now names `tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1`. The subsection at the end of the Per-Item section was verified as ledger-safe by the probe.
