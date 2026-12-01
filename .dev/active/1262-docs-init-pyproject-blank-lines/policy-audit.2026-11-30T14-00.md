# Policy Compliance Audit: docs-init pyproject blank lines (#1262)

**Audit Date:** 2026-11-30
**Code Under Test:** merge base `638a6e79b720c872c089aa8d68fa4f761a451ae3` of the base branch and reviewed head `495990eb492b8f06bbfe2d0966d2a3fac839d629`; the diff between them lists the changed files

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|----------|--------------|-------|-------------|-------------------|---------------------|-------------------|
| PowerShell | 5 files | 30633 tests | ✅ 30611 pass, 0 fail, 22 disabled | 96.92% lines (48467 covered, 1542 missed) | 96.92% lines (48467 covered, 1542 missed) | 97.83% (DocsProfileSourceRoot.psm1, one attribute added, no line added) |

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: N/A - zero changed TypeScript files
- TypeScript post-change coverage artifact: N/A - zero changed TypeScript files
- PowerShell baseline coverage artifact: `.dev/active/1262-docs-init-pyproject-blank-lines/evidence/baseline/pester-gate.2026-11-30T13-21.md`
- PowerShell post-change coverage artifact: `.dev/active/1262-docs-init-pyproject-blank-lines/evidence/qa-gates/final-qc-pester.2026-11-30T13-56.md`, with the raw report `artifacts/pester/powershell-coverage.xml`
- Per-language comparison summary: `.dev/active/1262-docs-init-pyproject-blank-lines/evidence/qa-gates/coverage-comparison.2026-11-30T13-56.md` and section 1.2.1

---

## Executive Summary

The change adds `[AllowEmptyString()]` to the `-Line` parameter of `Get-DocsProfileTomlKeyValue` in `.claude/lib/docs/DocsProfileSourceRoot.psm1` and to its bundle copy, and adds eight Pester cases in three existing test files. The full-branch diff against the merge base was audited: two module files (one changed line each), three test files (additions only), and feature-folder documents and evidence. Read independently: the two module copies share one SHA-256 (`21133d75...a045a`), contain zero CR bytes, and begin `3c 23 0a` (no BOM). The final-QC static artifact records format drift 0 and PSScriptAnalyzer findings 0; the Pester gate at head records 30633 tests, 0 failures, 0 errors. The review audited the full branch diff and received no scope narrowing.

**Policy documents evaluated:**
- ✅ `general-code-change.md`
- ✅ `general-unit-test.md`

**Language-specific policies evaluated:**
- ❌ N/A Python (no Python file changed)
- ✅ `powershell.md` code change and unit test rules
- ❌ N/A Bash (no bash file changed)
- ❌ N/A JSON (no JSON file changed)

Coverage figures are identical before and after: the production change is an attribute on an existing line, and the new tests exercise behavior without adding executable lines.

**Temporary artifacts cleanup:**
- ✅ No temporary or one-time script is committed; the branch diff holds only the module copies, three test files, and feature-folder documents.
- ✅ No ongoing tooling script was added.
- Executor scratch wrappers lived under the scratch directory and are not in the diff.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Independence** - Tests run in any order | ✅ PASS | Each new case builds its own in-memory pyproject text and list-file scriptblock; no shared mutable state. The Pester gate ran under parallel workers with 0 failures. |
| **Isolation** - Each test targets single behavior | ✅ PASS | One behavior per case: four selection cases (two forms by two line endings), a does-not-throw case, a retains-src precedence case, one command-level and one dispatcher-level case. |
| **Fast Execution** - Tests complete quickly | ✅ PASS | The three touched files plus consumers ran in a parallel launcher run with 98 tests in the pass-after record; no slow case is introduced. |
| **Determinism** - Consistent results | ✅ PASS | Fixtures are literal strings; no clock, random input, or I/O. |
| **Readability & Maintainability** - Clear structure | ✅ PASS | Descriptive names referencing issue 1262; one regression comment in the source-root file; command-level and dispatcher tests carry Arrange, Act, Assert comments. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Baseline Coverage Documented** | ✅ PASS | **Baseline:** 96.92% lines repo-wide (48467 covered, 1542 missed); DocsProfileSourceRoot.psm1 97.83% (45 covered, 1 missed), read from the Phase 0 baseline artifact<br>**Command:** launcher pester suite (one `Invoke-PoshQCParallelTest`, 8 workers)<br>**Artifact:** `.dev/active/1262-docs-init-pyproject-blank-lines/evidence/baseline/pester-gate.2026-11-30T13-21.md`<br>**Timestamp:** 2026-11-30 13:21 UTC |
| **No Coverage Regression** | ✅ PASS | **Post-change coverage:** 96.92% lines repo-wide; DocsProfileSourceRoot.psm1 97.83%, read from the single final-QC gate run<br>**Change:** 0.00% against the Phase 0 baseline; 8 new tests, 0 new failures<br>**Status:** No regression. I read `artifacts/pester/powershell-coverage.xml` at head: root LINE counter missed=1542 covered=48467, written 08:56 local (13:56 UTC), after the production commit (08:40 local) and before the evidence-only head commit (08:57 local). |
| **Changed Files Meet Thresholds** | ✅ PASS | **Post-change coverage:** DocsProfileSourceRoot.psm1 97.83% lines<br>**Thresholds:** 85% line; the branch threshold does not apply to PowerShell because Pester reports no branch counter<br>**Status:** The one covered production file meets the threshold. The bundle copy is byte-identical and outside the coverage population by design of the measured paths. |
| **New Code Coverage ≥90%** | ✅ PASS | **New/modified files:** the two module copies (one attribute, no executable line added)<br>**New code coverage:** the changed parameter line sits in a function whose body is executed by the new cases; the file figure is 97.83%<br>**Calculation method:** diff of one changed line plus per-file report; the fail-before run shows 7 new cases fail without the attribute, so the new behavior is exercised |
| **Comprehensive Coverage** | ✅ PASS | `Get-DocsProfileSourceRootDefault` and `Get-DocsProfileTomlKeyValue` (via it): six cases; `Invoke-DocsInitCommand`: one case; `Invoke-DocsCommandCli init`: one case. Untested: none in the changed behavior. |
| **Positive Flows** - Valid inputs | ✅ PASS | Four selection cases return the package directory for `tool.poetry.packages` include and `project.name`, each in LF and CRLF text; the command case previews planned writes and exits 0; the dispatcher case exits 0. |
| **Negative Flows** - Invalid inputs | ✅ PASS | The retains-src case checks precedence when `src` lists a file (pyproject text is not used). Pre-existing negative cases for absent or malformed pyproject remain unchanged and passing. |
| **Edge Cases** - Boundary conditions | ✅ PASS | Blank lines between tables, blank lines inside tables, LF and CRLF endings, empty `src`, and a listed package directory. |
| **Error Handling** - Error paths | ✅ PASS | The does-not-throw case asserts the former `ParameterBindingValidationException` no longer occurs; the dispatcher case asserts exit 0 instead of 3 (DOCS_CLI_RUNTIME). |
| **Concurrency** - If applicable | ✅ PASS | Not applicable to a parameter attribute; tests ran under parallel workers without interference. |
| **State Transitions** - If applicable | ✅ PASS | Not applicable; the function is stateless. |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 96.92% lines (from the Phase 0 baseline artifact) -> Post-change: 96.92% lines. Change: 0.00% lines delta. New/changed-code coverage: 97.83%. Disposition: PASS. Evidence: `.dev/active/1262-docs-init-pyproject-blank-lines/evidence/baseline/pester-gate.2026-11-30T13-21.md`, `.dev/active/1262-docs-init-pyproject-blank-lines/evidence/qa-gates/final-qc-pester.2026-11-30T13-56.md`, `.dev/active/1262-docs-init-pyproject-blank-lines/evidence/qa-gates/coverage-comparison.2026-11-30T13-56.md`.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Clear Failure Messages** | ✅ PASS | Fail-before record shows the binding message `Cannot bind argument to parameter 'Line' because it is an empty string` and `Expected 0, but got 3`; assertions are specific (`Should -BeExactly`, `Should -Be 0`). |
| **Arrange-Act-Assert Pattern** | ✅ PASS | Command and dispatcher tests carry labelled phases; function tests are two-line arrange and assert in the file's existing style. |
| **Document Intent** | ✅ PASS | Names state the scenario and the issue number; the `-ForEach` case uses `<Name>` and `<Eol>` templates. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Avoid External Dependencies** | ✅ PASS | None: in-memory fixtures and a stubbed context. |
| **Use Mocks/Stubs** | ✅ PASS | `New-TestListFile` and `New-DocsTestContext` are existing in-memory fixture factories; no new mock. |
| **Environment Stability** | ✅ PASS | Grep of the changed test file for TestDrive, GetTempFileName, and New-TemporaryFile returned no hit; CRLF text is built with a string replace in memory. No prohibited temporary file. |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Pre-submission Review** | ✅ PASS | The executor self-review at `.dev/active/1262-docs-init-pyproject-blank-lines/evidence/qa-gates/self-review.2026-11-30T13-58.md` and this audit; no outstanding item. |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Clarify the objective** | ✅ PASS | Issue 1262 and `spec.md` state the defect and root cause (line 68, missing `[AllowEmptyString()]`). |
| **Read existing change plans** | ✅ PASS | `plan.2026-11-30T07-54.md` exists; its checkboxes are ticked (0 open, 19 ticked) in the head commit. |
| **Document the plan** | ✅ PASS | The plan and the baseline artifacts (static, Pester, file size) precede the edits. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Simplicity first** | ✅ PASS | One attribute on one parameter; the diff of the module is one line per copy. |
| **Reusability** | ✅ PASS | Existing fixture factories reused; the rest of `.claude/lib` already carries the same attribute pattern per the defect-class assessment. |
| **Extensibility** | ✅ PASS | No public interface change; binding is widened for an empty string only. |
| **Separation of concerns** | ✅ PASS | Pure parsing helper untouched in logic. |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Cohesive modules** | ✅ PASS | Edits land in the existing module and its mirrored test files. |
| **At or below the 800-line hard limit** | ✅ PASS | Logical line counts at head: `DocsProfileSourceRoot.Tests.ps1` 117, `DocsProfileCommands.Tests.ps1` 413, `Invoke-DocsCommand.Tests.ps1` 525, module 164 (each copy). None reaches 700; no baseline entry changed (`config/file-size-baseline.json` not in the diff). The 500-line guidance tier produces no finding. |
| **Public vs internal** | ✅ PASS | `Test-DocsScannerPunct` was traced: not in the `Export-ModuleMember` list of `DocsScannerCommon.psm1`, and every call site in that file passes a literal array of non-empty punctuator strings (lines 174, 177, 178, 207, 213, 214, 246). |
| **No circular dependencies** | ✅ PASS | No import change. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Descriptive names** | ✅ PASS | Test names state scenario and expected result. |
| **Docs/docstrings** | ✅ PASS | No new function; the existing help is unchanged. |
| **Comment why, not what** | ✅ PASS | One comment: `Regression for issue 1262: a blank pyproject line is an empty string in the source-line array.` |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|------------|--------|----------|
| **1. Formatting** | ✅ PASS | **Command:** `run_poshqc_format` plus Invoke-Formatter drift check, per the final-QC static artifact<br>**Result:** FORMAT_DRIFT_COUNT=0; no file changed by the formatter |
| **2. Linting** | ✅ PASS | **Command:** Invoke-ScriptAnalyzer with `pssa.settings.psd1`<br>**Result:** PSSA_FINDING_COUNT=0 on the five changed files |
| **3. Type checking** | ✅ PASS | Not applicable for PowerShell. |
| **4. Testing** | ✅ PASS | **Command:** launcher pester suite<br>**Result:** tests=30633, failures=0, errors=0, disabled=22 |
| **Full toolchain loop** | ✅ PASS | One pass with no change and no failure per `final-qc-static-powershell.2026-11-30T13-56.md`. |
| **Explicit reporting** | ✅ PASS | Commands and results are recorded under the feature folder `evidence/qa-gates/`. |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Summarize changes** | ✅ PASS | Commit `f7c597fd4` and the feature-folder records. |
| **Design choices explained** | ✅ PASS | The defect-class assessment records the decision to leave `Test-DocsScannerPunct` unchanged. |
| **Update supporting documents** | ✅ PASS | `spec.md` and the plan updated; no user documentation describes the binding. |
| **Provide next steps** | ✅ PASS | Open the PR; pending-CI items listed in the feature audit. |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3B: PowerShell Code Change Policy Compliance

#### 3B.1 Tooling & Baseline

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Formatting with Invoke-Formatter** | ✅ PASS | FORMAT_DRIFT_COUNT=0 (final-QC static artifact). |
| **Linting with PSScriptAnalyzer** | ✅ PASS | PSSA_FINDING_COUNT=0 (final-QC static artifact). |
| **Fix all findings** | ✅ PASS | No finding to fix. The baseline record notes one transient analyzer null-reference that was retried to a clean result. |
| **PowerShell 5.1 & 7.6+ compatible** | ✅ PASS | `[AllowEmptyString()]` is available in both versions. |

#### 3B.2 PowerShell Design & Safety

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Advanced functions** | ✅ PASS | Existing `CmdletBinding`/parameter attributes unchanged apart from the added attribute. |
| **Parameter validation** | ✅ PASS | `Mandatory` and `AllowEmptyCollection` retained; the empty string is allowed only for `-Line`, whose empty elements are blank source lines. |
| **Avoid global state** | ✅ PASS | No global state touched. |
| **Error handling** | ✅ PASS | Behavior for non-blank input is unchanged. |

#### 3B.3 Structure, Naming, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Cohesive and at or below the 800-line hard limit** | ✅ PASS | See 2.3. |
| **Approved verbs** | ✅ PASS | No new function. |
| **Comment why** | ✅ PASS | See 2.4. |

#### 3B.4 Running the Toolchain

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Step 1: Format** | ✅ PASS | See 2.5. |
| **Step 2: Analyze** | ✅ PASS | See 2.5. |
| **Step 3: Type check** | N/A | Not applicable for PowerShell. |
| **Step 4: Test** | ✅ PASS | See 2.5. |
| **Rerun loop if needed** | ✅ PASS | No rerun required. |

---

## 4. Language-Specific Unit Test Policy Compliance

### Section 4B: PowerShell Unit Test Policy Compliance

#### 4B.1 Framework and Scope

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Use Pester v6.x** | ✅ PASS | `Describe`, `It`, and `-ForEach` data-driven cases; the launcher uses the repository Pester configuration. |
| **Use PoshQC Configuration** | ✅ PASS | `Invoke-PoshQCParallelTest` through the launcher, 8 workers. |
| **PowerShell 5.1 & 7.6+ Compatible** | ✅ PASS | Constructs used are available in both versions. |

#### 4B.2 Test Style and Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Focused Unit Tests** | ✅ PASS | Six cases on the source-root function, one each at command and dispatcher level. |
| **Test Behavior Over Implementation** | ✅ PASS | Assertions check returned directory, exit code, and write log, not internals. |
| **Mocking Used Sparingly** | ✅ PASS | No new mock. |
| **Organization** | ✅ PASS | **Test files:** `tests/scripts/claude-lib/docs/DocsProfileSourceRoot.Tests.ps1`, `DocsProfileCommands.Tests.ps1`, `Invoke-DocsCommand.Tests.ps1`<br>**Code file:** `.claude/lib/docs/DocsProfileSourceRoot.psm1` and the docs command modules; structure mirrors the code location. |

#### 4B.3 Naming and Readability

| Requirement | Status | Evidence |
|------------|--------|----------|
| **File Naming** - *.Tests.ps1 | ✅ PASS | Existing files extended. |
| **Describe/Context/It Structure** | ✅ PASS | One new `Describe` with three `It` blocks (the first data-driven over four rows), plus one `It` in each of two existing `Describe` blocks. |
| **Logical Grouping** | ✅ PASS | Blank-line regression cases grouped in one `Describe`. |
| **Docstrings/Comments** | ✅ PASS | Names are self-documenting. |

#### 4B.4 Running the Toolchain

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Use PoshQCTest Command** | ✅ PASS | `Invoke-PoshQCParallelTest` via the launcher. |
| **No Alternative Test Runners** | ✅ PASS | Only Pester through PoshQC; pytest used only for repository contract tests of mirrored files (16 passed). |

---

## 5. Test Coverage Detail

### Get-DocsProfileSourceRootDefault blank pyproject lines (6 tests)

| Test Name | Scenario Type | Lines Covered | Status |
|-----------|--------------|---------------|--------|
| selects the tool.poetry.packages include package directory for LF text with blank lines | Positive | module lines 62-102, 132 | ✅ |
| selects the tool.poetry.packages include package directory for CRLF text with blank lines | Edge Case | same | ✅ |
| selects the project.name package directory for LF text with blank lines | Positive | same | ✅ |
| selects the project.name package directory for CRLF text with blank lines | Edge Case | same | ✅ |
| does not throw on a blank pyproject line (issue 1262) | Error Handling | same | ✅ |
| retains src when src lists a file and pyproject text has blank lines | Negative | precedence branch | ✅ |

**Coverage:** the module reports 45 of 46 lines covered (97.83%); the one missed line is unchanged from the baseline.

**Not covered:** one pre-existing line, identical at baseline.

---

### Command-level cases (2 tests)

| Test Name | Scenario Type | Lines Covered | Status |
|-----------|--------------|---------------|--------|
| previews planned writes and exits 0 when pyproject.toml has blank lines and src lists no file (issue 1262) | Positive | init command path | ✅ |
| exits 0 for init on a pyproject.toml with blank lines and no src file (issue 1262) | Positive, end to end | dispatcher path | ✅ |

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|--------|-------|--------|
| Total Tests | 30633 | ✅ |
| Tests Passed | 30611 (22 disabled, unchanged from baseline) | ✅ |
| Tests Failed | 0 | ✅ |
| Execution Time | 922.14s total (8 workers) | ✅ Acceptable for a full suite |
| Average Time per Test | not recorded; no slow new case | ✅ |
| Discovery Time | not recorded | ✅ |
| Functions/Classes Tested | 2/2 changed functions reached by the new cases | ✅ |
| Test File Size | 117, 413, 525 logical lines | ✅ PASS below 700 |
| Code Coverage (if applicable) | 96.92% lines; no branch measure for Pester | ✅ |

---

## 7. Code Quality Checks

**For PowerShell:**

| Check | Command | Result | Status |
|-------|---------|--------|--------|
| Invoke-Formatter | `run_poshqc_format` and drift check | 0 files changed, drift 0 | ✅ |
| PSScriptAnalyzer | `Invoke-ScriptAnalyzer` with repository settings | 0 findings | ✅ |
| Pester Tests | `Invoke-PoshQCParallelTest` through the launcher | 30633 tests, 0 failures | ✅ |

**Notes:**
Format and lint were read from `evidence/qa-gates/final-qc-static-powershell.2026-11-30T13-56.md` and not re-run. The repository `CLAUDE.md` states no coverage thresholds, so the defaults (85% line, 75% branch where measured) govern. Evidence location scan: no changed path lies under `artifacts/baselines/`, `artifacts/qa/`, `artifacts/evidence/`, or `artifacts/coverage/`; all evidence sits under the feature folder `evidence/` subfolders. Documentation surface check: `docs/documentation-estate/docs-profile.json` is absent at head, so the check produces no finding. Quality tiers: `quality-tiers.yml` was not consulted as a finding source; no new project folder was added.

---

## CI Cross-check

| Check | Claimed outcome | Claimed figure | Head | Source |
|-------|-----------------|----------------|------|--------|
| PowerShell format check | pass | drift 0 | 495990eb4 | `evidence/qa-gates/final-qc-static-powershell.2026-11-30T13-56.md` |
| PowerShell lint (PSScriptAnalyzer) | pass | 0 findings | 495990eb4 | `evidence/qa-gates/final-qc-static-powershell.2026-11-30T13-56.md` |
| PowerShell tests (Pester) | pass | 30633 tests, 0 failures, 96.92% lines | 495990eb4 | `evidence/qa-gates/final-qc-pester.2026-11-30T13-56.md` |
| Mirror and bundle contract tests (pytest) | pass | 16 passed | 495990eb4 | `evidence/other/task-check.P1-T10.2026-11-30T13-34.md` |

The pull request has not been opened at review time, so no remote CI run exists for the head; the rows record local evidence and the CI result remains pending.

---

## 8. Gaps and Exceptions

### Identified Gaps

**None.** All policy requirements are met. Non-blocking observation: three Acceptance Criteria in `spec.md` carry an N/A rationale and remain unchecked as authored (see the feature audit).

### Approved Exceptions

**None.** No exceptions needed.

### Removed/Skipped Tests

**None.** All planned tests implemented.

### Rejected Scope Narrowing

None. The caller prompt did not narrow the audit scope.

---

## 9. Summary of Changes

The change lets `Get-DocsProfileTomlKeyValue` accept empty strings for `-Line`, so `docs-init` no longer exits 3 on a `pyproject.toml` that contains blank lines, and it adds eight regression tests.

---

## 10. Compliance Verdict

### Overall Status: ✅ FULLY COMPLIANT

All evaluated rows are PASS. No blocking finding was identified.

**Fail-closed reminder:** every required baseline, QA, and coverage-comparison artifact was present and read.

---

### Policy-by-Policy Summary

#### General Code Change Policy (Section 2)
- ✅ Before Making Changes: baseline artifacts precede edits
- ✅ Design Principles: one-attribute change
- ✅ Module & File Structure: all files below 700 lines
- ✅ Naming, Docs, Comments: compliant
- ✅ Toolchain Execution: one clean pass
- ✅ Summarize & Document: feature-folder records complete

#### Language-Specific Code Change Policy (Section 3)

**For PowerShell:**
- ✅ Tooling & Baseline: drift 0, findings 0
- ✅ PowerShell Design & Safety: attribute widening only
- ✅ Structure & Naming: compliant
- ✅ Toolchain: single pass

#### General Unit Test Policy (Section 1)
- ✅ Core Principles: compliant
- ✅ Coverage & Scenarios: no regression, thresholds met
- ✅ Test Structure: compliant
- ✅ External Dependencies: none, no temporary files
- ✅ Policy Audit: this document

#### Language-Specific Unit Test Policy (Section 4)

**For PowerShell:**
- ✅ Framework & Scope: Pester through PoshQC
- ✅ Test Style & Structure: focused, mirrored location
- ✅ Naming & Readability: compliant
- ✅ Toolchain: launcher run clean

---

### Metrics Summary

- ✅ 30611/30633 tests passing (22 disabled, unchanged), 0 failures
- ✅ 2/2 changed functions reached by new tests
- ✅ 96.92% repo-wide line coverage, unchanged; 97.83% on the changed module
- ✅ Test files mirror the source layout
- ✅ Format and lint clean

---

### Recommendation

**Ready for merge**

No blocking finding. Open the pull request and let CI confirm the head.

---

## Appendix A: Test Inventory

### Complete Test List

1. Get-DocsProfileSourceRootDefault blank pyproject lines › selects the tool.poetry.packages include package directory for LF text with blank lines
2. Get-DocsProfileSourceRootDefault blank pyproject lines › selects the tool.poetry.packages include package directory for CRLF text with blank lines
3. Get-DocsProfileSourceRootDefault blank pyproject lines › selects the project.name package directory for LF text with blank lines
4. Get-DocsProfileSourceRootDefault blank pyproject lines › selects the project.name package directory for CRLF text with blank lines
5. Get-DocsProfileSourceRootDefault blank pyproject lines › does not throw on a blank pyproject line (issue 1262)
6. Get-DocsProfileSourceRootDefault blank pyproject lines › retains src when src lists a file and pyproject text has blank lines
7. Invoke-DocsInitCommand › previews planned writes and exits 0 when pyproject.toml has blank lines and src lists no file (issue 1262)
8. Invoke-DocsCommandCli exit codes and output › exits 0 for init on a pyproject.toml with blank lines and no src file (issue 1262)

---

## Appendix B: Toolchain Commands Reference

**For PowerShell:**
```powershell
Import-Module ./scripts/powershell/PoshQC; Invoke-PoshQCFormat -Root .
Import-Module ./scripts/powershell/PoshQC; Invoke-PoshQCAnalyze -Root .
Import-Module ./scripts/powershell/PoshQC; Invoke-PoshQCParallelTest -Root .
```

---

**Audit Completed By:** feature-review agent
**Audit Date:** 2026-11-30
**Policy Version:** Current (as of audit date)
