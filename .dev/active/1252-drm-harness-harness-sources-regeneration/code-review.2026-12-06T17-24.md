# Code Review: drm-harness-harness-sources-regeneration (#1252), re-audit after remediation cycle 1

- Timestamp: 2026-12-06T17-24
- Branch: `feature/drm-harness-harness-sources-regeneration-1252` at `69ae27bd1`; reviewed head `728c3529108a4dd9ca342aec3c7f4f4b2747bd2b`; code head `fab8a83d5` (code last changed at `7a2e16b34`)
- Base: `origin/epic/drm-harness-rename-integration` (tip `1736801ac`), merge base `9c174e78a545781ddd76a1835ca65cd977c701ab`
- Companion artifacts: `policy-audit.2026-12-06T17-24.md`, `feature-audit.2026-12-06T17-24.md`
- Prior review: `code-review.2026-12-06T17-05.md` (CR-1 blocking; one Warning; five Info rows)

## Executive Summary

Remediation cycle 1 changed only feature-folder evidence; no product or test file changed since `fab8a83d5`, so every code-level conclusion of the prior review holds at the current head. CR-1 is resolved: the bats selection reading the two `.github/codex` scripts ran under kcov, every case passes except the two residual-owned banner cases, and both are recorded in the pending-integration addendum. The prior Warning (no Jest run) is resolved by `jest-resources.2026-12-06T17-16.md`: 627 of 633 pass, and the six failures are push-down-owned test files asserting pre-rename tokens, verified individually by the reviewer. The 290 count correction is recorded.

No blocking finding remains. One new Warning records the pre-existing low shell coverage of the two scripts (non-blocking, reasoning in policy audit RD-1). One Info row records a timestamp inconsistency in the cycle evidence.

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Info | `.github/codex/codex-web-setup.sh`, `.github/codex/codex-web-maintenance.sh` | banner lines | CR-1 of the prior review is resolved. Bats: 11 cases, 9 pass, 2 fail on `drm-copilot setup:` and `drm-copilot \[maintenance\]`, both listed in group F of the 2026-12-06T17-17 addendum as residual-owned. | None. | The two cases need the residual child (#1257) to update `tests/shell/`. | `bats-codex-web.2026-12-06T17-16.md`; reviewer `grep -c` = 0 for both tokens; `Get-ProductRenameSurfaceMap`: `tests/shell/*` residual, scripts harness |
| Info | `extensions/drm-harness/test/**` | Jest resources selection | Prior Warning resolved. 55 suites, 633 tests, 6 failures in three push-down-owned files: two caused by harness token renames (`.github/drm-harness/ci-required-checks.json` in the four brief copies; `[mcp_servers.drm-harness]` in the bundled config), four caused by the extension surface command id that already exists at the merge base. | None for this item; the push-down child updates the three test files. | Ownership and cause verified per node. | `jest-resources.2026-12-06T17-16.md`; test lines 286, 29, 184-240; merge-base `repo-automation-command-registration-admin.ts` line 233 |
| Warning | `.github/codex/codex-web-setup.sh`, `.github/codex/codex-web-maintenance.sh` | whole files; `scripts/bash/shell_qc_lib.sh` discovery roots line 85 | Pre-existing: `codex-web-setup.sh` has 15.0% kcov line coverage (31/207) and `codex-web-maintenance.sh` is executed by no test, at the merge base and at the head. `.github/codex/` is outside the shell-QC discovery roots, so the CI shell coverage gate does not measure either production script. This branch changes only banner tokens and whitespace and does not regress any changed line. | File a standalone issue to bring `.github/codex/*.sh` into the shell coverage population and add bats coverage for `main()` and the maintenance script. Not part of this rename child. | Coverage Exclusion Policy expects every production file in the denominator; the condition predates the branch. | `bats-codex-web.2026-12-06T17-16.md` merge-base run; `git diff -w` shows 2 changed lines; `shell_qc_lib.sh` unchanged on branch |
| Info | `artifacts/pester/powershell-coverage.xml` | top-level report (untracked runtime output) | The top-level Pester report (22.71% lines) predates the full run recorded in `run-scope.pester.json`; the full run left its coverage only in the eight shard reports (merged 96.92%). The feature-review stop hook reads the stale file as the repo-wide figure. Recorded as RD-2 in the policy audit. | Standalone tooling issue: have the parallel Pester launcher write the merged report even when shards record test failures. | Prevents a selection-run file from being read as a full-run figure. | file write time 16:17:28Z; run window 16:26:29Z to 16:38:14Z |
| Info | `evidence/qa-gates/bats-codex-web.2026-12-06T17-16.md`, `evidence/qa-gates/jest-resources.2026-12-06T17-16.md` | `Timestamp:` lines | The file-name stamps (17-16) differ from the internal `Timestamp:` values (17-12 and 17-14). The internal values appear to be run start times. No conclusion depends on the difference. | Use one clock reading for the file name and the `Timestamp:` line in future evidence. | Evidence consistency. | the two files |
| Info | `evidence/other/pending-integration.2026-12-06T15-12.md` | 2026-12-06T17-17 addendum | Append-only addendum: 34 insertions, 0 deletions; totals 330; group C cadence count corrected to 290. Prior Info row on 291 is resolved. | None. | Evidence accuracy. | `git diff --numstat 9610fdb31 HEAD` |
| Info | branch | merge base `9c174e78a` | Carried forward: the integration tip `1736801ac` contains python #1251 and release #1254; `git merge-tree` is clean (tree `da14e0513`). | Sync before the integration PR and re-run the 20 deselected pytest nodes and the four group D Pester cases. | Reduces the pending-integration surface. | `git merge-tree --write-tree HEAD origin/epic/drm-harness-rename-integration` |
| Info | `.claude/lib/docs/schemas/v1/docs-validation-receipt.schema.json`, `.claude/skills/execution-environment/SKILL.md`, `tests/scripts/claude-hooks/mcp-tool-name-matchers.Tests.ps1` | as in prior review | Carried forward unchanged: receipt writer const rename, interim CI context names, list-form-only `tools:` parse. | As in `code-review.2026-12-06T17-05.md`. | No file changed since. | prior review |

## Typed-Python Review

No Python file changed in cycle 1. The prior typed-Python review stands.

## File Size Advisory

No covered file changed in cycle 1. No covered added or modified file on the branch is at or above 700 logical lines (largest 552). No Warning rows for file size.
