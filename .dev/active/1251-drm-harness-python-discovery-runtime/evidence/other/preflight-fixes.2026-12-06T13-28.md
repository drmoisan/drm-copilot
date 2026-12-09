# Preflight Fixes: remediation cycle 2

Timestamp: 2026-12-06T13-28
Plan: .dev/active/1251-drm-harness-python-discovery-runtime/remediation-plan.2026-12-06T13-20.md
Signal: PREFLIGHT: ALL CLEAR
Validator: `env -u VIRTUAL_ENV poetry run python -m scripts.dev_tools.validate_orchestration_artifacts plan <plan>` exit 0 (after the fixes).

## Fixes (trivial, task text only)

1. Conventions, P1-T2, P1-T6, Pre-Mortem `CI-only behavior` | stale anchor | the test name `test_local_workspace_uses_live_source` was replaced by the actual function name `test_local_workspace_uses_live_source_and_isolated_linux_dependencies` in `tests/scripts/dev_tools/test_host_environment_contracts.py` (4 occurrences). Intent unchanged.
2. P1-T3 acceptance | literal defect | "untracked evidence files only" changed to "untracked files under `<FEATURE>/` only: the remediation plan, the inputs file, and evidence", because the remediation plan and inputs files are untracked at preflight. Assertion meaning unchanged (no tracked change, no unmerged entry).
3. P3-T6 | literal path-set defect | the `git add` set now also names `<FEATURE>/remediation-plan.2026-12-06T13-20.md` and `<FEATURE>/remediation-inputs.2026-12-06T13-20.md`, so the acceptance `git status --porcelain` is empty can be met. No task added, removed, or reordered.

## Design check (inputs file)

- F3 ours-side resolution: P1-T1, P1-T2 (marker count 0, ours token present, theirs token absent); merge completion P1-T3; sync check P1-T6.
- F1 thresholds 85% line / 75% branch, no exclusion, in-memory tests only: P2-T2, P2-T3, P3-T3.
- D-R1 and D-R2: P1-T5.
- Pending-integration rule: P1-T6, P3-T3 (coverage never pending: P2-T2, P3-T3).
- No gap found.
