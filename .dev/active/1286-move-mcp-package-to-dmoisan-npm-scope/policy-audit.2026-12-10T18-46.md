# Policy Compliance Audit: move the MCP package to the @dmoisan npm scope (#1286), re-audit after light remediation cycle 1

---

**Audit Date:** 2026-12-10 (UTC)
**Code Under Test:** merge base `aeaae31df95f9bc2d728f4801a7fda9184dbe2b1` (`git merge-base origin/main HEAD` after `git fetch origin`) to head `3de12e9bcb7cbd71013b9d3354f4b741006cb9b4` (PR #1297). The cycle delta since the prior review head `c5324504e` is two commits: `6ba7e2195` (the first review's artifacts and AC edits) and `3de12e9bc` (runbook fixes, task checks, consistency evidence, AC check-offs). The PR context artifacts were generated at `c5324504e`; the delta adds only Markdown under `.dev/` and `docs/`, so the prior review's code, test, and coverage conclusions carry forward and the delta was reviewed from `git diff c5324504e..HEAD`.

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|----------|--------------|-------|-------------|-------------------|---------------------|-------------------|
| PowerShell | 4 production, 6 test files (1 new) | 34041 tests | ✅ 0 fail, 18 skipped | 97.05% lines (51431/52996) | 97.05% lines (51453/53018) | 100% for ProductRename.Mapping.psm1 (221/221) |
| TypeScript | 3 production, 1 test file | 7375 extension, 7392 root | ✅ 0 fail | 97.73% lines, 95.25% branches | 97.73% lines, 95.25% branches | 96.5% to 100% lines per changed file |
| Python | 0 production, 1 test file | 17147 passed | ✅ 0 fail, 6 skipped | 98.03% lines, 95.52% branches | 98.03% lines, 95.52% branches | N/A - no production file changed |
| Bash | 0 files | none | N/A | N/A - no Bash file in the branch diff | N/A - no Bash file in the branch diff | N/A - no Bash file in the branch diff |
| C# | 0 files | none | N/A | N/A - no C# file in the branch diff | N/A - no C# file in the branch diff | N/A - no C# file in the branch diff |

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: evidence/baseline/jest-extension-baseline.2026-12-10T16-29.md
- TypeScript post-change coverage artifact: evidence/qa-gates/final-jest-extension.2026-12-10T17-53.md and evidence/qa-gates/review-jest-root.2026-12-10T18-17.md (local file coverage/lcov.info)
- PowerShell baseline coverage artifact: evidence/baseline/pester-baseline.2026-12-10T16-23.md
- PowerShell post-change coverage artifact: evidence/qa-gates/final-pester.2026-12-10T17-47.md (local file artifacts/pester/powershell-coverage.xml)
- Python baseline coverage artifact: evidence/baseline/pytest-baseline.2026-12-10T16-27.md
- Python post-change coverage artifact: evidence/qa-gates/final-pytest.2026-12-10T17-50.md (local file artifacts/python/lcov.info)
- Per-language comparison summary: section 1.2.1 of this audit

Evidence paths are relative to the feature folder. Freshness: `git diff --name-only c5324504e..HEAD` lists only Markdown files (two runbooks, spec.md, user-story.md, review artifacts, evidence records). No PowerShell, TypeScript, or Python file changed in the cycle, so the final-gate figures recorded at `c5324504e` describe the production and test code at `3de12e9bc`.

---

## Executive Summary

The three blocking findings of the first review (R1 to R3) are resolved at `3de12e9bc`. The cycle also applied the optional `<pack>` legend entry and the rename Stage 5 precondition correction and removed the obsolete alternative from the ordered step 4 `Check`. The reviewer re-read both runbooks end to end in the `Start here` order and found no contradiction with the table or between steps, no completed or obsolete state presented as pending, and no undefined term. The `Start here` sections remain identical. No blocking finding remains.

CI at the head is green for the product rename guard, documentation validation, the npm audit gates, the extension and root TypeScript jobs, and the three modified workflows (pull_request runs 48619473107, 48619473539, 48619473102, all success). The PowerShell QC shards, Linux hook suites, Python jobs, and shell coverage were still running at review time; AC-16 stays pending-CI.

**Policies evaluated:** general-code-change, general-unit-test, quality-tiers, powershell, python (test only), typescript, ci-workflows, tonality, owner directives.

**Temporary artifacts cleanup:** no temporary script is tracked on the branch. The reviewer wrote only the review artifacts and its owner-directive decision files.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| Independence, determinism | ✅ PASS | Unchanged in the cycle; prior review evidence stands |
| Isolation | ✅ PASS | Unchanged in the cycle |
| Fast execution | ✅ PASS | OwnerRunbookStartHere.Tests.ps1: 12 tests passed in the cycle selection run (task-check.P0-T3) |
| Readability | ✅ PASS | Unchanged in the cycle |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|------------|--------|----------|
| Baseline documented | ✅ PASS | evidence/baseline/ holds static, Pester, pytest, and Jest baselines |
| No regression | ✅ PASS | Repository-wide figures equal the baseline; the cycle changed no code file |
| Changed files at or above 85% lines | ✅ PASS | Lowest changed production file: Invoke-FullRelease.ps1 at 91.35% (unchanged from the baseline) |
| Changed lines | ✅ PASS | ProductRename.Mapping.psm1 0 uncovered lines; no code line changed in the cycle |
| Positive, negative, edge, and error flows | ✅ PASS | Prior review evidence stands; the cycle added no behavior |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.05% lines -> Post-change: 97.05% lines. Change: +0.00%. New/changed-code coverage: 100% for ProductRename.Mapping.psm1 (221/221). Disposition: PASS. Evidence: evidence/baseline/pester-baseline.2026-12-10T16-23.md, evidence/qa-gates/final-pester.2026-12-10T17-47.md; no PowerShell file changed since c5324504e.
- TypeScript: Baseline: 97.73% lines, 95.25% branches -> Post-change: 97.73% lines, 95.25% branches. Change: +0.00%. New/changed-code coverage: 100% lines for legacy-name-mapping.ts and integration-legacy-names.ts, 96.5% lines for migrate-development-docs-cli.ts. Disposition: PASS. Evidence: evidence/baseline/jest-extension-baseline.2026-12-10T16-29.md, evidence/qa-gates/final-jest-extension.2026-12-10T17-53.md, evidence/qa-gates/review-jest-root.2026-12-10T18-17.md; CI extension and root TypeScript jobs pass at 3de12e9bc.
- Python: Baseline: 98.03% lines, 95.52% branches -> Post-change: 98.03% lines, 95.52% branches. Change: +0.00%. No Python production file changed. Disposition: PASS. Evidence: evidence/baseline/pytest-baseline.2026-12-10T16-27.md, evidence/qa-gates/final-pytest.2026-12-10T17-50.md, CI step `Enforce Python coverage thresholds` success at c5324504e (run 48611890098); no Python file changed since.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|------------|--------|----------|
| Clear failures, Arrange-Act-Assert, intent | ✅ PASS | Unchanged in the cycle |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|------------|--------|----------|
| No external dependency or temporary file | ✅ PASS | Unchanged in the cycle |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|------------|--------|----------|
| Review before submission | ✅ PASS | This re-audit |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|------------|--------|----------|
| Objective and plan documented | ✅ PASS | spec.md, user-story.md, plan, and remediation-inputs.2026-12-10T18-20.md with three light tasks, all checked |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| Simplicity, reuse, extensibility, separation | ✅ PASS | The cycle edits six Markdown lines; no design change |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| File size tiers | ✅ PASS | The cycle changed no covered file; the largest changed covered file on the branch stays ProductRename.Mapping.psm1 at 624 logical lines. config/file-size-baseline.json is not in the diff |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| Names, help, comments | ✅ PASS | Unchanged in the cycle |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|------------|--------|----------|
| Formatting, linting, type checking | ✅ PASS | No code file changed in the cycle; Markdown has no formatter or linter in the toolchain (task-check.P0-T3) |
| Architecture boundaries | N/A | No architecture-boundary tool is configured for these paths |
| Testing | ✅ PASS | Cycle selection run: 266 passed, 0 failed (OwnerRunbookStartHere and four product-rename suites), task-check.P0-T3.2026-12-10T18-40.md |
| Contract checks | ✅ PASS | Product rename guard exit 0 (executor run) and CI `product-rename-guard / Product Rename Guard` pass at 3de12e9bc |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|------------|--------|----------|
| Decisions and open items recorded | ✅ PASS | runbook-consistency.2026-12-10T18-40.md lists each fix and the row-by-row reading |

---

## 3. Language-Specific Code Change Policy Compliance

| Language | Status | Evidence |
|------------|--------|----------|
| PowerShell | ✅ PASS | Unchanged in the cycle; prior review evidence stands |
| Python | ✅ PASS | Unchanged in the cycle |
| TypeScript | ✅ PASS | Unchanged in the cycle |
| JSON | ✅ PASS | Unchanged in the cycle |
| GitHub Actions | ✅ PASS | Three modified workflows each have a green pull_request run at 3de12e9bc |
| Markdown runbooks | ✅ PASS | R1 to R3 resolved; reviewer end-to-end reading found no contradiction (section 8) |

---

## 4. Language-Specific Unit Test Policy Compliance

| Language | Status | Evidence |
|------------|--------|----------|
| PowerShell | ✅ PASS | Final gate 34041 tests, 0 failures; cycle selection 266 tests, 0 failures |
| Python | ✅ PASS | Final gate 17147 passed, 0 failures |
| TypeScript | ✅ PASS | 7375 extension and 7392 root tests, 0 failures; CI pass at 3de12e9bc |

---

## 5. Test Coverage Detail

| Changed PowerShell production file | Covered/total lines | Baseline |
|------|------|------|
| scripts/product-rename/ProductRename.Mapping.psm1 | 221/221 (100%) | 199/199 (100%) |
| scripts/ci/Wait-PinnedMcpServerVersion.ps1 | 51/55 (92.73%) | 51/55 (92.73%) |
| scripts/dev-tools/Invoke-FullRelease.ps1 | 95/104 (91.35%) | 95/104 (91.35%) |
| scripts/dev-tools/Invoke-ReleaseVerification.ps1 | 32/32 (100%) | 32/32 (100%) |

None of these files changed in the cycle.

---

## 6. Test Execution Metrics

| Suite | Result | Seconds |
|--------|-------|--------|
| Pester (final gate, c5324504e tree) | 34041 tests, 0 failures, 18 skipped | 732 |
| pytest (final gate) | 17147 passed, 0 failures, 6 skipped | 158 |
| Jest extension (final gate) | 7375 passed | 13 |
| Jest root (first review run) | 7392 passed | 18 |
| Pester selection (cycle task check) | 266 passed, 0 failed | not recorded in the evidence |

---

## 7. Code Quality Checks

| Check | Result | Status |
|-------|--------|--------|
| Start here identity (reviewer extraction of the `## Start here` section of both runbooks, byte comparison) | identical, 22 lines | ✅ |
| AC-17 and AC-19 zero-match searches (reviewer spot run of six strings over both runbooks, plus the executor's twelve) | 0 hits | ✅ |
| Obsolete fallback text "manual first publish" (reviewer search over both runbooks) | 0 hits | ✅ |
| Product rename guard | executor exit 0; CI pass at 3de12e9bc | ✅ |
| Documentation Validation | CI pass at 3de12e9bc | ✅ |

The reviewer's own local guard invocation was refused by a command-text hook (false match on the combined PowerShell command line); the CI result at the head is used instead.

## CI Cross-check

The PR is open and CI ran concurrently with this review. Outcomes come from local evidence; the source column names the CI result read with `gh pr checks 1297` and `gh run list --commit 3de12e9bc` at about 18:46 UTC.

| Check | Claimed outcome | Claimed figure | Head | Source |
|-------|-----------------|----------------|------|--------|
| poshqc / PowerShell QC shards 1 to 6 | pass | 34041 tests, 0 failures, 97.05% lines | 3de12e9bc | final-pester.2026-12-10T17-47.md (no PowerShell change since); CI pending at review time |
| quality-checks7 / Python jobs | pass | 98.03% lines, 95.52% branches | 3de12e9bc | final-pytest.2026-12-10T17-50.md; CI pending at review time |
| Enforce Python coverage thresholds | pass | 98.03% lines, 95.52% branches (local) | c5324504e | CI step success in run 48611890098; no Python change since |
| drm-harness-extension-tests (ubuntu and windows) | pass | 7375 tests, 97.73% lines, 95.25% branches | 3de12e9bc | final-jest-extension.2026-12-10T17-53.md; CI pass |
| root-typescript-tests (ubuntu and windows) | pass | 7392 tests | 3de12e9bc | review-jest-root.2026-12-10T18-17.md; CI pass |
| product-rename-guard / Product Rename Guard | pass | exit 0 | 3de12e9bc | task-check.P0-T3.2026-12-10T18-40.md; CI pass |
| docs-validation / Documentation Validation | pass | success | 3de12e9bc | CI pass |
| NPM Audit Gate / npm audit (packages/mcp-server) | pass | exit 0 | 3de12e9bc | CI pass |
| Publish MCP Server to npm (pull_request run) | pass | success | 3de12e9bc | run 48619473107, success |
| Publish Extension to VS Code Marketplace (pull_request run) | pass | success | 3de12e9bc | run 48619473539, success |
| Verify Published Releases (pull_request run) | pass | success | 3de12e9bc | run 48619473102, success |

---

## 8. Gaps and Exceptions

### Identified Gaps

- R1 (CR-1) resolved: release `### Owner step 3` item 6 now reads "The agent starts step 5 only after you have also reported step 4 done." This agrees with `Start here` row 4, `Order and timing`, and owner step 4 item 6.
- R2 (CR-2) resolved: ordered step 4 `Fallback` states the policy is created in step 4 and that a manual upload follows only an authorization failure of the step 6 extension publish job; this matches `### Owner step 4`. The ordered step 4 `Check` no longer offers the superseded manual-publish alternative.
- R3 (CR-3) resolved: owner step 2 item 6 states that `--tag bootstrap` adds the `bootstrap` label and that npm also set `latest` to the placeholder, agreeing with item 7, the status paragraph, ordered step 2, and H5.
- No new blocking gap. Non-blocking observations are listed in the code review.
- Pending CI (not a finding): AC-16 and the matching user-story criterion close when the PowerShell QC test shards pass at the final head.

### Modified Workflow Green Run

`.github/workflows/publish-mcp-npm.yml`, `verify-published-releases.yml`, and `publish-extension.yml` changed on the branch. Each has a pull_request run with conclusion `success` whose head SHA is the reviewed head `3de12e9bcb7cbd71013b9d3354f4b741006cb9b4` (runs 48619473107, 48619473102, 48619473539). The orchestrator's S9 CI green gate remains responsible for the final head.

### Approved Exceptions

None.

### Removed/Skipped Tests

None removed in the cycle.

### Additional Policy Checks

- Light-path conformity: the cycle changed only the two runbooks (both in the branch diff), the AC source files, and evidence records; no spec criterion text, public interface, validator contract, hook decision, or production logic changed. The two rename runbook edits were the optional items of the prior non-remediation notes, applied with a repeated end-to-end reading as those notes required. PASS.
- Coverage exclusions: none changed. PASS.
- File-size baseline: not in the diff. PASS.
- Tier classification: unchanged from the prior review. PASS.
- Documentation surface: `docs/documentation-estate/docs-profile.json` is absent on the head; the check does not apply.
- Process-reduction ledger: the cycle reduces no evidence, gate, or review process. PASS.
- Evidence is append-only: the cycle added `runbook-consistency.2026-12-10T18-40.md` and three task-check files and modified no existing evidence file. PASS.
- Owner directive OD-1 (scope_narrowing): the cycle publishes, tags, deprecates, and renames nothing; the pull_request publish runs are verification runs. PASS.

---

## Evidence Location Compliance

`git diff --name-only aeaae31df..HEAD` lists no file under `artifacts/baselines/`, `artifacts/qa/`, `artifacts/evidence/`, or `artifacts/coverage/`. All cycle evidence is under the feature folder's `evidence/` tree. PASS.

## Rejected Scope Narrowing

None detected. The delegation directs evaluation of the cycle delta plus the prior review's conclusions; the reviewer kept the full branch diff against `origin/main` as the audit scope and carried forward prior evidence only for files that the cycle did not change.

## Owner Directive Decisions

- OD-1 (scope_narrowing): honored; the review publishes, tags, deprecates, and renames nothing.
- OD-2 to OD-5 (unclassified): refused, because the class accepts only refused. Their content is graded only where the spec states it as acceptance criteria (AC-15 to AC-22).
- Decision files: artifacts/orchestration/owner-directive-decisions/aa82a085e8f61d84c/OD-1.md to OD-5.md in the item worktree.

---

## 9. Summary of Changes

The cycle corrects three release-runbook sentences (R1 to R3), removes the superseded alternative from the ordered step 4 check, defines `<pack>` in the rename runbook legend, aligns the rename Stage 5 precondition with stage order, records the repeated consistency reading, and checks off AC-17, AC-22, and the matching user-story criteria.

## 10. Compliance Verdict

### Overall Status: ✅ COMPLIANT

No blocking finding remains. AC-16 is pending CI on the PowerShell QC shards at the final head.

---

## Appendix A: Test Inventory

No test was added or changed in the cycle. The branch's test inventory is unchanged from the prior review: `tests/scripts/docs/OwnerRunbookStartHere.Tests.ps1` (12 tests) added; the scope-move and M7 cases in `ProductRename.Mapping.Tests.ps1`; name updates in seven other test files.

## Appendix B: Toolchain Commands Reference

```bash
# Run by the reviewer
git fetch origin
git merge-base origin/main HEAD
git diff c5324504e..HEAD
gh pr checks 1297 --repo drmoisan/drm-copilot
gh run list --repo drmoisan/drm-copilot --commit 3de12e9bcb7cbd71013b9d3354f4b741006cb9b4
# Start here extraction with awk over both runbooks, then cmp

# Read from evidence, not re-run by the reviewer
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/docs/OwnerRunbookStartHere.Tests.ps1 (and four product-rename suites)
pwsh -NoProfile -File scripts/product-rename/Invoke-ProductRenameGuard.ps1
```
