# Policy Compliance Audit: Product rename tool and guard (#1250)

---

**Audit Date:** 2026-12-06
**Code Under Test:** merge base `a32688eb8b176b651635ff7989016ea2827de470` of the base branch `epic/drm-harness-rename-integration` and reviewed head `bdf2a4bed343ad1496f811a4eed1b3a173219e65`; the diff between them lists the changed files

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|----------|--------------|-------|-------------|-------------------|---------------------|-------------------|
| PowerShell | 5 production files (new), 10 test files (9 new, 1 modified) | 33938 tests (full final run) | ✅ 33920 pass, 0 fail, 18 skipped | 97.00% lines repo-wide (50581/52143) | 97.04% lines repo-wide (51409/52978) | 96.82% lowest new file (828/835 lines = 99.16% across the five new files) |
| Python | 0 files | 17146 tests (full final run, contract tests in scope) | ✅ 17146 pass, 0 fail | N/A - no changed Python file | N/A - no changed Python file | N/A - no changed Python file |

**Non-coverage file types on the branch** (no coverage tooling applies; verified by other checks):
- GitHub Actions workflows (`ci.yml` modified, `_product-rename-guard.yml` new): actionlint 0 findings; the workflow structure is asserted by the PowerShell tests counted in the PowerShell row above.
- JSON data files (`rename-mapping.json`, `rename-surfaces.json`): committed-data rules R1, R3, R6 to R10 pass; TG-D18 check 38 and 80 rows PASS.
- Markdown (four brief copies, workflows README, feature records): the four brief copies are byte-identical (sha256 `d80d0afb...`).

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: N/A - out of scope (no TypeScript file changed on the branch)
- TypeScript post-change coverage artifact: N/A - out of scope (no TypeScript file changed on the branch)
- PowerShell baseline coverage artifact: `.dev/active/1250-drm-harness-rename-tool-and-guard/evidence/baseline/pester.2026-12-06T05-41.md` (97.00% lines repo-wide)
- PowerShell post-change coverage artifact: `artifacts/pester/powershell-coverage.xml` of the final run recorded in `.dev/active/1250-drm-harness-rename-tool-and-guard/evidence/qa-gates/pester-final.2026-12-06T07-38.md` (97.04% lines repo-wide)
- Per-language comparison summary: section 1.2.1 below and `.dev/active/1250-drm-harness-rename-tool-and-guard/evidence/qa-gates/coverage-comparison.2026-12-06T07-42.md`

Baseline coverage is read from the plan's `Phase 0 baseline` artifact, one run of the language's gate. The five PowerShell production files are new and have no pre-change run.

**CI-proven checks:** this item runs with `child_ci: integration_only` and has no child pull request and no child CI run. Format, lint, and test results are read from the local final-QC artifacts and are recorded in `## CI Cross-check` for comparison with integration CI.

---

## Executive Summary

The branch adds a deterministic PowerShell 7.4 product rename tool (`scripts/product-rename/Invoke-ProductRename.ps1`), a CI guard (`Invoke-ProductRenameGuard.ps1`), three pure modules (Mapping, Surface, Report), two versioned data files, a reusable guard workflow wired ungated into `ci.yml` and into the `CI Required Gate` `needs:` list, the generated execution-environment brief update with its three copies, and a T4 `quality-tiers.yml` entry. It renames nothing in the product tree and ships no marker file.

Every local gate passes: format 0 differing files and analyzer 0 findings over 1080 PowerShell files, actionlint 0 findings, a full Pester run of 33938 tests with 0 failures, a full pytest run of 17146 passed with 0 failures, and each new production file at or above 96.82% line coverage. The evidence-location scan exits 0, no covered file reaches 700 lines, and no `config/file-size-baseline.json` entry is added or changed.

One policy rule produces a blocking finding: `modified-workflow-needs-green-run`. The branch changes `.github/workflows/ci.yml`, `.github/workflows/_product-rename-guard.yml`, and `.github/workflows/README.md`, and no green workflow run exists against the reviewed head (`gh run list --branch feature/drm-harness-rename-tool-and-guard-1250` returns an empty list). Under `child_ci: integration_only` this is expected; the finding is classified `awaiting_ci` and is satisfied by the integration PR CI run (or a `workflow_dispatch` of `ci.yml` at this head). The orchestrator's S9 CI green gate on the integration PR remains responsible for `ci_gate.conclusion == "success"` with `ci_gate.head_sha` equal to the final PR head.

**Policy documents evaluated:**
- ✅ `.claude/rules/general-code-change.md`
- ✅ `.claude/rules/general-unit-test.md`
- ✅ `.claude/rules/quality-tiers.md` (tiers adopted: `quality-tiers.yml` exists; new T4 entry added)
- ✅ `.claude/rules/tonality.md`

**Language-specific policies evaluated:**
- N/A `.claude/rules/python.md` (no Python file changed)
- ✅ `.claude/rules/powershell.md`
- ✅ `.claude/rules/ci-workflows.md` (workflow files changed)
- N/A Bash: no `.sh` or `.bats` file changed
- ✅ JSON: data files validated by the committed-data rules

**Temporary artifacts cleanup:**
- ✅ The scratch scripts named in the evidence (`SCRATCH/issue-1250-*.sh`) live outside the repository; no scratch file is tracked on the branch.
- ✅ No ongoing tooling script was added beyond the five tested production files.

---

## Rejected Scope Narrowing

None. The delegation prompt states the run context (`child_ci: integration_only`, no child CI, local final-QC evidence as the gate record) and does not narrow the audit scope. The audit covers the full diff `a32688eb..bdf2a4be`.

---

## Evidence Location Compliance

- `poetry run python scripts/dev_tools/validate_evidence_locations.py --root .`: exit 0, no reported path.
- The branch diff adds no file under `artifacts/baselines/`, `artifacts/qa/`, `artifacts/evidence/`, or `artifacts/coverage/`. All evidence is under `.dev/active/1250-drm-harness-rename-tool-and-guard/evidence/<kind>/`.
- Verdict: PASS.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Independence** - Tests run in any order | ✅ PASS | Each `Describe` builds its in-memory world in `BeforeAll`/`BeforeEach`; the full final run used 8 parallel shard processes with 0 failures. |
| **Isolation** - Each test targets single behavior | ✅ PASS | One test file per production unit (Mapping, Surface, Report, tool, apply split sibling, guard, repository gate, workflow); one `It` per rule or exit code. |
| **Fast Execution** - Tests complete quickly | ✅ PASS | Phase gate P3 union of 30 Pester files ran in 189 s across 8 workers; the product-rename files use in-memory stores only. |
| **Determinism** - Consistent results | ✅ PASS | `Invoke-GitExe` and `Invoke-GhExe` are mocked with production parameter names; the byte store is an in-memory hashtable; AC-03 asserts byte-identical reports on two runs. |
| **Readability & Maintainability** - Clear structure | ✅ PASS | Test names cite the spec rule (for example "gives UNSUPPORTED_ENCODING for <Name>", "resolves ... in its tracked form (rule R7)"). |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Baseline Coverage Documented** | ✅ PASS | **Baseline:** 97.00% lines repo-wide (Pester); 98.03% line / 95.52% branch (pytest)<br>**Command:** launcher `pester` and `pytest` suites (one parallel run each)<br>**Artifact:** `evidence/baseline/pester.2026-12-06T05-41.md`, `evidence/baseline/pytest.2026-12-06T05-46.md`<br>**Timestamp:** 2026-12-06 05:41 and 05:46 UTC |
| **No Coverage Regression** | ✅ PASS | **Post-change coverage:** 97.04% lines repo-wide (Pester); pytest equal to baseline<br>**Change:** +0.04 points (Pester); 0.00 points (pytest)<br>**Status:** No regression |
| **Changed Files Meet Thresholds** | ✅ PASS | **Thresholds:** 85% line (root `CLAUDE.md` states none, so defaults govern); no PowerShell branch gate<br>**Status:** all five new files at or above 96.82%; no existing production file changed |
| **New Code Coverage** | ✅ PASS | Verified from `artifacts/pester/powershell-coverage.xml` (JaCoCo `LINE` counters): Mapping 199/199 = 100%; Surface 286/286 = 100%; Report 128/129 = 99.22%; Invoke-ProductRename 152/157 = 96.82%; Invoke-ProductRenameGuard 63/64 = 98.44%. |
| **Comprehensive Coverage** | ✅ PASS | Uncovered lines are the guarded script-entry blocks and the default store write/directory closures (7 lines total). |
| **Positive Flows** - Valid inputs | ✅ PASS | Mapping rewrite per entry, surface classification per row, report section order, guard clean marked surface (exit 0). |
| **Negative Flows** - Invalid inputs | ✅ PASS | M1 to M6 and S1 to S6 fixtures, marker invalid cases (exit 2), parameter rule violations (`PRODUCT_RENAME_USAGE_INVALID`, `SURFACE_UNKNOWN`, `SURFACE_NOT_INVOCABLE`, `REPORT_PATH_INVALID`). |
| **Edge Cases** - Boundary conditions | ✅ PASS | BOM, CRLF, LF, mixed endings, no final newline, UTF-16, binary, non-UTF-8, symlink; empty sections render `None.`. |
| **Error Handling** - Error paths | ✅ PASS | Dirty tree exit 5, failing `git mv` exit 6 with applied list, gh lookup failure modes `LOOKUP_FAILED`, collision exit 4. |
| **Concurrency** - If applicable | N/A | Single-process command-line tool; no concurrent state. |
| **State Transitions** - If applicable | ✅ PASS | Apply then re-run reports zero changes (AC-03); move unit status `planned` to `applied`. |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.00% lines repo-wide (from the `Phase 0 baseline` artifact) -> Post-change: 97.04% lines repo-wide. Change: +0.04 points lines. New/changed-code coverage: 96.82% (lowest of the five new files; 828/835 lines = 99.16% combined). Disposition: PASS. Evidence: `evidence/baseline/pester.2026-12-06T05-41.md`, `evidence/qa-gates/pester-final.2026-12-06T07-38.md`, `evidence/qa-gates/coverage-comparison.2026-12-06T07-42.md`, `artifacts/pester/powershell-coverage.xml`.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Clear Failure Messages** | ✅ PASS | Assertions use `-Because` text and compare named error lines exactly (for example `PRODUCT_RENAME_SURFACE_COLLISION: <path>: <surface>, <surface>`). |
| **Arrange-Act-Assert Pattern** | ✅ PASS | In-memory world arranged, tool function invoked, exit code and report asserted. |
| **Document Intent** | ✅ PASS | Header comments in each test file name the spec rules covered; test names cite rule identifiers. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Avoid External Dependencies** | ✅ PASS | No network and no gh call in tests. `ProductRename.RepoGate.Tests.ps1` reads the local tracked list through `Invoke-GitExe` read-only, as a planned repository gate (plan verification notes); this follows the existing `HarnessGeneration.RepoGate.Tests.ps1` precedent. |
| **Use Mocks/Stubs** | ✅ PASS | `Invoke-GitExe` and `Invoke-GhExe` mocked with `param([string[]]$GitArgs)` / `$GhArgs` parity; byte store injected. |
| **Environment Stability** | ✅ PASS | No `TestDrive:`, `New-TemporaryFile`, `GetTempPath`, `Set-Location`, or `Start-Sleep` in the new tests (grep over `tests/scripts/product-rename/` and the workflow test returned no match). |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Pre-submission Review** | ✅ PASS | This audit is the required policy review; the one blocking item is the awaited CI run. |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Clarify the objective** | ✅ PASS | Issue #1250, child of epic #1249; spec `## Overview`. |
| **Read existing change plans** | ✅ PASS | `plan.2026-11-28T21-22.md` with preflight clearance `evidence/other/preflight-clearance.2026-11-29T18-23.md`. |
| **Document the plan** | ✅ PASS | Plan tasks P0 to P4 checked off with task-check evidence per task. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Simplicity first** | ✅ PASS | Entry scripts are wiring only; logic in three pure modules. |
| **Reusability** | ✅ PASS | Glob semantics reuse `BlastRadiusGlob.psm1`'s own translator (TG-D24); the guard reuses the tool's modules. |
| **Extensibility** | ✅ PASS | Surface table and mapping are data (`rename-surfaces.json`, `rename-mapping.json`); markers enable enforcement per surface without workflow change. |
| **Separation of concerns** | ✅ PASS | I/O isolated in `Invoke-GitExe`, `Invoke-GhExe`, and the byte store; modules take bytes and return objects. |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Cohesive modules** | ✅ PASS | Mapping (rewrite, spans, text decision), Surface (classification, exclusions, folder binding, markers), Report (formatting). |
| **At or below the 800-line hard limit** | ✅ PASS | Logical line counts: Surface.psm1 693, Mapping.psm1 585, Invoke-ProductRename.ps1 425, Report.psm1 273, Guard 173; largest test 400. No file at or above 700; `config/file-size-baseline.json` unchanged. |
| **Public vs internal** | ✅ PASS | Modules export the functions the entry scripts call; module constants are script-scoped and read-only. |
| **No circular dependencies** | ✅ PASS | Mapping imports BlastRadiusGlob; Surface and Report depend on Mapping; entry scripts import all three. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Descriptive names** | ✅ PASS | `Get-ProductRenameSurfaceMap`, `Test-ProductRenameMarker`, `ConvertFrom-ProductRenameLookupResult`. |
| **Docs/docstrings** | ✅ PASS | Comment-based help with `.SYNOPSIS` on every function inspected. |
| **Comment why, not what** | ✅ PASS | For example the UTF-8 console encoding comment in `Invoke-GitExe`, and the TG-D24 rationale in `New-ProductRenameGlobMatcher` help. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|------------|--------|----------|
| **1. Formatting** | ✅ PASS | **Command:** in-memory `Invoke-Formatter` comparison with PoshQC settings over 1080 files<br>**Result:** 0 differing files |
| **2. Linting** | ✅ PASS | **Command:** `Invoke-ScriptAnalyzer` with PoshQC settings; actionlint on both workflows<br>**Result:** 0 findings |
| **3. Type checking** | N/A | PowerShell has no type checker; no Python or TypeScript file changed. |
| **4. Testing** | ✅ PASS | **Command:** launcher `pester` suite (one `Invoke-PoshQCParallelTest` run) and launcher `pytest` suite<br>**Result:** 33920 passed, 0 failed; 17146 passed, 0 failed |
| **Full toolchain loop** | ✅ PASS | Final QC completed in one pass; no step rewrote a file. |
| **Explicit reporting** | ✅ PASS | Commands and results recorded under `evidence/qa-gates/`. |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Summarize changes** | ✅ PASS | `evidence/qa-gates/self-review.2026-12-06T07-44.md`, `scope-and-ac.2026-12-06T07-43.md`. |
| **Design choices explained** | ✅ PASS | Decisions TG-D20 to TG-D28 recorded in `evidence/other/executor-decisions.*.md` and `task-check.P3-T1.*.md`. |
| **Update supporting documents** | ✅ PASS | `.github/workflows/README.md`, execution-environment brief through its source and `Invoke-HarnessGeneration.ps1`. |
| **Provide next steps** | ✅ PASS | AC-18 and US-10 pending integration CI. |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3B: PowerShell Code Change Policy Compliance

#### 3B.1 Tooling & Baseline

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Formatting with Invoke-Formatter** | ✅ PASS | 0 differing files of 1080 (`final-qc-powershell-static.2026-12-06T07-25.md`). |
| **Linting with PSScriptAnalyzer** | ✅ PASS | 0 findings, 0 analyzer errors. |
| **Fix all findings** | ✅ PASS | No findings; suppressions are attribute-scoped with justifications (`PSUseShouldProcessForStateChangingFunctions` on pure builders, `PSReviewUnusedParameter` on closure-captured `Root`). |
| **PowerShell 7+ compatible** | ✅ PASS | PowerShell 7.4 target per spec; the guard workflow runs with `shell: pwsh` on `ubuntu-latest`. |

#### 3B.2 PowerShell Design & Safety

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Advanced functions** | ✅ PASS | `[CmdletBinding()]` on every function inspected; `SupportsShouldProcess` on the tool, `Invoke-ProductRename`, and `Invoke-ProductRenameApply`. |
| **Parameter validation** | ✅ PASS | Mandatory attributes plus `Assert-ProductRenameParameter` (mutual exclusion, surface name, repository shape, safe report path). |
| **Avoid global state** | ✅ PASS | Script-scoped values are constant lookup arrays and the imported glob module handle; no mutable global state. |
| **Error handling** | ✅ PASS | Named errors through `New-ProductRenameError`; each catch rethrows a named error or maps to an exit code; the marker JSON parse catch converts to `PRODUCT_RENAME_MARKER_INVALID`. |

#### 3B.3 Structure, Naming, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Cohesive and at or below the 800-line hard limit** | ✅ PASS | Largest production file 693 logical lines; none at or above 700. |
| **Approved verbs** | ✅ PASS | Analyzer `PSUseApprovedVerbs` reports 0 findings. |
| **Comment why** | ✅ PASS | Rationale comments at encoding, glob compilation, and move ordering. |

#### 3B.4 Running the Toolchain

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Step 1: Format** | ✅ PASS | 0 differing files. |
| **Step 2: Analyze** | ✅ PASS | 0 findings. |
| **Step 3: Type check** | N/A | Not applicable for PowerShell. |
| **Step 4: Test** | ✅ PASS | 33920 passed, 0 failed (full final run with coverage). |
| **Rerun loop if needed** | ✅ PASS | One pass. |

### Section 3D: JSON Configuration Policy Compliance

#### 3D.1 JSON Tooling

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Content validation** | ✅ PASS | `rename-mapping.json` passes M1 to M6; `rename-surfaces.json` passes S1 to S6 and R3, R7, R8, R10 (`ProductRename.RepoGate.Tests.ps1`); TG-D18 one-time equality 38 and 80 rows PASS. |
| **Schema validation** | N/A | The data files are validated by the tool's own loaders, not by a JSON schema. |

#### 3D.2 JSON Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Strict JSON only** | ✅ PASS | Both files parse with `ConvertFrom-Json` in the loader; no comments or trailing commas. |

### Section 3E: GitHub Actions Workflow Policy Compliance

| Requirement | Status | Evidence |
|------------|--------|----------|
| **actionlint** | ✅ PASS | 0 findings on `ci.yml` and `_product-rename-guard.yml`. |
| **Least privilege** | ✅ PASS | Reusable workflow declares `permissions: contents: read` at workflow and job level; `persist-credentials: false`. |
| **Gate wiring** | ✅ PASS | `product-rename-guard` added to `ci-required-gate` `needs:`; WG02 updated to 13 (decision TG-D28). |
| **modified-workflow-needs-green-run** | ❌ FAIL (awaiting_ci) | Workflow paths changed; no run exists for the branch head (`gh run list --branch feature/drm-harness-rename-tool-and-guard-1250` returned `[]`). Satisfied by the integration PR CI run under `child_ci: integration_only`. |

---

## 4. Language-Specific Unit Test Policy Compliance

### Section 4B: PowerShell Unit Test Policy Compliance

#### 4B.1 Framework and Scope

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Use Pester v6.x** | ✅ PASS | `BeforeDiscovery`, `BeforeAll`, `Describe`/`Context`/`It`, `-TestCases`, `Should -Invoke`. |
| **Use PoshQC Configuration** | ✅ PASS | **Command:** launcher `pester` suite running `Invoke-PoshQCParallelTest`<br>**Config:** `scripts/powershell/PoshQC/settings/pester.runsettings.psd1` (unchanged). |
| **PowerShell 7+ Compatible** | ✅ PASS | Runs under pwsh 7 locally; Linux execution of the guard is the awaited CI item. |

#### 4B.2 Test Style and Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Focused Unit Tests** | ✅ PASS | 186 `It` blocks across 8 files (Mapping 47, Surface 40, tool 24, apply 14, guard 22, report 22, repo gate 10, workflow 7), several with test cases. |
| **Test Behavior Over Implementation** | ✅ PASS | Assertions on exit codes, error lines, report text, and recorded store writes and git arguments. |
| **Mocking Used Sparingly** | ✅ PASS | Only the two executable wrappers are mocked; the modules run for real. |
| **Organization** | ✅ PASS | **Test file:** `tests/scripts/product-rename/*.Tests.ps1`<br>**Code file:** `scripts/product-rename/*`<br>Structure mirrors code location; `ProductRename.SpecTables.ps1` is test support data. |

#### 4B.3 Naming and Readability

| Requirement | Status | Evidence |
|------------|--------|----------|
| **File Naming** - *.Tests.ps1 | ✅ PASS | All test files end `.Tests.ps1`; the support file is dot-sourced only. |
| **Describe/Context/It Structure** | ✅ PASS | One `Describe` per function group, `Context` per rule family. |
| **Logical Grouping** | ✅ PASS | Apply tests split into `Invoke-ProductRename.Apply.Tests.ps1` under the plan split clause. |
| **Docstrings/Comments** | ✅ PASS | Header comments state the seams and rules. |

#### 4B.4 Running the Toolchain

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Use PoshQCTest Command** | ✅ PASS | **Command:** `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester`<br>**Result:** 33938 tests, 33920 passed, 0 failed, 18 skipped |
| **No Alternative Test Runners** | ✅ PASS | Only Pester through PoshQC. |

---

## 5. Test Coverage Detail

### scripts/product-rename (5 production files, 186 It blocks)

| Test File | Scenario Type | Lines Covered | Status |
|-----------|--------------|---------------|--------|
| `ProductRename.Mapping.Tests.ps1` | Positive, Negative, Edge Case | Mapping.psm1 199/199 | ✅ |
| `ProductRename.Surface.Tests.ps1` | Positive, Negative, Edge Case | Surface.psm1 286/286 | ✅ |
| `ProductRename.Report.Tests.ps1` | Positive, Edge Case | Report.psm1 128/129 | ✅ |
| `Invoke-ProductRename.Tests.ps1`, `Invoke-ProductRename.Apply.Tests.ps1` | Positive, Negative, Error Handling | Invoke-ProductRename.ps1 152/157 | ✅ |
| `Invoke-ProductRenameGuard.Tests.ps1` | Positive, Negative, Error Handling | Invoke-ProductRenameGuard.ps1 63/64 | ✅ |
| `ProductRename.RepoGate.Tests.ps1` | Repository data rules | committed data | ✅ |

**Coverage:** 828/835 lines (99.16%) across the five new production files.

**Not covered:** the script-entry blocks (`if ($MyInvocation.InvocationName -ne '.')`) and the default store's write and directory closures, which would require file writes in unit tests.

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|--------|-------|--------|
| Total Tests | 33938 (Pester full run) | ✅ |
| Tests Passed | 33920 (99.95%; 18 skipped) | ✅ |
| Tests Failed | 0 | ✅ |
| Execution Time | 740 s wall (8 shard processes) | ✅ |
| Average Time per Test | about 16 ms (551 s summed suite time / 33938) | ✅ Fast |
| Discovery Time | not separately reported by the launcher | N/A |
| Functions/Classes Tested | 5/5 production files covered at or above 96.82% | ✅ |
| Test File Size | largest 400 logical lines | ✅ PASS |
| Code Coverage (if applicable) | 97.04% lines repo-wide; no PowerShell branch metric | ✅ |

---

## 7. Code Quality Checks

**For PowerShell:**

| Check | Command | Result | Status |
|-------|---------|--------|--------|
| Invoke-Formatter | in-memory `Invoke-Formatter` comparison, PoshQC settings | 0 differing of 1080 | ✅ |
| PSScriptAnalyzer | `Invoke-ScriptAnalyzer`, PoshQC settings | 0 findings | ✅ |
| Leak scan | `Invoke-PoshQCLeakScan -Root <worktree>` | 0 failures; allowlist unchanged | ✅ |
| Pester Tests | launcher `pester` (`Invoke-PoshQCParallelTest`) | 33920 passed, 0 failed | ✅ |

**For Python (contract tests only; no Python file changed):**

| Check | Command | Result | Status |
|-------|---------|--------|--------|
| Pytest Tests | launcher `pytest` (`pytest -n auto` with coverage) | 17146 passed, 0 failed | ✅ |

**For workflows:**

| Check | Command | Result | Status |
|-------|---------|--------|--------|
| actionlint | `scripts/dev-tools/run-actionlint.ps1` on both workflows | 0 findings | ✅ |

**Notes:** the leak scan printed a pre-existing configuration warning that `tests/powershell` does not exist; it is unrelated to this change.

---

## CI Cross-check

No child CI run exists (`child_ci: integration_only`); each row compares with the local final-QC evidence and is to be confirmed by integration CI.

| Check | Claimed outcome | Claimed figure | Head | Source |
|-------|-----------------|----------------|------|--------|
| `poshqc / PowerShell QC static` (format, analyze, leak scan) | pass | 0 differing, 0 findings, 0 leak failures | bdf2a4bed343ad1496f811a4eed1b3a173219e65 | `evidence/qa-gates/final-qc-powershell-static.2026-12-06T07-25.md` |
| `poshqc / PowerShell QC` (Pester shards and coverage) | pass | 33920 passed, 0 failed; 97.04% lines | bdf2a4bed343ad1496f811a4eed1b3a173219e65 | `evidence/qa-gates/pester-final.2026-12-06T07-38.md` |
| `quality-checks7 / Code Quality & Tests (3.13)` (Python total, `Enforce Python coverage thresholds`) | pass | 98.03% line, 95.52% branch | bdf2a4bed343ad1496f811a4eed1b3a173219e65 | `evidence/qa-gates/pytest-final.2026-12-06T07-42.md` |
| `product-rename-guard / Product Rename Guard` | pass (local repository gate R6/R10 runs the guard on the tree) | exit 0 | bdf2a4bed343ad1496f811a4eed1b3a173219e65 | `evidence/other/task-check.P2-T3.2026-12-06T06-58.md`; awaiting integration CI (AC-18) |
| actionlint (workflow lint) | pass | 0 findings | bdf2a4bed343ad1496f811a4eed1b3a173219e65 | `evidence/qa-gates/final-qc-powershell-static.2026-12-06T07-25.md` |

---

## 8. Gaps and Exceptions

### Identified Gaps
- PA-B1 `modified-workflow-needs-green-run`: workflow files changed and no green workflow run exists against the reviewed head. Classified `awaiting_ci`; it is cleared by the integration PR CI run (or a `workflow_dispatch` of `ci.yml` at this head). The orchestrator's S9 CI green gate remains responsible for `ci_gate.conclusion == "success"` with `ci_gate.head_sha` equal to the final PR head before DONE.

### Approved Exceptions
- Tier classification: `scripts/product-rename` is T4 (dev tooling and CI scaffolding); tier-dependent gates beyond the uniform coverage gate do not apply to T4.

### Removed/Skipped Tests
**None.** All planned tests implemented. The 18 skipped Pester tests are pre-existing and equal to the baseline count.

---

## 9. Summary of Changes

The branch adds a data-driven PowerShell product rename tool and a marker-activated CI guard for epic #1249, with their tests and CI wiring, and renames nothing in the product tree.

---

## 10. Compliance Verdict

### Overall Status: ⚠️ PARTIALLY COMPLIANT

All local policy checks pass with numeric evidence. The single open item is the CI-dependent `modified-workflow-needs-green-run` rule, which cannot be satisfied before the integration PR runs CI.

---

### Policy-by-Policy Summary

#### General Code Change Policy (Section 2)
- ✅ Before Making Changes: plan and preflight clearance present
- ✅ Design Principles: wiring scripts over pure modules
- ✅ Module & File Structure: largest file 693 lines
- ✅ Naming, Docs, Comments: comment-based help throughout
- ✅ Toolchain Execution: single clean pass
- ✅ Summarize & Document: self-review and scope evidence

#### Language-Specific Code Change Policy (Section 3)

**For PowerShell:**
- ✅ Tooling & Baseline: 0 format and analyzer findings
- ✅ PowerShell Design & Safety: wrapper seams, ShouldProcess, named errors
- ✅ Structure & Naming: approved verbs
- ✅ Toolchain: one pass

**For GitHub Actions:**
- ⚠️ Green run at head: awaiting integration CI

#### General Unit Test Policy (Section 1)
- ✅ Core Principles: parallel-safe, in-memory
- ✅ Coverage & Scenarios: 96.82% lowest new file
- ✅ Test Structure: AAA, rule-named tests
- ✅ External Dependencies: no network, no temporary files
- ✅ Policy Audit: this document

#### Language-Specific Unit Test Policy (Section 4)

**For PowerShell:**
- ✅ Framework & Scope: Pester 6 via PoshQC
- ✅ Test Style & Structure: focused files mirroring code
- ✅ Naming & Readability: `.Tests.ps1`
- ✅ Toolchain: launcher parallel run

---

### Metrics Summary

- ✅ 33920/33938 Pester tests passing (18 skipped, 0 failed)
- ✅ 5/5 new production files at or above 96.82% line coverage
- ✅ 97.04% repo-wide PowerShell line coverage (+0.04 points)
- ✅ Test files mirror `scripts/product-rename/` under `tests/scripts/product-rename/`
- ✅ Format, analyzer, leak scan, actionlint clean
- ✅ Final Pester run 740 s on 8 shards

---

### Recommendation

**Blocked (awaiting CI)**

Proceed to the integration PR. When integration CI reports `success` for `product-rename-guard / Product Rename Guard` and `CI Required Gate`, PA-B1 clears and AC-18 and US-10 can be checked off by the owning orchestrator run.

---

## Appendix A: Test Inventory

### Complete Test List

- `tests/scripts/product-rename/ProductRename.Mapping.Tests.ps1` (47 It blocks): committed load R1; M1 to M6 fixtures; per-entry rewrite; spans 1 to 17 including X-5 line-scoped spans; byte preservation and skip reasons; glob matcher parity with `Test-GlobMatch`.
- `tests/scripts/product-rename/ProductRename.Surface.Tests.ps1` (40): S1 to S6; collision and residual; X1 to X7 and X-4 exclusions; folder binding and lookup states; move units; marker validation.
- `tests/scripts/product-rename/ProductRename.Report.Tests.ps1` (22): section order, `None.` rendering, folder table, advisories, path-safety.
- `tests/scripts/product-rename/Invoke-ProductRename.Tests.ps1` (24): parameter rules, exit codes 2 to 7, determinism, lookup argument lists, dry run writes nothing.
- `tests/scripts/product-rename/Invoke-ProductRename.Apply.Tests.ps1` (14): apply writes, deepest-first moves, deferred units, move failure, reference scope, X-3 follow-through.
- `tests/scripts/product-rename/Invoke-ProductRenameGuard.Tests.ps1` (22): guard modes, finding format, marker errors, X-5 qualified spans, no gh call.
- `tests/scripts/product-rename/ProductRename.RepoGate.Tests.ps1` (10, row-driven): R6, R7, R8, R10 over the tracked tree.
- `tests/scripts/workflows/ProductRenameGuardWorkflow.Tests.ps1` (7): triggers, permissions, runner, checkout credentials, run line, ungated caller.
- `tests/scripts/workflows/CiRequiredGateWorkflow.Tests.ps1` (modified): WG02 count 13.

---

## Appendix B: Toolchain Commands Reference

**For PowerShell:**
```powershell
# Formatting and analysis (in-memory, no writes): Invoke-Formatter and Invoke-ScriptAnalyzer with
# scripts/powershell/PoshQC/settings/pssa.settings.psd1
# Testing (one parallel run with coverage)
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
```

**For Python (contract tests):**
```bash
env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch --cov-report=term --cov-report=json:artifacts/python/coverage.json
```

**Review checks run by this audit (read-only):**
```bash
env -u VIRTUAL_ENV poetry run python scripts/dev_tools/validate_evidence_locations.py --root .
gh run list --branch feature/drm-harness-rename-tool-and-guard-1250 --limit 10 --json databaseId,workflowName,headSha,conclusion,status,event
```

---

**Audit Completed By:** feature-review agent
**Audit Date:** 2026-12-06
**Policy Version:** Current (as of audit date)
