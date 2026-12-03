# Policy Compliance Audit: marketplace-trusted-publishing (#724)

**Audit Date:** 2026-12-03
**Code Under Test:** merge base `7946c1f073150d3d2050e2aa36bb39f7940796f4` of `origin/main` and reviewed head `d8ec28f60700b0a010ba9425993d618ba135ae2f`; the diff between them lists the changed files

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|----------|--------------|-------|-------------|-------------------|---------------------|-------------------|
| PowerShell | 1 file (new test, 118 lines) | 32507 tests, 7 new | PASS 32485 pass, 0 fail | 96.95% lines | 96.95% lines | N/A - no production file changed |

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: N/A - zero changed TypeScript files in the branch diff
- TypeScript post-change coverage artifact: N/A - zero changed TypeScript files in the branch diff
- PowerShell baseline coverage artifact: `.dev/active/0724-marketplace-trusted-publishing/evidence/baseline/pester-baseline.2026-12-03T18-04.md`
- PowerShell post-change coverage artifact: `.dev/active/0724-marketplace-trusted-publishing/evidence/qa-gates/final-qc-pester.2026-12-03T18-32.md`
- Per-language comparison summary: `### 1.2.1 Per-Language Coverage Comparison` and `.dev/active/0724-marketplace-trusted-publishing/evidence/qa-gates/coverage-comparison.2026-12-03T18-33.md`

The changed PowerShell file is a Pester test; the production source set is unchanged, so the repo-wide figure is the governing coverage metric.

---

## Executive Summary

The branch moves the `publish` job of `.github/workflows/publish-extension.yml` from a personal access token to Marketplace Trusted Publishing. It adds job-level permissions (`contents: read`, `id-token: write`), changes the publish command to `npx --yes @vscode/vsce publish --oidc`, keeps the tag guard, and adds no `environment:` key. It updates `README.md` and `extensions/drm-copilot/PUBLISHING.md`, and adds the Pester suite `tests/scripts/workflows/PublishExtensionWorkflow.Tests.ps1` (7 cases). Evidence was read from the feature folder; no format, lint, or full test run was repeated.

**Policy documents evaluated:**
- PASS `general-code-change.md`
- PASS `general-unit-test.md`
- PASS `tonality.md`
- PASS `quality-tiers.md` (applicable because `quality-tiers.yml` exists; no project added, so no classification change)

**Language-specific policies evaluated:**
- PASS `powershell.md` (one test file)
- N/A Python, TypeScript, C#, Bash: zero changed files in those languages; the branch adds no Python (`git diff --name-only` lists no `.py` path)
- PASS `ci-workflows.md` (workflow permission scope, no secret reference)

**Temporary artifacts cleanup:**
- PASS No temporary or one-time scripts are in the branch diff.
- PASS No ongoing tooling script was added.

Evidence-location compliance, documentation-surface, file-size, and vendored-coverage checks produced no finding.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Independence** | PASS | Seven `It` cases read shared immutable `$script:` text built in `BeforeAll`; no case mutates state. |
| **Isolation** | PASS | One invariant per case, named for the invariant. |
| **Fast Execution** | PASS | Text-only assertions; no process, network, or file write. Full gate wall-clock 780.76 s for 32507 tests (`final-qc-pester` artifact). |
| **Determinism** | PASS | Reads the workflow file from a fixed path relative to `$PSScriptRoot`; no clock, randomness, or network. |
| **Readability & Maintainability** | PASS | Header comment states purpose and location rationale; descriptive `It` names. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Baseline Coverage Documented** | PASS | **Baseline:** 96.95% lines (49741 covered, 1563 missed) from `evidence/baseline/pester-baseline.2026-12-03T18-04.md`. |
| **No Coverage Regression** | PASS | **Post-change coverage:** 96.95% lines, read from the single full gate run `final-qc-pester.2026-12-03T18-32.md`. **Change:** 0.00% against the `Phase 0 baseline`. |
| **Changed Files Meet Thresholds** | PASS | Repo-wide 96.95% against the 85% line threshold. PowerShell has no branch figure and no branch threshold applies. No production file changed. |
| **New Code Coverage** | PASS | The only new code is a test file; no production code added, so no per-file new-code figure exists. The repo-wide figure is unchanged. |
| **Comprehensive Coverage** | PASS | Workflow invariants asserted: job permissions (2), no top-level permissions, publish command, no PAT reference, tag guard, no environment key. |
| **Positive Flows** | PASS | Cases for permissions, command, and tag guard assert presence. |
| **Negative Flows** | PASS | Cases for no top-level permissions, no `--pat`/`VSCE_PAT`, and no `environment:` assert absence. |
| **Edge Cases** | PASS | Word-bounded `--pat\b` pattern; job-block and step-block partitioning prevents a match in the `test` job. |
| **Error Handling** | PASS | `Resolve-Path` fails the suite if the workflow file moves; guard `Should -BeGreaterThan 0` and `-Not -BeNullOrEmpty` assertions defeat an empty partition passing negative checks. |
| **Concurrency** | N/A | Text assertion suite. |
| **State Transitions** | N/A | Stateless. |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 96.95% lines (from the `Phase 0 baseline` artifact) -> Post-change: 96.95% lines. Change: 0.00% lines. New/changed-code coverage: 96.95% (repo-wide gate figure; the only new file is a test, so no production line was added or changed). Disposition: PASS. Evidence: `.dev/active/0724-marketplace-trusted-publishing/evidence/qa-gates/coverage-comparison.2026-12-03T18-33.md`, `.dev/active/0724-marketplace-trusted-publishing/evidence/qa-gates/final-qc-pester.2026-12-03T18-32.md`.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Clear Failure Messages** | PASS | Regex `Should -Match` failures print the partition text; names identify the invariant. |
| **Arrange-Act-Assert Pattern** | PASS | `BeforeAll` arranges; each `It` asserts on the arranged text. |
| **Document Intent** | PASS | File header comments and `It` names. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Avoid External Dependencies** | PASS | No network, process, or YAML module. |
| **Use Mocks/Stubs** | N/A | Nothing to mock; read-only file read of a repository file. |
| **Environment Stability** | PASS | No temporary file creation in the suite. |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Pre-submission Review** | PASS | This audit; the executor self-review is `evidence/qa-gates/self-review.2026-12-03T18-35.md`. |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Clarify the objective** | PASS | `spec.md` states the root cause: PAT authentication retired. |
| **Read existing change plans** | PASS | `plan.2026-12-03T12-39.md`; 15 of 15 task checkboxes ticked. |
| **Document the plan** | PASS | Plan and `evidence/other/preflight-fixes.2026-12-03T17-52.md`. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Simplicity first** | PASS | Three-line workflow change; text-based test with no YAML parser. |
| **Reusability** | PASS | Follows the technique of `PublishMcpNpmWorkflow.Tests.ps1`. |
| **Extensibility** | PASS | Job and step partitions are keyed by id and name. |
| **Separation of concerns** | PASS | Test only reads; docs and workflow are separate files. |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Cohesive modules** | PASS | One suite for one workflow. |
| **At or below the 800-line hard limit** | PASS | Logical lines: test file 118; no covered file at or above 700 lines; no baseline file edit (`config/file-size-baseline.json` not in the diff). |
| **Public vs internal** | N/A | No public API. |
| **No circular dependencies** | N/A | No module imports. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Descriptive names** | PASS | e.g. `publish job declares permissions id-token write`. |
| **Docs/docstrings** | PASS | Header comment block. |
| **Comment why, not what** | PASS | Comments state the location rationale (issue #526) and the partition rules. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|------------|--------|----------|
| **1. Formatting** | PASS | `final-qc-static-powershell.2026-12-03T18-18.md`: format exit 0, 0 changes. |
| **2. Linting** | PASS | Same artifact: PSScriptAnalyzer 0 findings. |
| **3. Type checking** | N/A | Not applicable for PowerShell. |
| **4. Testing** | PASS | `final-qc-pester.2026-12-03T18-32.md`: exit 0, 32485 pass, 0 fail. |
| **Full toolchain loop** | PASS | Static and full test artifacts clean at one pass. |
| **Explicit reporting** | PASS | Evidence artifacts carry Timestamp, Command, EXIT_CODE, Output Summary. |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Summarize changes** | PASS | Section 9. |
| **Design choices explained** | PASS | `spec.md` decisions D-3 (unpinned vsce) and the no-environment invariant. |
| **Update supporting documents** | PASS | `README.md` and `PUBLISHING.md` updated. Tonality: factual, neutral wording, no hyperbole (read in the diff). |
| **Provide next steps** | PASS | `spec.md` Rollout: owner tags the next release. |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3B: PowerShell Code Change Policy Compliance

#### 3B.1 Tooling & Baseline

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Formatting with Invoke-Formatter** | PASS | Static artifact: 0 changes. |
| **Linting with PSScriptAnalyzer** | PASS | Static artifact: 0 findings. |
| **Fix all findings** | PASS | No findings. |
| **PowerShell 5.1 & 7.6+ compatible** | PASS | Uses `Get-Content`, `Resolve-Path`, `[regex]`, `[array]::IndexOf`; no 7-only syntax (no ternary, no `??`). Inspected by reading the file. |

#### 3B.2 PowerShell Design & Safety

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Advanced functions** | N/A | Test file. |
| **Parameter validation** | N/A | Test file. |
| **Avoid global state** | PASS | `$script:` scope only; `Set-StrictMode -Version Latest` present. |
| **Error handling** | PASS | `Resolve-Path` throws on a moved workflow. |

#### 3B.3 Structure, Naming, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Cohesive and at or below the 800-line hard limit** | PASS | 118 logical lines. |
| **Approved verbs** | N/A | No function defined. |
| **Comment why** | PASS | Comments give rationale. |

#### 3B.4 Running the Toolchain

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Step 1: Format** | PASS | Static artifact. |
| **Step 2: Analyze** | PASS | Static artifact. |
| **Step 3: Type check** | N/A | Not applicable for PowerShell. |
| **Step 4: Test** | PASS | Full gate exit 0. |
| **Rerun loop if needed** | PASS | One pass recorded. |

---

## 4. Language-Specific Unit Test Policy Compliance

### Section 4B: PowerShell Unit Test Policy Compliance

#### 4B.1 Framework and Scope

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Use Pester v6.x** | PASS | `Describe`, `BeforeAll`, `It`, `Should -Match`. |
| **Use PoshQC Configuration** | PASS | Launcher `run-test-suite.sh pester` used; file placed under `tests/scripts/workflows/`, a discovered root. |
| **PowerShell 5.1 & 7.6+ Compatible** | PASS | See 3B.1. |

#### 4B.2 Test Style and Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Focused Unit Tests** | PASS | 7 cases, one invariant each. |
| **Test Behavior Over Implementation** | PASS | Asserts the workflow's authentication contract. |
| **Mocking Used Sparingly** | PASS | No mocks. |
| **Organization** | PASS | **Test file:** `tests/scripts/workflows/PublishExtensionWorkflow.Tests.ps1`; **Code file:** `.github/workflows/publish-extension.yml`; it sits beside the sibling `PublishMcpNpmWorkflow.Tests.ps1`. |

#### 4B.3 Naming and Readability

| Requirement | Status | Evidence |
|------------|--------|----------|
| **File Naming** | PASS | `*.Tests.ps1`. |
| **Describe/Context/It Structure** | PASS | 1 Describe, 7 It. |
| **Logical Grouping** | PASS | Single Describe for one workflow. |
| **Docstrings/Comments** | PASS | Header block. |

#### 4B.4 Running the Toolchain

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Use PoshQCTest Command** | PASS | Launcher over `Invoke-PoshQCParallelTest`, 8 workers. |
| **No Alternative Test Runners** | PASS | Pester only. |

---

## 5. Test Coverage Detail

### publish-extension.yml invariants (7 tests)

| Test Name | Scenario Type | Lines Covered | Status |
|-----------|--------------|---------------|--------|
| publish job declares permissions contents read | Positive | n/a (text assertion) | PASS |
| publish job declares permissions id-token write | Positive | n/a | PASS |
| workflow declares no top-level permissions key | Negative | n/a | PASS |
| publish step runs vsce publish --oidc | Positive | n/a | PASS |
| workflow contains neither --pat nor VSCE_PAT | Negative | n/a | PASS |
| publish step keeps the tag guard | Positive | n/a | PASS |
| publish job declares no environment key | Negative | n/a | PASS |

**Discrimination evidence:** `evidence/regression-testing/fail-before.2026-12-03T18-09.md` records 3 pass and 4 fail against the unfixed workflow. The four failing cases are the ones that guard changed behavior (both permission keys, the command, the PAT absence). The three passing cases guard invariants that hold before and after (no top-level permissions, tag guard, no environment key). I read the regex of each case: permissions regexes anchor at six spaces under a four-space `permissions:` key; the environment regex anchors at four spaces within the `publish` job block; the tag-guard regex requires the exact `startsWith(github.ref, 'refs/tags/v')` line within the step block. A live mutation probe was attempted in a scratch copy but the test-execution policy hook denied a direct Pester run outside the launcher, so the three pass-before cases are judged by regex inspection only (assumption, not a finding).

**Not covered:** None applicable.

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|--------|-------|--------|
| Total Tests | 32507 (22 disabled) | PASS |
| Tests Passed | 32485 | PASS |
| Tests Failed | 0 | PASS |
| Execution Time | 780.76 s total (parallel, 8 workers) | PASS |
| Test File Size | 118 logical lines | PASS at or below 800 lines |
| Code Coverage | 96.95% lines; no branch figure for PowerShell | PASS |

---

## 7. Code Quality Checks

**For PowerShell:**

| Check | Command | Result | Status |
|-------|---------|--------|--------|
| Invoke-Formatter | `run_poshqc_format` | exit 0, 0 changes | PASS |
| PSScriptAnalyzer | `Invoke-ScriptAnalyzer -Recurse` over `tests/scripts/workflows` | 0 findings | PASS |
| Pester Tests | `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester` | exit 0, 32485 pass, 0 fail | PASS |

**Notes:** Evidence-location scan: the branch diff contains no path under `artifacts/baselines/`, `artifacts/qa/`, `artifacts/evidence/`, or `artifacts/coverage/`. A search of the feature folder for absolute user paths and host names returned no match. Evidence files are append-only in the diff (all status `A`, none modified or deleted). `docs/documentation-estate/docs-profile.json` is absent, so the documentation-surface check does not apply. `.push-down-manifest.json` is not in the diff and no coverage exclusion entry changed.

---

## CI Cross-check

| Check | Claimed outcome | Claimed figure | Head | Source |
|-------|-----------------|----------------|------|--------|
| Pester full gate (local launcher) | pass | 32485 pass, 0 fail, 96.95% lines | d8ec28f60700b0a010ba9425993d618ba135ae2f | `evidence/qa-gates/final-qc-pester.2026-12-03T18-32.md` |
| PowerShell format and analyzer | pass | 0 changes, 0 findings | d8ec28f60700b0a010ba9425993d618ba135ae2f | `evidence/qa-gates/final-qc-static-powershell.2026-12-03T18-18.md` |
| `publish-extension.yml` PR run | pass (pending) | no PR run exists yet at review time | d8ec28f60700b0a010ba9425993d618ba135ae2f | AC-7; pending-CI, resolved at S9 |

---

## 8. Gaps and Exceptions

### Identified Gaps
- AC-7 green PR run of `publish-extension.yml` is CI-dependent and pending until the PR exists. It is not a policy failure and not a blocking finding.
- Observation D-5 (non-blocking): `evidence/other/preflight-fixes.2026-12-03T17-52.md` carries stamp 17-52 while the recorded write time was 17:49Z. Evidence is append-only and the file was not rewritten, so the filename stays; the deviation is recorded here.

### Approved Exceptions
**None.** No exceptions needed.

### Removed/Skipped Tests
**None.** All planned tests implemented.

---

## 9. Summary of Changes

The `publish` job authenticates with Marketplace Trusted Publishing (`id-token: write`, `vsce publish --oidc`) in place of a retired PAT, the two documents describe the new flow, and a seven-case Pester suite pins the workflow invariants.

---

## 10. Compliance Verdict

### Overall Status: FULLY COMPLIANT

Every audited policy passes. No blocking finding. One observation (D-5) and one pending-CI criterion (AC-7) are recorded.

### Metrics Summary

- PASS 32485 of 32485 counted passing, 0 failing
- PASS 96.95% repo-wide line coverage, unchanged from baseline
- PASS test file located under the mirrored `tests/scripts/workflows/` tree
- PASS format and analyzer clean

### Recommendation

**Ready for merge** after the PR run of `publish-extension.yml` is green (AC-7).

---

## Appendix A: Test Inventory

### Complete Test List

1. publish-extension.yml workflow invariants › publish job declares permissions contents read
2. publish-extension.yml workflow invariants › publish job declares permissions id-token write
3. publish-extension.yml workflow invariants › workflow declares no top-level permissions key
4. publish-extension.yml workflow invariants › publish step runs vsce publish --oidc
5. publish-extension.yml workflow invariants › workflow contains neither --pat nor VSCE_PAT
6. publish-extension.yml workflow invariants › publish step keeps the tag guard
7. publish-extension.yml workflow invariants › publish job declares no environment key

---

## Appendix B: Toolchain Commands Reference

**For PowerShell:**
```powershell
# Testing (through the launcher)
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
```

---

**Audit Completed By:** feature-review agent
**Audit Date:** 2026-12-03
**Policy Version:** Current (as of audit date)
