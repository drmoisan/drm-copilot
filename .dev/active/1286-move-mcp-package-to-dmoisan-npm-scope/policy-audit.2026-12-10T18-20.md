# Policy Compliance Audit: move the MCP package to the @dmoisan npm scope (#1286)

---

**Audit Date:** 2026-12-10 (UTC)
**Code Under Test:** merge base `aeaae31df95f9bc2d728f4801a7fda9184dbe2b1` (`git merge-base origin/main HEAD` after `git fetch origin`) to head `c5324504eedd62c35589d899dd492f4b4667ece0` (PR #1297); 67 changed paths, including this feature folder's records. The PR context summary (generated 2026-12-10 18:02:41 UTC) names the same base and head. The delegation named merge base `333a59903`; `origin/main` advanced to `aeaae31df` (pull request #1295, eight files under `.dev/potential/promoted/`), which the head already contains through its sync merge.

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

Evidence paths are relative to the feature folder. The root `coverage/lcov.info` was absent at the start of the review; the reviewer ran the root Jest suite once through the launcher (18 seconds) and recorded it in `evidence/qa-gates/review-jest-root.2026-12-10T18-17.md`. The reviewer also ran a Pester selection (three files, 207 tests) through the launcher; it rewrote `artifacts/pester/`, so the reviewer copied the executor's reports before the run and restored them after it.

---

## Executive Summary

The repository rename of the package reference is complete and verified: no live file names `@danmoisan/drm-harness-mcp`, the product rename mapping declares the scope move under the new rule M7, the guard and the generator check exit 0 at the head, and the toolchains and coverage meet every threshold. CI at the head is green for the product rename guard, the npm audit gates, the Python jobs including `Enforce Python coverage thresholds`, the extension and root TypeScript jobs, shell coverage, and the three modified workflows; the six PowerShell QC test shards and the Linux hook suites were still running when this audit was written.

The end-to-end reading of both runbooks required by AC-22 found three instruction conflicts in the release runbook (CR-1 to CR-3 in the code review). Each contradicts the `Start here` sequence table or another step of the same runbook. They are small text corrections in one file and are routed to a light remediation cycle.

**Policies evaluated:** general-code-change, general-unit-test, quality-tiers, powershell, python (test only), typescript, ci-workflows, tonality, owner directives.

**Temporary artifacts cleanup:** no temporary script is tracked on the branch. Reviewer launcher scripts are in the session scratch directory.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| Independence, determinism | ✅ PASS | The new suite reads two tracked files and uses in-memory strings; it passed in the parallel full run and in the reviewer's selection run |
| Isolation | ✅ PASS | Each scope-move case targets one M7 or M2 condition; the Start here helpers are tested separately from the repository cases |
| Fast execution | ✅ PASS | OwnerRunbookStartHere.Tests.ps1: 12 tests in 0.65 s |
| Readability | ✅ PASS | Case names state the condition and the expected outcome |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|------------|--------|----------|
| Baseline documented | ✅ PASS | evidence/baseline/ holds static, Pester, pytest, and Jest baselines |
| No regression | ✅ PASS | Repository-wide figures are equal to the baseline in all three languages; no changed file dropped |
| Changed files at or above 85% lines | ✅ PASS | Lowest changed production file: Invoke-FullRelease.ps1 at 91.35% (unchanged from the baseline) |
| Changed lines | ✅ PASS | ProductRename.Mapping.psm1 0 uncovered lines; the other changed lines are literal edits on covered lines |
| Positive, negative, edge, and error flows | ✅ PASS | M7: not an array, not an object, absent or non-string key, invalid prefix, duplicate from, from equal to to; M2: undeclared `@dmoisan/` target fails, declared move passes, mapping without scope_moves loads as before |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.05% lines -> Post-change: 97.05% lines. Change: +0.00%. New/changed-code coverage: 100% for ProductRename.Mapping.psm1 (221/221, every M7 and scope-move line covered). Disposition: PASS. Evidence: evidence/baseline/pester-baseline.2026-12-10T16-23.md, evidence/qa-gates/final-pester.2026-12-10T17-47.md.
- TypeScript: Baseline: 97.73% lines, 95.25% branches -> Post-change: 97.73% lines, 95.25% branches. Change: +0.00%. New/changed-code coverage: 100% lines for legacy-name-mapping.ts and integration-legacy-names.ts, 96.5% lines for migrate-development-docs-cli.ts; branches 94.11% to 98.36%. Disposition: PASS. Evidence: evidence/baseline/jest-extension-baseline.2026-12-10T16-29.md, evidence/qa-gates/final-jest-extension.2026-12-10T17-53.md, evidence/qa-gates/review-jest-root.2026-12-10T18-17.md.
- Python: Baseline: 98.03% lines, 95.52% branches -> Post-change: 98.03% lines, 95.52% branches. Change: +0.00%. No Python production file changed. Disposition: PASS. Evidence: evidence/baseline/pytest-baseline.2026-12-10T16-27.md, evidence/qa-gates/final-pytest.2026-12-10T17-50.md, CI step `Enforce Python coverage thresholds` success at head c5324504e.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|------------|--------|----------|
| Clear failures, Arrange-Act-Assert, intent | ✅ PASS | The identity case reports the first differing line; `-Because` texts name the file and the rule |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|------------|--------|----------|
| No external dependency or temporary file | ✅ PASS | The release runbook path resolver takes an injected existence check; the repository cases only read tracked files |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|------------|--------|----------|
| Review before submission | ✅ PASS | This audit |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|------------|--------|----------|
| Objective and plan documented | ✅ PASS | spec.md (v0.3), user-story.md, plan.2026-12-10T10-02.md, two research records |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| Simplicity, reuse, extensibility, separation | ✅ PASS | The scope move is one compact helper and a four-line M2 adjustment; a mapping without scope_moves validates as before |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| File size tiers | ✅ PASS | Largest changed covered file: ProductRename.Mapping.psm1 at 624 logical lines (Get-Content count). None reaches 700. config/file-size-baseline.json is unchanged |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| Names, help, comments | ✅ PASS | Module description and `.DESCRIPTION` name M7 and the new rule order; `.OUTPUTS` names ScopeMoves |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|------------|--------|----------|
| Formatting, linting, type checking | ✅ PASS | evidence/qa-gates/final-static-powershell, final-static-python, final-static-typescript (2026-12-10T17-34): all exit 0, 0 findings |
| Architecture boundaries | N/A | No architecture-boundary tool is configured for these paths; not run and not counted as passed |
| Testing | ✅ PASS | Final Pester, pytest, and Jest gates exit 0 with 0 failures |
| Contract checks | ✅ PASS | Harness generator `-Check`: no drift (executor gate and reviewer run at head); push-down contract tests pass |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|------------|--------|----------|
| Decisions and open items recorded | ✅ PASS | Decisions D-1286-5 to D-1286-10 in spec.md; evidence/qa-gates/self-review.2026-12-10T17-58.md |

---

## 3. Language-Specific Code Change Policy Compliance

| Language | Status | Evidence |
|------------|--------|----------|
| PowerShell | ✅ PASS | 0 format drift, 0 analyzer findings, leak scan 0 failures; strict comparison operators (`-cnotcontains`, `-cnotmatch`, `-ceq`) and ordinal comparison used |
| Python | ✅ PASS | One literal in a test module; Black, Ruff, Pyright exit 0 |
| TypeScript | ✅ PASS | Literal edits only; Prettier, ESLint, tsc exit 0 |
| JSON | ✅ PASS | rename-mapping.json, mcp-servers.json, package.json, package-lock.json name fields; generated files changed only through the generator |
| GitHub Actions | ✅ PASS | Three workflows changed (literal package names); each has a green pull_request run at head c5324504e |
| Markdown runbooks | ❌ FAIL | Three instruction conflicts in the release runbook (CR-1 to CR-3); see section 8 |

---

## 4. Language-Specific Unit Test Policy Compliance

| Language | Status | Evidence |
|------------|--------|----------|
| PowerShell | ✅ PASS | Pester through the launcher; 34041 tests, 0 failures; reviewer selection run 207 tests, 0 failures |
| Python | ✅ PASS | pytest through the launcher; 17147 passed, 0 failures |
| TypeScript | ✅ PASS | Jest through the launcher; 7375 extension and 7392 root tests, 0 failures |

---

## 5. Test Coverage Detail

| Changed PowerShell production file | Covered/total lines | Baseline |
|------|------|------|
| scripts/product-rename/ProductRename.Mapping.psm1 | 221/221 (100%) | 199/199 (100%) |
| scripts/ci/Wait-PinnedMcpServerVersion.ps1 | 51/55 (92.73%) | 51/55 (92.73%) |
| scripts/dev-tools/Invoke-FullRelease.ps1 | 95/104 (91.35%) | 95/104 (91.35%) |
| scripts/dev-tools/Invoke-ReleaseVerification.ps1 | 32/32 (100%) | 32/32 (100%) |

The reviewer's selection run confirmed ProductRename.Mapping.psm1 at 221 of 221 lines (0 missed) at the head before the executor's reports were restored.

---

## 6. Test Execution Metrics

| Suite | Result | Seconds |
|--------|-------|--------|
| Pester (final gate) | 34041 tests, 0 failures, 18 skipped | 732 |
| pytest (final gate) | 17147 passed, 0 failures, 6 skipped | 158 |
| Jest extension (final gate) | 7375 passed | 13 |
| Jest root (reviewer run) | 7392 passed | 18 |
| Pester selection (reviewer run) | 207 tests, 0 failures | 137 |

---

## 7. Code Quality Checks

| Check | Result | Status |
|-------|--------|--------|
| PowerShell format, analyzer, leak scan | 0 drift, 0 findings, 0 failures | ✅ |
| Black, Ruff, Pyright | 0 findings | ✅ |
| Prettier, ESLint, tsc | 0 findings | ✅ |
| Product rename guard (reviewer run at head) | exit 0 | ✅ |
| Harness generator -Check (reviewer run at head) | exit 0 | ✅ |
| Start here identity (reviewer diff of lines 3 to 23 of both runbooks) | identical | ✅ |
| AC-17 and AC-19 zero-match searches (reviewer run) | 0 hits for all 14 strings in both runbooks | ✅ |

## CI Cross-check

The PR is open and CI ran concurrently with this review. Outcomes in the second column come from local evidence; the source column also names the CI result read with `gh pr checks 1297` at about 18:20 UTC.

| Check | Claimed outcome | Claimed figure | Head | Source |
|-------|-----------------|----------------|------|--------|
| poshqc / PowerShell QC static | pass | 0 findings | c5324504e | final-static-powershell.2026-12-10T17-34.md; CI pass |
| poshqc / PowerShell QC shards 1 to 6 | pass | 34041 tests, 0 failures, 97.05% lines | c5324504e | final-pester.2026-12-10T17-47.md; CI pending at review time |
| quality-checks7 / Python 3.13 static | pass | 0 findings | c5324504e | final-static-python.2026-12-10T17-34.md; CI pass |
| quality-checks7 / Code Quality & Tests (3.13) | pass | 98.03% lines, 95.52% branches | c5324504e | final-pytest.2026-12-10T17-50.md; CI pass |
| Enforce Python coverage thresholds | pass | 98.03% lines, 95.52% branches (local) | c5324504e | CI step success in run 48611890098 |
| drm-harness-extension-tests (ubuntu and windows) | pass | 7375 tests, 97.73% lines, 95.25% branches | c5324504e | final-jest-extension.2026-12-10T17-53.md; CI pass |
| root-typescript-tests (ubuntu and windows) | pass | 7392 tests | c5324504e | review-jest-root.2026-12-10T18-17.md; CI pass |
| product-rename-guard / Product Rename Guard | pass | exit 0 | c5324504e | reviewer run; CI pass |
| NPM Audit Gate / npm audit (packages/mcp-server) | pass | exit 0 | c5324504e | CI pass |
| Publish MCP Server to npm (pull_request run) | pass | publish steps skipped on pull_request | c5324504e | run 48611889549, success |
| Publish Extension to VS Code Marketplace (pull_request run) | pass | success | c5324504e | run 48611889996, success |
| Verify Published Releases (pull_request run) | pass | success | c5324504e | run 48611890173, success |

---

## 8. Gaps and Exceptions

### Identified Gaps

- **CR-1, blocking, AC-22:** release runbook `### Owner step 3` item 6 says the agent starts step 5 once step 3 is reported, while `## Start here` row 4 starts when row 3 (steps 3 and 4) is complete, and `Order and timing` says steps 3 and 4 come before step 5.
- **CR-2, blocking, AC-22:** release runbook ordered step 4 `Fallback` says the owner creates the policy after the manual first publish, while `### Owner step 4` creates the policy first (items 3 to 5) and uploads manually only when the publish job fails.
- **CR-3, blocking, AC-22:** release runbook `### Owner step 2` item 6 says `--tag bootstrap` keeps the version from being offered as the normal version, which contradicts the status paragraph, ordered step 2, item 7, and H5: `latest` points to the placeholder.
- **Pending CI (not a finding):** the PowerShell QC test shards and the Linux hook suites were still running. AC-16 requires the Start here test to pass in CI; it stays pending-CI until those jobs end.

### Modified Workflow Green Run

`.github/workflows/publish-mcp-npm.yml`, `verify-published-releases.yml`, and `publish-extension.yml` changed. Each has a pull_request run with conclusion `success` whose head SHA equals the reviewed head `c5324504eedd62c35589d899dd492f4b4667ece0` (runs 48611889549, 48611890173, 48611889996). The rule is satisfied under condition (a). In the npm run, the publish, version check, and registry-verification steps were skipped, as designed for pull_request events. The orchestrator's S9 CI green gate remains responsible for `ci_gate.conclusion == "success"` with `ci_gate.head_sha` equal to the final PR head before DONE.

### Approved Exceptions

None.

### Removed/Skipped Tests

None removed. The skipped counts (18 Pester, 6 pytest) match the baselines.

### Additional Policy Checks

- Coverage exclusions: no `exclude`, `omit`, `coveragePathIgnorePatterns`, or kcov exclusion entry changed; `.push-down-manifest.json` is not in the diff. PASS.
- File-size baseline: `config/file-size-baseline.json` is not in the diff. PASS.
- Tier classification: `quality-tiers.yml` exists on the base. The branch adds no project; the new test folder `tests/scripts/docs/` is a test path under the existing `tests/scripts` scan folder. PASS.
- Documentation surface: `docs/documentation-estate/docs-profile.json` is absent on the head; the check does not apply.
- Process-reduction ledger: the branch reduces no evidence, plan task, gate, or review process. PASS.
- Owner directive OD-1 (scope_narrowing, publish nothing): the branch publishes, tags, deprecates, and renames nothing. `git ls-remote --tags origin` lists no tag on a branch commit (scope-verification.2026-12-10T17-55.md), and the publish steps of the pull_request runs were skipped. PASS.
- Evidence is append-only: no branch commit modifies or deletes an evidence file. PASS.

---

## Evidence Location Compliance

The branch diff has no file under `artifacts/baselines/`, `artifacts/qa/`, `artifacts/evidence/`, or `artifacts/coverage/`. All evidence is in the feature folder's `evidence/` tree. The reviewer's own evidence file is `evidence/qa-gates/review-jest-root.2026-12-10T18-17.md`. PASS.

## Rejected Scope Narrowing

None detected. The delegation asks for the full feature-vs-base review.

## Owner Directive Decisions

- OD-1 (scope_narrowing): honored; the review publishes, tags, deprecates, and renames nothing.
- OD-2 to OD-5 (unclassified): refused, because the class accepts only refused. Their content is graded only where the spec states it as acceptance criteria (AC-15 to AC-22).
- Decision files: artifacts/orchestration/owner-directive-decisions/a1623838deb983363/OD-1.md to OD-5.md in the item worktree.

---

## 9. Summary of Changes

The branch renames the MCP package reference to `@dmoisan/drm-harness-mcp` in every live file, adds rule M7 and the declared scope move to the product rename mapping, rewrites both owner runbooks with a shared `Start here` section, and adds a Pester gate that proves the two sections are identical.

## 10. Compliance Verdict

### Overall Status: ❌ NON-COMPLIANT until CR-1 to CR-3 are fixed

Code, tests, coverage, and CI evidence meet policy. The runbook consistency criterion AC-22 fails on three release-runbook text conflicts, each contained and autonomous.

---

## Appendix A: Test Inventory

Tests added: `tests/scripts/docs/OwnerRunbookStartHere.Tests.ps1` (12 tests: 9 in-memory helper cases, 1 identity case, 2 first-section cases) and the scope-move and M7 cases in `tests/scripts/product-rename/ProductRename.Mapping.Tests.ps1` (149 tests in the file at head). Tests updated for the new name: Wait-PinnedMcpServerVersion, Invoke-FullRelease, Invoke-ReleaseVerification, PublishMcpNpmWorkflow, ProductRename.SpecTables, push-down-legacy-conversion, and the push-down Codex resource contract test.

## Appendix B: Toolchain Commands Reference

```bash
# Run by the reviewer
git fetch origin
git merge-base origin/main HEAD
git diff --stat aeaae31df..HEAD
pwsh -NoProfile -File scripts/product-rename/Invoke-ProductRenameGuard.ps1
pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check
env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/docs/OwnerRunbookStartHere.Tests.ps1 tests/scripts/product-rename/ProductRename.Mapping.Tests.ps1 tests/scripts/product-rename/ProductRename.RepoGate.Tests.ps1
env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest --coverage --coverageReporters=lcov --coverageReporters=json-summary --coverageReporters=text-summary
gh pr checks 1297 --repo drmoisan/drm-copilot
gh run view 48611889549 --repo drmoisan/drm-copilot --json jobs

# Read from evidence, not re-run by the reviewer
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension
```
