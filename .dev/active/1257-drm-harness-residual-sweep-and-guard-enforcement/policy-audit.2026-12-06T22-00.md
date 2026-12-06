# Policy Compliance Audit: drm-harness residual sweep and guard enforcement (#1257)

---

**Audit Date:** 2026-12-06  
**Code Under Test:** merge base `06332e613e1d90897fd2a067253747cfbc2a1348` of the base branch `epic/drm-harness-rename-integration` and reviewed head `ead669680379d3347930efd1397086c6ec9671c3`; the diff between them lists the changed files (154 paths: 4 renames, 2 added marker files, the rest modified, plus this feature folder's plan, AC check-offs, and evidence).

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|----------|--------------|-------|-------------|-------------------|---------------------|-------------------|
| PowerShell | 7 production, 18 test files | 34003 tests | ❌ 33983 pass, 2 fail, 18 skipped | 96.92% lines repo-wide (51361/52993) | 97.04% lines repo-wide (51423/52993) | 0% for scripts/dev-tools/Enter-DrmHarnessShell.ps1 (0/6); 87.5% to 100% for the other 6 changed production files |
| TypeScript | 0 production, 1 test file | 7375 extension tests, 7392 root tests | ✅ 0 fail | 97.73% lines, 95.25% branches (extension) | 97.73% lines, 95.25% branches (extension) | N/A - no TypeScript production file changed |
| Python | 0 files | 17152 tests | ✅ 17146 pass, 0 fail, 6 skipped | 98.03% lines, 95.52% branches | 98.03% lines, 95.52% branches | N/A - no Python file changed |
| Bash | 1 production (.devcontainer/post-create.sh), 2 bats test files | N/A - bats runs in CI only | N/A - pending integration CI | N/A - kcov runs in CI only | N/A - kcov runs in CI only | N/A - changed file lies outside the kcov include pattern |
| JSON | 17 files (config, examples, schemas, fixtures, markers) | N/A | ✅ consumed by the passing test suites | N/A (config files) | N/A (config files) | N/A |

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: .dev/active/1257-drm-harness-residual-sweep-and-guard-enforcement/evidence/baseline/gate-jest.2026-12-06T20-43.md
- TypeScript post-change coverage artifact: .dev/active/1257-drm-harness-residual-sweep-and-guard-enforcement/evidence/qa-gates/final-gate-jest.2026-12-06T21-49.md (local summary file extensions/drm-harness/coverage/coverage-summary.json)
- PowerShell baseline coverage artifact: .dev/active/1257-drm-harness-residual-sweep-and-guard-enforcement/evidence/baseline/gate-pester.2026-12-06T20-38.md
- PowerShell post-change coverage artifact: .dev/active/1257-drm-harness-residual-sweep-and-guard-enforcement/evidence/qa-gates/final-gate-pester.2026-12-06T21-49.md (local file artifacts/pester/powershell-coverage.xml)
- Per-language comparison summary: section 1.2.1 of this audit

Baseline coverage is read from the plan's `Phase 0 baseline` artifacts (`evidence/baseline/gate-*.md`), one run of each language's gate.

---

## Executive Summary

The branch runs the product rename tool over the residual surface (one tool-produced commit, 116 files, 4 `git mv` renames), adds the `residual` and `full` guard markers, and records evidence. Format, lint, and type checks are clean for PowerShell, Python, and TypeScript in the final-QC static artifacts. pytest and Jest pass with no failures. The final Pester gate fails with 2 cases (ProcessReductionChain ledger replay), and one renamed production PowerShell file has 0% line coverage. The whole-tree zero-change dry run after the apply reports one file (the release-owned `extensions/drm-harness/CHANGELOG.md`). The branch modifies `.github/workflows/**`, and no green workflow run against the branch head exists because child CI is `integration_only`.

**Policy documents evaluated:**
- ✅ `general-code-change.md`
- ✅ `general-unit-test.md`
- ✅ `quality-tiers.md` (tiers adopted: `quality-tiers.yml` exists on the base branch; the branch only rewrites name tokens in it)

**Language-specific policies evaluated:**
- N/A `python.md` + `python-suppressions.md` (no Python file changed)
- ✅ `powershell.md`
- ✅ `typescript.md` (one test file changed)
- ✅ Bash: shfmt + shellcheck + bats (evaluated; results pending integration CI)
- ✅ JSON: consumed through the test suites
- ✅ `ci-workflows.md` (workflow file rename and job id change)

Toolchain: static checks pass for all three toolchain languages; Pester has 2 failures; coverage FAIL for one changed PowerShell file. Verdict: NON-COMPLIANT pending remediation.

**Temporary artifacts cleanup:**
- ✅ No temporary script was added to the branch; helper scripts lived in the issue scratch directory outside the repository.
- ✅ No ongoing tooling script was added.
- Scratch scripts named in evidence (`SCRATCH/issue-1257-*.sh`) are outside the tracked tree.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Independence** - Tests run in any order | ✅ PASS | All gates ran in parallel (8 Pester shards, pytest -n auto, Jest workers); no order-dependent failure observed. |
| **Isolation** - Each test targets single behavior | ✅ N/A | No test logic was written by hand; the tool rewrote name tokens in existing tests. |
| **Fast Execution** - Tests complete quickly | ✅ PASS | Pester 785 s full, pytest 205 s, Jest 20 s; unchanged from the baseline. |
| **Determinism** - Consistent results | ✅ PASS | Final gates reproduce the baseline except nodes the sweep fixed; the 2 remaining Pester failures are deterministic and also fail at the baseline. |
| **Readability & Maintainability** - Clear structure | ✅ PASS | Renamed tests keep their structure; only tokens changed. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Baseline Coverage Documented** | ✅ PASS | **Baseline:** PowerShell 96.92% lines; Python 98.03% lines, 95.52% branches; TypeScript 97.73% lines, 95.25% branches<br>**Artifact:** evidence/baseline/gate-pester.2026-12-06T20-38.md, gate-pytest.2026-12-06T20-42.md, gate-jest.2026-12-06T20-43.md |
| **No Coverage Regression** | ✅ PASS | PowerShell 96.92% → 97.04% (+0.12%); Python and TypeScript unchanged; per-file comparisons report 0 drops. |
| **Changed Files Meet Thresholds** | ❌ FAIL | `scripts/dev-tools/Enter-DrmHarnessShell.ps1` (renamed from `Enter-DrmCopilotShell.ps1`, content changed): 0/6 lines (0%), below the 85% line threshold. Verified in artifacts/pester/powershell-coverage.xml (`LINE missed=6 covered=0`). |
| **New Code Coverage ≥90%** | ❌ FAIL | Same file: changed line 18 (dot-source of `DrmHarnessPromptSupport.ps1`) and line 20 (`Start-DrmHarnessPromptSession`) are uncovered. Other changed production files: 87.5% to 100%. |
| **Comprehensive Coverage** | ❌ FAIL | The entry-script wiring of `Enter-DrmHarnessShell.ps1` has no test; `tests/scripts/dev-tools/Enter-DrmHarnessShell.Tests.ps1` tests only `DrmHarnessPromptSupport.ps1`. |
| **Positive Flows** - Valid inputs | ✅ N/A | No behavior change; token rename only. |
| **Negative Flows** - Invalid inputs | ✅ N/A | No behavior change. |
| **Edge Cases** - Boundary conditions | ✅ N/A | No behavior change. |
| **Error Handling** - Error paths | ✅ N/A | No behavior change. |
| **Concurrency** - If applicable | ✅ N/A | Not applicable. |
| **State Transitions** - If applicable | ✅ N/A | Not applicable. |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 96.92% lines repo-wide (from the `Phase 0 baseline` artifact) -> Post-change: 97.04% lines repo-wide. Change: +0.12% lines. New/changed-code coverage: 0% for scripts/dev-tools/Enter-DrmHarnessShell.ps1 (0/6), 87.5% to 100% for the other changed production files. Disposition: FAIL. Evidence: evidence/baseline/gate-pester.2026-12-06T20-38.md, evidence/qa-gates/final-gate-pester.2026-12-06T21-49.md, artifacts/pester/powershell-coverage.xml.
- TypeScript: Baseline: 97.73% lines, 95.25% branches (extension) -> Post-change: 97.73% lines, 95.25% branches. Change: +0.00%. New/changed-code coverage: none, only a test file changed. Disposition: PASS. Evidence: evidence/baseline/gate-jest.2026-12-06T20-43.md, evidence/qa-gates/final-gate-jest.2026-12-06T21-49.md.
- Python: Baseline: 98.03% lines, 95.52% branches -> Post-change: 98.03% lines, 95.52% branches. Change: +0.00%. New/changed-code coverage: none, no Python file changed. Disposition: PASS. Evidence: evidence/baseline/gate-pytest.2026-12-06T20-42.md, evidence/qa-gates/final-gate-pytest.2026-12-06T21-49.md.
- Bash: Baseline: N/A - no local kcov run -> Post-change: N/A - no local kcov run. Change: N/A. New/changed-code coverage: N/A - .devcontainer/post-create.sh lies outside the kcov include pattern of scripts/bash/shell_qc_lib.sh. Disposition: FAIL (no coverage artifact in the item worktree; the CI `shell-coverage` job result is awaited). Evidence: evidence/regression-testing/pending-integration-closure.2026-12-06T21-17.md.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Clear Failure Messages** | ✅ PASS | The ledger chain failure messages name the entry and region that failed to revert (`-Because` with joined errors). |
| **Arrange-Act-Assert Pattern** | ✅ N/A | No test written by hand. |
| **Document Intent** | ✅ N/A | No test written by hand. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Avoid External Dependencies** | ✅ PASS | No test change adds an external dependency. |
| **Use Mocks/Stubs** | ✅ N/A | No mocking change. |
| **Environment Stability** | ✅ PASS | No temporary file creation added. |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Pre-submission Review** | ✅ PASS | This audit. Outstanding items listed in section 8. |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Clarify the objective** | ✅ PASS | spec.md and user-story.md for #1257; epic manifest .dev/epics/drm-harness-rename/epic.md. |
| **Read existing change plans** | ✅ PASS | plan.2026-11-28T21-25.md with preflight clearance evidence. |
| **Document the plan** | ✅ PASS | plan.2026-11-28T21-25.md; executor decisions in evidence/other/executor-decisions.2026-12-06T20-17.md. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Simplicity first** | ✅ PASS | Sweep produced by the tool; markers are data-only. |
| **Reusability** | ✅ PASS | Reuses the #1250 tool and guard. |
| **Extensibility** | ✅ PASS | Marker-selected enforcement; no mode switch. |
| **Separation of concerns** | ✅ PASS | No production logic added. |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Cohesive modules** | ✅ PASS | Renamed scripts keep their content. |
| **At or below the 800-line hard limit** | ✅ PASS | Largest changed covered file: scripts/dev-tools/HostBootstrap.psm1 at 529 logical lines; no file at or above 700 lines; config/file-size-baseline.json unchanged. |
| **Public vs internal** | ✅ PASS | Renamed functions (`Start-DrmHarnessPromptSession`, `Enter-DrmHarnessShell`) are callers-updated by the tool; README updated. |
| **No circular dependencies** | ✅ PASS | No dependency change. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Descriptive names** | ✅ PASS | Product-name tokens only. |
| **Docs/docstrings** | ⚠️ PARTIAL | `.devcontainer/TROUBLESHOOTING.md` line 193 now names a legacy volume `drm-harness-workspace`, which never existed (non-blocking, see code review). |
| **Comment why, not what** | ✅ N/A | No comment added by hand. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|------------|--------|----------|
| **1. Formatting** | ✅ PASS | **Command:** `Invoke-PoshQCFormat` check, `black --check .`, Prettier check (root and extension)<br>**Result:** 0 drift (final-static-*.2026-12-06T21-38.md) |
| **2. Linting** | ✅ PASS | **Command:** `Invoke-PoshQCAnalyze`, `ruff check .`, ESLint<br>**Result:** 0 findings |
| **3. Type checking** | ✅ PASS | **Command:** `pyright`, `tsc --noEmit` (root and extension)<br>**Result:** 0 errors |
| **4. Testing** | ❌ FAIL | **Command:** launcher `pester`, `pytest`, `jest-extension`, `jest`<br>**Result:** Pester 2 failures (PRC-LEDGER-CHAIN-HOLDS, PRC-LEDGER-SUBCHAIN-HOLDS); others 0 failures |
| **Full toolchain loop** | ❌ FAIL | Final QC aggregate EXIT_CODE 1 (evidence/qa-gates/local-final-qc.2026-12-06T21-52.md). |
| **Explicit reporting** | ✅ PASS | Every gate recorded as timestamped evidence. |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Summarize changes** | ✅ PASS | Commit subjects and evidence files. |
| **Design choices explained** | ✅ PASS | Decisions D-EX-7 to D-EX-12 in executor-decisions. |
| **Update supporting documents** | ✅ PASS | README and devcontainer docs rewritten by the tool. |
| **Provide next steps** | ✅ PASS | Findings F-1257-1 to F-1257-4 carried to review; dispositions in section 8. |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3B: PowerShell Code Change Policy Compliance

#### 3B.1 Tooling & Baseline

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Formatting with Invoke-Formatter** | ✅ PASS | **Command:** `Invoke-PoshQCFormat -Root .` (check seam)<br>**Result:** 0 files with drift |
| **Linting with PSScriptAnalyzer** | ✅ PASS | **Command:** `Invoke-PoshQCAnalyze -Root .`<br>**Result:** 0 findings |
| **Fix all findings** | ✅ PASS | None reported. |
| **PowerShell 5.1 & 7.6+ compatible** | ✅ PASS | Token rename only. |

#### 3B.2 PowerShell Design & Safety

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Advanced functions** | ✅ PASS | Unchanged structure. |
| **Parameter validation** | ✅ PASS | Unchanged. |
| **Avoid global state** | ✅ PASS | Unchanged. |
| **Error handling** | ✅ PASS | Unchanged. |

#### 3B.3 Structure, Naming, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Cohesive and at or below the 800-line hard limit** | ✅ PASS | Maximum 529 logical lines (HostBootstrap.psm1). |
| **Approved verbs** | ✅ PASS | `Start-DrmHarnessPromptSession`, `Enter-DrmHarnessShell`, `Get-`, `Set-`, `Test-`, `Resolve-` verbs. |
| **Comment why** | ✅ N/A | No comment added by hand. |

#### 3B.4 Running the Toolchain

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Step 1: Format** | ✅ PASS | final-static-powershell.2026-12-06T21-38.md |
| **Step 2: Analyze** | ✅ PASS | final-static-powershell.2026-12-06T21-38.md |
| **Step 3: Type check** | N/A | Not applicable for PowerShell. |
| **Step 4: Test** | ❌ FAIL | final-gate-pester.2026-12-06T21-49.md: 2 failures. |
| **Rerun loop if needed** | ❌ FAIL | Loop not closed; remediation required. |

### Section 3C: Bash Script Policy Compliance

#### 3C.1 Tooling & Baseline

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Formatting with shfmt** | ⚠️ PARTIAL | Runs in CI (`shell-coverage` job); pending integration CI. The change to post-create.sh is a literal inside a quoted heredoc. |
| **Linting with shellcheck** | ⚠️ PARTIAL | Pending integration CI. |
| **Testing with bats** | ⚠️ PARTIAL | 2 bats nodes are CI-only Linux suites, pending integration CI. |

#### 3C.2 Bash Script Design

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Portable shebang** | ✅ PASS | Unchanged. |
| **Error handling** | ✅ PASS | Unchanged. |
| **At or below the 800-line hard limit** | ✅ PASS | post-create.sh 308 lines. |

### Section 3D: JSON Configuration Policy Compliance

#### 3D.1 JSON Tooling

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Formatting with jq** | ✅ N/A | Repository JSON formatting is checked by Prettier where configured (pass). |
| **Schema validation** | ✅ PASS | Schema and example suites in pytest pass. |
| **Required $schema** | ✅ N/A | Marker files follow the guard marker contract (schema_version 1, surface equal to stem). |

#### 3D.2 JSON Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Strict JSON only** | ✅ PASS | Consumed by passing tests and the guard. |
| **Deterministic key order** | ✅ N/A | Tool preserves existing order. |

---

## 4. Language-Specific Unit Test Policy Compliance

### Section 4B: PowerShell Unit Test Policy Compliance

#### 4B.1 Framework and Scope

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Use Pester v6.x** | ✅ PASS | Launcher `pester` suite. |
| **Use PoshQC Configuration** | ✅ PASS | **Command:** `Invoke-PoshQCParallelTest -Root .` through the launcher<br>**Config:** `scripts/powershell/PoshQC/settings/pester.runsettings.psd1` (unchanged) |
| **PowerShell 5.1 & 7.6+ Compatible** | ✅ PASS | No version-specific change. |

#### 4B.2 Test Style and Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Focused Unit Tests** | ✅ PASS | Unchanged structure. |
| **Test Behavior Over Implementation** | ✅ PASS | Unchanged. |
| **Mocking Used Sparingly** | ✅ PASS | Unchanged. |
| **Organization** | ⚠️ PARTIAL | **Test file:** `tests/scripts/dev-tools/Enter-DrmHarnessShell.Tests.ps1`<br>**Code file:** `scripts/dev-tools/Enter-DrmHarnessShell.ps1`<br>The test file mirrors the entry script's name but tests `DrmHarnessPromptSupport.ps1` only (pre-existing). |

#### 4B.3 Naming and Readability

| Requirement | Status | Evidence |
|------------|--------|----------|
| **File Naming** - *.Tests.ps1 | ✅ PASS | All renamed tests keep `.Tests.ps1`. |
| **Describe/Context/It Structure** | ✅ PASS | Unchanged. |
| **Logical Grouping** | ✅ PASS | Unchanged. |
| **Docstrings/Comments** | ✅ PASS | Unchanged. |

#### 4B.4 Running the Toolchain

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Use PoshQCTest Command** | ❌ FAIL | **Command:** `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester`<br>**Result:** 33983 passed, 2 failed, 18 skipped |
| **No Alternative Test Runners** | ✅ PASS | Only Pester through PoshQC. |

---

## 5. Test Coverage Detail

### scripts/dev-tools/Enter-DrmHarnessShell.ps1 (0 tests)

| Test Name | Scenario Type | Lines Covered | Status |
|-----------|--------------|---------------|--------|
| (none) | Positive | 0 of lines 5, 8, 15, 16, 18, 20 | ❌ |

**Coverage:** 0% (0/6 lines).

**Not covered:** the entire entry script. Fix: a Pester test that runs the script with explicit `-RepoRootPath`, `-VirtualEnvironmentPath`, and `-PromptName` and a mocked `Start-DrmHarnessPromptSession`, asserting the forwarded parameters.

### tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1 (2 failing)

| Test Name | Scenario Type | Lines Covered | Status |
|-----------|--------------|---------------|--------|
| PRC-LEDGER-CHAIN-HOLDS | Positive (committed ledger) | n/a | ❌ |
| PRC-LEDGER-SUBCHAIN-HOLDS | Positive (committed ledger) | n/a | ❌ |

**Coverage:** ProcessReductionChain.psm1 100%, ProcessReductionLedger.psm1 100%; the failure is in the committed ledger data, not in module code.

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|--------|-------|--------|
| Total Tests | Pester 34003; pytest 17152; Jest extension 7375; Jest root 7392 | ✅ |
| Tests Passed | Pester 33983; pytest 17146; Jest 7375 and 7392 | ❌ |
| Tests Failed | Pester 2; pytest 0; Jest 0 | ❌ |
| Execution Time | Pester 785 s, pytest 205 s, Jest 20 s | ✅ Fast relative to baseline |
| Average Time per Test | Pester about 23 ms | ✅ |
| Discovery Time | Not separately recorded by the launcher | ✅ |
| Functions/Classes Tested | No new function | ✅ |
| Test File Size | Largest changed test file 411 logical lines | ✅ PASS |
| Code Coverage (if applicable) | PowerShell 97.04% lines; Python 98.03% lines, 95.52% branches; TypeScript 97.73% lines, 95.25% branches | ✅ repo-wide |

---

## 7. Code Quality Checks

**For PowerShell:**

| Check | Command | Result | Status |
|-------|---------|--------|--------|
| Invoke-Formatter | `Invoke-PoshQCFormat -Root .` | 0 drift | ✅ |
| PSScriptAnalyzer | `Invoke-PoshQCAnalyze -Root .` | 0 findings | ✅ |
| Pester Tests | `Invoke-PoshQCParallelTest -Root .` (launcher) | 2 failed | ❌ |

**For Python:**

| Check | Command | Result | Status |
|-------|---------|--------|--------|
| Black Formatting | `poetry run black --check .` | 1072 files unchanged | ✅ |
| Ruff Linting | `poetry run ruff check .` | All checks passed | ✅ |
| Pyright Type Checking | `poetry run pyright` | 0 errors | ✅ |
| Pytest Tests | `poetry run pytest -n auto` (launcher) | 0 failed | ✅ |

**For TypeScript:**

| Check | Command | Result | Status |
|-------|---------|--------|--------|
| Prettier | `npm run format:check`; extension Prettier check | clean | ✅ |
| ESLint | `npm run lint` (root and extension) | 0 findings | ✅ |
| tsc | `npm run typecheck` (root and extension) | 0 errors | ✅ |

**Notes:**
The 2 Pester failures also fail at the `Phase 0 baseline`. #1252 and #1253 recorded them as pending integration on the residual surface (#1257), so they belong to this item.

---

## CI Cross-check

Child CI is `integration_only` (epic fast mode); no CI run exists at the reviewed head. Outcomes below are from local evidence.

| Check | Claimed outcome | Claimed figure | Head | Source |
|-------|-----------------|----------------|------|--------|
| poshqc / PowerShell format and analyze | pass | 0 drift, 0 findings | de41e5fb7 (non-evidence head; ead669680 reviewed) | evidence/qa-gates/final-static-powershell.2026-12-06T21-38.md |
| poshqc / Pester tests | fail | 2 failed of 34003; 97.04% lines | de41e5fb7 | evidence/qa-gates/final-gate-pester.2026-12-06T21-49.md |
| quality-checks7 / Black, Ruff, Pyright | pass | 0 findings | de41e5fb7 | evidence/qa-gates/final-static-python.2026-12-06T21-38.md |
| quality-checks7 / Code Quality & Tests (3.13) | pass | 98.03% lines, 95.52% branches (local full suite) | de41e5fb7 | evidence/qa-gates/final-gate-pytest.2026-12-06T21-49.md |
| Enforce Python coverage thresholds | pass | 98.03% lines, 95.52% branches (local); CI result pending integration CI | de41e5fb7 | evidence/qa-gates/final-gate-pytest.2026-12-06T21-49.md |
| drm-harness-extension-tests / drm-harness Extension Tests | pass | 7375 passed, 97.73% lines, 95.25% branches (local) | de41e5fb7 | evidence/qa-gates/final-gate-jest.2026-12-06T21-49.md |
| TypeScript format, lint, typecheck | pass | 0 findings | de41e5fb7 | evidence/qa-gates/final-static-typescript.2026-12-06T21-38.md |
| shell-coverage / Shell Coverage (Bats + kcov) | fail | no local run; pending integration CI | ead669680 | evidence/regression-testing/pending-integration-closure.2026-12-06T21-17.md |
| product rename guard | pass | PRODUCT_RENAME_GUARD_PASS full=true (local) | 2b7ea5334 | evidence/regression-testing/guard-full-enforcement.2026-12-06T21-20.md |

Commits after de41e5fb7 change only paths inside the feature folder (verified with `git log de41e5fb7..HEAD`: one evidence commit, ead669680).

---

## 8. Gaps and Exceptions

### Identified Gaps

- **Pester ledger chain (F-1257-2), FAIL, blocking, autonomous:** `PRC-LEDGER-CHAIN-HOLDS` and `PRC-LEDGER-SUBCHAIN-HOLDS` fail because #1252 re-baselined `PINNED_FROZEN_SURFACE_HASHES` in `tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py` without a `### Later Landing: #1252` record in the ledger entries (0015, 0017) and patch 0010 that quote it. The siblings deferred these nodes to this item.
- **Changed-file coverage (F-1257-4), FAIL, blocking, autonomous:** `scripts/dev-tools/Enter-DrmHarnessShell.ps1` 0% lines.
- **Zero-change run (F-1257-3), FAIL, blocking, autonomous:** the whole-tree dry run after the apply reports `extensions/drm-harness/CHANGELOG.md` (10 occurrences). `scripts/product-rename/rename-surfaces.json` `permanent_exclusions` lacks `extensions/*/CHANGELOG.md`, while the release marker excludes it from the guard. Spec AC 14 and user-story AC 8 are unmet.
- **Tool report undercount (F-1257-1), FAIL, blocking, autonomous:** `Invoke-ProductRenameRewrite` in `scripts/product-rename/ProductRename.Mapping.psm1` builds `Counts` with `[ordered]@{}` (case-insensitive keys), so case-variant `from` keys collapse and report counts are understated (871 reported against 873 rewritten).
- **Devcontainer workspace path (code review CR-5), FAIL, blocking, autonomous:** `.devcontainer/post-create.sh` writes `$env:WORKSPACE_DIR = '/workspaces/drm-harness'` into the PowerShell profile; Codespaces mounts the repository at `/workspaces/<repository name>`, which stays `drm-copilot` until the owner renames the repository (D3).
- **Workflow green run (modified-workflow-needs-green-run), blocking, awaiting_ci:** `.github/workflows/_drm-harness-extension-tests.yml` (renamed) and `.github/workflows/ci.yml` are modified; no green run against the branch head exists.
- **Bash coverage, FAIL, blocking, awaiting_ci:** no kcov artifact in the item worktree; the CI `shell-coverage` job result is awaited.

### Approved Exceptions

**None.** No exceptions needed.

### Removed/Skipped Tests

**None.** All planned tests implemented; 18 Pester and 6 pytest skips are pre-existing.

### Evidence Location Compliance

`env -u VIRTUAL_ENV poetry run python scripts/dev_tools/validate_evidence_locations.py --root .` exited 0. No branch file lies under `artifacts/baselines/`, `artifacts/qa/`, `artifacts/evidence/`, or `artifacts/coverage/`. All evidence is under `<FEATURE>/evidence/<kind>/`.

### Rejected Scope Narrowing

None detected. The delegation prompt states the full branch diff against `epic/drm-harness-rename-integration` as scope.

### Additional Policy Checks

- Vendored push-down exemptions: no `vendored-coverage-exemptions.json` beside any coverage output, no `.push-down-manifest.json` change, and no `exclude`, `omit`, or `coveragePathIgnorePatterns` change in the branch diff. PASS.
- File-size policy: no changed covered file at or above 700 lines; `config/file-size-baseline.json` unchanged. PASS.
- Documentation surface check: `docs/documentation-estate/docs-profile.json` is absent on the branch head; not applicable, no finding.
- Process-reduction ledger: the branch rewrites name tokens in ledger entries 0011, 0012, 0016, 0017 and patches 0001, 0006, 0010, 0014. This is not a reduction of evidence, tasks, gates, or review, so no ledger entry is required. PASS.
- Tier classification: `quality-tiers.yml` exists; the branch only rewrites tokens in it and adds no project. PASS.
- Owner directives: no recorded `Owner directives:` block with directive ids was relayed, and the item checkpoint carries no `owner_directives`; the standing rules in the prompt were applied as task direction.

---

## 9. Summary of Changes

The branch applies the product rename tool's residual surface to the remaining tree (including the X-6 workflow set and open-issue `.dev/active` folders) and switches the rename guard to full enforcement with two marker files.

---

## 10. Compliance Verdict

### Overall Status: ❌ NON-COMPLIANT

Five autonomous blocking findings (ledger chain failures, one changed file at 0% coverage, the zero-change run, the tool count defect, the Codespaces workspace path) and two awaiting_ci findings (workflow green run, shell coverage) remain.

**Fail-closed reminder:** this audit does not mark the branch ready for merge.

---

### Policy-by-Policy Summary

#### General Code Change Policy (Section 2)
- ✅ Before Making Changes: plan and preflight recorded
- ✅ Design Principles: tool-produced sweep
- ✅ Module & File Structure: within size tiers
- ⚠️ Naming, Docs, Comments: one historical doc reference changed meaning
- ❌ Toolchain Execution: Pester failures
- ✅ Summarize & Document: evidence complete

#### Language-Specific Code Change Policy (Section 3)

**For PowerShell:**
- ✅ Tooling & Baseline: static clean
- ✅ PowerShell Design & Safety: unchanged
- ✅ Structure & Naming: approved verbs
- ❌ Toolchain: Pester failures

#### General Unit Test Policy (Section 1)
- ✅ Core Principles: parallel, deterministic
- ❌ Coverage & Scenarios: Enter-DrmHarnessShell.ps1 at 0%
- ✅ Test Structure: unchanged
- ✅ External Dependencies: none added
- ✅ Policy Audit: this document

#### Language-Specific Unit Test Policy (Section 4)

**For PowerShell:**
- ✅ Framework & Scope: Pester 6 through PoshQC
- ⚠️ Test Style & Structure: entry-script test gap
- ✅ Naming & Readability: unchanged
- ❌ Toolchain: 2 failures

---

### Metrics Summary

- ❌ Pester 33983/34003 passing (2 failed, 18 skipped)
- ✅ pytest 17146/17152 passing (0 failed)
- ✅ Jest 7375 and 7392 passing
- ✅ Repo-wide coverage above thresholds for every measured language
- ❌ One changed PowerShell production file below 85% lines
- ✅ Static checks clean in all three languages

---

### Recommendation

**Needs revision**

Run a full remediation cycle for the five autonomous findings, then wait on integration CI for the workflow and shell-coverage checks. See remediation-inputs.2026-12-06T22-00.md.

---

## Appendix A: Test Inventory

Failing tests:

1. Committed process-reduction ledger chain › PRC-LEDGER-CHAIN-HOLDS reverts every entry newest-first with no error
2. Committed process-reduction ledger chain › PRC-LEDGER-SUBCHAIN-HOLDS reverts the newer entries and later landings before each stored patch with no error

Renamed test files: `tests/scripts/dev-tools/Enter-DrmHarnessShell.Tests.ps1` (from `Enter-DrmCopilotShell.Tests.ps1`). The full suite inventory is in the JUnit outputs referenced by the final gate artifacts.

---

## Appendix B: Toolchain Commands Reference

```bash
# Review checks run by this reviewer
git diff --name-status -M 06332e613e1d90897fd2a067253747cfbc2a1348..HEAD
git log --format='%h %s' 06332e613e1d90897fd2a067253747cfbc2a1348..HEAD
env -u VIRTUAL_ENV poetry run python scripts/dev_tools/validate_evidence_locations.py --root .
grep -n -A12 'Enter-DrmHarnessShell.ps1">' artifacts/pester/powershell-coverage.xml

# Executor gates (read from evidence, not re-run)
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch --cov-report=term-missing
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension --coverage
poetry run black --check . ; poetry run ruff check . ; poetry run pyright
npm run format:check ; npm run lint ; npm run typecheck
```

```powershell
Import-Module ./scripts/powershell/PoshQC; Invoke-PoshQCFormat -Root .
Import-Module ./scripts/powershell/PoshQC; Invoke-PoshQCAnalyze -Root .
Import-Module ./scripts/powershell/PoshQC; Invoke-PoshQCParallelTest -Root .
./scripts/product-rename/Invoke-ProductRename.ps1 -DryRun -ReportPath <FEATURE>/evidence/regression-testing/zero-change-run.<timestamp>.md
./scripts/product-rename/Invoke-ProductRenameGuard.ps1
```

---

**Audit Completed By:** feature-review agent  
**Audit Date:** 2026-12-06  
**Policy Version:** Current (as of audit date)
