# Preflight Fixes (round 2)

Timestamp: 2026-11-29T02-25
Plan: .dev/active/1248-additive-memory-index-conflict-resolver/plan.2026-11-28T19-59.md
Pre-edit snapshot: SCRATCH/issue-1248-plan-snapshot-preflight2.md
Prior record: .dev/active/1248-additive-memory-index-conflict-resolver/evidence/other/preflight-fixes.2026-11-29T01-57.md (unchanged)

## Fixes

1. [P3-T2] | Changed-behavior test dispositions | Added `tests/scripts/dev_tools/test_parallel_orchestrator_permission_contracts.py` to the acceptance with its disposition (unchanged). The suite extracts every backticked command span and every write target from `.claude/skills/parallel-orchestrate/SKILL.md` (`prescribed_command_invocations`, `prescribed_parent_write_targets` in `tests/scripts/dev_tools/parallel_orchestrator_permission_seam_support.py`) and requires a matching `Bash(...)` or `Write(...)` grant in `.claude/agents/parallel-orchestrator.md`, so the amendment of steps (b) and (c) is read by it.
2. [P3-T3] | Changed-behavior test dispositions | Added `tests/scripts/dev_tools/test_completion_gate_documentation_contracts.py` to the acceptance with its disposition (unchanged). It reads `claude-cleanup-merged-worktrees` fragment pins and the bundle mirror pair from `tests/scripts/dev_tools/merge_queue_documentation_expectations.py`; the pinned fragments are in step 5 of `## End-to-End Workflow`, outside the edited step 3.

## Round 1 Defects

- [P1-T5] glob scope, base absent, written text and BOM, operation `none`, single-stage refusal: present as named cases in the task text. Closed.
- [P1-T2] final-line terminator state: present as two named cases. Closed.
