# Policy Compliance Audit: records-only changes blocked by gates (#1296), remediation cycle 1 reaudit

---

**Audit Date:** 2026-12-10 (UTC)
**Code Under Test:** merge base `4e7371dab7f2d80679d39648acda0c3d49e981bf` (equal to `origin/main` after a fetch) to head `9561e6358cd0ab1491da00488a012a509807951d` (PR #1300, branch `bug/records-only-changes-blocked-by-gates-1296`). The PR context artifacts carry the same head and were generated at 2026-12-10 21:25:17 UTC. The audit covers the full branch diff (127 files), not only the remediation commit.

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|----------|--------------|-------|-------------|-------------------|---------------------|-------------------|
| PowerShell | 13 production files outside the bundles (5 new), their bundle mirrors, and 26 test files | 34493 in CI shards 1 to 6; 17891 in the Linux hook suites | ✅ 0 failures, 0 errors | 97.05% lines | 97.15% lines (CI merged, 52058 of 53586) | 98.08% to 100% lines per new file |
| Python | 0 files | CI Python 3.11, 3.12, and 3.13 jobs | ✅ pass | 98.03% lines, 95.52% branches | N/A - no Python file in the branch diff | N/A - no Python file in the branch diff |
| TypeScript | 0 files | CI root and extension jobs | ✅ pass | N/A - no TypeScript file in the branch diff | N/A - no TypeScript file in the branch diff | N/A - no TypeScript file in the branch diff |
| Bash | 0 files | CI shell coverage job | ✅ pass | N/A - no Bash file in the branch diff | N/A - no Bash file in the branch diff | N/A - no Bash file in the branch diff |
| C# | 0 files | none | N/A | N/A - no C# file in the branch diff | N/A - no C# file in the branch diff | N/A - no C# file in the branch diff |

### Coverage Evidence Checklist

- PowerShell baseline coverage artifact: evidence/baseline/pester-baseline.2026-12-10T17-07.md
- PowerShell post-change coverage artifact: CI run 48651095841, job `poshqc / PowerShell QC` (merged line coverage) and the six `poshqc-test-results-shard-*` coverage reports, merged per file by the reviewer; local gate evidence/qa-gates/remediation-gate.2026-12-10T21-19.md
- TypeScript baseline coverage artifact: N/A - no TypeScript file in the branch diff
- TypeScript post-change coverage artifact: N/A - no TypeScript file in the branch diff
- Python baseline coverage artifact: evidence/baseline/pytest-baseline.2026-12-10T17-12.md
- Python post-change coverage artifact: CI run 48651095841, artifact `python-coverage` (no Python file changed)
- Per-language comparison summary: section 1.2.1 of this audit

Evidence paths are relative to the feature folder. The local `artifacts/pester/powershell-coverage.xml` was written by a selection run and is not read as a repository-wide figure.

---

## Executive Summary

Findings C1 to C4 of the first cycle are resolved, and no guard suite, isolation census, process-reduction ledger file, or test-name check was changed to resolve them. All CI checks pass at the reviewed head, including `CI Required Gate`.

One defect remains in branch code that the first review also missed. The model-routing records leg treats a zero-byte checkpoint file as absent. With a zero-byte `artifacts/orchestration/orchestrator-state.json` at the worktree root, the shipped hook allows `Agent(pr-author)`; the base hook denies the same call. The same reader treats a zero-byte checkpoint of another live worktree as not holding a folder open. This contradicts AC-10 and AC-7. The preimplementation leg does not have the defect: the adapter added in this cycle reads an empty existing file as a checkpoint.

Verdict: REMEDIATION_REQUIRED, one finding (D1), autonomous, contained.

**Policies evaluated:** general-code-change, general-unit-test, quality-tiers, powershell, tonality, owner directives, evidence-location, file-size.

**Temporary artifacts cleanup:** the reviewer's probe scripts and clones are in the session scratch directory, outside the repository. `git status` of the item worktree was clean after every reviewer command and before the review artifacts were written. After the audits were first written, the coverage check reported that the local PowerShell coverage report predated the head commit. The reviewer then ran 120 suites (the branch's changed suites, the suites of the changed hooks, and the four guard suites) through the parallel launcher at the head, with exit 0. That run replaced the ignored reports under `artifacts/pester/`; tracked files are unchanged.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| Independence, determinism | ✅ PASS | Git, listing, and checkpoint facts are injected; the isolation census suite passes in CI shard 1 and on Linux |
| Isolation | ✅ PASS | The checkpoint adapter has direct rows and gate-level rows in both hook trees |
| Fast execution | ✅ PASS | CI shards finished in 9m41s to 17m45s |
| Readability | ✅ PASS | Arrange-Act-Assert comments; the nine plain-path rows now carry a distinct case label |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|------------|--------|----------|
| Baseline documented | ✅ PASS | evidence/baseline/ |
| No regression | ✅ PASS | Repository-wide 97.05% to 97.15% lines; every modified file is at or above its full-run baseline percentage |
| New files at or above 85% lines | ✅ PASS | Section 5 |
| Modified files at or above 85% lines | ✅ PASS | Section 5; lowest is enforce-pr-author-skill.ps1 at 91.23%, equal to its baseline |
| Edge cases | ❌ FAIL | Finding D1: no test covers a zero-byte file in `Get-ModelRoutingRecordsOnlyFileText`; the only direct row covers a non-empty file and an absent file |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.05% lines -> Post-change: 97.15% lines. Change: +0.10%. New/changed-code coverage: 98.08% to 100% lines per new file. Disposition: PASS. Evidence: evidence/baseline/pester-baseline.2026-12-10T17-07.md, CI run 48651095841 job `poshqc / PowerShell QC`, and its shard coverage reports.
- Python: Baseline: 98.03% lines, 95.52% branches -> Post-change: not changed by the branch. Change: +0.00%. No Python file changed. Disposition: PASS. Evidence: evidence/baseline/pytest-baseline.2026-12-10T17-12.md and CI step `Enforce Python coverage thresholds` (success).

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|------------|--------|----------|
| Clear failures, Arrange-Act-Assert, intent | ✅ PASS | Diff of the four changed suites |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|------------|--------|----------|
| No external dependency or temporary file | ✅ PASS | New rows mock `Get-CheckpointContent` and `Test-Path` on synthetic roots and write no file |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|------------|--------|----------|
| Review before submission | ✅ PASS | evidence/qa-gates/self-review.2026-12-10T21-20.md and this audit |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|------------|--------|----------|
| Objective and plan documented | ✅ PASS | spec.md, plan.2026-12-10T10-42.md, remediation-plan.2026-12-10T20-02.md with every task checked |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| Simplicity, reuse, extensibility, separation | ✅ PASS | The preimplementation leg now reuses the gate's isolated checkpoint seam in place of its own file read |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| File size tiers | ✅ PASS | No changed covered file reaches 700 logical lines; the largest is hook-docs-only-diff.ps1 at 522. `config/file-size-baseline.json` is not in the diff |
| Codex gate at or below 500 lines | ✅ PASS | 499 lines |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| Names, help, comments | ✅ PASS | Comment help on both new functions; the header states the read order and the new call-time dependency |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|------------|--------|----------|
| Formatting, linting | ✅ PASS | CI `poshqc / PowerShell QC static`; remediation gate: 0 differing files and 0 findings over 52 files |
| Type checking | N/A | PowerShell has no type-checking stage |
| Architecture boundaries | N/A | No architecture-boundary tool is configured for hook scripts |
| Testing | ✅ PASS | CI shards 1 to 6 and Linux hook suites |
| Contract checks | ✅ PASS | Reviewer run of harness generation `-Check`: no drift; push-down suites pass in CI |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|------------|--------|----------|
| Decisions and open items recorded | ✅ PASS | RD-1 to RD-3; preflight-fixes.2026-12-10T20-32.md records the read-order correction; the two uncaptured exit codes of the gate record are disclosed in remediation-gate-correction.2026-12-10T21-23.md |

---

## 3. Language-Specific Code Change Policy Compliance

| Language | Status | Evidence |
|------------|--------|----------|
| PowerShell | ❌ FAIL | Finding D1: `[string](Get-Content -Raw)` yields `$null` for a zero-byte file, so an existing checkpoint is read as absent and the leg admits the call. Other code conforms |
| JSON manifests | ✅ PASS | Both `core.json` manifests list the new files; completeness and closure tests pass |
| Markdown skills and rule | ✅ PASS | Sources edited, generated copies regenerated, no drift |

---

## 4. Language-Specific Unit Test Policy Compliance

| Language | Status | Evidence |
|------------|--------|----------|
| PowerShell | ✅ PASS | Pester only, parallel launcher only, seams in place of temporary files. The missing edge row is recorded in section 1.2 |
| Python | ✅ PASS | No Python test changed |

---

## 5. Test Coverage Detail

Figures are from the six CI shard coverage reports of run 48651095841, merged per line by the reviewer. The merged total equals the figure the CI job printed (52058 of 53586).

| PowerShell production file | Covered/total lines | Baseline (full run) |
|------|------|------|
| .claude/hooks/hook-records-only-context.ps1 (new) | 157/158 (99.37%) | new |
| .codex/hooks/hook-records-only-context.ps1 (new) | 157/158 (99.37%) | new |
| .claude/hooks/enforce-orchestration-preimplementation-gate-records.ps1 (new) | 102/104 (98.08%) | new |
| .codex/hooks/enforce-orchestration-preimplementation-gate-records.ps1 (new) | 102/104 (98.08%) | new |
| .claude/hooks/enforce-model-routing-receipt-records.ps1 (new) | 36/36 (100%) | new |
| .claude/hooks/enforce-orchestration-preimplementation-gate.ps1 | 177/183 (96.72%) | 96.69% |
| .codex/hooks/enforce-orchestration-preimplementation-gate.ps1 | 188/188 (100%) | 100% |
| .claude/hooks/enforce-model-routing-receipt.ps1 | 118/122 (96.72%) | 96.55% |
| .claude/lib/review-verdict/ReviewVerdictEligibility.psm1 | 200/200 (100%) | 100% |
| .claude/hooks/hook-docs-only-diff.ps1 | 132/134 (98.51%) | 98.47% |
| .codex/hooks/hook-docs-only-diff.ps1 | 131/134 (97.76%) | 97.71% |
| .claude/hooks/enforce-pr-author-skill.docs-only.ps1 | 54/55 (98.18%) | 98.18% |
| .claude/hooks/enforce-pr-author-skill.ps1 | 52/57 (91.23%) | 91.23% |

---

## 6. Test Execution Metrics

| Suite | Result | Source |
|--------|-------|--------|
| Pester, CI shards 1 to 6 | 34493 tests, 0 failures, 0 errors | JUnit reports of run 48651095841 |
| Pester hook suites, Linux | 17891 tests, 0 failures, 0 errors, 8 disabled | JUnit report of the same run |
| Pester, remediation gate (targeted under OD-4) | 27661 tests, 0 failures | remediation-gate.2026-12-10T21-19.md |
| Pester, reviewer run (120 suites, targeted, parallel) | 5786 tests, 0 failures, 0 errors | local run at the head, finished 21:58 UTC |
| Reviewer real-process probes | 48 base-against-head comparisons, 20 checkpoint-state calls, and 8 folder-open calls | code review, Research Log |

---

## 7. Code Quality Checks

| Check | Result | Status |
|-------|--------|--------|
| Four-copy identity of the classifier, the preimplementation leg, and hook-docs-only-diff.ps1 (reviewer sha256) | 1 distinct hash each | ✅ |
| Every changed bundle file against its root file, both directions (reviewer cmp) | identical | ✅ |
| Four copies of the execution-environment brief | 1 distinct hash | ✅ |
| Harness generation `-Check` (reviewer run) | no drift, worktree unchanged | ✅ |
| Moved rule section and moved brief bullet, text before against after the move (reviewer hash) | identical text | ✅ |
| Guard suites, census helpers, ledger folder, and `config/` in the diff | none changed | ✅ |
| validate_evidence_locations.py (reviewer run) | exit 0 | ✅ |
| Shipped hooks on a zero-byte checkpoint (reviewer probe) | model-routing leg allows | ❌ D1 |

## CI Cross-check

Every outcome was read with `gh pr checks 1300` at 2026-12-10 21:47 UTC, after the last check finished: 35 pass, 6 skipped, 0 failed, 0 pending. The run is 48651095841 and the head is from `git log` of the reviewed branch.

| Check | Claimed outcome | Claimed figure | Head | Source |
|-------|-----------------|----------------|------|--------|
| CI Required Gate | pass | success | 9561e6358cd0ab1491da00488a012a509807951d | CI, read 21:47 UTC |
| poshqc / PowerShell QC | pass | 97.15% lines (52058 of 53586) | 9561e6358cd0ab1491da00488a012a509807951d | CI job log, read 21:47 UTC |
| poshqc / PowerShell QC shards 1 to 6 | pass | 34493 tests, 0 failures | 9561e6358cd0ab1491da00488a012a509807951d | CI, JUnit artifacts |
| poshqc / PowerShell hook suites (Linux) | pass | 17891 tests, 0 failures | 9561e6358cd0ab1491da00488a012a509807951d | CI, JUnit artifact |
| poshqc / PowerShell QC static | pass | success | 9561e6358cd0ab1491da00488a012a509807951d | CI, read 21:47 UTC |
| quality-checks7 / Code Quality & Tests (3.13) | pass | step `Enforce Python coverage thresholds` success; 35416 of 36140 lines, 13121 of 13740 branches | 9561e6358cd0ab1491da00488a012a509807951d | CI, artifact python-coverage |
| quality-checks7 / Code Quality & Tests (3.11) and (3.12), Python 3.13 static and coverage shards 1 and 2 | pass | success | 9561e6358cd0ab1491da00488a012a509807951d | CI, read 21:47 UTC |
| root-typescript-tests and drm-harness-extension-tests (ubuntu, windows) | pass | success | 9561e6358cd0ab1491da00488a012a509807951d | CI, read 21:47 UTC |
| shell-coverage / Shell Coverage (Bats + kcov) | pass | success | 9561e6358cd0ab1491da00488a012a509807951d | CI, read 21:47 UTC |
| docs-validation, build-check, product-rename-guard, security-scan, NPM Audit Gate | pass | success | 9561e6358cd0ab1491da00488a012a509807951d | CI, read 21:47 UTC |

---

## 8. Gaps and Exceptions

### Identified Gaps

- D1 (remediation required): the model-routing records leg treats a zero-byte checkpoint as absent. Details are in the code review and in remediation-inputs.2026-12-10T21-47.md.
- Non-blocking observations CR-5 to CR-7 are in the code review.

### Approved Exceptions

- Owner directive OD-4 (recorded in the evidence as OD-1296-3): targeted local test runs. CI ran the full suites at this head and passed, so finding F1 of the first review is closed.

### Removed/Skipped Tests

None removed. No expected text was edited.

### Additional Policy Checks

- Coverage exclusions: none added. PASS.
- Tier classification: `quality-tiers.yml` does not exist at the repository root; not applicable.
- Documentation surface: the documentation-estate profile is absent on the head; the check does not apply.
- No new Python: the diff holds no `.py` file, and no hook invokes Python. PASS.
- Evidence append-only: the remediation commit only adds files under the feature folder. PASS.
- Absolute paths: a search of the added feature-folder lines found no host path. PASS.
- Owner directive OD-3: the CI job `Publish to Marketplace` packaged the extension only; its publish step was skipped on the pull-request event. PASS.

---

## Evidence Location Compliance

The branch diff lists no file under `artifacts/`. `validate_evidence_locations.py` exited 0. PASS.

## Rejected Scope Narrowing

None detected. OD-4 narrows which suites run locally and removes no language or file from this audit.

## Owner Directive Decisions

- OD-1 (unclassified): refused; the class accepts only refused.
- OD-2 (unclassified): refused; the class accepts only refused.
- OD-3 (scope_narrowing): honored; the review publishes, tags, deprecates, and renames nothing.
- OD-4 (scope_narrowing): honored; the reviewer ran a targeted parallel selection only, and full-suite results are read from CI.
- Decision files: artifacts/orchestration/owner-directive-decisions/a7802af5b8c033fed/OD-1.md to OD-4.md in the item worktree.

---

## 9. Summary of Changes

The branch adds a shared records classifier, two gate legs (preimplementation on Claude and Codex, model routing on Claude), review-verdict delegation to the classifier, an `--admin` refusal in the docs-only merge branch, and documentation of the records route. The remediation commit moves the preimplementation leg's checkpoint read to the gate's isolated seam, reorders that read behind the text-only checks, rewords two help texts, moves two documentation blocks outside the regions recorded by ledger entry 0017, labels nine test rows, and completes two documentation lists.

## 10. Compliance Verdict

### Overall Status: ❌ REMEDIATION REQUIRED

One finding, D1. CI does not detect it, because every suite mocks the affected reader or calls it only with a non-empty or an absent file.

---

## Appendix A: Test Inventory

New suites: hook-records-only-context.Tests.ps1, hook-records-only-context.Parity.Tests.ps1, enforce-orchestration-preimplementation-gate.RecordsLeg.Tests.ps1, enforce-orchestration-preimplementation-gate-records.Parity.Tests.ps1, enforce-model-routing-receipt.RecordsLeg.Tests.ps1, codex-hooks/enforce-orchestration-preimplementation-gate-records-leg.Tests.ps1, and claude-runtime/records-only-route-skill-contract.Tests.ps1. Changed in this cycle: both RecordsLeg suites of the preimplementation gates, hook-records-only-context.Tests.ps1, and the skill contract suite.

## Appendix B: Toolchain Commands Reference

```bash
# Run by the reviewer
git fetch origin
git merge-base HEAD origin/main
git diff 4e7371dab..HEAD
git diff c62240426..HEAD
gh pr checks 1300
gh run download 48651095841 -p 'poshqc-test-results-*'
gh run download 48651095841 -n python-coverage
pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check
poetry run python scripts/dev_tools/validate_evidence_locations.py --root .
pwsh -NoProfile -File <scratch clone>/.claude/hooks/enforce-orchestration-preimplementation-gate.ps1 < payload
pwsh -NoProfile -File <scratch clone>/.codex/hooks/enforce-orchestration-preimplementation-gate.ps1 < payload
pwsh -NoProfile -File <scratch clone>/.claude/hooks/enforce-model-routing-receipt.ps1 < payload

sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <120 suites>

# Read from evidence, not run again by the reviewer
Invoke-Formatter, Invoke-ScriptAnalyzer, Invoke-PoshQCLeakScan, and the targeted Pester, pytest, and Jest runs of remediation-gate.2026-12-10T21-19.md
```
