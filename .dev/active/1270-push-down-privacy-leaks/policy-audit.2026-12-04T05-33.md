# Policy Compliance Audit: push-down-privacy-leaks (#1270)

**Audit Date:** 2026-12-04
**Code Under Test:** merge base `fe64e5d91cbd607ea7a3610a8a7486f61946447a` of `origin/main` and reviewed head `b959cefa5abcc175be2071725b1637f7ba6594a5` of `bug/push-down-privacy-leaks-1270`; the diff between them lists the changed files (171 files, 4758 insertions, 435 deletions)

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|----------|--------------|-------|-------------|-------------------|---------------------|-------------------|
| TypeScript | 38 files (16 production, 22 test) | 7095 extension Jest tests | PASS 7094 pass, 1 fail (the Phase 0 baseline failure, location-induced) | 97.66% lines, 95.11% branches | 97.68% lines, 95.14% branches | 100% lines, 93.93% branches (push-down-privacy-guard.ts) |
| Python | 5 files (1 production, 4 test) | 17146 pytest tests | PASS 17146 pass, 0 fail | 98.02% lines, 95.50% branches | 98.03% lines, 95.52% branches | 95.10% lines, 100% branches (new_potential_bug_entry.py) |
| PowerShell | 19 files (7 production, 12 test) | 32620 Pester tests | PASS 32598 pass, 0 fail, 22 skipped | 96.95% lines | 96.96% lines | 100% lines (PushDownPrivacyScan.psm1) |
| Bash | 1 file (bats test, author literal only) | N/A tests | PASS suite run in task-check P1-T4 | N/A (no coverage) | N/A (no coverage) | N/A |
| JSON | 8 files | N/A | PASS parsed by the consuming suites; prettier clean | N/A (config files) | N/A (config files) | N/A |

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: `.dev/active/1270-push-down-privacy-leaks/evidence/baseline/jest-extension-baseline.2026-12-04T02-51.md`
- TypeScript post-change coverage artifact: `.dev/active/1270-push-down-privacy-leaks/evidence/qa-gates/final-jest-extension.2026-12-04T05-26.md` and the reviewer root report `coverage/lcov.info` (selection-recorded run, per-file figures only)
- PowerShell baseline coverage artifact: `.dev/active/1270-push-down-privacy-leaks/evidence/baseline/pester-baseline.2026-12-04T02-49.md`
- PowerShell post-change coverage artifact: `.dev/active/1270-push-down-privacy-leaks/evidence/qa-gates/final-pester.2026-12-04T05-22.md` and `artifacts/pester/powershell-coverage.xml`
- Python baseline coverage artifact: `.dev/active/1270-push-down-privacy-leaks/evidence/baseline/pytest-baseline.2026-12-04T02-51.md`
- Python post-change coverage artifact: `.dev/active/1270-push-down-privacy-leaks/evidence/qa-gates/final-pytest.2026-12-04T05-24.md` and `artifacts/python/lcov.info`
- Per-language comparison summary: `### 1.2.1 Per-Language Coverage Comparison` and `.dev/active/1270-push-down-privacy-leaks/evidence/qa-gates/coverage-comparison.2026-12-04T05-27.md`

---

## Executive Summary

The branch fixes the eight items of issue #1270: it removes `permissions.additionalDirectories` from both copies of `.claude/settings.json` and from the parity matrix, replaces home-directory literals in payload skills and in tests and fixtures with synthetic values, changes the potential-entry author default to `repository owner` with a validated optional override, writes placeholder roots into push-down records, routes the self-review template read through `resolve_policy_audit_template_asset`, makes `config/orchestration-routing.json` the single authority for the `fable_policy` default, adds a privacy guard (a PowerShell repository gate and a TypeScript publisher guard over one pattern file and one shared vector corpus), and documents the item 8 routes with a recorded deferral for 8(b).

I read the PR context summary and appendix (collected at the reviewed head), the spec, the plan, the Phase 0 baseline and final-QC evidence, the self-review, and the full diff of every production file. I re-ran three check-only probes: the generator `-Check` (no drift), the evidence-location validator (exit 0, no finding), and a privacy scan of the added lines. I also ran the root Jest suite once with coverage to produce the canonical `coverage/lcov.info`, which was absent; this is disclosed under `## 8. Gaps and Exceptions`.

**Policy documents evaluated:**
- PASS `general-code-change.md`
- PASS `general-unit-test.md`
- PASS `tonality.md`
- PASS `quality-tiers.md` (`quality-tiers.yml` exists; no new top-level project folder; `scripts/ci/` existed at the merge base)

**Language-specific policies evaluated:**
- PASS `typescript.md` and `typescript-suppressions.md`
- PASS `python.md` and `python-suppressions.md` (no new Python file; one existing production file reduced)
- PASS `powershell.md`
- PASS Bash: one bats test literal changed; no production shell file
- PASS JSON: strict JSON in the new pattern file and vector corpus
- N/A `csharp.md` and `ci-workflows.md`: zero changed files under those scopes

**Temporary artifacts cleanup:**
- PASS No temporary script is in the branch diff; executor helpers lived under the issue scratch directory.
- PASS The worktree is clean at the reviewed head after the review probes (`git status --porcelain` empty).

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Independence** | PASS | New suites read tracked files once in `BeforeAll` or module scope and keep no shared mutable state; the full parallel gates (Invoke-PoshQCParallelTest, pytest -n auto, Jest workers) passed. |
| **Isolation** | PASS | One behavior per `It`/`it`: vector cases, author rejections, record roots, guard ordering, delivery exemption. |
| **Fast Execution** | PASS | Full Pester 676 s, pytest 159 s, extension Jest 12 s; the new suites run in seconds. |
| **Determinism** | PASS | Fixed clocks, in-memory filesystems, injected runners and providers; no wall clock or random input. |
| **Readability & Maintainability** | PASS | Arrange-Act-Assert comments, issue-tagged headers, descriptive names. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Baseline Coverage Documented** | PASS | Phase 0 full runs: Pester 96.95% lines; pytest 98.02% lines, 95.50% branches; extension Jest 97.66% lines, 95.11% branches, with per-file figures for every TypeScript file the plan edits. |
| **No Coverage Regression** | PASS | Final full runs: Pester 96.96%; pytest 98.03% and 95.52%; Jest 97.68% and 95.14%. No changed file's uncovered-line count grew (coverage-comparison artifact). |
| **Changed Files Meet Thresholds** | PASS | Every changed TypeScript and Python production file is at or above 85% line and 75% branch, read from the single gate run; `feature-entry-handlers.ts` is unchanged by the branch and rose from 71.42% to 85.71%. `repo-automation-service-contract.ts` is declarations only (0 of 359 lines executable behavior), unchanged in kind. Changed PowerShell production files: `new-potential-entry.ps1` 93.55%, `TestCadenceDiagnostic.psm1` 98.21%. |
| **New Code Coverage** | PASS | `push-down-privacy-guard.ts` 199/199 lines, 31/33 branches; `PushDownPrivacyScan.psm1` 58/58 lines. |
| **Comprehensive Coverage** | PASS | Every exported function of both new modules has direct tests: `findPrivacyFindings`, `assertNoPrivacyFindings`, `readGitUserName`, `resolveGitUserName`, `ConvertFrom-PushDownPrivacyPatternText`, `Test-PushDownPrivacyNoreplyAddress`, `Find-PushDownPrivacyFinding`, `Get-PushDownPrivacyFileList`. |
| **Positive Flows** | PASS | 21-vector corpus positives, default and override author, record placeholders, clean real payload. |
| **Negative Flows** | PASS | Author rejections (whitespace-only, CR or LF, angle brackets) in the MCP parser, the VS Code invocation, and the PowerShell script; pattern-file schema, allow-rule, and kind errors. |
| **Edge Cases** | PASS | Placeholder segments, lower-case `/users/` URL paths, regex source text, `noreply` local part and domain, a positive address beside a noreply address, padded and whitespace user names. |
| **Error Handling** | PASS | The guard throws before the first write; messages and validation errors are asserted not to contain the matched or supplied value. |
| **Concurrency** | N/A | No concurrent code path added. |
| **State Transitions** | N/A | No stateful component added. |

### 1.2.1 Per-Language Coverage Comparison

- TypeScript: Baseline: 97.66% lines, 95.11% branches (from the `Phase 0 baseline` artifact) -> Post-change: 97.68% lines, 95.14% branches. Change: +0.02% lines, +0.03% branches. New/changed-code coverage: 100% lines and 93.93% branches for the new guard; every changed production file at or above 85% lines and 75% branches with no per-file drop. Disposition: PASS. Evidence: `.dev/active/1270-push-down-privacy-leaks/evidence/baseline/jest-extension-baseline.2026-12-04T02-51.md`, `.dev/active/1270-push-down-privacy-leaks/evidence/qa-gates/final-jest-extension.2026-12-04T05-26.md`, `coverage/lcov.info` (reviewer root report, per-file figures equal to the final run).
- Python: Baseline: 98.02% lines, 95.50% branches (from the `Phase 0 baseline` artifact) -> Post-change: 98.03% lines, 95.52% branches. Change: +0.01% lines, +0.02% branches. New/changed-code coverage: 95.10% lines and 100% branches for `scripts/dev_tools/new_potential_bug_entry.py`. Disposition: PASS. Evidence: `.dev/active/1270-push-down-privacy-leaks/evidence/baseline/pytest-baseline.2026-12-04T02-51.md`, `.dev/active/1270-push-down-privacy-leaks/evidence/qa-gates/final-pytest.2026-12-04T05-24.md`, `artifacts/python/lcov.info`.
- PowerShell: Baseline: 96.95% lines (from the `Phase 0 baseline` artifact) -> Post-change: 96.96% lines. Change: +0.01% lines. New/changed-code coverage: 100% lines for `scripts/ci/PushDownPrivacyScan.psm1`; `scripts/dev-tools/new-potential-entry.ps1` 91.21% to 93.55%. Disposition: PASS. Evidence: `.dev/active/1270-push-down-privacy-leaks/evidence/baseline/pester-baseline.2026-12-04T02-49.md`, `.dev/active/1270-push-down-privacy-leaks/evidence/qa-gates/final-pester.2026-12-04T05-22.md`, `artifacts/pester/powershell-coverage.xml`.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Clear Failure Messages** | PASS | The repository gate's `-Because` text lists each finding as relative path and pattern id; Jest assertions name the expected `<relative path> (<pattern id>)` strings. |
| **Arrange-Act-Assert Pattern** | PASS | Section comments in the new Jest and Pester cases. |
| **Document Intent** | PASS | Suite headers state the issue and the invariant; test names state the scenario. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Avoid External Dependencies** | PASS | No test starts git: the two service push-down suites inject a fake runner, and the PowerShell author tests use an AST check instead of a git invocation. Tests read tracked files only. |
| **Use Mocks/Stubs** | PASS | Fake `CommandRunner`, in-memory filesystems, injected `gitUserName` providers, Pester mocks of `Copy-Item`, `Set-Content`, and `New-Item`. |
| **Environment Stability** | PASS | No test creates a file (searched the added test lines for temporary-file APIs: none); the leak scan reports 0 failures. |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Pre-submission Review** | PASS | `evidence/qa-gates/self-review.2026-12-04T05-30.md` has 74 rows and no FAIL row; this audit repeats the checks against the head. |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Clarify the objective** | PASS | `spec.md` root-cause analysis per item and 39 acceptance criteria. |
| **Read existing change plans** | PASS | `plan.2026-12-03T20-23.md`, two preflight rounds recorded under `evidence/other/`. |
| **Document the plan** | PASS | Plan plus one task-check record per task (P0-T1 to P4-T6) and four phase gates. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Simplicity first** | PASS | One pure guard module per runtime; the record change is three written values; the author path is a pure function with no process. |
| **Reusability** | PASS | One pattern file and one vector corpus consumed by both runtimes; `validateAuthorOverride` shared by the MCP parser, the VS Code invocation, and the library. |
| **Extensibility** | PASS | Optional `gitUserName` provider and `runner` seams; allow rules are data-driven. |
| **Separation of concerns** | PASS | Pure scan functions are separate from file enumeration (PowerShell `ListChildItem` seam) and from the git lookup (TypeScript runner). |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Cohesive modules** | PASS | `PushDownPrivacyScan.psm1` (171 lines) and `push-down-privacy-guard.ts` (199 lines) each hold one concern. |
| **At or below the 800-line hard limit** | PASS | Logical line counts of all added or modified covered files: largest `repo-automation-service.ts` 554, `codex-agents-customizations.test.ts` 547, `push-down-service-call.test.ts` 544. No covered file at or above 700 lines, so no Warning. `config/file-size-baseline.json` is not in the diff. |
| **Public vs internal** | PASS | Exports limited to the guard API, the pattern and allow constants, `RECORD_BUNDLE_ROOT_PLACEHOLDER`, `DEFAULT_AUTHOR`, `resolveAuthor`, and `validateAuthorOverride`; `isAllowed` and `regexFinds` stay private. |
| **No circular dependencies** | PASS | The guard imports only `subprocess-runner` types; `new-potential-bug-entry.ts` imports `workflow-command-arguments.ts`, which imports nothing from `lib/new-potential-bug-entry`. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Descriptive names** | PASS | `Find-PushDownPrivacyFinding`, `assertNoPrivacyFindings`, `resolveAuthor`, `validateAuthorOverride`. |
| **Docs/docstrings** | PASS | TSDoc on each new export; comment-based help on each new PowerShell function and on `Get-AuthorName`. |
| **Comment why, not what** | PASS | Issue-tagged comments explain the record placeholders, the scan point before the first write, and the delivery-entry exemption. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|------------|--------|----------|
| **1. Formatting** | PASS | prettier, black, PoshQC format: 0 drift (final static artifacts). |
| **2. Linting** | PASS | eslint 0, ruff 0, PSScriptAnalyzer 0 across the 19 PowerShell files (retry loop for a known analyzer hang recorded). |
| **3. Type checking** | PASS | tsc over both TypeScript configs 0 errors; pyright 0 errors. |
| **4. Testing** | PASS | Pester 0 failures, pytest 0 failures, extension Jest one failure equal to the Phase 0 baseline failure. |
| **Full toolchain loop** | PASS | One restart (a branch-coverage drop in `repo-automation-service-push-down.ts` fixed by making `runner` required), then a clean static and Jest pass. |
| **Explicit reporting** | PASS | Every evidence file carries Timestamp, Command, EXIT_CODE, and Output Summary. |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Summarize changes** | PASS | Section 9 and the phase commit messages. |
| **Design choices explained** | PASS | `spec.md` design table; the plan records the `jest.push-down-coverage.json` placement for the per-file threshold. |
| **Update supporting documents** | PASS | Skills, the orchestrator-state rule, the epic-orchestrator and atomic-executor agents, and the execution-environment brief, changed through sources and the generator; process-reduction ledger entries 0001, 0008, 0010, 0015, and 0017 updated in the same commit, which carries the `reduction:` trailers. |
| **Provide next steps** | PASS | Open the pull request; AC-31 and AC-38 are checked off at S9 after CI. |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3A: Python Code Change Policy Compliance

#### 3A.1 Tooling & Baseline

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Formatting with Black** | PASS | `final-static-python.2026-12-04T05-10.md`. |
| **Linting with Ruff** | PASS | Same artifact; 0 findings. |
| **Type checking with Pyright** | PASS | Same artifact; 0 errors. |
| **Testing with Pytest** | PASS | `final-pytest.2026-12-04T05-24.md`: 17146 passed, 0 failed. |

#### 3A.2 Python Design & Typing

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Strong typing** | PASS | `get_author() -> str`; module constant `DEFAULT_AUTHOR`. |
| **Dataclasses for value objects** | N/A | No value object added. |
| **Protocols/ABCs for interfaces** | N/A | No interface added. |
| **Avoid utility classes** | PASS | Module functions only. |

#### 3A.3 Python Error Handling

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Specific exceptions** | PASS | The removed `default_git_config_lookup` was the only subprocess path; no new handler. |
| **Logging over print** | N/A | No output change. |
| **Invariants at construction** | N/A | No class added. |

### Section 3B: PowerShell Code Change Policy Compliance

#### 3B.1 Tooling & Baseline

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Formatting with Invoke-Formatter** | PASS | `final-static-powershell.2026-12-04T05-10.md`: drift 0. |
| **Linting with PSScriptAnalyzer** | PASS | Same artifact: 0 findings across 19 files. |
| **Fix all findings** | PASS | No findings. |
| **PowerShell 5.1 & 7.6+ compatible** | PASS | The new module and gate declare `#Requires -Version 7.0`, as the existing `scripts/ci` modules do; the repository rule requires PowerShell 7+. |

#### 3B.2 PowerShell Design & Safety

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Advanced functions** | PASS | `CmdletBinding` and `OutputType` on every new function and on `Get-AuthorName`. |
| **Parameter validation** | PASS | `Mandatory`, `AllowEmptyString`, `AllowNull` where required; author rules enforced in `Get-AuthorName`. |
| **Avoid global state** | PASS | `Set-StrictMode -Version Latest`; no script-scope mutable state in the module. |
| **Error handling** | PASS | `ConvertFrom-Json -ErrorAction Stop`; terminating errors for schema, allow-rule, kind, and author violations. |

#### 3B.3 Structure, Naming, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Cohesive and at or below the 800-line hard limit** | PASS | Largest changed PowerShell file `new-potential-entry.Tests.ps1` 518 lines. |
| **Approved verbs** | PASS | ConvertFrom, Test, Find, Get. |
| **Comment why** | PASS | Module description states why findings never carry matched text. |

#### 3B.4 Running the Toolchain

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Step 1: Format** | PASS | Static artifact. |
| **Step 2: Analyze** | PASS | Static artifact. |
| **Step 3: Type check** | N/A | Not applicable for PowerShell. |
| **Step 4: Test** | PASS | Full parallel Pester gate, exit 0. |
| **Rerun loop if needed** | PASS | The TypeScript-only restart did not touch PowerShell files. |

### Section 3C: Bash Script Policy Compliance

#### 3C.1 Tooling & Baseline

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Formatting with shfmt** | N/A | No production shell file changed. |
| **Linting with shellcheck** | N/A | No production shell file changed. |
| **Testing with bats** | PASS | `tests/shell/test_cleanup_worktrees_classification.bats` (author literal only) ran in task-check P1-T4; run-scope record `bats` full run. |

#### 3C.2 Bash Script Design

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Portable shebang** | N/A | No script added. |
| **Error handling** | N/A | No script added. |
| **At or below the 800-line hard limit** | PASS | The bats file is below 500 lines. |

### Section 3D: JSON Configuration Policy Compliance

#### 3D.1 JSON Tooling

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Formatting with jq** | PASS | prettier `*.json` check clean for the extension; the new config and corpus parse in both runtimes. |
| **Schema validation** | PASS | `PushDownPrivacyScan.Tests.ps1` asserts `schema_version` 1, ids PD1 to PD5, and the single allow rule; the Jest test pins the constants to the file. |
| **Required $schema** | N/A | The new files are not governed schema documents. |

#### 3D.2 JSON Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Strict JSON only** | PASS | No comments or trailing commas. |
| **Deterministic key order** | PASS | Key order is fixed by the files and matches the spec order. |

---

## 4. Language-Specific Unit Test Policy Compliance

### Section 4A: Python Unit Test Policy Compliance

#### 4A.1 Framework and Scope

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Use Pytest** | PASS | Existing test modules updated; no new Python file. |
| **Coverage expectation** | PASS | Changed module 95.10% lines and 100% branches; repo-wide figures read from the final-QC full run (98.03%, 95.52%); the CI threshold step is listed in `## CI Cross-check`. |

#### 4A.2 Test Style and Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Focused unit tests** | PASS | `test_new_potential_bug_entry.py` asserts the default author with no git lookup. |
| **Mocking sparingly** | PASS | No new mocks. |
| **Organization** | PASS | Tests mirror `scripts/dev_tools`. |

#### 4A.3 Naming and Readability

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Naming conventions** | PASS | Descriptive `test_` names. |
| **Docstrings/comments** | PASS | Existing docstring style kept. |

#### 4A.4 Running the Toolchain

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Use Pytest** | PASS | Launcher `run-test-suite.sh pytest` with `-n auto`. |
| **No Alternative Test Runners** | PASS | Pytest only. |

### Section 4B: PowerShell Unit Test Policy Compliance

#### 4B.1 Framework and Scope

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Use Pester v6.x** | PASS | `Describe`/`It` with `-ForEach` data cases and `Should -Invoke`. |
| **Use PoshQC Configuration** | PASS | Launcher `run-test-suite.sh pester` over `Invoke-PoshQCParallelTest`. |
| **PowerShell 5.1 & 7.6+ Compatible** | PASS | See 3B.1. |

#### 4B.2 Test Style and Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Focused Unit Tests** | PASS | Vector cases, schema cases, enumeration seam cases, and gate cases are separate `It` blocks. |
| **Test Behavior Over Implementation** | PASS | Assertions on finding ids, file presence, and written author lines. |
| **Mocking Used Sparingly** | PASS | File cmdlets mocked only in the entry-guard and author tests; no executable is mocked. |
| **Organization** | PASS | **Test file:** `tests/scripts/ci/PushDownPrivacyScan.Tests.ps1`; **Code file:** `scripts/ci/PushDownPrivacyScan.psm1`. |

#### 4B.3 Naming and Readability

| Requirement | Status | Evidence |
|------------|--------|----------|
| **File Naming** | PASS | `*.Tests.ps1`. |
| **Describe/Context/It Structure** | PASS | The repository gate has 2 Describe blocks and 4 test definitions. |
| **Logical Grouping** | PASS | Grouped by function and by gate. |
| **Docstrings/Comments** | PASS | Comment-based help headers. |

#### 4B.4 Running the Toolchain

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Use PoshQCTest Command** | PASS | Launcher over `Invoke-PoshQCParallelTest`. |
| **No Alternative Test Runners** | PASS | Pester only. |

---

## 5. Test Coverage Detail

### push-down-privacy-guard.ts (Jest, 37 cases including 21 corpus vectors)

| Test Name | Scenario Type | Lines Covered | Status |
|-----------|--------------|---------------|--------|
| privacy pattern constants equal the pattern file | Positive | constants | PASS |
| returns the expected pattern ids for each corpus vector | Positive, Negative, Edge Case | `findPrivacyFindings`, `regexFinds`, `isAllowed` | PASS |
| PD5 matches case-insensitively; skipped for empty, unset, throwing provider | Edge Case, Error Handling | `findPrivacyFindings`, `resolveGitUserName` | PASS |
| lists every finding without the matched text | Error Handling | `assertNoPrivacyFindings` | PASS |
| readGitUserName trimmed value, non-zero exit, empty, runner throws | Positive, Error Handling | `readGitUserName` | PASS |
| zero findings over the five real payload roots | Positive | all | PASS |

**Coverage:** 100% lines, 93.93% branches.

**Not covered:** two default-operand branches (`pattern.source ?? ""` and `pattern.flags ?? ""`) that the fixed constants never take.

### applyPushDownPlan guard integration (push-down-apply.test.ts, 6 cases)

| Test Name | Scenario Type | Lines Covered | Status |
|-----------|--------------|---------------|--------|
| throws before any write for a claude, codex, copilot payload with a finding | Error Handling | guard call before `WriteIfChangedFileSystem` | PASS |
| throws before any write for the provider user name | Error Handling | PD5 path | PASS |
| writes a clean payload when the provider throws | Edge Case | provider failure | PASS |
| does not scan delivery entries | Edge Case | `entry.kind` filter | PASS |

### PushDownPrivacyScan.psm1 (Pester)

**Coverage:** 58 of 58 lines. The vector cases consume the same corpus as Jest.

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|--------|-------|--------|
| Total Tests | Pester 32620, pytest 17152 (6 skipped), extension Jest 7095 | PASS |
| Tests Passed | Pester 32598, pytest 17146, Jest 7094 | PASS |
| Tests Failed | Pester 0, pytest 0, Jest 1 (Phase 0 baseline failure) | PASS |
| Execution Time | Pester 676 s, pytest 159 s, Jest 12 s | PASS |
| Test File Size | largest changed test file 547 logical lines | PASS at or below 800 lines |
| Code Coverage | see the coverage table | PASS |

---

## 7. Code Quality Checks

**For Python:**

| Check | Command | Result | Status |
|-------|---------|--------|--------|
| Black Formatting | `poetry run black --check` | 0 changes | PASS |
| Ruff Linting | `poetry run ruff check` | 0 findings | PASS |
| Pyright Type Checking | `poetry run pyright` | 0 errors | PASS |
| Pytest Tests | launcher `pytest -n auto` | 17146 pass, 0 fail | PASS |

**For PowerShell:**

| Check | Command | Result | Status |
|-------|---------|--------|--------|
| Invoke-Formatter | PoshQC format, check-only | 0 drift | PASS |
| PSScriptAnalyzer | per-file analyzer with repo settings | 0 findings | PASS |
| Pester Tests | launcher `pester` | 32598 pass, 0 fail | PASS |

**For TypeScript:**

| Check | Command | Result | Status |
|-------|---------|--------|--------|
| Prettier | `npx prettier --check` | clean | PASS |
| ESLint | `npx eslint src test` | 0 findings | PASS |
| tsc | both configs, `--noEmit` | 0 errors | PASS |
| Jest | launcher `jest-extension --coverage` | 7094 pass, 1 baseline fail | PASS |

**Notes:**
- Pre-existing Jest failure: `test/lib/validate/orchestration-handoff-materializer-production.test.ts` asserts that no recorded git invocation matches the word pattern for fetch, ls-remote, pull, push, or clone. The recorded invocation contains the absolute worktree folder, and the worktree folder name begins with the word "push", so the word-boundary pattern matches. I reproduced the failure in the reviewer root run and confirmed the received string is the `rev-parse --show-toplevel` call under the worktree folder. The test file is not in the branch diff, and CI run on the merge base `fe64e5d91` (main, workflow CI) concluded `success`. The failure is baseline and location-induced and does not occur in a checkout whose path holds none of those words, such as the CI runner checkout.
- Generator: `scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check` re-run by the reviewer: "harness-generation: no drift".
- Bundle parity re-checked by byte comparison: all 15 changed source surfaces equal their bundle copies; the two `new-potential-entry.ps1` copies are equal; `additionalDirectories` occurs 0 times in both settings copies.
- Pinned hashes: the SHA-256 of `.claude/agents/epic-orchestrator.md` and `.claude/skills/epic-orchestrate/SKILL.md` at the head equal the two new values in `PINNED_FROZEN_SURFACE_HASHES`; no other pin changed.
- Ledger: the commit that edits recorded regions carries `reduction: 0001`, `0008`, `0010`, `0015`, and `0017`, and the same commit updates those entries; the process-reduction chain suites ran inside the full Pester gate with 0 failures.
- Coverage exclusion: no `exclude`, `omit`, `coveragePathIgnorePatterns`, or settings-file coverage path changed; the only coverage-config change adds a per-file threshold. No `.push-down-manifest.json` or `vendored-coverage-exemptions.json` is in the diff.
- Report freshness: the newest commit touching `*.py` and PowerShell files is `9bcf1b558` (04:54Z), earlier than the Python (05:24Z) and Pester (05:21Z) reports; the newest `*.ts` commit `b959cefa5` (05:31Z) is earlier than the reviewer root report (05:39Z). The restart edit to `repo-automation-service-push-down.ts` (05:25Z) precedes the final Jest run (05:26Z).
- Documentation surface check: `docs/documentation-estate/docs-profile.json` is absent at the head, so the check is not applicable.

---

## CI Cross-check

| Check | Claimed outcome | Claimed figure | Head | Source |
|-------|-----------------|----------------|------|--------|
| PowerShell QC (Pester full gate, includes PushDownPrivacy.RepoGate) | pass | 32598 pass, 0 fail, 96.96% lines | b959cefa5abcc175be2071725b1637f7ba6594a5 | `evidence/qa-gates/final-pester.2026-12-04T05-22.md` |
| PowerShell static (format, analyze) | pass | 0 drift, 0 findings | b959cefa5abcc175be2071725b1637f7ba6594a5 | `evidence/qa-gates/final-static-powershell.2026-12-04T05-10.md` |
| quality-checks7 / Code Quality & Tests (3.13) and Enforce Python coverage thresholds | pass | 98.03% lines, 95.52% branches | b959cefa5abcc175be2071725b1637f7ba6594a5 | `evidence/qa-gates/final-pytest.2026-12-04T05-24.md`, `evidence/qa-gates/final-static-python.2026-12-04T05-10.md` |
| drm-copilot extension tests (Jest, prettier, eslint, tsc) | pass | 97.68% lines, 95.14% branches; 1 location-induced local failure | b959cefa5abcc175be2071725b1637f7ba6594a5 | `evidence/qa-gates/final-jest-extension.2026-12-04T05-26.md`, `evidence/qa-gates/final-static-typescript.2026-12-04T05-26.md` |
| Harness generation drift check | pass | no drift | b959cefa5abcc175be2071725b1637f7ba6594a5 | `evidence/qa-gates/privacy-review.2026-12-04T05-28.md`; reviewer re-run |

No pull request and no CI run exist for the head yet; the orchestrator compares these rows with CI at S9.

---

## Evidence Location Compliance

`validate_evidence_locations.py --root .` exited 0 with no output. The branch diff contains no path under `artifacts/baselines/`, `artifacts/qa/`, `artifacts/evidence/`, or `artifacts/coverage/`; every evidence file is under `.dev/active/1270-push-down-privacy-leaks/evidence/<kind>/`. All evidence files in the diff have status `A` (append-only); no earlier evidence is modified.

## Privacy Review

- PD1 to PD4 over the 4762 added lines of the diff: every PD1 to PD3 match carries the synthetic account segment `example`, except three in the committed research artifact that name the hosted-runner account and two synthetic test accounts (`operator`, `dev`) used by existing tests; none names a person or this host's account. PD4 matches: 29, all in the `example.invalid` domain or carrying `noreply`.
- Case-insensitive search of the added lines for the configured git user name: 0 matches. Whole-word search for its first and last tokens: 0 and 0. Search for the configured git email and for the local home-account segment: 0 and 0. Values were read at run time and are not recorded here.
- Untracked files at the head: none.
- The real payload contains no file with the configured git user name (count over the five payload roots: 0), so PD5 does not block the owner's own push-down.

## Rejected Scope Narrowing

None detected. The caller stated the full branch diff against `main` as the scope, listed AC-31 and AC-38 as CI-dependent (consistent with the spec), and asked for evidence reads instead of static re-runs, which matches the evidence model.

---

## 8. Gaps and Exceptions

### Identified Gaps
- AC-31 and AC-38 are CI-dependent and pending-CI; they are not blocking findings.
- Reviewer process disclosure: the canonical TypeScript report `coverage/lcov.info` at the worktree root was absent (the executor gate ran in `extensions/drm-copilot`). I ran `run-test-suite.sh jest --coverage` once at the worktree root with the changed Jest test files as arguments. The launcher recorded the run as a selection run, but Jest executed the whole root population (436 suites, 7111 pass, 1 fail, the same baseline failure, 14 s). This exceeds the review contract's selection-only instruction; it wrote only gitignored output. Its per-file figures for all 16 changed TypeScript production files equal the final-QC figures exactly; repo-wide figures are read from the final-QC artifact, not from this run.

### Approved Exceptions
- The final self-review read the three templates from `.dev/templates/policy_audit/` in the repository, which the new contract text forbids; the plan records this as the P5-T8 exception because the executing `atomic-executor` definition gains `resolve_policy_audit_template_asset` only after this branch merges.

### Removed/Skipped Tests
- Tests of the removed git and `USERNAME` author lookups (TypeScript `defaultGitConfigLookup` and `getAuthor`, PowerShell `Get-AuthorName` lookup cases, Python `default_git_config_lookup`) were removed with the behavior they tested; each is replaced by default-author and override tests, and the service-call test now asserts that the runner records no call at all.

---

## 9. Summary of Changes

Push-down no longer carries personal or machine-specific data: the settings entry and home-path literals are removed, potential entries default to `repository owner`, records use placeholder roots, and a guard in CI and in every publisher fails before any write when payload text holds a home path, a non-noreply address, or the local git user name. The template route and `fable_policy` authority are documented, and item 8 is documented with a recorded deferral.

---

## 10. Compliance Verdict

### Overall Status: FULLY COMPLIANT

Every audited policy passes. No blocking finding. Two criteria are pending-CI.

### Metrics Summary

- PASS Pester 32598 of 32598 counted passing; pytest 17146 of 17146; Jest 7094 of 7095 with the single baseline failure
- PASS repo-wide coverage at or above baseline in all three languages
- PASS new modules: 100% lines (both), 93.93% branches (TypeScript)
- PASS generator no drift; bundle parity; pinned hashes; evidence append-only
- PASS privacy scan of added lines; git user name 0 matches

### Recommendation

**Ready for merge** after the PR CI run is green at the head and AC-31 and AC-38 are checked off at S9.

---

## Appendix A: Test Inventory

### Complete Test List

1. privacy pattern constants › equal config/push-down-privacy-patterns.json
2. findPrivacyFindings over the shared vector corpus › returns the expected pattern ids for vector (21 vectors)
3. findPrivacyFindings over the shared vector corpus › records the relative path on every finding
4. PD5 git user name › matches the provider value case-insensitively; is skipped for an empty, unset, throwing provider; is skipped when no provider is supplied
5. assertNoPrivacyFindings › returns without error; lists every finding without the matched text
6. readGitUserName › trimmed value; non-zero exit; empty value; runner throws
7. guard over the real payload roots › zero findings across the five payload roots
8. applyPushDownPlan privacy guard › throws before any write (claude, codex, copilot); PD5 provider; provider throws; delivery entries not scanned
9. Push-down payload privacy gate › enumerates each root; includes dot-entries; zero PD1 to PD4 findings
10. .claude/settings.json permissions › no additionalDirectories (two copies)
11. PushDownPrivacyScan › schema, allow rule, unknown kind, vector cases, noreply helper, file enumeration seam
12. new-potential-entry › default author, trimmed override, invalid override aborts before any write, no git or USERNAME read (AST)
13. newPotentialBugEntryServiceCall › default author with no runner call; trimmed override
14. validateAuthorOverride, MCP input parsers, workflow invocations, MCP schemas › optional author property and rejections
15. renderPushDownSummary and exclusionReportPayload › placeholder roots and relative manifest path; per-publisher records hold no absolute path
16. fable-policy-authority-wording and push-down-privacy-wording suites › authority sentence, marker line, template route, tool route, root-file route, cleanup-manifest sentence

---

## Appendix B: Toolchain Commands Reference

```text
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension --coverage
pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check
poetry run python scripts/dev_tools/validate_evidence_locations.py --root .
```

---

**Audit Completed By:** feature-review agent
**Audit Date:** 2026-12-04
**Policy Version:** Current (as of audit date)
