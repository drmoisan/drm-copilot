# Policy Compliance Audit: drm-harness residual sweep and guard enforcement (#1257), re-audit after remediation cycle 1

---

**Audit Date:** 2026-12-09 (UTC)
**Code Under Test:** merge base `06332e613e1d90897fd2a067253747cfbc2a1348` of `epic/drm-harness-rename-integration` (equal to the fetched remote tip) to head `5f9e6b6ed370954ffbb2e2ebe3678f921972232e`; 197 changed paths, including this feature folder's records. The PR context names the same base and head.

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|----------|--------------|-------|-------------|-------------------|---------------------|-------------------|
| PowerShell | 8 production, 16 test files, 1 fixture | 34014 tests | ✅ 0 fail, 18 skipped, 4 disabled | 96.92% lines (51361/52993) | 97.05% lines (51432/52996) | 87.5% to 100% per changed file |
| TypeScript | 0 production, 1 test file | 7375 extension, 7392 root | ✅ 0 fail | 97.73% lines, 95.25% branches | 97.73% lines, 95.25% branches | N/A - no production file changed |
| Python | 0 production, 1 test file | 17147 passed | ✅ 0 fail, 6 skipped | 98.03% lines, 95.52% branches | 98.03% lines, 95.52% branches | N/A - no production file changed |
| Bash | 1 production, 2 bats files | 6 bats nodes (reviewer run) | ✅ 0 fail locally; CI job UNVERIFIED | N/A - no kcov run | N/A - no kcov run | N/A - no kcov run |
| JSON | 13 files outside .dev | none of its own | ✅ read by the passing suites | N/A (data files) | N/A (data files) | N/A (data files) |

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: evidence/baseline/gate-jest.2026-12-06T20-43.md
- TypeScript post-change coverage artifact: evidence/qa-gates/final-gate-cycle1.2026-12-09T02-42.md (local files coverage/lcov.info and extensions/drm-harness/coverage/lcov.info)
- PowerShell baseline coverage artifact: evidence/baseline/gate-pester.2026-12-06T20-38.md
- PowerShell post-change coverage artifact: evidence/qa-gates/final-gate-cycle1.2026-12-09T02-42.md (local file artifacts/pester/powershell-coverage.xml)
- Per-language comparison summary: section 1.2.1 of this audit

Evidence paths are relative to the feature folder. The reviewer copied the local reports before the concurrent suite re-run could replace them and read the figures from those copies; they match the committed evidence. The suites started at 3f10fea7a (Pester) and b196953a9 (the others); every later commit changes only this feature folder. The concurrent re-run is not used in this audit.

---

## Executive Summary

The five findings of the previous review that needed a code or data fix (CR-1 to CR-5) are closed, as is its Minor documentation finding. The reviewer re-ran the rename guard and the whole-tree dry run at the reviewed head: the guard passes with `full=true`, and the dry run reports 0 files, 0 occurrences, and 0 path renames with no failed issue lookup.

Two items are UNVERIFIED, not passed: the green run of the modified workflows (CR-6) and the shell-coverage job (CR-7). The epic coordinator deferred both to the integration pull request, as non-blocking for this child. It is a coordinator decision, not an owner decision. One criterion (S15, order of the marker commits) is PARTIAL and non-blocking.

**Policies evaluated:** general-code-change, general-unit-test, quality-tiers, powershell, python (test only), typescript (test only), ci-workflows, tonality, and the Bash tool checks.

**Temporary artifacts cleanup:** no temporary script is tracked on the branch. Reviewer probe files are in the session scratch directory.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| Independence, determinism | ✅ PASS | All suites pass in parallel runs; the new entry-script tests remove the global functions they load |
| Isolation | ✅ PASS | One behavior per new case; only `Start-DrmHarnessPromptSession` is mocked |
| Fast execution | ✅ PASS | Full Pester run 773 s, close to the earlier 785 s |
| Readability | ✅ PASS | Case names state input and outcome |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|------------|--------|----------|
| Baseline documented | ✅ PASS | evidence/baseline/gate-*.md |
| No regression | ✅ PASS | Repository-wide figures are equal or higher; the changed production files are not below their earlier figures |
| Changed files at or above 85% lines | ✅ PASS | Lowest is DrmHarnessPromptSupport.ps1 at 35/40 (87.5%) |
| Changed lines | ✅ PASS | One swept line, DrmHarnessPromptSupport.ps1 line 165, is uncovered; the file figure is unchanged, so this is not a regression |
| Positive, negative, edge, and error flows | ✅ PASS | Entry script: all values, no values, root only, empty venv path, empty root rejected. Count fix: case-variant keys, with a recorded fail-before run |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 96.92% lines -> Post-change: 97.05% lines. Change: +0.13%. New/changed-code coverage: 87.5% for the lowest changed file, 100% for Enter-DrmHarnessShell.ps1 (9/9, earlier 0/6) and ProductRename.Mapping.psm1 (199/199). Disposition: PASS. Evidence: evidence/baseline/gate-pester.2026-12-06T20-38.md, evidence/qa-gates/final-gate-cycle1.2026-12-09T02-42.md.
- TypeScript: Baseline: 97.73% lines, 95.25% branches -> Post-change: 97.73% lines, 95.25% branches. Change: +0.00%. No TypeScript production file changed; coverage is equal to the baseline. Disposition: PASS. Evidence: evidence/baseline/gate-jest.2026-12-06T20-43.md, evidence/qa-gates/final-gate-cycle1.2026-12-09T02-42.md.
- Python: Baseline: 98.03% lines, 95.52% branches -> Post-change: 98.03% lines, 95.52% branches. Change: +0.00%. No Python production file changed. Disposition: PASS. Evidence: evidence/baseline/gate-pytest.2026-12-06T20-42.md, artifacts/python/lcov.info (35429/36140 lines, 13124/13740 branches).
- Bash: no kcov run exists. Status: UNVERIFIED, pending integration CI (CR-7). `.devcontainer/post-create.sh` is outside the discovery roots and the kcov include pattern in scripts/bash/shell_qc_lib.sh, so a green shell-coverage job will not measure it either (CR-9 in the code review).

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|------------|--------|----------|
| Clear failures, Arrange-Act-Assert, intent | ✅ PASS | Exact-value parameter filters; sections marked; docstring on the pytest case |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|------------|--------|----------|
| No external dependency or temporary file | ✅ PASS | Fixture paths are never created or read |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|------------|--------|----------|
| Review before submission | ✅ PASS | This audit |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|------------|--------|----------|
| Objective and plan documented | ✅ PASS | spec.md, user-story.md, remediation-plan.2026-12-06T22-05.md; no open task in either plan |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| Simplicity, reuse, extensibility, separation | ✅ PASS | Cycle 1 made small local fixes; parameter names, types, and order of the entry script are unchanged |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| File size tiers | ✅ PASS | Largest changed covered file: ProductRename.Mapping.psm1, 586 lines. None reaches 700. config/file-size-baseline.json is unchanged |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| Names, help, comments | ✅ PASS | `.OUTPUTS` help updated; the retired-volume sentence in TROUBLESHOOTING.md is corrected |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|------------|--------|----------|
| Formatting, linting, type checking | ✅ PASS | evidence/qa-gates/remediation-gate.2026-12-09T02-18.md, on 5ecd53327; later commits change only this feature folder |
| Architecture boundaries | N/A | dependency-cruiser is not configured in this repository; not run and not counted as passed |
| Testing | ✅ PASS | evidence/qa-gates/final-gate-cycle1.2026-12-09T02-42.md: all four suites exit 0 |
| Contract checks | ✅ PASS | Harness generator and Codex variant checks: no drift |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|------------|--------|----------|
| Decisions and open items recorded | ✅ PASS | evidence/other/ decision records and pending-integration.2026-12-07T17-03.md |

---

## 3. Language-Specific Code Change Policy Compliance

| Language | Status | Evidence |
|------------|--------|----------|
| PowerShell | ✅ PASS | 0 format drift, 0 analyzer findings, leak scan 0 failures; strict mode and stop preference kept |
| Python | ✅ PASS | Test module only; Black, Ruff, and Pyright exit 0 |
| TypeScript | ✅ PASS | Test file only; Prettier, ESLint, and tsc exit 0 |
| Bash static checks | ✅ PASS | shfmt and shellcheck clean in the gate; the reviewer's shellcheck run also exits 0 |
| JSON | ✅ PASS | Markers follow the contract; one exclusion entry appended |
| GitHub Actions | UNVERIFIED | Names are consistent on read (file, `name:`, job id, `uses:`, `needs:`, CiRequiredGate.psm1). No run exists on this branch (CR-6) |

---

## 4. Language-Specific Unit Test Policy Compliance

| Language | Status | Evidence |
|------------|--------|----------|
| PowerShell | ✅ PASS | Pester 6 through the launcher; 34014 tests, 0 failures |
| Python | ✅ PASS | pytest through the launcher; 17147 passed, 0 failures |
| TypeScript | ✅ PASS | Jest through the launcher; 0 failures |
| Bash | UNVERIFIED | Pending integration CI (CR-7). The reviewer's local Linux run of the two changed bats files passed 6 of 6; it does not replace the CI job |

---

## 5. Test Coverage Detail

| Changed PowerShell production file | Covered/total lines | Uncovered lines |
|------|------|------|
| scripts/ci/CiRequiredGate.psm1 | 90/90 | none |
| scripts/ci/Wait-PinnedMcpServerVersion.ps1 | 51/55 | 265, 266, 267, 269 |
| scripts/dev-tools/DrmHarnessPromptSupport.ps1 | 35/40 | 28, 94, 156, 160, 165 |
| scripts/dev-tools/Enter-DrmHarnessShell.ps1 | 9/9 | none |
| scripts/dev-tools/HookProcessCost.psm1 | 176/177 | 95 |
| scripts/dev-tools/HostBootstrap.psm1 | 191/191 | none |
| scripts/dev-tools/HostBootstrapWorkspace.psm1 | 66/66 | none |
| scripts/product-rename/ProductRename.Mapping.psm1 | 199/199 | none |

---

## 6. Test Execution Metrics

| Suite | Result | Seconds |
|--------|-------|--------|
| Pester | 34014 tests, 0 failures, 18 skipped, 4 disabled | 773 |
| pytest | 17147 passed, 0 failures, 6 skipped | 187 |
| Jest extension | 7375 passed | 14 |
| Jest root | 7392 passed | 15 |

---

## 7. Code Quality Checks

| Check | Result | Status |
|-------|--------|--------|
| PowerShell format, analyzer, leak scan | 0 drift, 0 findings, 0 failures | ✅ |
| Black, Ruff, Pyright | 0 findings | ✅ |
| Prettier, ESLint, tsc (root and extension) | 0 findings | ✅ |
| shfmt, shellcheck on post-create.sh | 0 findings | ✅ |
| Rename guard (reviewer run at head) | PRODUCT_RENAME_GUARD_PASS, full=true | ✅ |
| Whole-tree dry run (reviewer run at head) | 0 files, 0 occurrences, 0 renames, 0 failed lookups | ✅ |

## CI Cross-check

`gh run list` returns no run for this branch. Outcomes below come from local evidence. The two CI-only checks of CR-6 and CR-7 have no local outcome and are recorded as UNVERIFIED instead of `pass` or `fail`.

| Check | Claimed outcome | Claimed figure | Head | Source |
|-------|-----------------|----------------|------|--------|
| poshqc format and analyze | pass | 0 findings | 5ecd53327 | remediation-gate.2026-12-09T02-18.md |
| poshqc tests | pass | 0 failures, 97.05% lines | 3f10fea7a | final-gate-cycle1.2026-12-09T02-42.md |
| quality-checks7 static checks | pass | 0 findings | 5ecd53327 | remediation-gate.2026-12-09T02-18.md |
| quality-checks7 / Code Quality & Tests (3.13) | pass | 98.03% lines, 95.52% branches (local) | b196953a9 | final-gate-cycle1.2026-12-09T02-42.md; artifacts/python/lcov.info |
| Enforce Python coverage thresholds | pass | 98.03% lines, 95.52% branches (local) | b196953a9 | artifacts/python/lcov.info |
| TypeScript static checks | pass | 0 findings | 5ecd53327 | remediation-gate.2026-12-09T02-18.md |
| Extension Jest suite (local equivalent) | pass | 97.73% lines, 95.25% branches | b196953a9 | final-gate-cycle1.2026-12-09T02-42.md |
| product-rename-guard | pass | full=true | 5f9e6b6ed | reviewer run |
| ci.yml with _drm-harness-extension-tests.yml (CR-6) | UNVERIFIED | no run | 5f9e6b6ed | pending integration CI |
| shell-coverage / Shell Coverage (Bats + kcov) (CR-7) | UNVERIFIED | no run | 5f9e6b6ed | pending integration CI |

---

## 8. Gaps and Exceptions

### Identified Gaps

- **CR-6, UNVERIFIED, non-blocking for the child:** no green run of the modified workflows exists. Without the deferral, the modified-workflow-needs-green-run rule makes this a blocking `awaiting_ci` finding.
- **CR-7, UNVERIFIED, non-blocking for the child:** no Bats + kcov CI result exists.
- **CR-8, S15 PARTIAL, non-blocking:** the guard markers were committed on 2026-12-06 after a dry run that still reported one file. The end state is correct. A later change cannot repair the commit order, so no remediation is requested; see the feature audit.
- **CR-9, pre-existing, non-blocking:** the shell-coverage job does not measure `.devcontainer/post-create.sh`.

### Coordinator Deferral of CR-6 and CR-7

The delegation relayed the deferral in evidence/other/coordinator-decision-cr6-cr7.2026-12-07T16-39.md. The reviewer found the matching entry (2026-12-07T16:37:26Z) in the epic checkpoint. The checkpoint's `integration_pr_required_runs` list also requires a green `ci.yml` run on the integration PR head, including the extension and shell-coverage jobs. The epic records `child_ci: integration_only`, under which CI-dependent child criteria are checked off after integration CI is green. The deferral is applied to these two findings only, and neither counts as passed.

### Approved Exceptions

None. The deferral above is a coordinator decision and not an owner approval.

### Removed/Skipped Tests

None removed. The skipped counts (18 Pester, 6 pytest) match the earlier final gates.

### Additional Policy Checks

- Process-reduction ledger: the only cycle 1 ledger change adds the `Later Landing: #1252` record to entry 0017, in its own commit 6d62ec653 with the `reduction: 0017` token. No new reduction is made. PASS.
- Exclusions: the PoshQC settings, pyproject.toml, push-down manifest, and file-size baseline are unchanged. The new `extensions/*/CHANGELOG.md` entry is a rename-tool exclusion. PASS.
- Documentation surface: `docs/documentation-estate/` is absent; the check does not apply.
- Evidence is append-only: no commit on the branch modifies or deletes an evidence file. A search found no user-profile or home-directory path in the feature folder. PASS.

---

## Evidence Location Compliance

The branch diff has no file under `artifacts/`. All evidence is in the feature folder's `evidence/` tree. PASS.

## Rejected Scope Narrowing

None detected. The delegation states a full review and limits the deferral to CR-6 and CR-7.

---

## 9. Summary of Changes

The branch applies the rename tool to the residual surface, enables full guard enforcement with two marker files, and fixes the findings of the first review.

## 10. Compliance Verdict

### Overall Status: ✅ COMPLIANT for the child scope, with two items UNVERIFIED

No blocking finding remains. CR-6 and CR-7 must be green on the integration pull request before it merges into main.

---

## Appendix A: Test Inventory

Tests added in cycle 1: five cases for Enter-DrmHarnessShell.ps1, one count case in ProductRename.Mapping.Tests.ps1, one exclusion row in ProductRename.Surface.Tests.ps1, and `test_post_create_profile_uses_resolved_workspace_directory`. PRC-LEDGER-CHAIN-HOLDS and PRC-LEDGER-SUBCHAIN-HOLDS pass in the full run.

## Appendix B: Toolchain Commands Reference

```bash
# Run by the reviewer
git diff --name-status -M 06332e613..HEAD
git log --diff-filter=MD --name-status 06332e613..HEAD -- '.dev/active/*/evidence'
pwsh -NoProfile -File scripts/product-rename/Invoke-ProductRenameGuard.ps1
pwsh -NoProfile -File scripts/product-rename/Invoke-ProductRename.ps1 -DryRun
bats tests/shell/test_codex_web_setup_source_safety.bats tests/shell/test_codex_web_setup_pypi_connectivity.bats
shellcheck -x .devcontainer/post-create.sh
git merge-tree --write-tree --name-only HEAD origin/main
gh run list --branch feature/drm-harness-residual-sweep-and-guard-enforcement-1257

# Read from evidence, not re-run by the reviewer
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest
```
