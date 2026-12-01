# Task Check: P3-T1 [expect-fail]

Timestamp: 2026-11-29T07-00
Command: sh SCRATCH/issue-1244-retry.sh <out> pester -TestPath tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.Tests.ps1 tests/scripts/codex-hooks/enforce-epic-merge-gate-direct.Tests.ps1; SCRATCH/issue-1244-psqc.ps1 on both suites; npx prettier --check tests/fixtures/epic_merge_gate_direct/decision-table.json
ExpectedExitCode: 1
EXIT_CODE: 1
Output Summary:
- Created tests/fixtures/epic_merge_gate_direct/decision-table.json (Prettier-formatted, 25434 lines): 236 alternatives (ids A-D<n>-<k>, A-CF<k>-<j>, A-CV<k>-<j>, A-DS-<stage>-<k>, A-SW-<k>) with source tags 81 table:, 55 enum:command-forms:, 33 enum:config-field-values:, 28 denial:, 39 sweep:, and one entry per alternative (id, alternative_id, row_ids, faults, session_root, command, worktree_listing, epic_checkpoints, child_checkpoints, reader_throws, git seam outcomes, expected applies/allowed/stage/reason_template/placeholders, stages_reached, git_calls, session_root_calls). Roots are forward-slash synthetic roots under /synthetic-worktrees/; the SW-3 backslash form exists only in listing text; no drive letter. Authored by a SCRATCH helper from the ## Row-Set Derivation rule; no generator is added to the repository (PD-9).
- Created tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.Tests.ps1 (305 lines; release-merge.Parity.Tests.ps1 isolation form plus the Claude gate dot-source) and tests/scripts/codex-hooks/enforce-epic-merge-gate-direct.Tests.ps1 (309 lines; the enforce-epic-merge-gate-child-ci-opt-out.Tests.ps1 form). Each dot-sources its leg only when the file exists.
- Pester: each suite 244 tests, 6 passed (probe, bound, four data-integrity rows), 238 failed; all 476 failures are CommandNotFoundException for Get-EpicMergeGateDirectMergeDecision. Evidence: .dev/active/1244-runtime-tiered-test-cadence/evidence/regression-testing/fail-before.direct-leg.2026-11-29T07-00.md (#1246 AC-5).
- Disclosure: that evidence file was first written with a truncated name list (40 names, from a summary helper that caps its output) and replaced in the same minute with the full 476-name list read from the shard JUnit files, before this record referenced it.
- Static: Invoke-Formatter no change; PSScriptAnalyzer 0 findings; Prettier check clean on the row set.
- Execution note: the leg draft was written before this task's run and was moved out of the repository to SCRATCH until P3-T2, so the fail-before run saw no leg file.
