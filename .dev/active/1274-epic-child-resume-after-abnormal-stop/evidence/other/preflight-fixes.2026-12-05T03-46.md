# Preflight Fixes (confirming round)

Timestamp: 2026-12-05T03-46
Plan: .dev/active/1274-epic-child-resume-after-abnormal-stop/plan.2026-12-04T21-25.md
Prior record: .dev/active/1274-epic-child-resume-after-abnormal-stop/evidence/other/preflight-fixes.2026-12-05T03-26.md (unchanged)

## Ledger verification of the D-9 revision

Command: sh SCRATCH/issue-1274-probe4.sh (runs SCRATCH/issue-1274-ledger-probe4.ps1 against the worktree)
EXIT_CODE: 0
Output Summary: one in-memory chain run applied all planned placements together: the executor paragraph directly after the `[expect-fail]` paragraph in the source and in every generated Claude, Codex, variant, and bundle executor copy; the rule section before `release-commit-allowance-scope` (source md, Claude rule) and before `## Enforcement` (Codex skill); both target lists of the rule json; the brief bullet after `Post-fan-in allowance (#1136)` and the contract-test line after `test_quality_checks_workflow_contracts.py` in all four brief copies; the orchestrate appends in all four copies; the epic-run append; the parallel-orchestrate subsection; and the three `core.json` insertions. Result: `Invoke-ProcessReductionChain` valid=True, errors=0.

## Validator

Command: env -u VIRTUAL_ENV poetry -C <worktree> run python -m scripts.dev_tools.validate_orchestration_artifacts plan <plan>
EXIT_CODE: 0
Output Summary: plan validation passed (G1 to G13, including the Size Justification for 44 tasks).

## Fixes

1. [P1-T1] | design-check discriminating rows (owned behavior, #1016 and #1233 precedent) | The admission row now runs over each non-terminal `merge_status` (`worktree_created`, `pr_open`, `ci_green`, `merge_conflict`), so a narrowed BC-5 set fails a row; a `target-not-single-worktree` case with a target only under a `prunable` registration covers the BC-2 live-listing filter.
2. [P1-T3] | design-check discriminating rows (owned behavior) | Added: the exact add for a main-session caller and a subagent caller (RL-9); an admit row at a receipt age of exactly 60 minutes and a stale row at 61 minutes (RL-3 parameter); deny rows for a letter-case path variant (RL-6 ordinal), receipt `schema_version` 2 and a mismatched receipt `issue` (RL-2 conjuncts), an add option other than `--` (RL-6), `--allow-empty` (RL-7 "no other option"); and an unchanged-text row for a Write or Edit leg (Bash-only applicability). The minimum count of 26 remains valid.
3. [P1-T4] | design-check discriminating rows (owned behavior) | Added: the status call argv row (`--porcelain=v1`, `-z`, `--untracked-files=all`, no `--ignored`; CR-4), a deleted path that is not scanned (CR-5), overwrite of an earlier receipt (CR-6), and the message body content with no absolute path (CR-7). The minimum count of 40 remains valid.
4. [P4-T3] | missing asserting-test disposition | Named the Describe 'Get-EpicProgressReport.ps1 repository constraints' of `Get-EpicProgressReport.Tests.ps1`, which scans the Stages file, with disposition unchanged.
5. [P5-T7] | typo | Added the missing comma between the two pytest file names in the acceptance list.
6. [P6-T6] | scope-check citation completeness | Added `extensions/drm-copilot/src/lib/push-down/push-down-privacy-guard.ts` (#1272) and any file named `validate-agent-memory-committed.ps1` (#1273), both in the spec's excluded list.
