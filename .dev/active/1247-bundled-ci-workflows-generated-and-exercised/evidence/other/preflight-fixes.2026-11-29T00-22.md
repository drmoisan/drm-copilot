# Preflight Fixes (Structural Revision Preflight)

Timestamp: 2026-11-29T00-22
Plan: .dev/active/1247-bundled-ci-workflows-generated-and-exercised/plan.2026-11-28T17-43.md
Validator: `env -u VIRTUAL_ENV poetry run python -m scripts.dev_tools.validate_orchestration_artifacts plan <plan>` exited 0 before this fix and is re-run after it.
Prior records: `evidence/other/preflight-fixes.2026-11-28T23-31.md` and `evidence/other/preflight-fixes.2026-11-28T23-51.md` (not edited).

Each fix edits plan preamble or task text only. No task was added, removed, or reordered.

1. [Terms and Constraints] | validator-blind defect class (batch-budget exhaustion within one worktree) | The plan writes four files that `.claude/hooks/enforce-powershell-batch-budget.ps1` counts as production PowerShell: `scripts/ci/HarnessSelfTest.psm1`, `scripts/ci/Invoke-HarnessSelfTest.ps1`, `scripts/ci/CiRequiredGate.psm1`, and `tests/fixtures/harness-ci/powershell/scripts/HarnessFixture.psm1`; the hook's test-file pattern `(^|/)tests/.*\.ps1$` does not match a `.psm1` file. In direct mode the fourth file would be denied with `POWERSHELL_LARGE_PATH_REQUIRED`. A preamble bullet now states that execution runs in a worktree whose checkpoint selects the `large` route. No assertion changes.

Substantive defects found in the same pass are returned to the planner and are not fixed here.
