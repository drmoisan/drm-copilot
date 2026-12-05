# Policy Compliance Audit: privacy-followups (#1272)

**Audit Date:** 2026-12-05
**Code Under Test:** merge base `19da8dc70f3b196c5fe9d4885634d00ed98ecee8` of `origin/main` and reviewed head `ff25aa287b93de161c83a2882686373bee154be8` of `bug/privacy-followups-1272`; the diff between them lists 98 changed files (5258 insertions, 11747 deletions), of which 17 are deletions of tracked output files. Review type: R4 re-audit after remediation cycle 1.

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|----------|--------------|-------|-------------|-------------------|---------------------|-------------------|
| TypeScript | 6 files (3 production, 3 test) | 7126 extension Jest tests (last full run) plus 109 selection tests at head | PASS 0 fail in both runs | 97.68% lines, 95.14% branches | 97.69% lines, 95.17% branches (derived) | 100% lines, 95.83% branches (guard); 100% and 100% (lowercase module); 98.20% and 92.31% (generator) |
| PowerShell | 3 files (1 production module, 2 test) | 32651 Pester tests (last full run) plus 99 selection tests at head | PASS 0 fail in both runs | 96.96% lines | 96.97% lines (derived) | 100% lines (PushDownPrivacyScan.psm1, 132 of 132) |
| Python | 0 files | 17146 pytest tests (collateral full run) | PASS 17146 pass, 0 fail | 98.03% lines, 95.52% branches | 98.03% lines, 95.52% branches | N/A - zero changed Python files |
| JSON | 4 files (pattern config, fixture corpus, pinned data file, Jest threshold map) | N/A | PASS parsed by both consuming suites | N/A (data files) | N/A (data files) | N/A |

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: `.dev/active/1272-privacy-followups/evidence/baseline/jest-extension-baseline.2026-12-04T12-28.md`
- TypeScript post-change coverage artifact: `.dev/active/1272-privacy-followups/evidence/qa-gates/final-qc-jest-extension.2026-12-05T04-09.md` (last full run), `.dev/active/1272-privacy-followups/evidence/qa-gates/phase-gate.R1-P1.2026-12-05T06-51.md` (remediation gate), and the reviewer selection report `coverage/lcov.info` recorded in `.dev/active/1272-privacy-followups/evidence/qa-gates/review-selection-coverage.2026-12-05T07-21.md`
- PowerShell baseline coverage artifact: `.dev/active/1272-privacy-followups/evidence/baseline/pester-baseline.2026-12-04T12-23.md`
- PowerShell post-change coverage artifact: `.dev/active/1272-privacy-followups/evidence/qa-gates/final-qc-pester.2026-12-05T03-36.md` (last full run), `.dev/active/1272-privacy-followups/evidence/qa-gates/phase-gate.R1-P1.2026-12-05T06-51.md`, and the reviewer selection report `artifacts/pester/powershell-coverage.xml` recorded in `.dev/active/1272-privacy-followups/evidence/qa-gates/review-selection-coverage.2026-12-05T07-21.md`
- Python baseline coverage artifact: `.dev/active/1272-privacy-followups/evidence/baseline/pytest-baseline.2026-12-04T12-27.md`
- Python post-change coverage artifact: `.dev/active/1272-privacy-followups/evidence/qa-gates/final-qc-pytest.2026-12-05T03-55.md` and `artifacts/python/lcov.info`
- Per-language comparison summary: `### 1.2.1 Per-Language Coverage Comparison`

---

## Executive Summary

Remediation cycle 1 replaced the runtime-dependent PD5 lowering with a pinned Unicode 17.0 lowercase table (`push-down-privacy-lowercase.json`, 1461 mappings) that both guards read, added a build-time generator for it under `extensions/drm-copilot/src/tools/`, and made both guards skip NFC for text holding an unpaired surrogate or U+FFFE. The PD5 `normalization` text in `config/push-down-privacy-patterns.json`, the module help, and the TSDoc state the new rule, and the shared corpus gained four vectors that both suites run.

I verified F1 and F2 independently at code level. I bundled the head TypeScript guard with esbuild and ran it in Node 26.13.0 (Unicode 17.0), imported the head PowerShell module on PowerShell 7.6.10 and .NET 10.0.15, and passed identical inputs to both. The F1 reproduction (NFC name, NFD text with U+FFFE) now gives no finding in both runtimes and no PowerShell error record, and the U+F900 to U+FB4E chunk with U+FFFE that produced the earlier 494-code-point divergence (549 in total with the 55 F2 code points) now normalizes identically. The F2 reproduction (U+10D50) gives PD5 in both, and a sweep of every scalar value shows no lowering difference. F1 and F2 are resolved.

A new sweep that passed every canonically decomposable code point in NFD form found a divergence that the earlier single-code-point sweep could not detect (F3). The NFC step still uses each runtime's normalization data. Node 26.13.0 composes 22 code points from scripts added in Unicode 16 (Todhri, Tulu-Tigalari, Gurung Khema, Kirat Rai) that .NET 10.0.15 leaves decomposed, and it reorders combining marks whose combining classes were added in Unicode 16 and 17 (U+0897 to U+089B, U+1AC1 to U+1ADD, U+1E5EE, U+1E5EF). Name `Example ` U+105C9 `x` against text `written by example ` U+105D2 U+0307 `x` gives PD5 in TypeScript and no finding in PowerShell. This contradicts the spec's expected result 3 and the config statement that the normalization is applied identically in both guards. It is the same runtime-data class as F2, applied to NFC instead of lowering. The extension's own NFC result also depends on the Node or Electron version that runs it.

All other checks pass: file-size tiers, coverage of every changed file against its Phase 0 baseline, generator drift, mirrors, privacy, absolute paths, no new Python, append-only evidence, and Jest independence from the running Node's Unicode data.

**Policy documents evaluated:**
- PASS `general-code-change.md`
- PARTIAL `general-unit-test.md` (scenario completeness: no vector exercises a composition or combining class added after the runtimes' shared Unicode data, and the runtimes diverge there; see F3)
- PASS `tonality.md`
- PASS `quality-tiers.md` (`quality-tiers.yml` exists; the remediation gate's quality-tiers check reported 38 entries and 38 discovered projects; no new top-level project folder)

**Language-specific policies evaluated:**
- PASS `typescript.md` and `typescript-suppressions.md`
- PASS `powershell.md`
- PASS JSON: strict JSON in the config, the corpus, the data file, and the threshold map
- N/A `python.md`, `python-suppressions.md`, `csharp.md`, `ci-workflows.md`, and Bash: zero changed files under those scopes

**Temporary artifacts cleanup:**
- PASS No temporary script is in the branch diff; executor and reviewer helpers lived under the issue scratch directory.
- PASS The worktree is clean at the reviewed head apart from this review's own artifacts, two reviewer evidence files, and the AC-3 checkbox revert in `spec.md`.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Independence** | PASS | Table-driven cases read tracked files only; the `String.prototype.toLowerCase` spy is restored in `finally`; the generator test mocks `node:fs` per case. |
| **Isolation** | PASS | Each new case targets one function: the parser, builder, serializer, generator `main`, or one normalization vector. |
| **Fast Execution** | PASS | Reviewer selection runs: Jest 109 tests in 6 s; Pester 99 tests in 133 s wall-clock including shard start-up. |
| **Determinism** | PASS | The only runtime-dependent case compares the data file with Node case data and runs only when `process.versions.unicode` equals the file's version; every other assertion reads committed data or a stub. |
| **Readability & Maintainability** | PASS | Case names state the rule or the violation label; Arrange-Act-Assert comments. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Baseline Coverage Documented** | PASS | Phase 0 full runs: Pester 96.96% lines with the module at 58 of 58; extension Jest 97.68% lines, 95.14% branches with the guard at 199/199 lines, 31/33 branches; pytest 98.03% and 95.52%. Cited again in `remediation-baseline/phase-0-citation.R1.2026-12-05T05-20.md`. |
| **No Coverage Regression** | PASS | Module 100% to 100%; guard lines 100% to 100%, branches 93.93% to 95.83%; repository-wide figures derived from the last full runs plus per-file deltas do not drop. |
| **Changed Files Meet Thresholds** | PASS | `PushDownPrivacyScan.psm1` 100% lines; `push-down-privacy-guard.ts` 100% lines, 95.83% branches. |
| **New Code Coverage** | PASS | `push-down-privacy-lowercase.ts` 100% lines, 100% branches; `generate-privacy-lowercase-data.ts` 98.20% lines, 92.31% branches (uncovered: the process-entry call at the end of the file). |
| **Comprehensive Coverage** | PASS | Every parse check has a direct case in both runtimes; the map hit, map miss, ASCII, U+0130, and NFC-skip paths are exercised. |
| **Positive Flows** | PASS | Valid data parses; `pd5-added-capital-u10d50` expects PD5; Unicode 16 and 17 lowering vectors. |
| **Negative Flows** | PASS | 19 Jest and 15 Pester parse violations; `pd5-nfc-name-nfd-text-noncharacter` expects no PD5; the generator refuses a runtime whose Unicode version is not 17.0. |
| **Edge Cases** | FAIL | U+FFFE, unpaired surrogates, supplementary-plane code points, and unmapped code points are covered; no vector holds a composition or combining class added in Unicode 16 or 17, and the runtimes diverge on them (F3). |
| **Error Handling** | PASS | Each parse violation throws with the prefix `push-down privacy lowercase data:`; U+FFFE text produces no PowerShell error record under `-ErrorAction Stop`. |
| **Concurrency** | N/A | Pure functions and an import-time constant. |
| **State Transitions** | N/A | Stateless functions. |

### 1.2.1 Per-Language Coverage Comparison

- TypeScript: Baseline: 97.68% lines, 95.14% branches (from the `Phase 0 baseline` artifact) -> Post-change: 97.69% lines, 95.17% branches. Change: +0.01% lines, +0.03% branches. The post-change repository-wide figure is derived from the last full run (77093 of 78922 lines, 12382 of 13013 branches) plus the per-file deltas of the head selection run (guard +16 lines and +2 branches, all covered; the lowercase module 240 of 240 lines and 50 of 50 branches; the generator 109 of 111 lines and 12 of 13 branches). New/changed-code coverage: 100% lines and 95.83% branches for `push-down-privacy-guard.ts` (baseline 100% and 93.93%); 100% lines and 100% branches for `push-down-privacy-lowercase.ts`; 98.20% lines and 92.31% branches for `generate-privacy-lowercase-data.ts`. Disposition: PASS. Evidence: `.dev/active/1272-privacy-followups/evidence/baseline/jest-extension-baseline.2026-12-04T12-28.md`, `.dev/active/1272-privacy-followups/evidence/qa-gates/final-qc-jest-extension.2026-12-05T04-09.md`, `.dev/active/1272-privacy-followups/evidence/qa-gates/review-selection-coverage.2026-12-05T07-21.md`, `coverage/lcov.info`.
- PowerShell: Baseline: 96.96% lines (from the `Phase 0 baseline` artifact) -> Post-change: 96.97% lines. Change: +0.01% lines. The post-change figure is derived from the last full run (49839 covered, 1561 missed) plus the module delta of the head selection run (94 to 132 covered lines, 0 missed). New/changed-code coverage: 100% lines for `scripts/ci/PushDownPrivacyScan.psm1` (132 of 132; baseline 58 of 58). Disposition: PASS. Evidence: `.dev/active/1272-privacy-followups/evidence/baseline/pester-baseline.2026-12-04T12-23.md`, `.dev/active/1272-privacy-followups/evidence/qa-gates/final-qc-pester.2026-12-05T03-36.md`, `.dev/active/1272-privacy-followups/evidence/qa-gates/review-selection-coverage.2026-12-05T07-21.md`, `artifacts/pester/powershell-coverage.xml`.
- Python: Baseline: 98.03% lines, 95.52% branches (from the `Phase 0 baseline` artifact) -> Post-change: 98.03% lines, 95.52% branches. Change: +0.00% lines, +0.00% branches. No Python production file changed. Disposition: PASS. Evidence: `.dev/active/1272-privacy-followups/evidence/baseline/pytest-baseline.2026-12-04T12-27.md`, `.dev/active/1272-privacy-followups/evidence/qa-gates/final-qc-pytest.2026-12-05T03-55.md`, `artifacts/python/lcov.info`.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Clear Failure Messages** | PASS | Exact-equality assertions per named vector; `-Because` reasons in Pester; message-prefix `toThrow` in Jest. |
| **Arrange-Act-Assert Pattern** | PASS | Section comments in the new Jest and Pester cases. |
| **Document Intent** | PASS | Suite headers state that no case asserts a mapping produced by the running runtime's case data. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Avoid External Dependencies** | PASS | Only tracked files are read; no network or process. |
| **Use Mocks/Stubs** | PASS | `node:fs` mocked in the generator test; injected `readUnicodeVersion` seam; the `toLowerCase` spy proves the guard does not call it. |
| **Environment Stability** | PASS | No temporary file; Jest does not depend on the running Node's Unicode data except for the one case that is skipped when the versions differ (Node 20 in the publish workflow skips it). |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Pre-submission Review** | PASS | `evidence/qa-gates/self-review.2026-12-05T06-54.md` with no FAIL row; this audit repeats its checks against the head and adds the cross-runtime probe. |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Clarify the objective** | PASS | `remediation-inputs.2026-12-05T04-34.md` (F1, F2). |
| **Read existing change plans** | PASS | `remediation-plan.2026-12-05T04-34.md`; two preflight records under `evidence/other/`. |
| **Document the plan** | PASS | Seven task-check records and one remediation gate; 13 of 13 plan checkboxes checked. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Simplicity first** | PASS | Lowering is three fixed rules and one map lookup. |
| **Reusability** | PASS | One data file and one schema shared by both parsers. |
| **Extensibility** | PASS | A Unicode upgrade is a generator run plus one constant change. |
| **Separation of concerns** | PASS | Pure build, serialize, and parse functions; I/O only in the generator `main`, behind seams. |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Cohesive modules** | PASS | Data logic in `push-down-privacy-lowercase.ts`; the generator under `src/tools/`. |
| **At or below the 800-line hard limit** | PASS | Logical line counts: `PushDownPrivacyScan.psm1` 353, `PushDownPrivacyScan.Tests.ps1` 310, `PushDownPrivacy.RepoGate.Tests.ps1` 78, `push-down-privacy-guard.ts` 293, its test 362, `push-down-privacy-lowercase.ts` 240, its test 249, `generate-privacy-lowercase-data.ts` 111, its test 200. No covered file at or above 700 lines; `config/file-size-baseline.json` is not in the diff. |
| **Public vs internal** | PASS | New exports are tested directly; `Test-PushDownPrivacyNfcSkipped` and `lowerPrivacyCodePoint` stay internal. |
| **No circular dependencies** | PASS | The guard imports the lowercase module; the lowercase module imports only its JSON; the generator imports the lowercase module. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Descriptive names** | PASS | `PRIVACY_LOWERCASE_MAP`, `NFC_SKIPPED`, `ConvertFrom-PushDownPrivacyLowercaseData`. |
| **Docs/docstrings** | PASS | Module help, TSDoc, data-file description, and the PD5 `normalization` text. The text's claim that the normalization is identical in both guards does not hold for the NFC step (F3). |
| **Comment why, not what** | PASS | Comments state why U+FFFE skips NFC and why no runtime case data is read. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|------------|--------|----------|
| **1. Formatting** | PASS | `phase-gate.R1-P1.2026-12-05T06-51.md`: PoshQC format 0 rewrites over 1970 files; prettier clean in the extension and the root. |
| **2. Linting** | PASS | PSScriptAnalyzer 0 findings; eslint 0. |
| **3. Type checking** | PASS | `tsc -p ./`, `tsc -p tsconfig.jest.json`, and the root typecheck 0 errors. |
| **4. Testing** | PASS | Remediation gate Pester 99 and Jest 211 with 0 failures; reviewer selection runs at head 0 failures. |
| **Full toolchain loop** | PASS | One clean pass of the remediation gate. |
| **Explicit reporting** | PASS | Every evidence file carries Timestamp, Command, EXIT_CODE, and Output Summary. |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Summarize changes** | PASS | Section 9 and the head commit message. |
| **Design choices explained** | PASS | `lowercase-data-generation.R1.2026-12-05T06-00.md` and the data-file description. |
| **Update supporting documents** | PASS | Config text, module help, TSDoc. |
| **Provide next steps** | PASS | Fix F3, then re-review; AC-1 at S9 after CI. |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3A: Python Code Change Policy Compliance

#### 3A.1 Tooling & Baseline

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Formatting with Black** | N/A | No Python file in the branch diff. |
| **Linting with Ruff** | N/A | No Python file in the branch diff. |
| **Type checking with Pyright** | N/A | No Python file in the branch diff. |
| **Testing with Pytest** | PASS | Collateral full run `final-qc-pytest.2026-12-05T03-55.md`: 17146 passed, 0 failed. |

#### 3A.2 Python Design & Typing

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Strong typing** | N/A | No Python file in the branch diff; the generator is TypeScript, so no new Python. |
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
| **Formatting with Invoke-Formatter** | PASS | Remediation gate: 0 rewrites. |
| **Linting with PSScriptAnalyzer** | PASS | Remediation gate: 0 findings. |
| **Fix all findings** | PASS | One `PSUseOutputTypeCorrectly` finding was fixed during the cycle. |
| **PowerShell 5.1 & 7.6+ compatible** | PASS | The module requires PowerShell 7.0 at the merge base, unchanged; `ConvertFrom-Json -AsHashtable` is consistent with it. |

#### 3B.2 PowerShell Design & Safety

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Advanced functions** | PASS | `CmdletBinding` and `OutputType` on the new functions. |
| **Parameter validation** | PASS | `Mandatory` text parameters. |
| **Avoid global state** | PASS | One script-scope map loaded at import; no global writes. |
| **Error handling** | PASS | The parser throws on each violation; the U+FFFE path no longer reaches `Normalize`. |

#### 3B.3 Structure, Naming, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Cohesive and at or below the 800-line hard limit** | PASS | Largest changed PowerShell file 353 lines. |
| **Approved verbs** | PASS | ConvertFrom, ConvertTo, Test, Find, Get. |
| **Comment why** | PASS | The module description states that the data file is read relative to the module, so the module runs only in this repository. |

#### 3B.4 Running the Toolchain

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Step 1: Format** | PASS | Remediation gate. |
| **Step 2: Analyze** | PASS | Remediation gate. |
| **Step 3: Type check** | N/A | Not applicable for PowerShell. |
| **Step 4: Test** | PASS | Remediation gate and reviewer selection run, 0 failures. |
| **Rerun loop if needed** | PASS | Gate clean in one pass. |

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
| **Formatting with jq** | PASS | All four files parse in Node and PowerShell; prettier clean. |
| **Schema validation** | PASS | Both parsers validate the data file at import; the Jest pin case and the Pester pin case assert the version and two Unicode 16 and 17 entries. |
| **Required $schema** | N/A | None of the files is a governed schema document. |

#### 3D.2 JSON Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Strict JSON only** | PASS | No comments or trailing commas. |
| **Deterministic key order** | PASS | The serializer writes ascending code-point order; the remediation gate regenerated the file with the same SHA-256. |

---

## 4. Language-Specific Unit Test Policy Compliance

### Section 4A: Python Unit Test Policy Compliance

#### 4A.1 Framework and Scope

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Use Pytest** | N/A | No Python test changed. |
| **Coverage expectation** | PASS | Repository-wide figures from the collateral full run (98.03%, 95.52%), unchanged from baseline. |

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
| **Focused Unit Tests** | PASS | One vector or one parse violation per case. |
| **Test Behavior Over Implementation** | PASS | Assertions on normalized output, finding ids, and thrown messages; one case checks the module text for the absence of `ToLowerInvariant` (noted in the code review as Info). |
| **Mocking Used Sparingly** | PASS | No mocks in the new cases. |
| **Organization** | PASS | **Test file:** `tests/scripts/ci/PushDownPrivacyScan.Tests.ps1`; **Code file:** `scripts/ci/PushDownPrivacyScan.psm1`. |

#### 4B.3 Naming and Readability

| Requirement | Status | Evidence |
|------------|--------|----------|
| **File Naming** | PASS | `*.Tests.ps1`. |
| **Describe/Context/It Structure** | PASS | New `Describe 'ConvertFrom-PushDownPrivacyLowercaseData'`. |
| **Logical Grouping** | PASS | Grouped by function. |
| **Docstrings/Comments** | PASS | Header updated. |

#### 4B.4 Running the Toolchain

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Use PoshQCTest Command** | PASS | Launcher over `Invoke-PoshQCParallelTest`. |
| **No Alternative Test Runners** | PASS | Pester only. |

---

## 5. Test Coverage Detail

### push-down-privacy-lowercase.ts (Jest)

| Test Name | Scenario Type | Lines Covered | Status |
|-----------|--------------|---------------|--------|
| buildPrivacyLowercaseData keeps only one-code-point results (stub seam) | Positive, Edge Case | builder filters | PASS |
| serializePrivacyLowercaseData (three cases) | Positive, Edge Case | serializer | PASS |
| parsePrivacyLowercaseData throws for (19 violations) | Negative, Error Handling | parser checks | PASS |
| committed data file pins the committed data file facts | Positive | import-time map | PASS |

**Coverage:** 100% lines, 100% branches.

**Not covered:** none.

### generate-privacy-lowercase-data.ts (Jest)

**Coverage:** 98.20% lines, 92.31% branches. **Not covered:** the process-entry statement at the end of the file.

### PushDownPrivacyScan.psm1 (Pester)

| Test Name | Scenario Type | Lines Covered | Status |
|-----------|--------------|---------------|--------|
| ConvertFrom-PushDownPrivacyLowercaseData rejects (15 violations) | Negative, Error Handling | parser | PASS |
| normalizes text holding U+FFFE without an error record | Edge Case | NFC skip | PASS |
| returns the expected output for normalization vector (21 vectors) | Positive, Negative, Edge Case | normalization | PASS |

**Coverage:** 132 of 132 lines.

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|--------|-------|--------|
| Total Tests | last full runs: Pester 32651, pytest 17152, extension Jest 7126; head selection: Jest 109, Pester 99 | PASS |
| Tests Passed | all executed tests passed | PASS |
| Tests Failed | 0 in each run | PASS |
| Execution Time | head selection: Jest 6 s, Pester 133 s | PASS |
| Test File Size | largest changed test file 362 logical lines | PASS at or below 800 lines |
| Code Coverage | see the coverage table | PASS |

---

## 7. Code Quality Checks

**For PowerShell:**

| Check | Command | Result | Status |
|-------|---------|--------|--------|
| Invoke-Formatter | PoshQC format, non-writing seam | 0 rewrites | PASS |
| PSScriptAnalyzer | repository settings | 0 findings | PASS |
| Pester Tests | launcher `pester -TestPath` (selection) | 99 pass, 0 fail | PASS |

**For TypeScript:**

| Check | Command | Result | Status |
|-------|---------|--------|--------|
| Prettier | `npx prettier --check` | clean | PASS |
| ESLint | `npx eslint src test` | 0 findings | PASS |
| tsc | three configurations, `--noEmit` | 0 errors | PASS |
| Jest | launcher `jest --coverage` (selection) | 109 pass, 0 fail | PASS |

**Notes:**
- Generator: `scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check` re-run by the reviewer: "harness-generation: no drift". No path under `.claude/`, `.agents/`, `.codex/`, `.github/`, `extensions/drm-copilot/resources/`, or `scripts/harness-generation/` is in the diff; no bundle copy of the module, the config, the corpus, or the data file exists.
- Pinned data file: the remediation gate regenerated it under Node 26.13.0 (Unicode 17.0) with SHA-256 equal to the committed file (1461 mappings). The generator refuses to write on any other Unicode version.
- Jest and Node 20: `publish-extension.yml` runs the extension tests on Node 20. No Jest assertion reads the running runtime's case data except the regeneration comparison, which is skipped when `process.versions.unicode` is not the data file's version. No vector holds a code point whose NFC result changed after Unicode 15, so the vectors hold on Node 20.
- Coverage exclusion: no `exclude`, `omit`, `coveragePathIgnorePatterns`, or settings-file coverage path changed; `jest.push-down-coverage.json` adds two per-file threshold entries (85% and 75%), not exclusions. No `.push-down-manifest.json` or `vendored-coverage-exemptions.json` is in the diff.
- Report freshness: the newest commit touching TypeScript and PowerShell files is the head `ff25aa287` (2026-12-05T06:56Z). The executor's reports predated it and the TypeScript reports held no record for the two new files, so the reviewer re-ran both selections through the launcher at head (2026-12-05T07:10Z and 07:18Z). The pre-run Pester reports were copied to the scratch directory; the selection reports were left in place.
- Documentation surface check: `docs/documentation-estate/docs-profile.json` is absent at the head, so the check is not applicable and produces no finding.
- Cross-runtime probe (reviewer, `evidence/other/review-cross-runtime-probe.2026-12-05T07-21.md`): 13800 normalization inputs and 6 PD5 inputs through the shipped functions of both runtimes. F1 and F2 reproductions agree; no lowering difference for any scalar value; 25 inputs differ, all from runtime NFC data (F3).

---

## CI Cross-check

| Check | Claimed outcome | Claimed figure | Head | Source |
|-------|-----------------|----------------|------|--------|
| PowerShell QC (Pester, includes PushDownPrivacy.RepoGate) | pass | 99 pass, 0 fail; module 132 of 132 lines | ff25aa287b93de161c83a2882686373bee154be8 | `evidence/qa-gates/review-selection-coverage.2026-12-05T07-21.md` |
| PowerShell static (format, analyze) | pass | 0 rewrites, 0 findings | ff25aa287b93de161c83a2882686373bee154be8 | `evidence/qa-gates/phase-gate.R1-P1.2026-12-05T06-51.md` |
| quality-checks7 / Code Quality & Tests (3.13) and Enforce Python coverage thresholds | pass | 98.03% lines, 95.52% branches | e1b78031004babbbf16011952a3d51f5aecd4ec1 | `evidence/qa-gates/final-qc-pytest.2026-12-05T03-55.md` (no Python file changed after it) |
| drm-copilot extension tests (Jest, prettier, eslint, tsc) | pass | 109 pass, 0 fail; changed files at or above 85% lines and 75% branches | ff25aa287b93de161c83a2882686373bee154be8 | `evidence/qa-gates/review-selection-coverage.2026-12-05T07-21.md`, `evidence/qa-gates/phase-gate.R1-P1.2026-12-05T06-51.md` |
| Harness generation drift check | pass | no drift | ff25aa287b93de161c83a2882686373bee154be8 | reviewer re-run |

No pull request and no CI run exist for the head yet; the orchestrator compares these rows with CI at S9.

---

## Evidence Location Compliance

`validate_evidence_locations.py --root .` exited 1 and reported the same two files as the previous review: `artifacts/research/2026-07-07T19-00-epic-folder-structure-research.md` and `artifacts/research/2026-08-04T09-53-crlf-atomic-plan-validator-434-research.md`. Neither is tracked and neither is in the branch diff; they are standing ignored files of the local checkout, not branch findings. The branch diff contains no path under `artifacts/baselines/`, `artifacts/qa/`, `artifacts/evidence/`, or `artifacts/coverage/`. Every evidence file in the diff has status `A` in every commit (`git log --diff-filter=MDR` over the feature folder lists only the plan, remediation plan, and spec checkbox edits), so the evidence is append-only. The reviewer's two evidence files are new files under `evidence/qa-gates/` and `evidence/other/`.

## Privacy Review

- Search of every added or modified line of the diff for drive roots, `/home/`, `/Users/`, `\Users\`, `AppData`, scratchpad paths, the worktree folder name, the local account name, and repository checkout paths: no match in any production, test, fixture, data, or evidence file. Evidence files record `SCRATCH`, `<worktree>`, and `MB` tokens instead of paths.
- The only owner-identifying text is the repository owner's public GitHub login in the `Owner:` field and the issue URL of `issue.md`, `spec.md`, and the promoted record, which is the standard template field.
- Corpus values are synthetic (`Example Author`, `Exämple Author`, `Example ` U+10D50 `uthor`); the data file holds code points only.
- `git ls-files testResults.xml virtual` lists 0 paths at the head; `git check-ignore -v` matches `/testResults.xml` and `/virtual/` at the root and not `sub/testResults.xml`.

## Rejected Scope Narrowing

None detected. The caller named the full branch diff against `main` as the scope and asked for evidence reads instead of full-suite re-runs; the reviewer ran selection-scope coverage only because the executor's reports predated the head commit.

---

## 8. Gaps and Exceptions

### Identified Gaps
- F3 (blocking): the NFC step uses each runtime's normalization data. Node 26.13.0 composes 22 code points of Unicode 16 scripts and reorders marks with Unicode 16 and 17 combining classes that .NET 10.0.15 leaves unchanged, so PD5 diverges (name with U+105C9 against text with U+105D2 U+0307). Pin the NFC behavior or narrow the contract with a recorded decision, and add vectors.
- AC-1 is pending-CI and also fails locally on the F3 inputs; AC-3 is reverted to unchecked because of F3.
- Reviewer process disclosure: the reviewer ran two selection-scope coverage runs through the launcher (Jest over the three changed Jest files, Pester over the two changed Pester files) because the executor's reports predated the head commit; no full suite was run.

### Approved Exceptions
- None.

### Removed/Skipped Tests
- None removed. The Jest case that compares the data file with the running Node's case data is skipped by design on a Node release whose Unicode version is not 17.0.

---

## 9. Summary of Changes

Cycle 1 pins the PD5 lowering to a generated Unicode 17.0 table read by both guards and makes both guards skip NFC for text holding U+FFFE or an unpaired surrogate. F1 and F2 are resolved: the reproductions agree and a full scalar-value sweep shows no lowering difference. The NFC step itself still uses runtime data, and a composition sweep shows 25 divergent inputs from Unicode 16 and 17 normalization data (F3).

---

## 10. Compliance Verdict

### Overall Status: PARTIALLY COMPLIANT

One blocking finding (F3, autonomous). All other audited policies pass. AC-1 is pending-CI.

### Metrics Summary

- PASS head selection runs: Jest 109 of 109, Pester 99 of 99; last full runs 0 failures in all three suites
- PASS repository-wide coverage at or above baseline in all three languages (TypeScript and PowerShell derived from the last full run plus per-file deltas)
- PASS changed and new files: 100% lines (module, guard, lowercase module), 98.20% lines (generator); branches 95.83%, 100%, 92.31%
- PASS generator no drift; no bundle copy affected; evidence append-only; no absolute path or personal data added; no new Python
- FAIL PD5 normalization parity for text holding compositions or combining classes added in Unicode 16 and 17 (F3)

### Recommendation

**Remediation required** for F3, then re-review; AC-1 is checked off at S9 after CI.

---

## Appendix A: Test Inventory

### Complete Test List

1. config/push-down-privacy-patterns.json schema › declares the PD5 normalization (selects PD5 by id)
2. Find-PushDownPrivacyFinding over the shared vector corpus › returns the expected pattern ids for vector (34 vectors)
3. ConvertTo-PushDownPrivacyComparableText › returns the expected output for normalization vector (21 vectors)
4. ConvertTo-PushDownPrivacyComparableText › passes an unpaired surrogate through, normalizes text holding U+FFFE without an error record, lowers without runtime case data
5. ConvertFrom-PushDownPrivacyLowercaseData › valid document, 15 violations, pin to Unicode 17.0
6. findPrivacyFindings over the shared vector corpus › returns the expected pattern ids for vector (34 vectors)
7. normalizePrivacyComparableText › normalization vectors, unpaired surrogate, no `toLowerCase` call, U+FFFE skip
8. buildPrivacyLowercaseData, serializePrivacyLowercaseData, parsePrivacyLowercaseData, committed data file
9. generate-privacy-lowercase-data › path resolution, entry detection, version refusal, write and error paths
10. Push-down payload privacy gate › zero PD1 to PD4 findings over the five payload roots

---

## Appendix B: Toolchain Commands Reference

```text
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest <changed Jest test paths> --coverage --coverageReporters=lcov --coverageReporters=json-summary
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/ci/PushDownPrivacyScan.Tests.ps1 tests/scripts/ci/PushDownPrivacy.RepoGate.Tests.ps1
pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check
poetry run python scripts/dev_tools/validate_evidence_locations.py --root .
```

---

**Audit Completed By:** feature-review agent
**Audit Date:** 2026-12-05
**Policy Version:** Current (as of audit date)
