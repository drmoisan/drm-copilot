# Coverage Comparison (P11-T8)

Timestamp: 2026-11-30T13-31
Command: comparison of the lexicographically greatest artifacts: baseline/pester-baseline.2026-11-29T03-46.md, baseline/pytest-baseline.2026-11-29T03-50.md, baseline/jest-baseline.2026-11-29T03-57.md, qa-gates/final-qc-pester.2026-11-29T19-38.md, qa-gates/final-qc-pytest.2026-11-30T12-48.md, qa-gates/final-qc-jest.2026-11-30T13-30.md
EXIT_CODE: 0
Output Summary:
- Outcome: PASS. No new failing test; no repository-wide or per-file drop for any changed file with a baseline figure; every new or changed production file meets its thresholds (PowerShell 85% line; Python and TypeScript 85% line and 75% branch).
- Note: the pytest and Jest finals ran on the head after the main sync (sync-check.2026-11-30T12-44.md); the Pester final ran before it, and the sync check ran the Pester tests of every merged path. The repository-wide figures therefore compare trees that also differ by the merged main commits; every per-file figure below belongs to a file of this item.

## Failing tests

| Gate | Baseline failures | Final failures | New failing test |
|---|---|---|---|
| Pester | 0 (30563 passed, 18 skipped) | 0 (32422 passed, 18 skipped) | none |
| pytest | 0 (17132 passed, 6 skipped) | 0 (17145 passed, 6 skipped) | none |
| Jest | 0 (6741 passed) | 0 (7010 passed) | none |

## Repository-wide coverage

| Gate | Baseline | Final | Result |
|---|---|---|---|
| Pester line | 96.91% | 96.91% | no drop |
| pytest line / branch | 98.02% / 95.48% | 98.02% / 95.50% | no drop |
| Jest lines / branches | 97.61% / 94.99% | 97.66% / 95.11% | no drop |

## Changed files with a baseline figure

| File | Baseline | Final | Result |
|---|---|---|---|
| .claude/hooks/enforce-epic-merge-gate.ps1 | 98.66% | 98.68% | no drop, >= 85% |
| .codex/hooks/enforce-epic-merge-gate.ps1 | 99.45% | 99.47% | no drop, >= 85% |
| .claude/hooks/enforce-completion-helpers.ps1 | 93.33% | 93.75% | no drop, >= 85% |
| .codex/hooks/enforce-completion-helpers.ps1 | 100.00% | 100.00% | no drop |
| .claude/hooks/enforce-completion-consistency.ps1 | 96.27% | 96.27% | no drop, >= 85% |
| .codex/hooks/enforce-completion-consistency.ps1 | 100.00% | 100.00% | no drop |
| .claude/hooks/hook-epic-fan-in.ps1 | 100.00% | 100.00% | no drop |
| .codex/hooks/hook-epic-fan-in.ps1 | 100.00% | 100.00% | no drop |
| .claude/lib/orchestrator-state/OrchestratorStateCompletionChecks.psm1 | 98.69% | 98.71% | no drop |
| .claude/lib/orchestrator-state/OrchestratorStateRoutingContract.psm1 | 99.11% | 99.13% | no drop |
| .claude/lib/orchestrator-state/OrchestratorStateCompletion.psm1 | 100.00% | 100.00% | no drop |
| scripts/ci/CiRequiredGate.psm1 | 100.00% | 100.00% | no drop |
| scripts.dev_tools._orchestrator_state_route_gates (line / branch) | 91.84% / 81.82% | 94.55% / 87.50% | no drop, >= 85 / 75 |
| scripts.dev_tools._orchestrator_state_routing (line / branch) | 92.80% / 85.29% | 93.33% / 85.71% | no drop, >= 85 / 75 |
| scripts.dev_tools.validate_orchestrator_state (line / branch) | 99.52% / 99.00% | 99.53% / 99.00% | no drop |
| orchestrator-state-completion.ts (lines / branches) | 100% / 100% | 100% / 100% | no drop |
| orchestrator-state-routing.ts (lines / branches) | 95.93% / 92.45% | 96.43% / 93.75% | no drop |
| orchestrator-state-core.ts (lines / branches) | 98.91% / 96.25% | 98.98% / 96.34% | no drop |
| push-down-ci-workflows.ts (lines / branches) | 100% / 97.1% | 100% / 97.18% | no drop |

## New files and changed files without a baseline figure (judged against the thresholds)

| File | Final | Result |
|---|---|---|
| .claude/skills/test-execution-policy/scripts/TestCadenceTier.psm1 | 99.64% line | >= 85% |
| .claude/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1 | 98.21% line | >= 85% |
| .claude/skills/test-execution-policy/scripts/TestCadenceCoverage.psm1 | 100.00% line | >= 85% |
| .claude/skills/test-execution-policy/scripts/Invoke-TestCadence.ps1 | 85.57% line | >= 85% |
| .claude/hooks/enforce-epic-merge-gate-direct.ps1 | 99.54% line | >= 85% |
| .codex/hooks/enforce-epic-merge-gate-direct.ps1 | 99.54% line | >= 85% |
| .claude/lib/orchestrator-state/OrchestratorStateFastMode.psm1 | 100.00% line | >= 85% |
| scripts/ci/HarnessSelfTest.psm1 | 100.00% line | >= 85% |
| scripts/ci/Invoke-HarnessSelfTest.ps1 | 87.76% line | >= 85% |
| orchestrator-state-fast-mode.ts | 100% lines / 100% branches | >= 85 / 75 |
| push-down-ci-bundle-sync.ts | 100% / 100% | >= 85 / 75 |
| sync-ci-workflow-bundle.ts | 100% / 100% | >= 85 / 75 |
| push-down-shared-layer.ts (changed by DEC-66; not in the Jest baseline list) | 100% / 100% | >= 85 / 75 |

Criteria served: #1244 AC-30, #1246 AC-28, #1246 AC-15, and the #1247 coverage criteria.
