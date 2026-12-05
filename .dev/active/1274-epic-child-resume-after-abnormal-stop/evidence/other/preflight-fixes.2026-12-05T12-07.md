# Preflight Fixes — Remediation Plan, Review Cycle 1 (issue #1274)

Timestamp: 2026-12-05T12-07
Plan: .dev/active/1274-epic-child-resume-after-abnormal-stop/remediation-plan.2026-12-05T11-32.md
Command: single-pass preflight read of the plan against the tree; plan validated with the branch-current Python CLI (`scripts.dev_tools.validate_orchestration_artifacts plan`) through `env -u VIRTUAL_ENV poetry run python -m`
EXIT_CODE: 0
Output Summary: seven trivial defects fixed in task text and preamble; no task added, removed, or reordered. Two substantive defects returned to the planner as PREFLIGHT-DEFECT lines.

## Fixes

1. `## Terms and Standing Rules`, Commits bullet | stale fact | The bullet said the reviewer's unchecks of the CR-6 to CR-8 and Resume procedure criteria were uncommitted and would be committed with [P1-T1]. They were committed with the review artifacts (`spec.md` is clean in the worktree). The sentence now states that and that [P1-T1] starts from a clean `spec.md`.
2. `## Pre-Mortem`, File size bullet | count correction | Starting logical line counts corrected to the tree: module 390 (was 391), leg 247 (was 248), `ChildWorktreeRecovery.Tests.ps1` 383 (was 384), gate suite 360 (was 361). The upper bounds are unchanged.
3. [P1-T2] | changed-behavior test disposition | The two new printing rows are stated to assert the line count, the subcommand of each line, and the add operands, not the `-C` or `-F` spelling, so the quoting change of [P1-T3] does not break them.
4. [P1-T3] | changed-behavior test disposition | The two [P1-T2] printing rows are added to the unchanged list with the reason (they do not assert the `-C` or `-F` spelling).
5. [P1-T6] | token placement | The task text now names `paths` and `add_paths` in `## Procedure` and states in `## Receipt and Gate Leg` that `add_paths` omits the paths already staged as final, so the `SKILL-PROCEDURE` token `add_paths` and the `SKILL-RECEIPT` token `already staged` have stated text in their sections.
6. [P1-T9] | intra-task step order and scratch spelling | The steps are stated in order: the full-set gate control runs before the commit, because the commit moves HEAD and the leg would then report `CHILD_RECOVERY_HEAD_MOVED` instead of the asserted `CHILD_RECOVERY_PATHS_MISMATCH`. The scratch repositories use the long-path spelling of `SCRATCH` so the session root and the worktree listing agree, and host paths in both the long and any 8.3 short spelling are replaced by the token `SCRATCH`. The acceptance condition is unchanged.
7. [P1-T10] | like-for-like comparison | "finding counts no higher than [P0-T1] and [P0-T2]" now reads "no higher than [P0-T1] for its file set and [P0-T2] for the repository", because [P0-T1] is scoped to six PowerShell files while [P1-T10] runs across the repository.
