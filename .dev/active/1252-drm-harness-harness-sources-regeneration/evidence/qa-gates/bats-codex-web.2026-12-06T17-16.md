# Bats and kcov: .github/codex scripts (remediation cycle 1, finding F1)

Timestamp: 2026-12-06T17-12
Command: sh SCRATCH/issue-1252-cycle1-bats.sh (runs SCRATCH/issue-1252-cycle1-bats-inner.sh in WSL Ubuntu: from the worktree root, `kcov --include-pattern=<worktree>/.github/codex --exclude-pattern=<worktree>/tests <out>/run bats --tap tests/shell/test_codex_web_setup_apt_helpers.bats tests/shell/test_codex_web_setup_pypi_connectivity.bats tests/shell/test_codex_web_setup_source_safety.bats`, then `kcov --merge`)
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: 11 cases, 9 passed, 2 failed. The two failures are exactly the two residual-owned banner cases listed in the pending-integration addendum of this cycle; every other case passes. kcov line coverage at the head: `.github/codex/codex-web-setup.sh` 15.0% (31 of 207 lines); `.github/codex/codex-web-maintenance.sh` has no kcov entry (0 executed lines), because no bats case executes it: its only test greps the file. The merge-base comparison run gives the same 15.0% for `codex-web-setup.sh` with 11 of 11 passing, so coverage of the changed script did not drop.

## Tool versions (WSL Ubuntu)

- bats 1.13.0
- kcov 43+dfsg-2

## Selection

The selection rule: the bats files under `tests/shell/` that source or read a script under `.github/codex/`. Seven files match `tests/shell/test_codex_web_setup_*.bats`; four of them (`codex_copy`, `codex_dotnet`, `codex_installers`, `codex_verify`) exercise only `.codex/codex-web-setup.sh` and are outside this selection. The three selected files are the ones the remediation inputs name. `tests/shell/` is unchanged on this branch since the merge base.

## Per-case results (head)

| # | File | Case | Result |
| --- | --- | --- | --- |
| 1 | test_codex_web_setup_apt_helpers.bats | apt_with_retries succeeds on first attempt when command succeeds | ok |
| 2 | test_codex_web_setup_apt_helpers.bats | apt_with_retries exhausts retries and fails with non-zero exit | ok |
| 3 | test_codex_web_setup_apt_helpers.bats | apt_update includes timeout and pipelining options when configured | ok |
| 4 | test_codex_web_setup_apt_helpers.bats | apt_install includes timeout and fix-missing options | ok |
| 5 | test_codex_web_setup_apt_helpers.bats | codex-web-setup.sh includes required tool parity assertions | ok |
| 6 | test_codex_web_setup_pypi_connectivity.bats | check_pypi_connectivity skips when ALLOW_OFFLINE_INSTALL=1 | ok |
| 7 | test_codex_web_setup_pypi_connectivity.bats | check_pypi_connectivity fails when curl fails and offline not allowed | ok |
| 8 | test_codex_web_setup_pypi_connectivity.bats | check_pypi_connectivity succeeds when curl succeeds | ok |
| 9 | test_codex_web_setup_pypi_connectivity.bats | codex-web-maintenance.sh naming banner uses drm-copilot | not ok (pending integration, residual) |
| 10 | test_codex_web_setup_source_safety.bats | codex-web-setup.sh contains main() guard for source safety | ok |
| 11 | test_codex_web_setup_source_safety.bats | codex-web-setup.sh naming banner uses drm-copilot | not ok (pending integration, residual) |

Failure detail: case 9 fails at `[ "$status" -eq 0 ]` (test file line 68) because `grep -n 'drm-copilot \[maintenance\]'` finds no line in the renamed script, which now prints `drm-harness [maintenance]`. Case 11 fails at `[ "$status" -eq 0 ]` (test file line 34) because `grep -n 'drm-copilot setup:'` finds no line in the renamed script, which now prints `drm-harness setup:`.

## kcov line coverage

| File | Head | Merge base | Note |
| --- | --- | --- | --- |
| .github/codex/codex-web-setup.sh | 15.0% (31/207) | 15.0% | no drop; the branch change is the banner token and a whitespace-only shfmt reformat |
| .github/codex/codex-web-maintenance.sh | no kcov entry (0 executed lines) | no kcov entry | no bats case executes the script; its only case greps it |

The merge-base comparison: `sh SCRATCH/issue-1252-cycle1-base.sh` copied the merge-base versions of both scripts (extracted with `git show` at the merge base of the branch and `origin/epic/drm-harness-rename-integration`) and the three bats files into a WSL `/tmp` mirror and ran the same kcov command there: exit 0, 11 of 11 passed, `codex-web-setup.sh` line rate 0.150.

Both figures are below the 85% line threshold, before and after this child. The `.github/codex/` folder is outside the kcov include pattern of `scripts/bash/shell-qc.sh test --coverage` (roots `tools/`, `scripts/`, `.claude/lib/bash/`, `.claude/skills/`, `.codex/`), so the CI job `shell-coverage / Shell Coverage (Bats + kcov)` does not measure these two scripts. This child changed no executable logic in either script, so the threshold gap is pre-existing and not caused by this change.

## Pending integration CI

`shell-coverage / Shell Coverage (Bats + kcov)` runs the full bats suite in the integration pull request CI run; until the residual child (#1257) updates the two banner cases, that job is expected to report the two cases above as failures.
