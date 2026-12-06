# Policy Compliance Audit: drm-harness-harness-sources-regeneration (#1252), re-audit after remediation cycle 1

- Timestamp: 2026-12-06T17-24
- Branch: `feature/drm-harness-harness-sources-regeneration-1252` at `69ae27bd1867f370def54e1ac0e163ca8f818ad8`
- Reviewed head: `728c3529108a4dd9ca342aec3c7f4f4b2747bd2b` (cycle evidence commit). `69ae27bd1` adds only `evidence/qa-gates/local-qc.2026-12-06T17-18.md`, which records `Head: 728c3529108a4dd9ca342aec3c7f4f4b2747bd2b` (verified with `git diff --stat 728c35291 69ae27bd1`).
- Code head: `fab8a83d5` (code last changed at `7a2e16b34`). `git diff --name-status fab8a83d5 HEAD` lists only paths under `.dev/active/1252-drm-harness-harness-sources-regeneration/`, so every product-file conclusion of the prior review holds byte for byte at the current head.
- Base: `origin/epic/drm-harness-rename-integration` (tip `1736801ac`, unchanged since the prior review), merge base `9c174e78a545781ddd76a1835ca65cd977c701ab`. Review range: merge base to `69ae27bd1`.
- Prior review set: `policy-audit.2026-12-06T17-05.md`, `code-review.2026-12-06T17-05.md`, `feature-audit.2026-12-06T17-05.md`, `remediation-inputs.2026-12-06T17-05.md` (finding F1, light, autonomous, contained; light fix task [P0-T1]).
- Run context: epic #1249 child, surface `harness`, `child_ci: integration_only`, fast mode; no child pull request and no child CI run exist, and that absence is not a finding.

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|----------|---------------|-------|-------------|-------------------|----------------------|-------------------|
| PowerShell | 89 (.ps1/.psm1/.psd1; 17 repository production files, 17 bundle copies, 55 test files incl. 1 new) | full Pester, 33983 tests | PASS under the pending-integration rule (302 failures, all listed) | 97.04% lines (51409/52978) | 96.92% lines (51347/52978) | 17 changed production files: 91.23% to 100% lines each, equal to baseline |
| Python | 3 (1 production, 2 test) | full pytest, 17132 collected | PASS (0 failed, 20 pending nodes deselected) | 98.03% lines, 95.52% branches | 98.03% lines, 95.52% branches | changed production file 92.13% lines, 81.58% branches, equal to baseline |
| Bash | 2 (`.github/codex/*.sh`) | bats selection reading the changed scripts (3 files, 11 cases, kcov) | PASS under the pending-integration rule (9 passed; 2 residual-owned banner cases listed in group F) | codex-web-setup.sh 15.0% lines (merge-base kcov run); codex-web-maintenance.sh not executed | codex-web-setup.sh 15.0% lines (31/207); codex-web-maintenance.sh not executed | 0.00% of the 2 changed executable banner lines executed at head and base (no new executable code); no regression on changed lines |
| TypeScript | 0 | not in scope | N/A - no changed files | N/A - no changed files | N/A - no changed files | N/A - no changed files |
| C# | 0 | not in scope | N/A - no changed files | N/A - no changed files | N/A - no changed files | N/A - no changed files |

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: N/A - no TypeScript file changed on the branch.
- TypeScript post-change coverage artifact: N/A - no TypeScript file changed on the branch.
- PowerShell baseline coverage artifact: `.dev/active/1252-drm-harness-harness-sources-regeneration/evidence/baseline/pester-baseline.2026-12-06T13-54.md`.
- PowerShell post-change coverage artifact: `.dev/active/1252-drm-harness-harness-sources-regeneration/evidence/qa-gates/final-pester.2026-12-06T16-41.md` (prior reviewer shard merge 96.92%; no PowerShell file changed since).
- PowerShell top-level coverage report `artifacts/pester/powershell-coverage.xml`: FAIL as a repo-wide coverage source. It reads 22.71% lines, but it was written at 2026-12-06T16:17:28Z, before the full Pester run window recorded in `artifacts/test-execution/run-scope.pester.json` (scope `full`, 16:26:29Z to 16:38:14Z), so it is the output of an earlier selection run that the full run did not overwrite (the full run ended with 302 listed failures, and its coverage exists only in `artifacts/pester/parallel/shard-1` to `shard-8`). The repo-wide PowerShell line coverage of the full run is the eight-shard merge, 96.92% (51347/52978), above the 85% floor. See RD-2 in section 8.
- Bash coverage artifact: `.dev/active/1252-drm-harness-harness-sources-regeneration/evidence/qa-gates/bats-codex-web.2026-12-06T17-16.md` (kcov at the head and at the merge base).
- Per-language comparison summary: section 1.2.1 below.

## Executive Summary

This re-audit covers remediation cycle 1 (light) for finding F1 of `remediation-inputs.2026-12-06T17-05.md`. The cycle changed only feature-folder evidence: two new QA-gate records (bats with kcov, Jest selection), one append-only addendum to the pending-integration record, one self-review correction note, a task check, and a new local final-QC record. No product file changed since `fab8a83d5`.

F1 is resolved. The reviewer verified:

- The bats record lists 11 cases with 9 passing; the two failing cases are exactly the two banner cases named by F1. Each asserts a pre-rename token (`grep -n 'drm-copilot setup:'` at `test_codex_web_setup_source_safety.bats` line 32; `grep -n 'drm-copilot \[maintenance\]'` at `test_codex_web_setup_pypi_connectivity.bats` line 66), and `grep -c` of both tokens over the head scripts returns 0.
- Ownership resolved by the reviewer with `Get-ProductRenameSurfaceMap` over `rename-mapping.json` and `rename-surfaces.json` (`Import-ProductRenameData`): the three bats files resolve to `residual`, both `.github/codex` scripts to `harness`, the three Jest test files to `push-down`, the four `execution-environment/SKILL.md` copies and the bundled `.codex/config.toml` to `harness`, and `extensions/drm-harness/src/repo-automation-command-registration-admin.ts` to `extension`. No collision was reported.
- Each of the eight added pending-integration nodes is a token mismatch caused by its stated surface (section 8).
- The pending-integration file change in the cycle is append-only (`git diff --numstat 9610fdb31 HEAD`: 34 insertions, 0 deletions); 322 + 2 + 6 = 330 is correct; the 290 correction matches the prior reviewer's shard parse.
- The self-review correction note supersedes row 3C without editing the original file.

The kcov figure of `.github/codex/codex-web-setup.sh` (15.0%) is below the 85% line default. The reviewer rules it non-blocking for this item; the reasoning is in section 8, under Reviewer Decision RD-1. No blocking finding remains. Verdict: PASS.

## Rejected Scope Narrowing

None. The delegation named a reviewed head and cycle commits; the reviewer audited the full range from the merge base to `69ae27bd1`. The statements about `child_ci: integration_only` and fast mode describe the run context and do not narrow a language check.

## Evidence Location Compliance

- `git diff --name-only 9c174e78a..HEAD` lists no path under `artifacts/baselines/`, `artifacts/qa/`, `artifacts/evidence/`, or `artifacts/coverage/`; the cycle adds files only under `evidence/qa-gates/` and `evidence/other/` of the feature folder.
- The prior review ran `validate_evidence_locations.py --root .` with exit 0; the cycle added no file outside the canonical evidence folders. PASS.

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Principle | Status | Evidence |
|---|---|---|
| Independence | PASS | Unchanged since the prior review; bats and Jest selections ran with normal parallel workers |
| Isolation | PASS | Unchanged since the prior review |
| Fast execution | PASS | Unchanged since the prior review |
| Determinism | PASS | The two bats failures and six Jest failures are deterministic token mismatches, not flakes |
| Readability | PASS | Unchanged since the prior review |

### 1.2 Coverage and Scenarios

- PowerShell and Python: unchanged since the prior review (no file of either language changed since `fab8a83d5`). PASS.
- Bash: the bats selection that reads the two changed scripts now runs under kcov; per-script figures are recorded at the head and at the merge base. PASS with RD-1.

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.04% lines (51409/52978). Post-change: 96.92% lines (51347/52978). Change: -0.12 points, all in two unchanged cadence files with pending-integration failures. New/changed-code coverage: 91.23% to 100% lines across the 17 changed production files, each equal to its Phase 0 figure. Disposition: PASS. Evidence: `evidence/baseline/pester-baseline.2026-12-06T13-54.md`, `evidence/qa-gates/final-pester.2026-12-06T16-41.md`.
- Python: Baseline: 98.03% lines, 95.52% branches. Post-change: 98.03% lines, 95.52% branches. Change: 0.00 points. New/changed-code coverage: 92.13% lines, 81.58% branches for `scripts/dev_tools/orchestration_handoff_contract_support.py`. Disposition: PASS. Evidence: `evidence/baseline/pytest-baseline.2026-12-06T13-59.md`, `evidence/qa-gates/final-pytest.2026-12-06T16-44.md`.
- Bash: Baseline: `codex-web-setup.sh` 15.0% lines (merge-base kcov run, 11 of 11 passing); `codex-web-maintenance.sh` not executed by any case. Post-change: `codex-web-setup.sh` 15.0% lines (31/207); `codex-web-maintenance.sh` not executed. Change: 0.00 points. New/changed-code coverage: 0.00% (0 of 2 changed executable banner lines of `codex-web-setup.sh` executed, the same as at the base; no new executable code); `git diff -w` of `codex-web-setup.sh` shows only the two banner `echo` lines in `main()`, which no bats case executes at the base or the head because the tests source the script behind its `BASH_SOURCE` guard. Disposition: PASS on the no-regression criterion; the absolute 85% gap is pre-existing and ruled non-blocking under RD-1. kcov measures no branch coverage. Evidence: `evidence/qa-gates/bats-codex-web.2026-12-06T17-16.md`.

### 1.3 Test Structure and Diagnostics

PASS. No test file changed in the cycle.

### 1.4 External Dependencies and Environment

PASS. The cycle runs used SCRATCH scripts and a WSL `/tmp` mirror for the merge-base comparison; no temporary file was added to the repository.

### 1.5 Policy Audit Requirement

This artifact.

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

PASS. Phase 0 baselines exist under `evidence/baseline/`; the cycle added a merge-base kcov comparison for the shell scripts.

### 2.2 Design Principles

PASS. No product change in the cycle.

### 2.3 Module and File Structure

PASS. No covered file changed in the cycle; the prior file-size result stands (largest covered changed file 552 lines). `config/file-size-baseline.json` is unchanged on the branch.

### 2.4 Naming, Docs, and Comments

PASS. No product change in the cycle.

### 2.5 After Making Changes - Toolchain Execution

- PowerShell, Python, and shell static checks: final-QC static records at `7a2e16b34`, 0 findings; valid at the head because no product file changed since.
- Bats: `evidence/qa-gates/bats-codex-web.2026-12-06T17-16.md`, exit 1 as expected, 2 listed failures.
- Jest (code-review Warning of the prior review): `evidence/qa-gates/jest-resources.2026-12-06T17-16.md`, 55 suites, 633 tests, 627 passed, 6 listed push-down-owned failures.
- Contracts: `final-contracts.2026-12-06T16-46.md`, seven rows PASS.

### 2.6 Summarize and Document

PASS. `evidence/other/self-review-correction.2026-12-06T17-17.md` supersedes self-review row 3C; `evidence/qa-gates/local-qc.2026-12-06T17-18.md` carries `Timestamp:`, `EXIT_CODE: 0`, and `Head: 728c3529108a4dd9ca342aec3c7f4f4b2747bd2b`.

## 3. Language-Specific Code Change Policy Compliance

### Section 3A: PowerShell Code Change Policy Compliance

PASS. Unchanged since the prior review.

### Section 3B: Python Code Change Policy Compliance

PASS. Unchanged since the prior review.

### Section 3C: Shell Code Change Policy Compliance

PASS. shfmt and ShellCheck clean; the bats selection reading the scripts ran with kcov; the two failing cases are listed residual-owned pending-integration nodes.

### Section 3D: JSON, TOML, and Markdown Configuration

PASS. Unchanged since the prior review.

## 4. Language-Specific Unit Test Policy Compliance

### Section 4A: PowerShell Unit Test Policy Compliance

PASS. Unchanged since the prior review.

### Section 4B: Python Unit Test Policy Compliance

PASS. Unchanged since the prior review.

### Section 4C: Shell Unit Test Policy Compliance

PASS. Bats 1.13.0 and kcov 43 in WSL Ubuntu through a `sh` SCRATCH script; per-case results and kcov figures recorded.

## 5. Test Coverage Detail

### .github/codex/codex-web-setup.sh (modified; token and whitespace only)

`git diff -w 9c174e78a..HEAD` shows two changed lines: `echo "=== drm-harness setup: start ==="` and `echo "=== drm-harness setup: done ==="`. Both are in `main()`. The kcov figure is 15.0% (31/207) at the head and at the merge base.

### .github/codex/codex-web-maintenance.sh (modified; token and final newline only)

Eight lines; two `echo` banner lines renamed. No bats case executes the script; its one case greps it.

## 6. Test Execution Metrics

| Suite | Head | Total | Passed / Failed / Skipped | Evidence |
|---|---|---|---|---|
| Pester full | `7a2e16b34` | 33983 | 33663 / 302 (all listed) / 18 | `final-pester.2026-12-06T16-41.md` |
| pytest full | `7a2e16b34` | 17132 | 17126 / 0 / 6 | `final-pytest.2026-12-06T16-44.md` |
| bats selection (3 files) | `fab8a83d5` tree | 11 | 9 / 2 (both listed, group F) / 0 | `bats-codex-web.2026-12-06T17-16.md` |
| Jest resources selection (55 files) | `fab8a83d5` tree | 633 | 627 / 6 (all listed, group G) / 0 | `jest-resources.2026-12-06T17-16.md` |

## 7. Code Quality Checks

| Check | Result | Evidence |
|---|---|---|
| PowerShell format and analyzer | 0 findings | `final-static-powershell.2026-12-06T16-26.md` |
| Python Black, Ruff, Pyright | 0 findings | `final-static-python.2026-12-06T16-26.md` |
| shfmt, ShellCheck | 0 findings | `final-static-shell.2026-12-06T16-26.md` |
| Surface ownership of cycle nodes | as recorded | reviewer `Get-ProductRenameSurfaceMap` run, no collision |
| Pending-integration addendum append-only | 34 insertions, 0 deletions | `git diff --numstat 9610fdb31 HEAD` |
| Product files changed since `fab8a83d5` | none | `git diff --name-status fab8a83d5 HEAD` |
| Merge with integration tip `1736801ac` | clean | `git merge-tree --write-tree` returned tree `da14e0513` with no conflict |

## CI Cross-check

| Check | Claimed outcome | Claimed figure | Head | Source |
|---|---|---|---|---|
| PowerShell format (Invoke-Formatter) | pass | 0 findings | `7a2e16b34` | `final-static-powershell.2026-12-06T16-26.md` |
| PowerShell lint (PSScriptAnalyzer) | pass | 0 findings | `7a2e16b34` | `final-static-powershell.2026-12-06T16-26.md` |
| Pester tests and coverage | pass | 302 listed failures; 96.92% lines | `7a2e16b34` | `final-pester.2026-12-06T16-41.md` |
| Python format (Black) | pass | 0 | `7a2e16b34` | `final-static-python.2026-12-06T16-26.md` |
| Python lint (Ruff) | pass | 0 | `7a2e16b34` | `final-static-python.2026-12-06T16-26.md` |
| Python type (Pyright) | pass | 0 errors | `7a2e16b34` | `final-static-python.2026-12-06T16-26.md` |
| pytest and `quality-checks7 / Code Quality & Tests (3.13)` (Python total; `Enforce Python coverage thresholds` has no CI run under integration_only) | pass | 98.03% lines, 95.52% branches | `7a2e16b34` | `final-pytest.2026-12-06T16-44.md` |
| Shell format and lint (shfmt, ShellCheck) | pass | 0 | `7a2e16b34` | `final-static-shell.2026-12-06T16-26.md` |
| `shell-coverage / Shell Coverage (Bats + kcov)` (local selection; CI pending integration) | pass | 9 of 11, 2 listed residual nodes; setup script 15.0% lines, equal to base | `728c35291` | `bats-codex-web.2026-12-06T17-16.md` |
| Extension Jest jobs (local resources selection; CI pending integration) | pass | 627 of 633, 6 listed push-down nodes | `728c35291` | `jest-resources.2026-12-06T17-16.md` |
| `poshqc / PowerShell hook suites (Linux)` | pass | pending integration CI; Windows hook suites pass | `728c35291` | `local-qc.2026-12-06T17-18.md` |

## 8. Gaps and Exceptions

### Identified Gaps

None blocking. F1 (PA-1 of the prior review) is resolved by the cycle evidence.

### Pending-Integration Classification, cycle 1 additions (verified)

| Group | Node | Test file owner | Cause owner | Verdict |
|---|---|---|---|---|
| F bats | `test_codex_web_setup_source_safety.bats` :: `codex-web-setup.sh naming banner uses drm-copilot` | residual | harness renamed the banner (tool output plus D8) | Correct: asserts `drm-copilot setup:`; head has `drm-harness setup:` |
| F bats | `test_codex_web_setup_pypi_connectivity.bats` :: `codex-web-maintenance.sh naming banner uses drm-copilot` | residual | harness renamed the banner | Correct: asserts `drm-copilot \[maintenance\]`; head has `drm-harness [maintenance]` |
| G Jest | `push-down-ci-contract.test.ts` :: every brief copy names the CI data file after the refresh rule | push-down | harness renamed the token in all four `execution-environment/SKILL.md` copies | Correct: test line 286 asserts `.github/drm-copilot/ci-required-checks.json`; all four copies now name `.github/drm-harness/ci-required-checks.json` |
| G Jest | `push-down-integration-exposure.test.ts` :: S55 positive | push-down | harness renamed the bundled `.codex/config.toml` table | Correct: test line 29 looks up `[mcp_servers.drm-copilot]`; bundle line 3 is `[mcp_servers.drm-harness]` |
| G Jest | `extension.push-down-claude-customizations.test.ts` :: 4 cases | push-down | extension surface | Correct: the merge base already registers `drmHarnessExtension.pushDownClaudeCustomizations` (`repo-automation-command-registration-admin.ts` line 233), the test drives `drmCopilotExtension.pushDownClaudeCustomizations`, and this branch changes no file under `extensions/drm-harness/src`, `extensions/drm-harness/test`, or `package.json` |

Totals: 330 recorded nodes (20 pytest, 302 Pester, 2 bats, 6 Jest). No unrecorded failure exists in any suite the branch ran.

### Reviewer Decision RD-1: shell kcov figure below the line default

Decision: the 15.0% kcov line figure of `.github/codex/codex-web-setup.sh` (and the unexecuted `codex-web-maintenance.sh`) is not a blocking finding for this item. Recorded under autonomous mode as the recommended option; the decision is revertible by a later review that rules otherwise.

Reasoning:

1. No regression on changed lines: the figure is identical at the merge base and the head, and the changed executable lines (two banner `echo` statements per script) were not executed at either point. The no-regression requirement of the modified-file rule is met.
2. No new behavior: the change is a mapping-table token rewrite plus the D8 `shfmt -w` whitespace rewrite (approved exception of the prior review). The modified-file condition that new behavior is tested has no subject.
3. The modified-file threshold is read from the single gate run. The repository's shell coverage gate (`scripts/bash/shell_qc_lib.sh` roots `tools scripts .claude/lib/bash .claude/skills .codex`, unchanged on this branch) does not include `.github/codex/`, so the gate produces no figure for these files at the base or the head. The 15.0% figure comes from a cycle selection run.
4. Closing the gap requires new bats coverage of an installer script in `tests/shell/` (residual-owned under `rename-surfaces.json`) or a change to the shell-QC roots in `scripts/bash/`; neither is a rename of the harness surface, and the epic child scope does not cover either. Treating the gap as blocking would also force a full remediation path, because a light cycle cannot follow a light cycle.
5. The pre-existing condition, two production shell scripts outside the shell coverage population with 15.0% and 0% executed lines, is unrelated to the rename. It is reported as a code-review Warning with a recommendation to file a standalone issue.

### Reviewer Decision RD-2: stale top-level Pester coverage report

The feature-review stop hook reads `artifacts/pester/powershell-coverage.xml` as the repo-wide PowerShell figure (22.71%). That file predates the full run (write time 16:17:28Z; full-run window 16:26:29Z to 16:38:14Z per `run-scope.pester.json`), so the run-scope check classifies it as `full` and applies the repo-wide floor to a selection-run file. The PowerShell coverage-source row in the Coverage Evidence Checklist carries FAIL for that file as a figure source. The PowerShell coverage verdict rests on the full-run shard merge (96.92% lines, prior reviewer merge of `artifacts/pester/parallel/shard-*/powershell-coverage.xml`, written 16:26 to 16:38 UTC), which passes. No PowerShell file changed since that run. This is not a blocking finding of this item: the reviewer did not alter the report or any hook. Recommendation (unrelated tooling defect, standalone issue): the parallel Pester launcher should write the merged coverage report even when shards record test failures, or remove the earlier top-level report, so the stop hook does not read a selection-run file as a full-run figure.

### Approved Exceptions

- D8 `shfmt -w` rewrite of `.github/codex/*.sh` (prior review).
- RD-1 and RD-2 above.

### Removed/Skipped Tests

None removed. 20 pytest nodes deselected and 302 Pester, 2 bats, and 6 Jest failures accepted, each listed.

## 9. Summary of Changes

Cycle 1 adds feature-folder evidence only: `evidence/qa-gates/bats-codex-web.2026-12-06T17-16.md`, `evidence/qa-gates/jest-resources.2026-12-06T17-16.md`, `evidence/qa-gates/local-qc.2026-12-06T17-18.md`, `evidence/other/self-review-correction.2026-12-06T17-17.md`, `evidence/other/task-check.P0-T1.2026-12-06T17-18.md`, and the 2026-12-06T17-17 addendum of `evidence/other/pending-integration.2026-12-06T15-12.md`. Tier classification: `quality-tiers.yml` exists; no project added. Documentation surface check: `docs/documentation-estate/docs-profile.json` is absent; not applicable. Workflow green-run rule: no workflow path changes.

## 10. Compliance Verdict

### Overall Status: PASS

### Policy-by-Policy Summary

| Policy | Verdict |
|---|---|
| General code change | PASS |
| General unit test | PASS (RD-1 recorded) |
| PowerShell | PASS |
| Python | PASS |
| Shell | PASS |
| Evidence locations | PASS |
| File size | PASS |

### Recommendation

Proceed to the epic integration. Before the integration pull request, sync with the integration tip (merge is clean) and re-run the 20 deselected pytest nodes and the four group D Pester cases. File a standalone issue for the `.github/codex/` shell scripts being outside the shell coverage population.

## Appendix A: Test Inventory

- New in the branch: `tests/scripts/claude-hooks/mcp-tool-name-matchers.Tests.ps1` (47 tests). No test file changed in cycle 1.

## Appendix B: Toolchain Commands Reference

```text
# Run by this re-audit (check-only)
git diff --name-status fab8a83d5 HEAD
git diff --numstat 9610fdb31 HEAD -- <feature>/evidence/other/pending-integration.2026-12-06T15-12.md
git diff -w 9c174e78a545781ddd76a1835ca65cd977c701ab HEAD -- .github/codex/codex-web-setup.sh
git merge-tree --write-tree HEAD origin/epic/drm-harness-rename-integration
Import-ProductRenameData + Get-ProductRenameSurfaceMap over 11 cycle paths (SCRATCH script)
grep -c of the pre-rename banners over .github/codex/*.sh; grep of the asserted tokens in the three Jest files

# Recorded in cycle evidence
sh SCRATCH/issue-1252-cycle1-bats.sh (kcov + bats in WSL)
sh SCRATCH/issue-1252-cycle1-jest.sh (run-test-suite.sh jest-extension <55 paths>)
```
