# Scope Check (remediation cycle 2, P3-T4)

Timestamp: 2026-12-06T14-46
Command: sh SCRATCH/issue-1251-scope.sh (git diff --name-status -M origin/epic/drm-harness-rename-integration HEAD; git diff --numstat -M origin/epic/drm-harness-rename-integration HEAD; git status --porcelain); pwsh -File SCRATCH/issue-1251-surface-list.ps1 (Get-ProductRenameSurfaceMap over every old and new path)
EXIT_CODE: 0
Output Summary: base origin/epic/drm-harness-rename-integration (9c174e78a) is an ancestor of HEAD (88146674a). 510 name-status rows (263 M, 184 R, 62 A, 1 D) and 510 numstat rows; git status --porcelain lists 21 rows, all untracked feature-folder files (0 tracked). 694 distinct old and new paths: 630 on the python surface, 63 under the feature folder .dev/active/1251-drm-harness-python-discovery-runtime/, and 1 surface marker scripts/product-rename/enforced/python.json. No path owned by another surface appears. No changed .py file exceeds 800 lines (largest: tests/scripts/dev_tools/test_execution_environment_brief_contracts.py at 676 lines).

## Paths outside the P3-T4 prefix list

| Path | Surface | Disposition |
| --- | --- | --- |
| scripts/product-rename/enforced/python.json | tool (classifier) | the python surface marker of the main plan (P1-T9), named as allowed in P3-T4 |
| tests/schemas/discovery/test_v2_common_schemas.py | python | in the main plan's allowed set (`tests/schemas/discovery/` per ED-5 and ED-7, scope-check.2026-12-06T09-30.md); one-line import rename to drm_harness_discovery |
| tests/schemas/discovery/test_v2_control_schemas.py | python | same (1 in, 1 out) |
| tests/schemas/discovery/test_v2_inventory_schemas.py | python | same (1 in, 1 out) |
| tests/schemas/discovery/test_v2_observation_schemas.py | python | same (1 in, 1 out) |
| tests/schemas/discovery/test_v2_service_result_failures.py | python | same (4 in, 4 out) |
| tests/schemas/discovery/test_v2_target_schemas.py | python | same (1 in, 1 out) |
| tests/schemas/discovery/v2_control_test_support.py | python | same (1 in, 1 out) |

Executor decision (autonomous): the P3-T4 prefix list omits `tests/schemas/discovery/`, which the main plan's scope check allows (ED-5, ED-7) and which `Get-ProductRenameSurfaceMap` assigns to the python surface. These seven files were changed by the main plan's rename apply, not by this cycle; the condition "no path owned by another surface appears" holds. The scope is accepted with this disposition recorded. This cycle changed no tracked file other than the two merge-resolved paths, which equal the ours parent exactly.

## Acceptance

- Every old and new path lies in the allowed set (the P3-T4 list plus the main plan's `tests/schemas/discovery/`): PASS.
- No path owned by another surface: PASS.
- Every changed .py file at or below 800 lines: PASS.
