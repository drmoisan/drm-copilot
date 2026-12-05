# Preflight Fixes — Remediation Plan, Review Cycle 1, Confirming Preflight (issue #1274)

Timestamp: 2026-12-05T12-20
Plan: .dev/active/1274-epic-child-resume-after-abnormal-stop/remediation-plan.2026-12-05T11-32.md
Command: single-pass confirming preflight read of the revised plan against the tree; plan validated with the branch-current Python CLI (`scripts.dev_tools.validate_orchestration_artifacts plan`) through `env -u VIRTUAL_ENV poetry run python -m` from the worktree root
EXIT_CODE: 0
Output Summary: one trivial defect fixed in task text; no task added, removed, or reordered. No substantive defect remains. The earlier record preflight-fixes.2026-12-05T12-07.md is unchanged.

## Fixes

1. [P1-T4] | non-discriminating fixture | The `add_paths` validity rows 'a string' and 'holding a duplicate' named no value. A string that is not a member of `paths`, or a duplicate of a non-member, is also rejected by the membership rule, so a module that dropped the array check or the duplicate check would still pass those rows. The task text now states the fixture values: a string equal to a member of `paths` (for example `scripts/powershell/A.ps1`), and one member of `paths` held twice. The asserted outcome (`CHILD_RECOVERY_RECEIPT_INVALID`) is unchanged.
