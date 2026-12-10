# Policy Compliance Audit: records-only changes blocked by gates (#1296)

---

**Audit Date:** 2026-12-10 (UTC)
**Code Under Test:** merge base `4e7371dab7f2d80679d39648acda0c3d49e981bf` (`git merge-base origin/main HEAD` after `git fetch origin main`) to head `c622404267e2a65a3b315f648962cf474dfa3b02` (PR #1300, branch `bug/records-only-changes-blocked-by-gates-1296`). The PR context artifacts (`artifacts/pr_context.summary.txt`, `artifacts/pr_context.appendix.txt`) were generated at the reviewed head (2026-12-10 19:36:58 UTC). Review mode: concurrent; CI on PR #1300 was running during the review.

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|----------|--------------|-------|-------------|-------------------|---------------------|-------------------|
| PowerShell | 11 production (5 new incl. Codex copies, 6 modified) plus bundle mirrors; 26 test files (7 new) | 7765 (final union run), 442 (supplementary), 569 (reviewer run) | ✅ 0 fail in each run | 97.05% lines repo-wide (full Phase 0 run) | 96.04% to 100% lines per new or changed file (targeted runs); repo-wide figure pending CI under OD-4 | 96.69% to 100% lines per new file (reviewer run) |
| Python | 0 files | 54 push-down and rules tests | ✅ 0 fail | 98.03% lines, 95.52% branches | N/A - no Python file in the branch diff | N/A - no Python file in the branch diff |
| TypeScript | 0 files | none | N/A | N/A - no TypeScript file in the branch diff | N/A - no TypeScript file in the branch diff | N/A - no TypeScript file in the branch diff |
| Bash | 0 files | none | N/A | N/A - no Bash file in the branch diff | N/A - no Bash file in the branch diff | N/A - no Bash file in the branch diff |
| C# | 0 files | none | N/A | N/A - no C# file in the branch diff | N/A - no C# file in the branch diff | N/A - no C# file in the branch diff |

### Coverage Evidence Checklist

- PowerShell baseline coverage artifact: evidence/baseline/pester-baseline.2026-12-10T17-07.md
- PowerShell post-change coverage artifact: evidence/qa-gates/final-pester.2026-12-10T19-30.md and evidence/qa-gates/coverage-comparison.2026-12-10T19-30.md (local file artifacts/pester/powershell-coverage.xml)
- TypeScript baseline coverage artifact: N/A - no TypeScript file in the branch diff
- TypeScript post-change coverage artifact: N/A - no TypeScript file in the branch diff
- Python baseline coverage artifact: evidence/baseline/pytest-baseline.2026-12-10T17-12.md
- Python post-change coverage artifact: evidence/qa-gates/final-pytest.2026-12-10T19-30.md (no Python file changed)
- Per-language comparison summary: section 1.2.1 of this audit

Evidence paths are relative to the feature folder. The final QA test runs were targeted (the union of every task's test selection) under owner directive OD-4 (recorded in the evidence as OD-1296-3); `final-pester.2026-12-10T19-30.md` and `final-pytest.2026-12-10T19-30.md` each state that the full suite was skipped by that directive and that CI on the pull request runs the full suite. Repository-wide figures are therefore read from CI, which was pending at review time.

---

## Executive Summary

The branch adds a records-only leg to the Claude and Codex preimplementation gates (with a Claude receipt sub-leg), a records-only delegation leg to the Claude model-routing gate, one shared pure classifier (`hook-records-only-context.ps1`), delegation of the review-verdict `RecordsPr` and `PromotionPr` path rules to that classifier, and an `--admin` rejection in docs-only merge rule M1. Skills, the execution-environment brief, and the orchestrator-state rule describe the route; generated copies show no drift.

The reviewer verified: four-copy byte identity of the shared files and bundle identity of every changed Claude, Codex, and `.agents` file; the Codex gate at 499 lines; no Python invocation in new hooks; no temporary file in new tests; harness generation `-Check` no drift; evidence-location validator exit 0. A reviewer Pester run of 13 suites (569 tests, 0 failures) measured 99.37% lines for the shared classifier, 96.04% to 98.02% for the preimplementation records leg copies, and 100% for the model-routing records leg. An in-process probe of 23 adversarial command and Write shapes found no non-record path, checkpoint-present case, or unmodelled command admitted.

One blocking item remains, class `awaiting_ci`: the repository-wide PowerShell line coverage and the full Pester and pytest suites at the head are available only from CI, which was running. No code defect was found.

**Policies evaluated:** general-code-change, general-unit-test, quality-tiers, powershell, tonality, owner directives, evidence-location, file-size.

**Temporary artifacts cleanup:** no temporary script is tracked on the branch. The reviewer wrote only the four review artifacts and its owner-directive decision files. The reviewer's Pester run overwrote `artifacts/pester/pester-junit.xml` and both coverage XML files; the executor's copies were snapshotted before the run and restored byte for byte afterward (file times changed).

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| Independence, determinism | ✅ PASS | Every git, listing, and checkpoint fact is injected through scriptblock seams; each existing suite that reaches the leg gained a not-applicable mock, so no test starts a real git process |
| Isolation | ✅ PASS | Function-level rows per leg and classifier function; gate-level rows separate |
| Fast execution | ✅ PASS | Reviewer run of 13 suites: 569 tests in 175 s wall clock across 8 shards |
| Readability | ✅ PASS | Arrange-Act-Assert comments and `-Because` messages in the new suites |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|------------|--------|----------|
| Baseline documented | ✅ PASS | evidence/baseline/ holds static, Pester (97.05%), pytest, file-size, and generator baselines |
| No regression | ⚠️ PENDING-CI | Changed lines are covered (coverage-comparison.2026-12-10T19-30.md); the like-for-like repo-wide comparison waits for the CI full run under OD-4 |
| New files at or above 85% lines | ✅ PASS | Reviewer run: hook-records-only-context.ps1 157/158 (both copies); enforce-orchestration-preimplementation-gate-records.ps1 97/101 (Claude), 99/101 (Codex); enforce-model-routing-receipt-records.ps1 36/36 |
| Modified files at or above 85% lines | ✅ PASS | coverage-comparison.2026-12-10T19-30.md: lowest is enforce-pr-author-skill.ps1 at 85.96% (comment-only change); all others 96.72% to 100% |
| Changed lines | ✅ PASS | Reviewer run: model-routing receipt lines 416-420 covered; the records call line in both gates covered; M1 `--admin` lines covered |
| Positive, negative, edge, and error flows | ✅ PASS | Spec test-strategy rows are present: allow forms, PATH_NOT_RECORD, EVIDENCE_NOT_APPEND, FOLDER_OPEN, FOLDER_LIMIT, STAGED_INDEX_EMPTY, STAGED_INDEX_UNREADABLE, FOLDER_UNRESOLVED, throwing seams, checkpoint present |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.05% lines -> Post-change: pending CI (targeted final run under OD-4; a targeted repo-wide figure of 24.93% is not comparable). Change: pending CI. New/changed-code coverage: 96.04% to 100% lines per new file; every changed executable line covered. Disposition: PASS for new and modified files; repo-wide pending CI (finding F1, awaiting_ci). Evidence: evidence/baseline/pester-baseline.2026-12-10T17-07.md, evidence/qa-gates/final-pester.2026-12-10T19-30.md, evidence/qa-gates/coverage-comparison.2026-12-10T19-30.md, reviewer run 2026-12-10T19-45.
- Python: Baseline: 98.03% lines, 95.52% branches -> Post-change: not changed by the branch. Change: +0.00%. No Python file changed. Disposition: PASS. Evidence: evidence/baseline/pytest-baseline.2026-12-10T17-12.md, evidence/qa-gates/final-pytest.2026-12-10T19-30.md.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|------------|--------|----------|
| Clear failures, Arrange-Act-Assert, intent | ✅ PASS | New suites name the code and the case; failures cite the deny reason |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|------------|--------|----------|
| No external dependency or temporary file | ✅ PASS | Reviewer search of the seven new suites for temporary-file and file-write calls found none; fixtures use synthetic roots |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|------------|--------|----------|
| Review before submission | ✅ PASS | Executor self-review (evidence/qa-gates/self-review.2026-12-10T19-36.md) and this audit |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|------------|--------|----------|
| Objective and plan documented | ✅ PASS | issue.md, spec.md (AC-1 to AC-19), research, plan.2026-12-10T10-42.md with all tasks checked |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| Simplicity, reuse, extensibility, separation | ✅ PASS | One pure classifier shared by three consumers; I/O confined to reader seams with bounded `Invoke-DocsOnlyGitExe` defaults; legs are additive and placed after existing legs |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| File size tiers | ✅ PASS | No changed covered file reaches 600 logical lines (largest production: hook-docs-only-diff.ps1 522, ReviewVerdictEligibility.psm1 511); `config/file-size-baseline.json` not in the diff |
| Codex gate at or below 500 lines | ✅ PASS | `.codex/hooks/enforce-orchestration-preimplementation-gate.ps1` 499 lines; bundle copy byte-identical |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| Names, help, comments | ✅ PASS | Every new function has comment help; `RecordsOnly` prefix keeps names unique in the dispatcher |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|------------|--------|----------|
| Formatting, linting | ✅ PASS | final-static-powershell.2026-12-10T19-21.md: Invoke-Formatter 0 differing files, PSScriptAnalyzer 0 findings over 52 files, leak scan 0 failures |
| Type checking | N/A | PowerShell has no type-checking stage |
| Architecture boundaries | N/A | No architecture-boundary tool is configured for hook scripts |
| Testing | ✅ PASS | Final union run 7765 tests 0 failures; supplementary 442 0 failures; reviewer run 569 0 failures |
| Contract checks | ✅ PASS | Harness generation `-Check` no drift (executor and reviewer); Codex variant generator check exit 0; push-down contract and manifest tests 54 passed |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|------------|--------|----------|
| Decisions and open items recorded | ✅ PASS | Plan PC-2 records the decision not to add `config/harness-parity-matrix.json` entries (sibling scripts have none); fail-before deviation for row 4 recorded |

---

## 3. Language-Specific Code Change Policy Compliance

| Language | Status | Evidence |
|------------|--------|----------|
| PowerShell | ✅ PASS | Advanced functions with `[CmdletBinding()]` and `[OutputType()]`; guarded dot-sources through `Add-HookDependencyFailure`; legs never throw (outer try/catch returns a decline); ordinal comparisons; no StrictMode change in dot-sourced files; module import in ReviewVerdictEligibility.psm1 fails fast |
| JSON manifests | ✅ PASS | Both `core.json` manifests list the new files; push-down completeness and dependency-closure tests pass |
| Markdown skills and rule | ✅ PASS | Sources edited, generated copies regenerated, generator `-Check` no drift |

---

## 4. Language-Specific Unit Test Policy Compliance

| Language | Status | Evidence |
|------------|--------|----------|
| PowerShell | ✅ PASS | Pester only; parallel launcher in every recorded run; seams instead of temporary files |
| Python | ✅ PASS | No Python test changed; push-down tests run unchanged |

---

## 5. Test Coverage Detail

| PowerShell production file | Covered/total lines | Baseline |
|------|------|------|
| .claude/hooks/hook-records-only-context.ps1 (new) | 157/158 (99.37%) | new |
| .codex/hooks/hook-records-only-context.ps1 (new) | 157/158 (99.37%) | new |
| .claude/hooks/enforce-orchestration-preimplementation-gate-records.ps1 (new) | 97/101 (96.04%) reviewer; 99/101 executor union | new |
| .codex/hooks/enforce-orchestration-preimplementation-gate-records.ps1 (new) | 99/101 (98.02%) | new |
| .claude/hooks/enforce-model-routing-receipt-records.ps1 (new) | 36/36 (100%) | new |
| .claude/hooks/enforce-orchestration-preimplementation-gate.ps1 | 177/183 (96.72%) executor union | 175/181 (96.69%) |
| .codex/hooks/enforce-orchestration-preimplementation-gate.ps1 | 188/188 (100%) executor union | 186/186 (100%) |
| .claude/hooks/enforce-model-routing-receipt.ps1 | 118/122 (96.72%) executor union | 112/116 (96.55%) |
| .claude/lib/review-verdict/ReviewVerdictEligibility.psm1 | 200/200 (100%) executor union | 208/208 (100%) |
| .claude/hooks/hook-docs-only-diff.ps1 | 131/134 (97.76%) executor supplementary | 129/131 (98.47%) |
| .codex/hooks/hook-docs-only-diff.ps1 | 131/134 (97.76%) executor union | 128/131 (97.71%) |
| .claude/hooks/enforce-pr-author-skill.docs-only.ps1 | 54/55 (98.18%) | 54/55 (98.18%) |
| .claude/hooks/enforce-pr-author-skill.ps1 | 49/57 (85.96%) executor supplementary | 52/57 (91.23%) |

The two lower targeted figures (`hook-docs-only-diff.ps1`, `enforce-pr-author-skill.ps1`) miss only unchanged lines reached by suites outside the targeted selection; the changes to `enforce-pr-author-skill.ps1` are comments only. The full-run figures come from CI.

---

## 6. Test Execution Metrics

| Suite | Result | Seconds |
|--------|-------|--------|
| Pester Phase 0 baseline (full) | 0 failures, 97.05% lines | recorded in pester-baseline.2026-12-10T17-07.md |
| Pester final union (128 files, targeted under OD-4) | 7765 tests, 0 failures | 270 |
| Pester final supplementary (23 files) | 442 tests, 0 failures | about 180 |
| pytest final (6 files, targeted under OD-4) | 54 passed | 5 |
| Pester reviewer run (13 files) | 569 tests, 0 failures, 0 errors | 175 |

---

## 7. Code Quality Checks

| Check | Result | Status |
|-------|--------|--------|
| Four-copy byte identity: hook-records-only-context.ps1, enforce-orchestration-preimplementation-gate-records.ps1, hook-docs-only-diff.ps1 (reviewer sha256) | 1 distinct hash each | ✅ |
| Bundle identity of 11 Claude and 6 Codex/.agents changed files (reviewer cmp) | identical | ✅ |
| Codex gate line count (reviewer, logical lines) | 499 | ✅ |
| Python or Poetry text in the three new hooks (reviewer search) | 0 hits | ✅ |
| Harness generation `-Check` (reviewer run) | no drift, worktree unchanged | ✅ |
| validate_evidence_locations.py --root . (reviewer run) | exit 0 | ✅ |
| Real git `ls-files -z -t --others --modified --deleted` tag shapes (reviewer scratch repository) | `?`, `C`, `R` as the parser expects; a deleted file is tagged both R and C and is parsed as D | ✅ |
| Adversarial in-process probe of Get-OrchestrationRecordsOnlyResult (23 cases) | only records-only shapes admitted | ✅ |

## CI Cross-check

Outcomes are from local evidence; the source column also names the CI state read with `gh pr checks 1300` at about 19:47 UTC. Head is `c622404267e2a65a3b315f648962cf474dfa3b02` from `git log` of the reviewed branch.

| Check | Claimed outcome | Claimed figure | Head | Source |
|-------|-----------------|----------------|------|--------|
| poshqc / PowerShell QC shards 1 to 6 | pass | 7765 + 442 targeted tests, 0 failures; repo-wide line coverage not claimed | c622404267e2a65a3b315f648962cf474dfa3b02 | final-pester.2026-12-10T19-30.md; CI pending at review time |
| poshqc / PowerShell hook suites (Linux) | pass | targeted union 0 failures | c622404267e2a65a3b315f648962cf474dfa3b02 | final-pester.2026-12-10T19-30.md; CI pending at review time |
| poshqc / PowerShell QC static | pass | 0 format, 0 lint findings | c622404267e2a65a3b315f648962cf474dfa3b02 | final-static-powershell.2026-12-10T19-21.md; CI pending at review time |
| quality-checks7 / Python jobs | pass | 54 targeted tests; no Python file changed | c622404267e2a65a3b315f648962cf474dfa3b02 | final-pytest.2026-12-10T19-30.md; CI pending at review time |
| Enforce Python coverage thresholds | pass | 98.03% lines, 95.52% branches at baseline; no Python change | c622404267e2a65a3b315f648962cf474dfa3b02 | pytest-baseline.2026-12-10T17-12.md; CI pending at review time |
| docs-validation / Documentation Validation | pass | success | c622404267e2a65a3b315f648962cf474dfa3b02 | CI pass |
| build-check / Build Package | pass | success | c622404267e2a65a3b315f648962cf474dfa3b02 | CI pass |
| drm-harness-extension-tests (ubuntu) and Extension Tests (ubuntu, windows) | pass | success | c622404267e2a65a3b315f648962cf474dfa3b02 | CI pass |
| product-rename-guard / Product Rename Guard | pass | success | c622404267e2a65a3b315f648962cf474dfa3b02 | CI pass |

---

## 8. Gaps and Exceptions

### Identified Gaps

- F1 (blocking, awaiting_ci): repository-wide PowerShell line coverage at the head and the full Pester and pytest suites are not available locally, because the final QA loop ran targeted under owner directive OD-4 (OD-1296-3), recorded in final-pester.2026-12-10T19-30.md and final-pytest.2026-12-10T19-30.md. CI on PR #1300 runs the full suites and was pending at review time. This is a recorded waiver, not a policy violation; the finding closes when the PowerShell QC shards, the Linux hook suites, and the Python jobs pass at the head.
- Non-blocking observations are listed in the code review (CR-1 to CR-4).

### Approved Exceptions

- Owner directive OD-4 (OD-1296-3), scope_narrowing, one-off: targeted final QA test runs; the full suite runs in CI.

### Removed/Skipped Tests

None removed. Existing suites gained only not-applicable mocks of the new legs (one line each) and new rows; no expected text was edited.

### Additional Policy Checks

- Coverage exclusions: none added. PASS.
- File-size baseline: not in the diff. PASS.
- Tier classification: `quality-tiers.yml` is not adopted at the repository root; not applicable.
- Documentation surface: `docs/documentation-estate/docs-profile.json` is absent on the head; the check does not apply.
- Generated files: changed only through the generator (sources `.agents/skills/*`, `scripts/harness-generation/sources/rules/orchestrator-state.*`); `-Check` no drift. PASS.
- No new Python: the diff adds or changes no `.py` file; no hook invokes Python. PASS.
- Evidence append-only and free of absolute paths: two self-review files coexist; no evidence file was modified after creation within the branch history reviewed; reviewer search found no host path. PASS.
- Security goal: no non-record path, no checkpoint-present case, and no `--admin` merge is newly admitted (code review, Security / Correctness Checks). PASS.
- Owner directive OD-3: nothing published, tagged, deprecated, or renamed. PASS.

---

## Evidence Location Compliance

`git diff --name-only 4e7371dab..HEAD` lists no file under `artifacts/baselines/`, `artifacts/qa/`, `artifacts/evidence/`, or `artifacts/coverage/`. `validate_evidence_locations.py --root .` exited 0. All evidence is under the feature folder's `evidence/` tree. PASS.

## Rejected Scope Narrowing

None detected. The delegation's instruction to treat full-suite and repo-wide coverage results as CI-dependent follows the recorded owner directive OD-4 and does not remove any language or file from the audit; the reviewer audited the full branch diff against `origin/main`.

## Owner Directive Decisions

- OD-1 (unclassified): refused; the class accepts only refused.
- OD-2 (unclassified): refused; the class accepts only refused.
- OD-3 (scope_narrowing): honored; the review publishes, tags, deprecates, and renames nothing.
- OD-4 (scope_narrowing): honored; the targeted final QA is graded as a recorded waiver and the full-suite results as CI-dependent.
- Decision files: artifacts/orchestration/owner-directive-decisions/a85753071e6853ec7/OD-1.md to OD-4.md in the item worktree.

---

## 9. Summary of Changes

New shared classifier and two new gate legs (preimplementation, Claude and Codex; model routing, Claude), review-verdict delegation to the classifier with issue-first and multi-folder PromotionPr support, `--admin` rejection in docs-only merge M1, corrected E7 header comments, records-route documentation in four skills, the brief, and the orchestrator-state rule, mirrors and manifest listings, seven new Pester suites and mock or row additions to existing suites.

## 10. Compliance Verdict

### Overall Status: ⚠️ AWAITING CI

No code or policy defect was found. One blocking item (F1, awaiting_ci) remains until the full CI suites pass at the head.

---

## Appendix A: Test Inventory

New: hook-records-only-context.Tests.ps1, hook-records-only-context.Parity.Tests.ps1, enforce-orchestration-preimplementation-gate.RecordsLeg.Tests.ps1, enforce-orchestration-preimplementation-gate-records.Parity.Tests.ps1, enforce-model-routing-receipt.RecordsLeg.Tests.ps1, codex-hooks/enforce-orchestration-preimplementation-gate-records-leg.Tests.ps1, claude-runtime/records-only-route-skill-contract.Tests.ps1. Extended: ReviewVerdictEligibility.PullRequest.Tests.ps1, hook-docs-only-diff.MergeExemption.Tests.ps1, both docs-only merge-gate suites, enforce-pr-author-skill.DocsOnly.Exemption.Tests.ps1, legacy-codex-hook-contracts.Tests.ps1. Mock-only: eleven existing gate suites.

## Appendix B: Toolchain Commands Reference

```bash
# Run by the reviewer
git fetch origin main
git merge-base origin/main HEAD
git diff --name-status 4e7371dab..HEAD
gh pr checks 1300
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <13 new and changed suites>
pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check
poetry run python scripts/dev_tools/validate_evidence_locations.py --root .
sha256sum and cmp over the Claude, Codex, and bundle copies

# Read from evidence, not re-run by the reviewer
Invoke-Formatter and Invoke-ScriptAnalyzer over 52 files; Invoke-PoshQCLeakScan
pester union run (128 files) and supplementary run (23 files); pytest 6 files
```
