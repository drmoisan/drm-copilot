# Policy Compliance Audit: marketplace-trusted-publishing (#724), second remediation (Node 22 and vsce pin)

**Audit Date:** 2026-12-03
**Code Under Test:** merge base `a70c40cf4fa4f6e8a836742f0a539d3e2369572f` of `origin/main` and reviewed head `a72f48a8e0d9a22c03e09e813e2a1ee9eef400f2`; the diff between them lists the changed files

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|----------|--------------|-------|-------------|-------------------|---------------------|-------------------|
| PowerShell | 1 file (`PublishExtensionWorkflow.Tests.ps1`, a test file, 149 logical lines) | 32510 tests, 3 new | PASS 32488 pass, 0 fail | 96.95% lines | 96.95% lines | N/A - no production file changed |

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: N/A - zero changed TypeScript files in the branch diff
- TypeScript post-change coverage artifact: N/A - zero changed TypeScript files in the branch diff
- PowerShell baseline coverage artifact: `.dev/active/0724-marketplace-trusted-publishing/evidence/baseline/pester-baseline.2026-12-03T20-21.md`
- PowerShell post-change coverage artifact: `.dev/active/0724-marketplace-trusted-publishing/evidence/qa-gates/final-qc-pester.2026-12-03T20-44.md`
- Per-language comparison summary: `### 1.2.1 Per-Language Coverage Comparison` and `.dev/active/0724-marketplace-trusted-publishing/evidence/qa-gates/coverage-comparison.2026-12-03T20-44.md`

---

## Executive Summary

The second remediation of #724 changes job `publish` of `.github/workflows/publish-extension.yml` to Node 22 and pins both vsce invocations to `@vscode/vsce@^4.1.1`, because `--oidc` exists only from vsce 4.1.1 (engines Node 22 or later) and the v2.0.3 tag run failed with an unknown-option error. The Pester suite gains three cases and one case is updated. `spec.md` gains AC-8 to AC-10 and a Revision 0.3 note. The branch diff against the merge base lists 17 paths: three modified (`.github/workflows/publish-extension.yml`, `tests/scripts/workflows/PublishExtensionWorkflow.Tests.ps1`, `spec.md`) and fourteen added under the feature folder (one plan, thirteen evidence files). I read the workflow diff, the test diff, the spec diff, and the final-QC, coverage-comparison, phase-gate, fail-before, and self-review artifacts. No toolchain was re-run (evidence-read model).

**Policy documents evaluated:**
- PASS `general-code-change.md`
- PASS `general-unit-test.md`
- PASS `tonality.md`
- PASS `quality-tiers.md` (no project added, no classification change)

**Language-specific policies evaluated:**
- PASS `powershell.md` (one test file changed)
- PASS `ci-workflows.md` (job-scoped change; pending-CI item recorded in the CI Cross-check)
- N/A Python, TypeScript, C#, Bash: zero changed source files in those languages

**Temporary artifacts cleanup:**
- PASS No temporary or one-time script is in the branch diff (the static-analysis helper lived under the scratch directory).
- PASS No ongoing tooling script was added.

Evidence-location compliance, documentation-surface, file-size, vendored-coverage, and tier-classification checks produced no finding.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Independence** | PASS | Cases read the workflow as text; the new step texts (`$script:nodeStepText`, `$script:packageStepText`) are set once in `BeforeAll` and only read. |
| **Isolation** | PASS | Each case asserts one invariant (Node floor, pin lower bound, package/publish pin equality). |
| **Fast Execution** | PASS | Ten cases over one text file; no process or network. |
| **Determinism** | PASS | Text parsing only. |
| **Readability & Maintainability** | PASS | Header comment states the Node and pin invariant; `-Because` messages on parse guards. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Baseline Coverage Documented** | PASS | **Baseline:** 96.95% lines (49741 covered, 1563 missed) from `evidence/baseline/pester-baseline.2026-12-03T20-21.md`. |
| **No Coverage Regression** | PASS | **Post-change coverage:** 96.95% lines from the single full gate run `final-qc-pester.2026-12-03T20-44.md`. **Change:** 0.00%. |
| **Changed Files Meet Thresholds** | PASS | Repo-wide 96.95% against the 85% line threshold; PowerShell has no branch figure and no branch threshold applies. No production file changed. |
| **New Code Coverage** | PASS | No production code added; the changed code file is a test. |
| **Comprehensive Coverage** | PASS | Ten invariants; four discriminated before the fix (`fail-before.2026-12-03T20-24.md`). |
| **Positive Flows** | PASS | Node floor, pinned publish command, package/publish equality. |
| **Negative Flows** | PASS | Parse-failure guards (`Should -BeTrue -Because`) and the no-PAT and no-environment cases. |
| **Edge Cases** | PASS | Quoted and unquoted `node-version`; lower bound compared as `[version]`, not as a string. |
| **Error Handling** | PASS | An absent step yields an empty string and fails `Should -Not -BeNullOrEmpty`. |
| **Concurrency** | N/A | Text assertion suite. |
| **State Transitions** | N/A | Stateless. |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 96.95% lines (from the `Phase 0 baseline` artifact) -> Post-change: 96.95% lines. Change: 0.00% lines. New/changed-code coverage: 96.95% (repo-wide gate figure; the only changed code file is a test and no production file changed). Disposition: PASS. Evidence: `.dev/active/0724-marketplace-trusted-publishing/evidence/qa-gates/coverage-comparison.2026-12-03T20-44.md`, `.dev/active/0724-marketplace-trusted-publishing/evidence/qa-gates/final-qc-pester.2026-12-03T20-44.md`, `.dev/active/0724-marketplace-trusted-publishing/evidence/baseline/pester-baseline.2026-12-03T20-21.md`.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Clear Failure Messages** | PASS | `-Because` on each parse guard. |
| **Arrange-Act-Assert Pattern** | PASS | Regex match (act) then assertions; arrange is `BeforeAll`. |
| **Document Intent** | PASS | Descriptive `It` names and header comment. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Avoid External Dependencies** | PASS | No network, process, or registry call. |
| **Use Mocks/Stubs** | N/A | Nothing to mock. |
| **Environment Stability** | PASS | No temporary file creation. |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Pre-submission Review** | PASS | `evidence/qa-gates/self-review.2026-12-03T20-46.md` has no FAIL row; this audit repeats the checks against the tree. |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Clarify the objective** | PASS | `spec.md` Revision 0.3 states the cause (unknown-option error from an older engine-compatible vsce on Node 20). |
| **Read existing change plans** | PASS | `plan.2026-12-03T15-02.md`; tasks P1-T1, T3, T4 each have a task-check record. |
| **Document the plan** | PASS | Plan plus `evidence/other/preflight-fixes.2026-12-03T20-05.md`. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Simplicity first** | PASS | Three workflow lines changed, in job `publish` only. |
| **Reusability** | PASS | Tests extend the existing step-partition helper (`$steps` map). |
| **Extensibility** | N/A | No API. |
| **Separation of concerns** | PASS | Workflow change, test change, and records in separate commits (`1bea14c55`, `1d3b1fda7`, `a72f48a8e`). |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Cohesive modules** | PASS | One workflow file, one matching test file. |
| **At or below the 800-line hard limit** | PASS | Logical line count of `PublishExtensionWorkflow.Tests.ps1` is 149 (counted with `wc -l`; the file ends with a terminator, so the logical count is 149 as well). No covered file at or above 500 lines; `config/file-size-baseline.json` is not in the diff. |
| **Public vs internal** | N/A | No public API. |
| **No circular dependencies** | N/A | No module imports. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Descriptive names** | PASS | Cases named by the invariant they pin. |
| **Docs/docstrings** | PASS | Evidence records carry Timestamp, Command, EXIT_CODE, Output Summary. |
| **Comment why, not what** | PASS | Header comment explains why Node 22 and the pin lower bound are required. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|------------|--------|----------|
| **1. Formatting** | PASS | `final-qc-static-powershell.2026-12-03T20-31.md` (0 tracked-file changes); `phase-gate.P1.2026-12-03T20-30.md` Prettier check of the workflow clean. |
| **2. Linting** | PASS | Invoke-ScriptAnalyzer over `tests/scripts/workflows`: 0 findings. |
| **3. Type checking** | N/A | PowerShell and YAML. |
| **4. Testing** | PASS | `final-qc-pester.2026-12-03T20-44.md`: full gate, exit 0, 32488 pass, 0 fail. |
| **Full toolchain loop** | PASS | One clean pass, no restart. |
| **Explicit reporting** | PASS | Each artifact carries the four required fields; each `Timestamp` equals its filename stamp (checked for all thirteen new evidence files). |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Summarize changes** | PASS | Section 9. |
| **Design choices explained** | PASS | `spec.md` Revision 0.3 supersedes D-3 and gives the reason. |
| **Update supporting documents** | PASS | `README.md` and `PUBLISHING.md` contain no Node version or vsce spec reference (searched), so no document update is needed. |
| **Provide next steps** | PASS | AC-10 PR run (S9) and the next release tag. |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3B: PowerShell Code Change Policy Compliance

#### 3B.1 Tooling & Baseline

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Formatting with Invoke-Formatter** | PASS | `final-qc-static-powershell.2026-12-03T20-31.md`. |
| **Linting with PSScriptAnalyzer** | PASS | Same artifact; 0 findings. |
| **Fix all findings** | PASS | No findings. |
| **PowerShell 5.1 & 7.6+ compatible** | PASS | Test uses `[regex]::Match`, `[version]`, and `-Because`; no 7-only syntax. |

#### 3B.2 PowerShell Design & Safety

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Advanced functions** | N/A | Test file. |
| **Parameter validation** | N/A | Test file. |
| **Avoid global state** | PASS | `$script:` scope only; `Set-StrictMode -Version Latest` retained. |
| **Error handling** | PASS | Failed regex matches are asserted with `Should -BeTrue -Because` before groups are read. |

#### 3B.3 Structure, Naming, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Cohesive and at or below the 800-line hard limit** | PASS | 149 logical lines. |
| **Approved verbs** | N/A | No function defined. |
| **Comment why** | PASS | Header block. |

#### 3B.4 Running the Toolchain

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Step 1: Format** | PASS | Static artifact. |
| **Step 2: Analyze** | PASS | Static artifact. |
| **Step 3: Type check** | N/A | Not applicable for PowerShell. |
| **Step 4: Test** | PASS | Full gate, exit 0. |
| **Rerun loop if needed** | PASS | One pass recorded. |

---

## 4. Language-Specific Unit Test Policy Compliance

### Section 4B: PowerShell Unit Test Policy Compliance

#### 4B.1 Framework and Scope

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Use Pester v6.x** | PASS | Existing suite; `Describe`/`It`/`Should` syntax. |
| **Use PoshQC Configuration** | PASS | Launcher `run-test-suite.sh pester` (`final-qc-pester.2026-12-03T20-44.md`). |
| **PowerShell 5.1 & 7.6+ Compatible** | PASS | See 3B.1. |

#### 4B.2 Test Style and Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Focused Unit Tests** | PASS | 10 cases, one invariant each. |
| **Test Behavior Over Implementation** | PASS | Asserts the Node floor and pin contract, not formatting. |
| **Mocking Used Sparingly** | PASS | No mocks. |
| **Organization** | PASS | **Test file:** `tests/scripts/workflows/PublishExtensionWorkflow.Tests.ps1`; **Code file:** `.github/workflows/publish-extension.yml`. |

#### 4B.3 Naming and Readability

| Requirement | Status | Evidence |
|------------|--------|----------|
| **File Naming** | PASS | `*.Tests.ps1`. |
| **Describe/Context/It Structure** | PASS | 1 Describe, 10 It. |
| **Logical Grouping** | PASS | Single Describe. |
| **Docstrings/Comments** | PASS | Header block. |

#### 4B.4 Running the Toolchain

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Use PoshQCTest Command** | PASS | Launcher over `Invoke-PoshQCParallelTest`. |
| **No Alternative Test Runners** | PASS | Pester only. |

---

## 5. Test Coverage Detail

### publish-extension.yml invariants (10 tests)

| Test Name | Scenario Type | Lines Covered | Status |
|-----------|--------------|---------------|--------|
| publish job declares permissions contents read | Positive | n/a (text assertion) | PASS |
| publish job declares permissions id-token write | Positive | n/a | PASS |
| workflow declares no top-level permissions key | Negative | n/a | PASS |
| publish step runs vsce publish --oidc (updated: pinned spec required) | Positive | n/a | PASS |
| publish job setup-node uses Node 22 or later (new) | Positive | n/a | PASS |
| publish step pins vsce to a range with lower bound at least 4.1.1 (new) | Positive | n/a | PASS |
| package step uses the same vsce pin as the publish step (new) | Positive | n/a | PASS |
| workflow contains neither --pat nor VSCE_PAT | Negative | n/a | PASS |
| publish step keeps the tag guard | Positive | n/a | PASS |
| publish job declares no environment key | Negative | n/a | PASS |

**Discrimination evidence:** `evidence/regression-testing/fail-before.2026-12-03T20-24.md` records 6 passed and 4 failed against the unfixed workflow (the four named cases: the updated publish-command case and the three new cases), EXIT_CODE 1 equal to ExpectedExitCode 1. `phase-gate.P1.2026-12-03T20-30.md` records 10 passed, 0 failed after the fix.

**Not covered:** None applicable.

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|--------|-------|--------|
| Total Tests | 32510 (22 disabled), full gate at the head | PASS |
| Tests Passed | 32488 (baseline 32485, plus the three new cases) | PASS |
| Tests Failed | 0 | PASS |
| Test File Size | 149 logical lines | PASS at or below 800 lines |
| Code Coverage | 96.95% lines; no branch figure for PowerShell | PASS |

---

## 7. Code Quality Checks

**For PowerShell:**

| Check | Command | Result | Status |
|-------|---------|--------|--------|
| Invoke-Formatter | `run_poshqc_format` (folder `tests/scripts/workflows`) | exit 0, 0 tracked-file changes | PASS |
| PSScriptAnalyzer | `Invoke-ScriptAnalyzer -Recurse` over `tests/scripts/workflows` | 0 findings | PASS |
| Pester Tests | `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester` | exit 0, 32488 pass, 0 fail | PASS |

**For the workflow (YAML):**

| Check | Result | Status |
|-------|--------|--------|
| Prettier check of `publish-extension.yml` | "All matched files use Prettier code style!" (`phase-gate.P1.2026-12-03T20-30.md`) | PASS |
| Matrix job `drm-copilot-extension-tests` | Read at the head: `node-version: "20"`, matrix `ubuntu-latest` and `windows-latest`, steps and triggers unchanged; the diff hunks touch only lines 50-70 inside job `publish` | PASS |
| Job `publish` | `node-version: "22"`; package run line `npx --yes @vscode/vsce@^4.1.1 package`; publish run line `npx --yes @vscode/vsce@^4.1.1 publish --oidc`; tag guard, permissions (`contents: read`, `id-token: write`), and absence of `environment:` unchanged | PASS |
| PAT references | The workflow contains neither `--pat` nor `VSCE_PAT` (read in full) | PASS |
| Mirror or generator | No mirror or generator for `publish-extension.yml`; references elsewhere are documents, the release-tag script, and tests that do not assert the node version or vsce spec (searched) | PASS |

**Notes:**
- Evidence-location scan: the branch diff contains no path under `artifacts/baselines/`, `artifacts/qa/`, `artifacts/evidence/`, or `artifacts/coverage/`; the validator script was not re-run (name scan of the diff only).
- Evidence append-only: `git diff --name-status` of the merge base against HEAD lists status `M` for three paths only (workflow, test, `spec.md`); all fourteen feature-folder files outside `spec.md` are status `A`. No earlier evidence or review artifact is modified or deleted.
- Host data: a search of the changed workflow, test, `spec.md`, the plan, and the thirteen new evidence files for `C:\Users`, `/home/`, and the user name returned no match.
- No tag, release artifact, `.vsix`, or `.push-down-manifest.json` is in the diff. `config/file-size-baseline.json` is not in the diff.
- `docs/documentation-estate/docs-profile.json` is absent, so the documentation-surface check does not apply. `quality-tiers.yml` exists; no project was added, so no tier classification change is required.
- Tonality: workflow comments, test comments, spec Revision 0.3, and evidence prose are factual and neutral.
- Rejected Scope Narrowing: none. The caller prompt stated the full branch diff as the scope.

---

## CI Cross-check

| Check | Claimed outcome | Claimed figure | Head | Source |
|-------|-----------------|----------------|------|--------|
| Pester full gate (local launcher) | pass | 32488 pass, 0 fail, 96.95% lines | a72f48a8e0d9a22c03e09e813e2a1ee9eef400f2 (no executable file changed after the gate; the later commit adds records) | `evidence/qa-gates/final-qc-pester.2026-12-03T20-44.md` |
| Static PowerShell (format, analyze) | pass | 0 changes, 0 findings | a72f48a8e0d9a22c03e09e813e2a1ee9eef400f2 | `evidence/qa-gates/final-qc-static-powershell.2026-12-03T20-31.md` |
| Phase gate P1 (format, lint, workflow-suite selection) | pass | 10 passed, 0 failed | a72f48a8e0d9a22c03e09e813e2a1ee9eef400f2 | `evidence/qa-gates/phase-gate.P1.2026-12-03T20-30.md` |
| `publish-extension.yml` PR run (`modified-workflow-needs-green-run`, `.claude/rules/ci-workflows.md`) | pass (pending) | no result read for the reviewed head | a72f48a8e0d9a22c03e09e813e2a1ee9eef400f2 | AC-10; pending-CI, resolved at S9. The workflow's `pull_request` trigger covers the workflow path, so the PR run fires. |

---

## 8. Gaps and Exceptions

### Identified Gaps
- AC-10 (PR run green, `npm ci` and `vsce package` succeed under Node 22 for job `publish`) is CI-dependent and pending. It is not a blocking finding.
- The `modified-workflow-needs-green-run` requirement is satisfied only by a green workflow run on the PR head; listed as pending-CI for S9.
- Live Marketplace publishing is proven only by the next tagged release; the PR run skips the publish step through the tag guard.

### Approved Exceptions
**None.** No exceptions needed.

### Removed/Skipped Tests
**None.**

---

## 9. Summary of Changes

Job `publish` runs Node 22 and both vsce invocations use `@vscode/vsce@^4.1.1`, so `npx` can no longer resolve an older release that lacks `--oidc`. The Pester suite gains three cases and one updated case that pin the Node floor, the pin lower bound, and the package and publish pin equality. `spec.md` records AC-8 to AC-10 and Revision 0.3.

---

## 10. Compliance Verdict

### Overall Status: FULLY COMPLIANT

Every audited policy passes. No blocking finding.

### Metrics Summary

- PASS 32488 of 32488 counted passing, 0 failing
- PASS 96.95% repo-wide line coverage, unchanged from baseline
- PASS matrix job unchanged on Node 20; no tag or release artifact; evidence append-only
- PENDING-CI AC-10 and the green PR run of `publish-extension.yml`

### Recommendation

**Ready for merge** after the PR run of `publish-extension.yml` is green at the head.

---

## Appendix A: Test Inventory

### Complete Test List

1. publish-extension.yml workflow invariants › publish job declares permissions contents read
2. publish-extension.yml workflow invariants › publish job declares permissions id-token write
3. publish-extension.yml workflow invariants › workflow declares no top-level permissions key
4. publish-extension.yml workflow invariants › publish step runs vsce publish --oidc
5. publish-extension.yml workflow invariants › publish job setup-node uses Node 22 or later
6. publish-extension.yml workflow invariants › publish step pins vsce to a range with lower bound at least 4.1.1
7. publish-extension.yml workflow invariants › package step uses the same vsce pin as the publish step
8. publish-extension.yml workflow invariants › workflow contains neither --pat nor VSCE_PAT
9. publish-extension.yml workflow invariants › publish step keeps the tag guard
10. publish-extension.yml workflow invariants › publish job declares no environment key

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
