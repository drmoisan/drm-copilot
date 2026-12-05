# Policy Compliance Audit: privacy-followups (#1272)

**Audit Date:** 2026-12-05
**Code Under Test:** merge base `e06d47f8309d8756d4ecae5523040ad90c0eeaa0` of `origin/main` and reviewed head `1eef84d199ca1dff2331af5e70b630d709a6a755` of `bug/privacy-followups-1272`; `origin/main` equals the merge base, and the branch merged `origin/main` in commit `1d98e1619`. The diff lists 110 changed files, of which 17 are deletions of tracked output files. Review type: R4 re-audit after remediation cycle 2.

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|----------|--------------|-------|-------------|-------------------|---------------------|-------------------|
| TypeScript | 8 files (4 production, 4 test) | 7126 extension Jest tests (last full run) plus 285 selection tests in the cycle 2 gate and 183 reviewer selection tests at head | PASS 0 fail in every run | 97.68% lines, 95.14% branches | 97.71% lines, 95.20% branches (derived) | 100% lines, 96.07% branches (guard); 99.58% and 99% (nfc-skip module); 100% and 100% (lowercase module); 98.98% and 95.23% (generator) |
| PowerShell | 3 files (1 production module, 2 test) | 32651 Pester tests (last full run) plus 134 selection tests in the cycle 2 gate and 134 reviewer selection tests at head | PASS 0 fail in every run | 96.96% lines | 96.97% lines (derived) | 100% lines (PushDownPrivacyScan.psm1, 178 of 178) |
| Python | 0 files | 17146 pytest tests (collateral full run) | PASS 17146 pass, 0 fail | 98.03% lines, 95.52% branches | 98.03% lines, 95.52% branches | N/A - zero changed Python files |
| JSON | 7 files (pattern config, fixture corpus, two pinned data files, Jest threshold map, two tsconfig files) | N/A | PASS parsed by every consuming suite | N/A (data files) | N/A (data files) | N/A |

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: `.dev/active/1272-privacy-followups/evidence/baseline/jest-extension-baseline.2026-12-04T12-28.md`
- TypeScript post-change coverage artifact: `.dev/active/1272-privacy-followups/evidence/qa-gates/final-qc-jest-extension.2026-12-05T04-09.md` (last full run), `.dev/active/1272-privacy-followups/evidence/qa-gates/phase-gate.R2-P1.2026-12-05T10-26.md` (cycle 2 remediation gate, `extensions/drm-copilot/coverage/coverage-summary.json`), and the reviewer selection report `coverage/lcov.info` recorded in `.dev/active/1272-privacy-followups/evidence/qa-gates/review-selection-coverage.2026-12-05T11-07.md`
- PowerShell baseline coverage artifact: `.dev/active/1272-privacy-followups/evidence/baseline/pester-baseline.2026-12-04T12-23.md`
- PowerShell post-change coverage artifact: `.dev/active/1272-privacy-followups/evidence/qa-gates/final-qc-pester.2026-12-05T03-36.md` (last full run), `.dev/active/1272-privacy-followups/evidence/qa-gates/phase-gate.R2-P1.2026-12-05T10-26.md`, and `artifacts/pester/powershell-coverage.xml` recorded in `.dev/active/1272-privacy-followups/evidence/qa-gates/review-selection-coverage.2026-12-05T11-07.md`
- Python baseline coverage artifact: `.dev/active/1272-privacy-followups/evidence/baseline/pytest-baseline.2026-12-04T12-27.md`
- Python post-change coverage artifact: `.dev/active/1272-privacy-followups/evidence/qa-gates/final-qc-pytest.2026-12-05T03-55.md` and `artifacts/python/lcov.info`
- Per-language comparison summary: `### 1.2.1 Per-Language Coverage Comparison`

---

## Executive Summary

Remediation cycle 2 closed F3 of the previous review (`remediation-inputs.2026-12-05T07-21.md`) with the recommended option. Both guards now skip NFC for text that holds a code point of a pinned skip set S, stored in the new tracked file `push-down-privacy-nfc-skip.json` (748 ranges, 814822 code points). S is every code point unassigned in Unicode 17.0, plus every code point newer than the baseline Unicode version B = 14.0 that has a canonical decomposition, a non-zero combining class, or occurs in a canonical decomposition. The TypeScript generator writes S from the Unicode 17.0.0 `DerivedAge.txt`, which is held in SCRATCH with its SHA-256 recorded. B was set by a runtime probe and capped at 14.0 because the `windows-latest` CI runtime, Node 20, and Node 18.0.0 could not be probed locally. A B-witness Pester case is the CI-side proof that a runtime's data is at B or later. PD2 and PD3 now exclude an explicit whitespace class equal to the PD5 trim set instead of `\s`. Both PowerShell parsers anchor with `\z`.

I verified the fix against the whole divergence class, not only the two reported inputs:

1. I recomputed S independently from the Unicode 17.0.0 UCD text files (`UnicodeData.txt`, `DerivedAge.txt`, `CompositionExclusions.txt`) without any runtime normalization data. The result equals the committed ranges exactly (814822 code points, 0 differences). No primary composite newer than B has all of its components at B or earlier without a composition exclusion.
2. I ran 16 designed inputs through the shipped functions of both runtimes (Node 26.13.0; PowerShell 7.6.10 on .NET 10.0.15). They covered both F3 reproductions, Unicode 15 letters outside S next to reordered old marks, Hangul jamo, the trim set, U+0345 ordering, NEL and BOM in PD2 and PD3, U+180E and U+200B, a Kelvin sign in a noreply local part, and the U+0130 and U+0131 rules. All 16 gave equal findings and equal normalized text.
3. Both data-file parsers reject a key-casing variant of the data document in the same way.

The executor's sweep (`nfc-cross-runtime-sweep.R2.2026-12-05T09-38.md`) covered 4.45 million inputs over seven families with zero mismatches across Node 26, Electron, and .NET 10, and its module hash equals the reviewed module. No blocking finding remains. AC-1 stays pending-CI: the `windows-latest` Pester shards and the Node 20 publish jobs are verified only by CI at S9.

**Policy documents evaluated:**
- PASS `general-code-change.md`
- PASS `general-unit-test.md`
- PASS `tonality.md`
- PASS `quality-tiers.md` (`quality-tiers.yml` exists; the cycle 2 gate's quality-tiers check reported 38 of 38 projects; the new files sit in the existing `extensions/drm-copilot` project)

**Language-specific policies evaluated:**
- PASS `typescript.md` and `typescript-suppressions.md`
- PASS `powershell.md`
- PASS JSON: strict JSON in the config, the corpus, both data files, the threshold map, and the tsconfig files
- N/A `python.md`, `python-suppressions.md`, `csharp.md`, `ci-workflows.md`, and Bash: zero changed files under those scopes

**Temporary artifacts cleanup:**
- PASS No temporary script is in the branch diff; executor and reviewer helpers, the downloaded UCD files, and the probe outputs stay under the issue scratch directory.
- PASS The worktree was clean at the reviewed head before this review; the only new paths are this review's four artifacts and two reviewer evidence files.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Independence** | PASS | Table-driven cases read tracked files only; the generator test mocks `node:fs` per case; the build runs on stub seams. |
| **Isolation** | PASS | Each new case targets one function: the skip-set builder, parser, range search, generator `main`, or one vector. |
| **Fast Execution** | PASS | Cycle 2 gate: extension Jest 285 tests, Pester 134 tests in 132 s wall-clock including shard start-up. |
| **Determinism** | PASS | No Jest case asserts a value produced by the running Node's normalization or category data except corpus NFC results that hold on every runtime at B or later; the build is tested through stub seams. |
| **Readability & Maintainability** | PASS | Case names state the rule or violation label; Arrange-Act-Assert comments; the Pester normalization cases compare UTF-16 code units, because Pester string equality treats canonically equivalent texts as equal. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Baseline Coverage Documented** | PASS | Phase 0 full runs: Pester 96.96% lines; extension Jest 97.68% lines, 95.14% branches with the guard at 100% lines, 93.93% branches; pytest 98.03% and 95.52%. Cited in `remediation-baseline/phase-0-citation.R2.2026-12-05T08-06.md`. |
| **No Coverage Regression** | PASS | Module 100% to 100% (178 of 178); guard lines 100% to 100%, branches 93.93% to 96.07%; repository-wide figures derived from the last full runs plus per-file deltas do not drop. |
| **Changed Files Meet Thresholds** | PASS | `PushDownPrivacyScan.psm1` 100% lines; `push-down-privacy-guard.ts` 100% lines, 96.07% branches; `generate-privacy-lowercase-data.ts` 98.98% lines, 95.23% branches. |
| **New Code Coverage** | PASS | `push-down-privacy-nfc-skip.ts` 99.58% lines, 99% branches (uncovered: the surrogate skip inside the Age loop, unreachable with the real age source); `push-down-privacy-lowercase.ts` 100% and 100%. |
| **Comprehensive Coverage** | PASS | Each RD3 parse check, each RD4 generator refusal, the binary-search boundaries, and the skip rule have direct cases. |
| **Positive Flows** | PASS | B-witness vectors compose and reorder on runtimes at B or later; valid data documents parse in both runtimes. |
| **Negative Flows** | PASS | 19 Pester and the matching Jest skip-data violations; generator refusals for a wrong runtime, a missing age source, a wrong header, and a listed-set mismatch. |
| **Edge Cases** | PASS | Unicode 16 compositions, Kirat Rai pairs, a Unicode 16 mark reorder, an unassigned code point, NEL and BOM in path segments, U+FFFE, and unpaired surrogates are all in the shared corpus and run by both suites. |
| **Error Handling** | PASS | Every parse violation throws with the prefix `push-down privacy NFC skip data:` in both runtimes; the generator reports and returns 1. |
| **Concurrency** | N/A | Pure functions and import-time constants. |
| **State Transitions** | N/A | Stateless functions. |

### 1.2.1 Per-Language Coverage Comparison

- TypeScript: Baseline: 97.68% lines, 95.14% branches (from the `Phase 0 baseline` artifact) -> Post-change: 97.71% lines, 95.20% branches. Change: +0.03% lines, +0.06% branches. The post-change repository-wide figure is derived from the last full run (77093 of 78922 lines, 12382 of 13013 branches) plus the per-file deltas of the cycle 2 gate (guard 277 to 313 lines and 44 of 46 to 49 of 51 branches, all lines covered; lowercase module 240 of 240 and 50 of 50; nfc-skip module 484 of 486 and 99 of 100; generator 196 of 198 and 20 of 21), giving 78049 of 79882 lines (97.705%) and 12556 of 13189 branches (95.201%). New/changed-code coverage: 100% lines and 96.07% branches for `push-down-privacy-guard.ts` (baseline 100% and 93.93%); 99.58% lines and 99% branches for `push-down-privacy-nfc-skip.ts`; 100% and 100% for `push-down-privacy-lowercase.ts`; 98.98% lines and 95.23% branches for `generate-privacy-lowercase-data.ts`. Disposition: PASS. Evidence: `.dev/active/1272-privacy-followups/evidence/baseline/jest-extension-baseline.2026-12-04T12-28.md`, `.dev/active/1272-privacy-followups/evidence/qa-gates/final-qc-jest-extension.2026-12-05T04-09.md`, `.dev/active/1272-privacy-followups/evidence/qa-gates/phase-gate.R2-P1.2026-12-05T10-26.md`, `.dev/active/1272-privacy-followups/evidence/qa-gates/review-selection-coverage.2026-12-05T11-07.md`, `coverage/lcov.info`.
- PowerShell: Baseline: 96.96% lines (from the `Phase 0 baseline` artifact) -> Post-change: 96.97% lines. Change: +0.01% lines. The post-change figure is derived from the last full run (49839 covered, 1561 missed, with the module at 94 covered lines) plus the module delta to 178 covered lines and 0 missed, giving 49923 of 51484 (96.968%). New/changed-code coverage: 100% lines for `scripts/ci/PushDownPrivacyScan.psm1` (178 of 178; baseline 58 of 58). Disposition: PASS. Evidence: `.dev/active/1272-privacy-followups/evidence/baseline/pester-baseline.2026-12-04T12-23.md`, `.dev/active/1272-privacy-followups/evidence/qa-gates/final-qc-pester.2026-12-05T03-36.md`, `.dev/active/1272-privacy-followups/evidence/qa-gates/phase-gate.R2-P1.2026-12-05T10-26.md`, `artifacts/pester/powershell-coverage.xml`.
- Python: Baseline: 98.03% lines, 95.52% branches (from the `Phase 0 baseline` artifact) -> Post-change: 98.03% lines, 95.52% branches. Change: +0.00% lines, +0.00% branches. No Python production file changed. Disposition: PASS. Evidence: `.dev/active/1272-privacy-followups/evidence/baseline/pytest-baseline.2026-12-04T12-27.md`, `.dev/active/1272-privacy-followups/evidence/qa-gates/final-qc-pytest.2026-12-05T03-55.md`, `artifacts/python/lcov.info`.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Clear Failure Messages** | PASS | Per-vector cases; the B-witness case lists each mismatching vector with its code units and a `-Because` reason; message-prefix `toThrow` in Jest. |
| **Arrange-Act-Assert Pattern** | PASS | Section comments in the new Jest and Pester cases. |
| **Document Intent** | PASS | Suite headers and the B-witness case comment state which runtime data each case depends on. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Avoid External Dependencies** | PASS | Only tracked files are read; the age source is a generator argument and never a test input. |
| **Use Mocks/Stubs** | PASS | `node:fs` mocked in the generator test; injected Cn and NFD seams for the builder. |
| **Environment Stability** | PASS | No temporary file; the B-witness case fails loudly on a runtime whose normalization data is older than B, which is the intended environment check. |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Pre-submission Review** | PASS | `evidence/qa-gates/self-review.2026-12-05T10-28.md` with no FAIL row; this audit repeats its checks against the head and adds an independent recomputation of S and a cross-runtime probe. |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Clarify the objective** | PASS | `remediation-inputs.2026-12-05T07-21.md` (F3 and two notes). |
| **Read existing change plans** | PASS | `remediation-plan.2026-12-05T07-21.md`; two preflight records of this cycle under `evidence/other/`. |
| **Document the plan** | PASS | Nine task-check records, two gate records, and 15 of 15 plan checkboxes checked. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Simplicity first** | PASS | The fix adds a pinned range lookup before the existing NFC call rather than a custom NFC implementation. |
| **Reusability** | PASS | One data file and one schema shared by both parsers; one generator writes both data files. |
| **Extensibility** | PASS | A Unicode or baseline change is a generator run plus one constant change. |
| **Separation of concerns** | PASS | Pure build, serialize, parse, and search functions; I/O only in the generator `main`, behind seams. |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Cohesive modules** | PASS | Skip-set logic in `push-down-privacy-nfc-skip.ts`; the guard imports only the range constant and the search function. |
| **At or below the 800-line hard limit** | PASS | Logical line counts: `push-down-privacy-nfc-skip.ts` 486, its test 423, `push-down-privacy-guard.ts` 313, its test 412, `push-down-privacy-lowercase.ts` 240, its test 253, `generate-privacy-lowercase-data.ts` 198, its test 347, `PushDownPrivacyScan.psm1` 449, `PushDownPrivacyScan.Tests.ps1` 438, `PushDownPrivacy.RepoGate.Tests.ps1` 78. No covered file at or above 700 lines; `config/file-size-baseline.json` is not in the diff. |
| **Public vs internal** | PASS | New exports are tested directly; `rangesContain` and `hasNonZeroCombiningClass` stay internal. |
| **No circular dependencies** | PASS | The guard imports the lowercase and nfc-skip modules; each imports only its JSON file; the generator imports both. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Descriptive names** | PASS | `PRIVACY_NFC_SKIP_RANGES`, `holdsNfcSkipCodePoint`, `ConvertFrom-PushDownPrivacyNfcSkipData`. |
| **Docs/docstrings** | PASS | Module help, TSDoc, data-file description, and the PD5 `normalization` text state the skip rule, B, and the runtime condition. |
| **Comment why, not what** | PASS | Comments state why `\s` is replaced and why Pester comparisons use code units. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|------------|--------|----------|
| **1. Formatting** | PASS | `phase-gate.R2-P1.2026-12-05T10-26.md`: PoshQC format 0 rewrites; Prettier clean in the extension and the root. |
| **2. Linting** | PASS | PSScriptAnalyzer 0 findings; ESLint 0. |
| **3. Type checking** | PASS | `tsc -p ./`, `tsc -p tsconfig.jest.json`, and the root typecheck 0 errors. |
| **4. Testing** | PASS | Cycle 2 gate: Pester 134 and Jest 285 with 0 failures; reviewer selection runs at head 0 failures. |
| **Full toolchain loop** | PASS | The gate restarted from stage 1 after the vector rename and passed every stage in one pass. |
| **Explicit reporting** | PASS | Every evidence file carries Timestamp, Command, EXIT_CODE, Output Summary, and the Plan field. |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Summarize changes** | PASS | Section 9 and the head commit message. |
| **Design choices explained** | PASS | RD1 to RD8 of the remediation plan; `nfc-baseline-probe.R2.2026-12-05T08-12.md` derives B. |
| **Update supporting documents** | PASS | Config text, module help, TSDoc, data-file description. |
| **Provide next steps** | PASS | AC-1 at S9 after CI, including the B-witness case on the `windows-latest` shards. |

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
| **Formatting with Invoke-Formatter** | PASS | Cycle 2 gate: 0 rewrites. |
| **Linting with PSScriptAnalyzer** | PASS | Cycle 2 gate: 0 findings. |
| **Fix all findings** | PASS | No open finding. |
| **PowerShell 5.1 & 7.6+ compatible** | PASS | The module requires PowerShell 7.0 at the merge base, unchanged; `ConvertFrom-Json -AsHashtable` is consistent with it. |

#### 3B.2 PowerShell Design & Safety

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Advanced functions** | PASS | `CmdletBinding` and `OutputType` on `ConvertFrom-PushDownPrivacyNfcSkipData` and the extended `Test-PushDownPrivacyNfcSkipped`. |
| **Parameter validation** | PASS | `Mandatory` text parameters. |
| **Avoid global state** | PASS | Two script-scope constants loaded at import; no global writes. |
| **Error handling** | PASS | The parser throws on each violation; NFC is never called on text that .NET rejects. |

#### 3B.3 Structure, Naming, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Cohesive and at or below the 800-line hard limit** | PASS | Largest changed PowerShell file 449 lines. |
| **Approved verbs** | PASS | ConvertFrom, ConvertTo, Test, Find, Get. |
| **Comment why** | PASS | The module description states the runtime condition and the repository-relative data reads. |

#### 3B.4 Running the Toolchain

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Step 1: Format** | PASS | Cycle 2 gate. |
| **Step 2: Analyze** | PASS | Cycle 2 gate. |
| **Step 3: Type check** | N/A | Not applicable for PowerShell. |
| **Step 4: Test** | PASS | Cycle 2 gate and reviewer selection run, 0 failures. |
| **Rerun loop if needed** | PASS | Gate restarted after one fixture edit and passed in one pass. |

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
| **Formatting with jq** | PASS | All seven files parse in Node and PowerShell; Prettier clean. |
| **Schema validation** | PASS | Both parsers validate both data files at import; the pin cases in both suites assert the version, B, and the inclusion and exclusion code points. |
| **Required $schema** | N/A | None of the files is a governed schema document. |

#### 3D.2 JSON Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Strict JSON only** | PASS | No comments or trailing commas. |
| **Deterministic key order** | PASS | The serializer writes fixed key order and ascending ranges; three generator runs and the gate regeneration produced the same SHA-256. |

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
| **Use Pytest** | PASS | Launcher `run-test-suite.sh pytest` with `-n auto` in the final QC. |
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
| **Test Behavior Over Implementation** | PASS | Assertions on normalized code units, finding ids, and thrown messages. |
| **Mocking Used Sparingly** | PASS | No mocks in the new cases. |
| **Organization** | PASS | **Test file:** `tests/scripts/ci/PushDownPrivacyScan.Tests.ps1`; **Code file:** `scripts/ci/PushDownPrivacyScan.psm1`. |

#### 4B.3 Naming and Readability

| Requirement | Status | Evidence |
|------------|--------|----------|
| **File Naming** | PASS | `*.Tests.ps1`. |
| **Describe/Context/It Structure** | PASS | New `Describe 'ConvertFrom-PushDownPrivacyNfcSkipData'`. |
| **Logical Grouping** | PASS | Grouped by function. |
| **Docstrings/Comments** | PASS | The B-witness case and the code-unit helper carry intent comments. |

#### 4B.4 Running the Toolchain

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Use PoshQCTest Command** | PASS | Launcher over `Invoke-PoshQCParallelTest`. |
| **No Alternative Test Runners** | PASS | Pester only. |

---

## 5. Test Coverage Detail

### push-down-privacy-nfc-skip.ts (Jest)

| Test Name | Scenario Type | Lines Covered | Status |
|-----------|--------------|---------------|--------|
| buildPrivacyNfcSkipData through stub seams (parts a and b, components, Age at B excluded, merge) | Positive, Edge Case | builder | PASS |
| parseDerivedAge and findAgeSourceRuntimeMismatch (header rejection, mismatch report) | Negative, Error Handling | age parser | PASS |
| parsePrivacyNfcSkipData throws for each RD3 violation, including a trailing line feed | Negative, Error Handling | parser | PASS |
| holdsNfcSkipCodePoint binary-search boundaries | Edge Case | search | PASS |
| pins the committed NFC skip data facts | Positive | import-time ranges | PASS |

**Coverage:** 99.58% lines, 99% branches.

**Not covered:** the surrogate skip inside the Age loop (lines 300 and 301), unreachable with the real age source.

### generate-privacy-lowercase-data.ts (Jest)

**Coverage:** 98.98% lines, 95.23% branches. **Not covered:** the process-entry statement at the end of the file.

### PushDownPrivacyScan.psm1 (Pester)

| Test Name | Scenario Type | Lines Covered | Status |
|-----------|--------------|---------------|--------|
| ConvertFrom-PushDownPrivacyNfcSkipData rejects (19 violations) | Negative, Error Handling | parser | PASS |
| normalizes the B-witness vectors as the shared corpus expects | Positive, Environment | NFC on runtime data at B or later | PASS |
| returns the expected output for normalization vector (code-unit comparison) | Positive, Negative, Edge Case | normalization and skip rule | PASS |
| declares PD1 to PD4 as regex patterns with a source and flags (empty flags, trim-set class) | Positive | config | PASS |

**Coverage:** 178 of 178 lines.

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|--------|-------|--------|
| Total Tests | last full runs: Pester 32651, pytest 17146, extension Jest 7126; cycle 2 gate: Jest 285, Pester 134 | PASS |
| Tests Passed | all executed tests passed | PASS |
| Tests Failed | 0 in each run | PASS |
| Execution Time | cycle 2 gate: Pester 132 s | PASS |
| Test File Size | largest changed test file 438 logical lines | PASS at or below 800 lines |
| Code Coverage | see the coverage table | PASS |

---

## 7. Code Quality Checks

**For PowerShell:**

| Check | Command | Result | Status |
|-------|---------|--------|--------|
| Invoke-Formatter | PoshQC format, non-writing seam | 0 rewrites | PASS |
| PSScriptAnalyzer | repository settings | 0 findings | PASS |
| Pester Tests | launcher `pester -TestPath` (selection) | 134 pass, 0 fail | PASS |

**For TypeScript:**

| Check | Command | Result | Status |
|-------|---------|--------|--------|
| Prettier | `npx prettier --check` | clean | PASS |
| ESLint | `npx eslint src test` | 0 findings | PASS |
| tsc | three configurations, `--noEmit` | 0 errors | PASS |
| Jest | launcher `jest-extension` with coverage (selection) | 285 pass, 0 fail | PASS |

**Notes:**
- Generator: `scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check` re-run by the reviewer at head: "harness-generation: no drift". No path under `.claude/`, `.agents/`, `.codex/`, `.github/`, `extensions/drm-copilot/resources/`, or `scripts/harness-generation/` is in the diff; no bundle copy of the module, the config, the corpus, or either data file exists.
- Pinned data files: the gate regenerated both under Node 26.13.0 with the recorded age source and obtained the P1-T5 hashes; the lowercase file is byte-identical to cycle 1.
- Independent data check (reviewer): the RD1 set computed from the Unicode 17.0.0 UCD text files equals the committed ranges (814822 code points, 0 differences). See `evidence/other/review-cross-runtime-probe.2026-12-05T10-47.md`.
- Jest and Node 20: the corpus NFC results that apply NFC hold on every runtime at B = 14.0 or later; Node 20 ships Unicode 15 data. No Jest case asserts a runtime-dependent skip-set build.
- Coverage exclusion: no `exclude`, `omit`, `coveragePathIgnorePatterns`, or settings-file coverage path changed; `jest.push-down-coverage.json` adds three per-file threshold entries (85% and 75%), not exclusions. No `.push-down-manifest.json` or `vendored-coverage-exemptions.json` is in the diff.
- Report freshness: the head commit `1eef84d19` (2026-12-05T10:30Z) postdates the gate's coverage reports (Pester 10:23Z, extension Jest 10:24Z) and the root report `coverage/lcov.info` (07:10Z). The committed TypeScript and PowerShell files are the files the gate measured: the module hash equals the sweep's module hash, the data-file hashes equal the P1-T5 hashes, and no tracked code file changed after the 10-05 gate start. The reviewer re-ran the branch's test selection at head through the launcher (`review-selection-coverage.2026-12-05T11-07.md`); no full suite was run.
- Documentation surface check: `docs/documentation-estate/docs-profile.json` is absent at the head, so the check is not applicable and produces no finding.
- Tier classification: `quality-tiers.yml` exists; the gate's tier check reported 38 of 38 projects, and no new project folder was added.

---

## CI Cross-check

| Check | Claimed outcome | Claimed figure | Head | Source |
|-------|-----------------|----------------|------|--------|
| PowerShell QC (Pester, includes PushDownPrivacy.RepoGate and the B-witness case) | pass | 134 pass, 0 fail; module 178 of 178 lines | 1eef84d199ca1dff2331af5e70b630d709a6a755 | `evidence/qa-gates/phase-gate.R2-P1.2026-12-05T10-26.md`; `evidence/qa-gates/review-selection-coverage.2026-12-05T11-07.md` |
| PowerShell static (format, analyze) | pass | 0 rewrites, 0 findings | 1eef84d199ca1dff2331af5e70b630d709a6a755 | `evidence/qa-gates/phase-gate.R2-P1.2026-12-05T10-26.md` |
| quality-checks7 / Code Quality & Tests (3.13) and Enforce Python coverage thresholds | pass | 98.03% lines, 95.52% branches | e1b78031004babbbf16011952a3d51f5aecd4ec1 | `evidence/qa-gates/final-qc-pytest.2026-12-05T03-55.md` (no Python file changed after it) |
| drm-copilot extension tests (Jest, Prettier, ESLint, tsc) | pass | 285 pass, 0 fail; changed files at or above 85% lines and 75% branches | 1eef84d199ca1dff2331af5e70b630d709a6a755 | `evidence/qa-gates/phase-gate.R2-P1.2026-12-05T10-26.md`; `evidence/qa-gates/review-selection-coverage.2026-12-05T11-07.md` |
| Harness generation drift check | pass | no drift | 1eef84d199ca1dff2331af5e70b630d709a6a755 | reviewer re-run |

No pull request and no CI run exist for the head yet; the orchestrator compares these rows with CI at S9, including the B-witness case on the `windows-latest` shards.

---

## Evidence Location Compliance

`validate_evidence_locations.py --root <worktree>` exited 0 with no reported path. The branch diff contains no path under `artifacts/baselines/`, `artifacts/qa/`, `artifacts/evidence/`, or `artifacts/coverage/`. Every evidence file in the diff has status `A` in every commit; `git log --name-status` over the feature folder lists `M` only for the plan, the two remediation plans, and `spec.md` checkbox edits, and the cycle 2 diff of the remediation plan changes only `- [ ]` to `- [x]`. The evidence is append-only: the cycle 2 gate re-run wrote a new file and left `phase-gate.R2-P1.2026-12-05T10-04.md` unchanged. The reviewer's two evidence files are new files under `evidence/other/` and `evidence/qa-gates/`.

## Privacy Review

- Search of every added line of the branch diff (9146 lines, the 17 deletions aside) for PD1 to PD4 matches without an `example` segment or domain, drive roots, `AppData`, `/c/Users`, scratchpad paths, the worktree folder, the local account name, and host names: no match in any production, test, fixture, data, or evidence file. Evidence files record `SCRATCH`, `<worktree>`, and `MB` tokens instead of paths. The only `[A-Za-z]:/` matches are `https:` URLs of the Unicode data files and the GitHub issue.
- The only owner-identifying text is the repository owner's public GitHub login in the `Owner:` field and the issue URL of `issue.md`, `spec.md`, and the promoted record, which is the standard template field.
- The two cycle 2 regex vectors were renamed to the `example` segment before the final gate; corpus values are synthetic, and the data files hold code points only.

## Rejected Scope Narrowing

None detected. The caller named the full branch diff against the merge base of `origin/main` and `HEAD` as the scope and asked for evidence reads instead of full-suite re-runs; the reviewer ran selection-scope coverage only because the head commit postdates the gate's reports.

---

## 8. Gaps and Exceptions

### Identified Gaps
- AC-1 is pending-CI and is not a blocking finding: the `windows-latest` Pester shards (B-witness case), the Node 20 publish jobs, and the Linux Jest leg run only in CI. It is checked off at S9.
- B is capped at 14.0 instead of measured for Node 20, Node 18.0.0, the `windows-latest` .NET runtime, and a Linux PowerShell, because the delegation constraint barred executing downloaded runtimes. The plan allowed this route, and the cap only enlarges the skip set.
- Reviewer process disclosure: the template resolver `resolve_policy_audit_template_asset` is not available in this reviewer session; the headings follow the previous artifacts of this feature, which the artifact validator accepted. The reviewer downloaded three Unicode 17.0.0 UCD text files into their own SCRATCH directories as data, and ran one selection-scope Jest run and one selection-scope Pester run through the launcher.

### Approved Exceptions
- None.

### Removed/Skipped Tests
- None removed.

---

## 9. Summary of Changes

Cycle 2 pins the PD5 NFC step to a generated skip set read by both guards. The set holds every code point unassigned in Unicode 17.0 and every code point newer than B = 14.0 that takes part in canonical decomposition, composition, or reordering. Cycle 2 also replaces `\s` in PD2 and PD3 with an explicit class equal to the PD5 trim set, anchors both PowerShell parsers with `\z`, and adds Unicode 16 composition, reorder, unassigned, NEL, BOM, and B-witness vectors that both suites run. F3 is resolved. The reviewer's independent recomputation and probe found no remaining runtime-data divergence in PD5, PD2, PD3, or the PD4 allow rule.

---

## 10. Compliance Verdict

### Overall Status: COMPLIANT

No blocking finding. All audited policies pass. AC-1 is pending-CI.

### Metrics Summary

- PASS cycle 2 gate: Jest 285 of 285, Pester 134 of 134; reviewer selection runs at head 0 failures; last full runs 0 failures in all three suites
- PASS repository-wide coverage at or above baseline in all three languages (TypeScript and PowerShell derived from the last full run plus per-file deltas)
- PASS changed and new files: lines 100% (module, guard, lowercase module), 99.58% (nfc-skip module), and 98.98% (generator); branches 96.07%, 100%, 99%, and 95.23%
- PASS generator no drift; no bundle copy affected; evidence append-only; no absolute path or personal data added; no new Python
- PASS PD5 normalization parity: skip set equal to the independent UCD derivation; 0 mismatches in the executor sweep and the reviewer probe

### Recommendation

**Proceed to PR creation.** Check off AC-1 at S9 after CI passes on the PR head.

---

## Appendix A: Test Inventory

### Complete Test List

1. config/push-down-privacy-patterns.json schema › declares PD1 to PD4 as regex patterns with a source and flags (empty flags; PD2 and PD3 class equals the trim set) and declares the PD5 normalization (names both data files)
2. Find-PushDownPrivacyFinding over the shared vector corpus › returns the expected pattern ids for vector (every vector, including the five cycle 2 vectors)
3. ConvertTo-PushDownPrivacyComparableText › returns the expected output for normalization vector (code-unit comparison), normalizes the B-witness vectors as the shared corpus expects, passes an unpaired surrogate through, normalizes text holding U+FFFE without an error record, lowers without runtime case data
4. ConvertFrom-PushDownPrivacyLowercaseData › valid document, violations including a key with a trailing line feed, pin to Unicode 17.0
5. ConvertFrom-PushDownPrivacyNfcSkipData › returns ranges for a valid document, rejects 19 violations, pins the NFC skip data facts
6. findPrivacyFindings over the shared vector corpus and normalizePrivacyComparableText normalization vectors (Jest)
7. privacy pattern constants (empty flags; trim-set class) (Jest)
8. push-down-privacy-nfc-skip (builder, age parser, mismatch check, serializer, parser violations, search, committed data facts) (Jest)
9. push-down-privacy-lowercase (builder, serializer, parser violations, committed data) (Jest)
10. generate-privacy-lowercase-data (path resolution, entry detection, version and age-source refusals, SHA-256 of the age source, write and error paths) (Jest)
11. Push-down payload privacy gate › zero PD1 to PD4 findings over the payload roots

---

## Appendix B: Toolchain Commands Reference

```text
sh <worktree>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh jest <four privacy Jest test paths> --coverage --coverageReporters=lcov --coverageReporters=json-summary --coverageReporters=text-summary
sh <worktree>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/ci/PushDownPrivacyScan.Tests.ps1 tests/scripts/ci/PushDownPrivacy.RepoGate.Tests.ps1
pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check
poetry run python scripts/dev_tools/validate_evidence_locations.py --root <worktree>
```

---

**Audit Completed By:** feature-review agent
**Audit Date:** 2026-12-05
**Policy Version:** Current (as of audit date)
