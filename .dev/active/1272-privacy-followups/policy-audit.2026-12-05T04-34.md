# Policy Compliance Audit: privacy-followups (#1272)

**Audit Date:** 2026-12-05
**Code Under Test:** merge base `19da8dc70f3b196c5fe9d4885634d00ed98ecee8` of `origin/main` and reviewed head `e1b78031004babbbf16011952a3d51f5aecd4ec1` of `bug/privacy-followups-1272`; the diff between them lists 67 changed files (1461 insertions, 11744 deletions), of which 17 are deletions of tracked output files

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|----------|--------------|-------|-------------|-------------------|---------------------|-------------------|
| TypeScript | 2 files (1 production, 1 test) | 7126 extension Jest tests | PASS 7126 pass, 0 fail | 97.68% lines, 95.14% branches | 97.68% lines, 95.15% branches | 100% lines, 95.65% branches (push-down-privacy-guard.ts) |
| PowerShell | 3 files (1 production module, 2 test) | 32651 Pester tests | PASS 32629 pass, 0 fail, 22 skipped | 96.96% lines | 96.96% lines | 100% lines (PushDownPrivacyScan.psm1, 94 of 94) |
| Python | 0 files | 17146 pytest tests (collateral gate) | PASS 17146 pass, 0 fail | 98.03% lines, 95.52% branches | 98.03% lines, 95.52% branches | N/A - zero changed Python files |
| JSON | 2 files (config, fixture corpus) | N/A | PASS parsed by both consuming suites | N/A (config files) | N/A (config files) | N/A |

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: `.dev/active/1272-privacy-followups/evidence/baseline/jest-extension-baseline.2026-12-04T12-28.md`
- TypeScript post-change coverage artifact: `.dev/active/1272-privacy-followups/evidence/qa-gates/final-qc-jest-extension.2026-12-05T04-09.md` and the reviewer root report `coverage/lcov.info` (`.dev/active/1272-privacy-followups/evidence/qa-gates/review-jest-root.2026-12-05T04-39.md`, per-file figures only)
- PowerShell baseline coverage artifact: `.dev/active/1272-privacy-followups/evidence/baseline/pester-baseline.2026-12-04T12-23.md`
- PowerShell post-change coverage artifact: `.dev/active/1272-privacy-followups/evidence/qa-gates/final-qc-pester.2026-12-05T03-36.md` and `artifacts/pester/powershell-coverage.xml`
- Python baseline coverage artifact: `.dev/active/1272-privacy-followups/evidence/baseline/pytest-baseline.2026-12-04T12-27.md`
- Python post-change coverage artifact: `.dev/active/1272-privacy-followups/evidence/qa-gates/final-qc-pytest.2026-12-05T03-55.md` and `artifacts/python/lcov.info`
- Per-language comparison summary: `### 1.2.1 Per-Language Coverage Comparison`

---

## Executive Summary

The branch implements the three follow-ups of #1270: it removes the 17 tracked output files (`testResults.xml` and 16 files under `virtual/`) and adds root-anchored ignore entries; it corrects the header of `PushDownPrivacy.RepoGate.Tests.ps1` to state that the gate reads every file on disk under the payload roots; and it adds one PD5 normalization (explicit trim set, Unicode NFC, per-code-point lowering with a U+0130 override) to the TypeScript guard and the PowerShell scanner, documented in `config/push-down-privacy-patterns.json` and pinned by 11 new PD5 vectors and 18 normalization vectors in the shared corpus.

I read the PR context summary and appendix (collected at the reviewed head), the spec, the plan, the baseline and final-QC evidence, the self-review, the AC verification record, and the full diff of every production and test file. I re-ran check-only probes: the generator `-Check` (no drift), the evidence-location validator, a scan of all added lines for personal data and absolute paths, logical line counts, and a cross-runtime probe of the two normalization functions (the TypeScript guard bundled with esbuild and run in Node 26.13.0; the PowerShell module on PowerShell 7.6.10 and .NET 10.0.15).

The cross-runtime probe found one blocking defect (F1): for any text that contains U+FFFE, .NET `String.Normalize` throws `ArgumentException` ("String contains invalid Unicode code points"), while JavaScript `normalize` does not throw. `ConvertTo-PushDownPrivacyComparableText` guards only unpaired surrogates, so the PowerShell scanner emits an error and skips composition (or terminates under `-ErrorAction Stop`) while the TypeScript guard composes the text. With an NFC name and an NFD text that also contains U+FFFE, the TypeScript guard reports PD5 and the PowerShell scanner reports nothing. This contradicts the spec's expected result 3 and the config's statement that the normalization is applied identically in both guards.

The same probe found a second blocking defect (F2): the per-code-point lowering takes its case data from each runtime, and the runtimes carry different Unicode versions. Node 26.13.0 (the version CI pins) carries ICU 78.3 and Unicode 17; .NET 10.0.15 on this host lowers with older data. A sweep of every scalar value found 55 code points that TypeScript lowers and PowerShell keeps: U+1C89, U+A7CB, U+A7CC, U+A7CE, U+A7D2, U+A7D4, U+A7DA, U+A7DC, U+10D50 to U+10D65, and U+16EA0 to U+16EB8. Through the shipped functions, name `Example ` U+10D50 `uthor` against text `written by example ` U+10D70 `uthor` gives PD5 in TypeScript and no finding in PowerShell. The plan's runtime probe checked nine characters and concluded that no override beyond U+0130 was needed. NFC results of single code points agreed for every scalar value other than U+FFFE.

**Policy documents evaluated:**
- PASS `general-code-change.md`
- PARTIAL `general-unit-test.md` (scenario completeness: the U+FFFE edge case and the runtime case-data differences are not covered, and the two runtimes diverge on them; see F1 and F2)
- PASS `tonality.md`
- PASS `quality-tiers.md` (`quality-tiers.yml` exists; no new top-level project folder; no new production file)

**Language-specific policies evaluated:**
- PASS `typescript.md` and `typescript-suppressions.md`
- PARTIAL `powershell.md` (error handling: an unhandled .NET method exception escapes `ConvertTo-PushDownPrivacyComparableText` for U+FFFE input; see F1)
- PASS JSON: strict JSON in the config and the corpus
- N/A `python.md`, `python-suppressions.md`, `csharp.md`, `ci-workflows.md`, and Bash: zero changed files under those scopes

**Temporary artifacts cleanup:**
- PASS No temporary script is in the branch diff; executor and reviewer helpers lived under the issue scratch directory.
- PASS The worktree is clean at the reviewed head apart from this review's own artifacts, one new evidence file, and the AC-3 checkbox revert in `spec.md`.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Independence** | PASS | Table-driven cases read the tracked corpus once; the one prototype stub (`String.prototype.toLowerCase`) is restored in a `finally` block; the full parallel gates passed. |
| **Isolation** | PASS | One normalization vector or corpus vector per case; the unpaired-surrogate and multi-code-point cases are separate. |
| **Fast Execution** | PASS | The two Pester files hold 75 tests; the guard Jest file runs in under a second inside the 17.5 s root run. |
| **Determinism** | PASS | Fixed JSON escapes; no clock, randomness, network, or file write. |
| **Readability & Maintainability** | PASS | Names state the vector or behavior; Arrange-Act-Assert comments. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Baseline Coverage Documented** | PASS | Phase 0 full runs: Pester 96.96% lines with the module at 58 of 58; extension Jest 97.68% lines, 95.14% branches with the guard at 199/199 lines, 31/33 branches; pytest 98.03% and 95.52%. |
| **No Coverage Regression** | PASS | Final full runs: Pester 96.96% (49839 covered, 1561 missed, against 49803 and 1561); Jest 97.68% and 95.15% (631 uncovered branches before and after); pytest unchanged. |
| **Changed Files Meet Thresholds** | PASS | `scripts/ci/PushDownPrivacyScan.psm1` 100% lines; `push-down-privacy-guard.ts` 100% lines, 95.65% branches, confirmed by the reviewer root report. |
| **New Code Coverage** | PASS | New PowerShell functions 94 of 94 module lines; new TypeScript functions 100% lines and branches; the two uncovered branch records are the unchanged `??` operands in `regexFinds`. |
| **Comprehensive Coverage** | PASS | `Test-PushDownPrivacyUnpairedSurrogate`, `ConvertTo-PushDownPrivacyComparableText`, `lowerPrivacyCodePoint`, `normalizePrivacyComparableText`, and both PD5 branches are exercised. |
| **Positive Flows** | PASS | PD5 vectors that expect PD5: NFC name with NFD text and the reverse, non-ASCII case, U+0130, U+1E9E, edge trim of U+0085, U+FEFF, U+00A0. |
| **Negative Flows** | PASS | PD5 vectors that expect no finding: U+0131, U+00DF against `ss`, internal U+00A0, a name of only trim-set characters. |
| **Edge Cases** | FAIL | Empty input, the full trim set, a supplementary-plane code point, and unpaired surrogates are covered, but text holding U+FFFE is not (F1), and 55 code points lower differently in the two runtimes (F2). |
| **Error Handling** | FAIL | The self-review states the normalization has no error path; .NET `Normalize` throws for U+FFFE and the exception escapes the PowerShell function (F1). |
| **Concurrency** | N/A | Pure string functions with no shared state. |
| **State Transitions** | N/A | Stateless functions. |

### 1.2.1 Per-Language Coverage Comparison

- TypeScript: Baseline: 97.68% lines, 95.14% branches (from the `Phase 0 baseline` artifact) -> Post-change: 97.68% lines, 95.15% branches. Change: +0.00% lines, +0.01% branches. New/changed-code coverage: 100% lines and 95.65% branches for `push-down-privacy-guard.ts` (baseline 100% and 93.93%); the new functions are at 100% lines and branches. Disposition: PASS. Evidence: `.dev/active/1272-privacy-followups/evidence/baseline/jest-extension-baseline.2026-12-04T12-28.md`, `.dev/active/1272-privacy-followups/evidence/qa-gates/final-qc-jest-extension.2026-12-05T04-09.md`, `coverage/lcov.info` (reviewer root report, per-file figures equal to the final run).
- PowerShell: Baseline: 96.96% lines (from the `Phase 0 baseline` artifact) -> Post-change: 96.96% lines. Change: +0.00% lines (96.961% to 96.963%). New/changed-code coverage: 100% lines for `scripts/ci/PushDownPrivacyScan.psm1` (94 of 94; baseline 58 of 58). Disposition: PASS. Evidence: `.dev/active/1272-privacy-followups/evidence/baseline/pester-baseline.2026-12-04T12-23.md`, `.dev/active/1272-privacy-followups/evidence/qa-gates/final-qc-pester.2026-12-05T03-36.md`, `artifacts/pester/powershell-coverage.xml`.
- Python: Baseline: 98.03% lines, 95.52% branches (from the `Phase 0 baseline` artifact) -> Post-change: 98.03% lines, 95.52% branches. Change: +0.00% lines, +0.00% branches. No Python production file changed. Disposition: PASS. Evidence: `.dev/active/1272-privacy-followups/evidence/baseline/pytest-baseline.2026-12-04T12-27.md`, `.dev/active/1272-privacy-followups/evidence/qa-gates/final-qc-pytest.2026-12-05T03-55.md`, `artifacts/python/lcov.info`.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Clear Failure Messages** | PASS | Exact-equality assertions per named vector show expected and actual strings. |
| **Arrange-Act-Assert Pattern** | PASS | Section comments in the new Jest and Pester cases. |
| **Document Intent** | PASS | The stub case comment states why the stub is needed; suite headers name issue #1272. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Avoid External Dependencies** | PASS | Only the tracked corpus and config are read. |
| **Use Mocks/Stubs** | PASS | One stub of `String.prototype.toLowerCase` for the input `A`, restored with `mockRestore`; it reaches the multi-code-point branch that no current code point other than U+0130 takes. |
| **Environment Stability** | PASS | No temporary file; no global state left. |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Pre-submission Review** | PASS | `evidence/qa-gates/self-review.2026-12-05T04-15.md` with no FAIL row; this audit repeats its checks against the head and adds the cross-runtime probe. |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Clarify the objective** | PASS | `spec.md` root-cause analysis for the three items. |
| **Read existing change plans** | PASS | `plan.2026-12-04T06-32.md`; two preflight rounds recorded under `evidence/other/`. |
| **Document the plan** | PASS | One task-check record per task and two phase gates. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Simplicity first** | PASS | One normalization function per runtime with three linear passes. |
| **Reusability** | PASS | The same function normalizes the name and the text; one corpus drives both suites. |
| **Extensibility** | PASS | Trim set and override are module-level constants. |
| **Separation of concerns** | PASS | Pure functions; I/O (`readGitUserName`, `Get-PushDownPrivacyFileList`) unchanged. |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Cohesive modules** | PASS | The normalization lives in the existing privacy modules; no new production file. |
| **At or below the 800-line hard limit** | PASS | Logical line counts: `PushDownPrivacyScan.psm1` 269, `push-down-privacy-guard.ts` 277, `push-down-privacy-guard.test.ts` 343, `PushDownPrivacyScan.Tests.ps1` 222, `PushDownPrivacy.RepoGate.Tests.ps1` 78. No covered file at or above 700 lines; `config/file-size-baseline.json` is not in the diff. |
| **Public vs internal** | PASS | Exports added: `ConvertTo-PushDownPrivacyComparableText` and `normalizePrivacyComparableText`; helpers stay internal. |
| **No circular dependencies** | PASS | No new import. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Descriptive names** | PASS | `ConvertTo-PushDownPrivacyComparableText`, `normalizePrivacyComparableText`, `PRIVACY_TRIM_CODE_POINTS`. |
| **Docs/docstrings** | PASS | Comment-based help, TSDoc, and the PD5 `normalization` key in the config. |
| **Comment why, not what** | PASS | Comments state why the trim set is explicit and why NFC is skipped for unpaired surrogates. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|------------|--------|----------|
| **1. Formatting** | PASS | PoshQC format 0 drift; prettier clean (`final-qc-static-*.2026-12-05T03-21.md`). |
| **2. Linting** | PASS | PSScriptAnalyzer 0; eslint 0. |
| **3. Type checking** | PASS | `tsc -p ./` and `tsc -p tsconfig.jest.json` 0 errors. |
| **4. Testing** | PASS | Pester 0 failures; Jest 0 failures; pytest 0 failures. |
| **Full toolchain loop** | PASS | Three passes; passes 1 and 2 each fixed one per-file coverage drop; pass 3 clean. |
| **Explicit reporting** | PASS | Every evidence file carries Timestamp, Command, EXIT_CODE, and Output Summary. |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Summarize changes** | PASS | Section 9 and the commit messages. |
| **Design choices explained** | PASS | The config `normalization` text and the PD5 runtime probe record. |
| **Update supporting documents** | PASS | Module description, function help, TSDoc, RepoGate header, `.gitignore` comment. |
| **Provide next steps** | PASS | Fix F1, then the normal PR flow; AC-1 is checked off at S9. |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3A: Python Code Change Policy Compliance

#### 3A.1 Tooling & Baseline

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Formatting with Black** | N/A | No Python file in the branch diff. |
| **Linting with Ruff** | N/A | No Python file in the branch diff. |
| **Type checking with Pyright** | N/A | No Python file in the branch diff. |
| **Testing with Pytest** | PASS | Collateral gate `final-qc-pytest.2026-12-05T03-55.md`: 17146 passed, 0 failed. |

#### 3A.2 Python Design & Typing

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Strong typing** | N/A | No Python file in the branch diff; no new Python. |
| **Dataclasses for value objects** | N/A | No Python file in the branch diff. |
| **Protocols/ABCs for interfaces** | N/A | No Python file in the branch diff. |
| **Avoid utility classes** | N/A | No Python file in the branch diff. |

#### 3A.3 Python Error Handling

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Specific exceptions** | N/A | No Python file in the branch diff. |
| **Logging over print** | N/A | No Python file in the branch diff. |
| **Invariants at construction** | N/A | No Python file in the branch diff. |

### Section 3B: PowerShell Code Change Policy Compliance

#### 3B.1 Tooling & Baseline

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Formatting with Invoke-Formatter** | PASS | `final-qc-static-powershell.2026-12-05T03-21.md`: 0 drift over the three files. |
| **Linting with PSScriptAnalyzer** | PASS | Same artifact: 0 findings. |
| **Fix all findings** | PASS | No findings. |
| **PowerShell 5.1 & 7.6+ compatible** | PASS | The module declares `#Requires -Version 7.0` at the merge base; `System.Text.Rune` requires .NET Core, consistent with it. |

#### 3B.2 PowerShell Design & Safety

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Advanced functions** | PASS | `CmdletBinding` and `OutputType` on both new functions. |
| **Parameter validation** | PASS | `Mandatory` and `AllowEmptyString` on `Text`. |
| **Avoid global state** | PASS | One script-scope constant set; no writes. |
| **Error handling** | FAIL | `$trimmed.Normalize(FormC)` throws `MethodInvocationException` for any text containing U+FFFE; the exception is neither prevented nor handled, so the function writes an error and returns uncomposed text, or terminates under `-ErrorAction Stop` (F1). |

#### 3B.3 Structure, Naming, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Cohesive and at or below the 800-line hard limit** | PASS | Largest changed PowerShell file 269 lines. |
| **Approved verbs** | PASS | ConvertTo, Test, Find, Get. |
| **Comment why** | PASS | The trim-set comment states why the set is explicit. |

#### 3B.4 Running the Toolchain

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Step 1: Format** | PASS | Static artifact. |
| **Step 2: Analyze** | PASS | Static artifact. |
| **Step 3: Type check** | N/A | Not applicable for PowerShell. |
| **Step 4: Test** | PASS | Full parallel Pester gate, exit 0. |
| **Rerun loop if needed** | PASS | Pass 3 clean. |

### Section 3C: Bash Script Policy Compliance

#### 3C.1 Tooling & Baseline

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Formatting with shfmt** | N/A | No shell file in the branch diff. |
| **Linting with shellcheck** | N/A | No shell file in the branch diff. |
| **Testing with bats** | N/A | No shell file in the branch diff. |

#### 3C.2 Bash Script Design

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Portable shebang** | N/A | No shell file in the branch diff. |
| **Error handling** | N/A | No shell file in the branch diff. |
| **At or below the 800-line hard limit** | N/A | No shell file in the branch diff. |

### Section 3D: JSON Configuration Policy Compliance

#### 3D.1 JSON Tooling

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Formatting with jq** | PASS | Both files parse in Node and PowerShell; prettier clean. |
| **Schema validation** | PASS | `PushDownPrivacyScan.Tests.ps1` asserts the PD5 `normalization` key names NFC and U+0130; the Jest test pins the constants to the config. |
| **Required $schema** | N/A | Neither file is a governed schema document. |

#### 3D.2 JSON Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Strict JSON only** | PASS | No comments or trailing commas; the corpus is ASCII with `\u` escapes. |
| **Deterministic key order** | PASS | Fixed by the files. |

---

## 4. Language-Specific Unit Test Policy Compliance

### Section 4A: Python Unit Test Policy Compliance

#### 4A.1 Framework and Scope

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Use Pytest** | N/A | No Python test changed. |
| **Coverage expectation** | PASS | Repository-wide figures from the final-QC full run (98.03%, 95.52%), unchanged from baseline. |

#### 4A.2 Test Style and Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Focused unit tests** | N/A | No Python test changed. |
| **Mocking sparingly** | N/A | No Python test changed. |
| **Organization** | N/A | No Python test changed. |

#### 4A.3 Naming and Readability

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Naming conventions** | N/A | No Python test changed. |
| **Docstrings/comments** | N/A | No Python test changed. |

#### 4A.4 Running the Toolchain

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Use Pytest** | PASS | Launcher `run-test-suite.sh pytest` with `-n auto`. |
| **No Alternative Test Runners** | PASS | Pytest only. |

### Section 4B: PowerShell Unit Test Policy Compliance

#### 4B.1 Framework and Scope

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Use Pester v6.x** | PASS | `Describe`/`It` with `-ForEach` data cases. |
| **Use PoshQC Configuration** | PASS | Launcher `run-test-suite.sh pester` over `Invoke-PoshQCParallelTest`. |
| **PowerShell 5.1 & 7.6+ Compatible** | PASS | See 3B.1. |

#### 4B.2 Test Style and Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Focused Unit Tests** | PASS | One normalization vector per case. |
| **Test Behavior Over Implementation** | PASS | Assertions on normalized output and finding ids. |
| **Mocking Used Sparingly** | PASS | No mocks in the new cases. |
| **Organization** | PASS | **Test file:** `tests/scripts/ci/PushDownPrivacyScan.Tests.ps1`; **Code file:** `scripts/ci/PushDownPrivacyScan.psm1`. |

#### 4B.3 Naming and Readability

| Requirement | Status | Evidence |
|------------|--------|----------|
| **File Naming** | PASS | `*.Tests.ps1`. |
| **Describe/Context/It Structure** | PASS | New `Describe 'ConvertTo-PushDownPrivacyComparableText'` with two `It` blocks. |
| **Logical Grouping** | PASS | Grouped by function. |
| **Docstrings/Comments** | PASS | Header updated for issue #1272. |

#### 4B.4 Running the Toolchain

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Use PoshQCTest Command** | PASS | Launcher over `Invoke-PoshQCParallelTest`. |
| **No Alternative Test Runners** | PASS | Pester only. |

---

## 5. Test Coverage Detail

### push-down-privacy-guard.ts (Jest)

| Test Name | Scenario Type | Lines Covered | Status |
|-----------|--------------|---------------|--------|
| normalizePrivacyComparableText returns the expected output for normalization vector (18 vectors) | Positive, Negative, Edge Case | `normalizePrivacyComparableText`, `lowerPrivacyCodePoint` | PASS |
| passes an unpaired surrogate through and leaves the text uncomposed | Edge Case | surrogate guard | PASS |
| keeps a code point whose lowercase is more than one code point | Edge Case | multi-code-point branch | PASS |
| returns the expected pattern ids for vector pd5-* (11 new vectors) | Positive, Negative | PD5 branch of `findPrivacyFindings` | PASS |

**Coverage:** 100% lines, 95.65% branches.

**Not covered:** two unchanged default-operand branches in `regexFinds`; no test supplies text containing U+FFFE (F1).

### PushDownPrivacyScan.psm1 (Pester)

| Test Name | Scenario Type | Lines Covered | Status |
|-----------|--------------|---------------|--------|
| ConvertTo-PushDownPrivacyComparableText returns the expected output for normalization vector (18 vectors) | Positive, Negative, Edge Case | normalization function | PASS |
| passes an unpaired surrogate through and leaves the text uncomposed | Edge Case | `Test-PushDownPrivacyUnpairedSurrogate` | PASS |
| declares the PD5 normalization | Positive | config key | PASS |

**Coverage:** 94 of 94 lines.

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|--------|-------|--------|
| Total Tests | Pester 32651, pytest 17152 (6 skipped), extension Jest 7126 | PASS |
| Tests Passed | Pester 32629 (22 skipped), pytest 17146, Jest 7126 | PASS |
| Tests Failed | 0 in each suite | PASS |
| Execution Time | Pester 808 s, pytest 291 s, Jest 88 s | PASS |
| Test File Size | largest changed test file 343 logical lines | PASS at or below 800 lines |
| Code Coverage | see the coverage table | PASS |

---

## 7. Code Quality Checks

**For PowerShell:**

| Check | Command | Result | Status |
|-------|---------|--------|--------|
| Invoke-Formatter | PoshQC format, non-writing seam | 0 drift | PASS |
| PSScriptAnalyzer | per-file analyzer with repository settings | 0 findings | PASS |
| Pester Tests | launcher `pester` | 32629 pass, 0 fail | PASS |

**For TypeScript:**

| Check | Command | Result | Status |
|-------|---------|--------|--------|
| Prettier | `npx prettier --check` | clean | PASS |
| ESLint | `npx eslint src test` | 0 findings | PASS |
| tsc | both configs, `--noEmit` | 0 errors | PASS |
| Jest | launcher `jest-extension --coverage` | 7126 pass, 0 fail | PASS |

**Notes:**
- Generator: `scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check` re-run by the reviewer: "harness-generation: no drift". No path under `.claude/`, `.agents/`, `.codex/`, `.github/`, `extensions/drm-copilot/resources/`, or `scripts/harness-generation/` is in the diff, and `config/harness-parity-matrix.json` has no entry for the changed files, so no bundle copy exists to keep in step.
- Coverage exclusion: no `exclude`, `omit`, `coveragePathIgnorePatterns`, or settings-file coverage path changed; no `.push-down-manifest.json` or `vendored-coverage-exemptions.json` is in the diff.
- Report freshness: the newest commit touching PowerShell files is `2fac34b00` (2026-12-04T13:33Z), earlier than the Pester report (03:35Z on 2026-12-05). The head commit `e1b780310` (04:16Z) touches only the Jest test and the corpus and postdates the extension Jest report (04:09Z), so the reviewer wrote the root TypeScript report at 04:39Z; its per-file figures equal the final run.
- Documentation surface check: `docs/documentation-estate/docs-profile.json` is absent at the head, so the check is not applicable and produces no finding.
- Cross-runtime probe (reviewer): every Unicode scalar value except the surrogates was passed through both normalization functions with sentinel characters on each side. .NET `Normalize` rejected exactly one scalar value, U+FFFE, on this host. A direct PD5 probe with name `Ex` U+00E4 `mple Author` and text `written by Exa` U+0308 `mple Author ` U+FFFE gave TypeScript `[PD5]` and PowerShell no finding with one error record; under `-ErrorAction Stop` the PowerShell call terminated. The control text without U+FFFE gave PD5 in both. Lowering: the sweep found 55 code points that Node lowers and .NET keeps (listed in the Executive Summary); the shipped functions confirmed four of them (U+1C89, U+A7CB, U+10D50, U+16EA0) and a PD5 probe with U+10D50 gave TypeScript `[PD5]` and PowerShell no finding (F2). No code point lowered in .NET but not in Node. A second sweep called the shipped PowerShell function on 4096-code-point chunks (49 minutes) and differed from TypeScript for 549 code points. 55 are the F2 lowercase set. The other 494 (U+F900 to U+FB4E, characters whose normalized form is a different character) all lie in the chunk that also contains U+FFFE. That one U+FFFE stopped PowerShell from normalizing anything in its chunk, so F1 affects the whole text, not only the U+FFFE character.

---

## CI Cross-check

| Check | Claimed outcome | Claimed figure | Head | Source |
|-------|-----------------|----------------|------|--------|
| PowerShell QC (Pester full gate, includes PushDownPrivacy.RepoGate) | pass | 32629 pass, 0 fail, 96.96% lines | e1b78031004babbbf16011952a3d51f5aecd4ec1 | `evidence/qa-gates/final-qc-pester.2026-12-05T03-36.md` |
| PowerShell static (format, analyze) | pass | 0 drift, 0 findings | e1b78031004babbbf16011952a3d51f5aecd4ec1 | `evidence/qa-gates/final-qc-static-powershell.2026-12-05T03-21.md` |
| quality-checks7 / Code Quality & Tests (3.13) and Enforce Python coverage thresholds | pass | 98.03% lines, 95.52% branches | e1b78031004babbbf16011952a3d51f5aecd4ec1 | `evidence/qa-gates/final-qc-pytest.2026-12-05T03-55.md` |
| drm-copilot extension tests (Jest, prettier, eslint, tsc) | pass | 97.68% lines, 95.15% branches | e1b78031004babbbf16011952a3d51f5aecd4ec1 | `evidence/qa-gates/final-qc-jest-extension.2026-12-05T04-09.md`, `evidence/qa-gates/final-qc-static-typescript.2026-12-05T03-21.md` |
| Harness generation drift check | pass | no drift | e1b78031004babbbf16011952a3d51f5aecd4ec1 | reviewer re-run |

No pull request and no CI run exist for the head yet; the orchestrator compares these rows with CI at S9.

---

## Evidence Location Compliance

`validate_evidence_locations.py --root .` exited 1 and reported two files: `artifacts/research/2026-07-07T19-00-epic-folder-structure-research.md` and `artifacts/research/2026-08-04T09-53-crlf-atomic-plan-validator-434-research.md`. Neither is tracked (`git ls-files artifacts/research` lists 0 paths) and neither is in the branch diff; they are standing ignored files of the local checkout, not branch findings. The branch diff contains no path under `artifacts/baselines/`, `artifacts/qa/`, `artifacts/evidence/`, or `artifacts/coverage/`; every evidence file is under `.dev/active/1272-privacy-followups/evidence/<kind>/`. Every evidence file in the diff has status `A`, and re-runs wrote new files (final-qc-pester at 02-55, 03-09, 03-36), so the evidence is append-only.

## Privacy Review

- Search of every added line of the diff for drive roots, `/home/`, `/Users/`, `\Users\`, `AppData`, scratchpad paths, the worktree folder name, and non-example email domains: no match in any production, test, fixture, or evidence file. Evidence files record `SCRATCH`, `<worktree>`, and `MB` tokens instead of paths.
- The only owner-identifying text is the repository owner's GitHub login in the `Owner:` field and the issue URL of `issue.md` and `spec.md` and the promoted record; 895 tracked records on main carry the same template field. It is the public repository owner, not a destination-specific name.
- Corpus values are synthetic (`Example Author`, `Exämple Author`, `Åse Éxample`, `İlker Example`, `Straße Example`).
- The 17 removed files held home-directory paths; `git ls-files testResults.xml virtual` lists 0 paths at the head, and `git check-ignore` matches `/testResults.xml` and `/virtual/` at the root but not `sub/testResults.xml`. History still holds the old blobs; the spec puts history rewriting out of scope.

## Rejected Scope Narrowing

None detected. The caller named the full branch diff against `main` as the scope, asked for evidence reads instead of static re-runs (the evidence model), and listed AC-1 as pending-CI, which matches the spec.

---

## 8. Gaps and Exceptions

### Identified Gaps
- F1 (blocking): U+FFFE makes .NET `Normalize` throw; the PowerShell scanner and the TypeScript guard then disagree on PD5 and the PowerShell function emits an unhandled error. Fix both normalization functions with one shared rule and add corpus vectors.
- F2 (blocking): the per-code-point lowering uses each runtime's Unicode case data; 55 code points lower in Node 26.13.0 but not in .NET, so PD5 diverges for names that contain them. Pin the lowering to data both runtimes share, or record a decision that narrows the parity contract and the spec expectation.
- AC-1 is pending-CI and also fails locally on the F1 and F2 inputs; AC-3 is reverted to unchecked because of F1.
- Reviewer process disclosure: the canonical TypeScript report `coverage/lcov.info` at the worktree root was absent. I ran the launcher `jest --coverage` once with the changed Jest file as the intended selection; the path followed `--coverageReporters` and was read as a reporter name, so Jest ran the whole root population (436 suites, 7143 tests, 0 failed, 17.5 s). This exceeds the review contract's selection-only instruction; it wrote only gitignored output, and only its per-file figures are used.

### Approved Exceptions
- None.

### Removed/Skipped Tests
- None. The 17 removed files are generated outputs, not tests.

---

## 9. Summary of Changes

The branch removes 17 tracked output files with home-directory paths and ignores their paths, corrects the repository privacy gate header, and gives the TypeScript and PowerShell PD5 checks one documented normalization pinned by shared synthetic non-ASCII vectors. The normalization matches across runtimes for every corpus vector, but the reviewer's single-code-point sweep shows two divergences: text containing U+FFFE, which .NET rejects (F1), and 55 code points whose lowercase mapping exists only in the newer Unicode data of Node (F2).

---

## 10. Compliance Verdict

### Overall Status: PARTIALLY COMPLIANT

Two blocking findings (F1 and F2, both autonomous). All other audited policies pass. AC-1 is pending-CI.

### Metrics Summary

- PASS Pester 32629 of 32629 counted passing; pytest 17146 of 17146; Jest 7126 of 7126
- PASS repository-wide coverage at or above baseline in all three languages
- PASS changed modules: 100% lines (both), 95.65% branches (TypeScript)
- PASS generator no drift; no bundle copy affected; evidence append-only; no absolute path or personal data added
- FAIL PD5 normalization parity for text containing U+FFFE (F1) and for 55 code points with runtime-specific case data (F2)

### Recommendation

**Remediation required** for F1 and F2, then re-review; AC-1 is checked off at S9 after CI.

---

## Appendix A: Test Inventory

### Complete Test List

1. config/push-down-privacy-patterns.json schema › declares the PD5 normalization
2. Find-PushDownPrivacyFinding over the shared vector corpus › returns the expected pattern ids for vector (32 vectors, 11 new PD5 vectors)
3. ConvertTo-PushDownPrivacyComparableText › returns the expected output for normalization vector (18 vectors)
4. ConvertTo-PushDownPrivacyComparableText › passes an unpaired surrogate through and leaves the text uncomposed
5. Push-down payload privacy gate › zero PD1 to PD4 findings over the five payload roots (header corrected)
6. findPrivacyFindings over the shared vector corpus › returns the expected pattern ids for vector (32 vectors)
7. normalizePrivacyComparableText › returns the expected output for normalization vector (18 vectors)
8. normalizePrivacyComparableText › passes an unpaired surrogate through and leaves the text uncomposed
9. normalizePrivacyComparableText › keeps a code point whose lowercase is more than one code point
10. PD5 git user name › existing provider cases, unchanged

---

## Appendix B: Toolchain Commands Reference

```text
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension --coverage
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest --coverage
pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check
poetry run python scripts/dev_tools/validate_evidence_locations.py --root .
```

---

**Audit Completed By:** feature-review agent
**Audit Date:** 2026-12-05
**Policy Version:** Current (as of audit date)
