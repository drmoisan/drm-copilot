# Policy Compliance Audit: drm-harness push-down compatibility (#1253)

---

**Audit Date:** 2026-12-06
**Code Under Test:** merge base `4a3e5c9bcb3875b4cb96c0a0120e7b8232d01cfa` of the base branch `epic/drm-harness-rename-integration` and reviewed head `d1e42989a8672b153d1b1db38a456aa08f35f1cc`; the diff between them lists the changed files (123 files: 43 TypeScript, 4 Python, 3 PowerShell, 9 YAML, 4 JSON, 60 Markdown).

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|----------|--------------|-------|-------------|-------------------|---------------------|-------------------|
| TypeScript | 43 files (16 production, 27 test) | 7375 tests (jest-extension) | ✅ 7373 pass, 0 fail, 2 deselected pending-integration nodes | 97.68% lines, 95.18% branches (repo-wide extension) | 97.73% lines, 95.25% branches (repo-wide extension) | legacy-name-mapping.ts 100% lines / 94.11% branches; integration-legacy-names.ts 100% lines / 98.36% branches |
| Python | 4 files (1 production, 3 test; rename sweep only) | 17150 tests | ✅ 17144 pass, 0 fail, 2 deselected pending-integration nodes, 6 skipped | 98.03% lines, 95.52% branches (repo-wide) | 98.03% lines, 95.52% branches (repo-wide) | N/A - no new Python code; push_down_claude_gitignore_merge.py 100% lines / 100% branches |
| PowerShell | 3 files (2 production byte-identical copies, 1 test) | 34007 tests | ✅ 33687 pass; 298 failures equal the Phase 0 baseline set and the pending-integration list | 96.92% lines (repo-wide) | 96.92% lines (repo-wide) | scripts/ci/Set-CiRequiredChecks.ps1 98.39% lines (61/62) |
| YAML | 9 files (4 workflows, 5 CI bundle files; rename sweep only) | N/A | N/A (CI pending integration) | N/A (no coverage) | N/A (no coverage) | N/A |
| JSON | 4 files | N/A | ✅ parsed by the tools that read them | N/A (config files) | N/A (config files) | N/A |

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: `.dev/active/1253-drm-harness-push-down-compatibility/evidence/baseline/jest-coverage.2026-12-06T17-45.md`
- TypeScript post-change coverage artifact: `.dev/active/1253-drm-harness-push-down-compatibility/evidence/qa-gates/final-qc-jest.2026-12-06T19-30.md` (figures re-read by the reviewer from `extensions/drm-harness/coverage/coverage-summary.json` of the same run)
- PowerShell baseline coverage artifact: `.dev/active/1253-drm-harness-push-down-compatibility/evidence/baseline/pester.2026-12-06T17-58.md`
- PowerShell post-change coverage artifact: `.dev/active/1253-drm-harness-push-down-compatibility/evidence/qa-gates/final-qc-pester.2026-12-06T19-30.md` (per-file figure for `scripts/ci/Set-CiRequiredChecks.ps1` re-measured by the reviewer in `artifacts/pester/powershell-coverage.xml`)
- Python baseline coverage artifact: `.dev/active/1253-drm-harness-push-down-compatibility/evidence/baseline/pytest-coverage.2026-12-06T18-02.md`
- Python post-change coverage artifact: `.dev/active/1253-drm-harness-push-down-compatibility/evidence/qa-gates/final-qc-pytest.2026-12-06T19-30.md` (re-read by the reviewer from `artifacts/python/coverage-1253.json`)
- Per-language comparison summary: section 1.2.1 of this audit

Baseline coverage is read from the plan's `Phase 0 baseline` artifacts listed above, one run of each language's gate.

**CI-proven checks:** Format, lint, and type-check results are read from the final-QC static artifact of each language and are not re-run during the review. No CI runs on this child head (`child_ci: integration_only`, fast mode); each CI check is recorded in `## CI Cross-check` with its local-evidence outcome and is pending integration CI.

---

## Executive Summary

The branch sweeps the push-down surface with the rename tool and adds legacy-name recognition to the push-down: a compatibility data module (`legacy-name-mapping.ts`), a read-only scanner (`integration-legacy-names.ts`) that raises `legacy-name` and `legacy-path` items, legacy recognition in CI mode inference, the workflow-name collision check, orphaned legacy manifest records, the `.gitignore` managed block, the V4 reference regex, and the CI required-checks ruleset name. The review covered the full branch diff against `epic/drm-harness-rename-integration`.

**Policy documents evaluated:**
- ✅ `.claude/rules/general-code-change.md`
- ✅ `.claude/rules/general-unit-test.md`
- ✅ `.claude/rules/quality-tiers.md` (`quality-tiers.yml` exists; `extensions/drm-harness` is tier T3)

**Language-specific policies evaluated:**
- ✅ `.claude/rules/typescript.md` + `.claude/rules/typescript-suppressions.md`
- ✅ `.claude/rules/python.md` (sweep-only changes)
- ✅ `.claude/rules/powershell.md`
- ✅ `.claude/rules/ci-workflows.md` (sweep-only comment and path-token changes in four workflows)
- N/A Bash: no shell file changed on the branch

Local final QC at `a824b30e77197f94720c332998e212b8ad7165cf` is clean for every static stage of TypeScript, PowerShell, and Python, and every gate test failure is a verified pending-integration node owned by another rename surface. The four commits after that head (`37385367b`, `0c5cd3c92`, `6440a29e5`, `d1e42989a`) change only Markdown files inside the feature folder (`git diff --name-only a824b30e7..HEAD` lists no path outside it). Coverage meets the governing thresholds for every changed language with no regression against the `Phase 0 baseline`. The reviewer re-ran the rename guard (`PRODUCT_RENAME_GUARD_PASS: enforced=extension,harness,push-down,python,release`) and the `-Surface push-down` dry run (0 files, 0 occurrences, 0 path renames) at the reviewed head.

This is a re-review at head `d1e42989a`. No blocking finding remains. The three CI-dependent items of the prior review (modified-workflow-needs-green-run for four workflows, the CI guard job criterion, and the full integration CI criterion) are recorded as non-blocking pending-integration-CI notes with exit conditions, under the `child_ci: integration_only` and epic fast-mode rule of the orchestrate skill and the epic coordinator deferral recorded for #1254. The new evidence file `evidence/other/pending-integration.2026-12-06T19-56.md` lists every pending-integration node by id and was verified against the coordinator rule (section `## Pending-Integration Verification`); it closes the prior nonblocking evidence-completeness note.

**Temporary artifacts cleanup:**
- ✅ No temporary script is committed on the branch; the executor's helper scripts were kept in the issue scratch directory.
- ✅ No new ongoing tooling script was added.
- Reviewer helper scripts were written to the session scratchpad only.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Independence** - Tests run in any order | ✅ PASS | New Jest tests build in-memory destinations (`InMemoryPushDownFileSystem`, `buildInMemoryFileSystem`) per test; no shared mutable state; the gates ran with parallel workers. |
| **Isolation** - Each test targets single behavior | ✅ PASS | One behavior per `it` in `integration-legacy-names.test.ts` (B3 to B6 rules), `push-down-ci-legacy-paths.test.ts`, `integration-detect-legacy.test.ts`, `legacy-name-mapping.test.ts`, and the three new Pester `It` blocks. |
| **Fast Execution** - Tests complete quickly | ✅ PASS | Full jest-extension run 45 s; targeted `Set-CiRequiredChecks.Tests.ps1` run 33 tests in one shard. |
| **Determinism** - Consistent results | ✅ PASS | No clock, randomness, or network in the new tests; the parity test reads the tracked `scripts/product-rename/rename-mapping.json` read-only. |
| **Readability & Maintainability** - Clear structure | ✅ PASS | Descriptive behavior names, for example "counts a prefixed tool name once under the prefix" and "reports an existing ruleset with the legacy name and issues no write". |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Baseline Coverage Documented** | ✅ PASS | **Baseline:** TypeScript 97.68% lines / 95.18% branches; Python 98.03% lines / 95.52% branches; PowerShell 96.92% lines<br>**Command:** launcher `jest-extension`, `pytest`, `pester` suites (one run each)<br>**Artifact:** `evidence/baseline/jest-coverage.2026-12-06T17-45.md`, `evidence/baseline/pytest-coverage.2026-12-06T18-02.md`, `evidence/baseline/pester.2026-12-06T17-58.md`<br>**Timestamp:** 2026-12-06 17:45 to 18:02 UTC |
| **No Coverage Regression** | ✅ PASS | **Post-change coverage:** TypeScript 97.73% / 95.25%; Python 98.03% / 95.52%; PowerShell 96.92%<br>**Change:** +0.05% lines and +0.07% branches (TypeScript); 0.00% (Python); 0.00% (PowerShell)<br>**Status:** No regression; every changed TypeScript module is at or above its baseline (table in section 1.2.1). |
| **Changed Files Meet Thresholds** | ✅ PASS | **Post-change coverage:** every changed production TypeScript module at 100% lines and >= 93.24% branches; `Set-CiRequiredChecks.ps1` 98.39% lines; `push_down_claude_gitignore_merge.py` 100% / 100%<br>**Thresholds:** 85% lines, 75% branches (defaults; the root `CLAUDE.md` states no thresholds)<br>**Status:** All changed files meet the thresholds. |
| **New Code Coverage ≥90%** | ✅ PASS | **New/modified files:** `legacy-name-mapping.ts`, `integration-legacy-names.ts`<br>**New code coverage:** 100% lines each; branches 94.11% (16/17) and 98.36% (60/61)<br>**Calculation method:** per-file entries of `extensions/drm-harness/coverage/coverage-summary.json` from the final-QC run. |
| **Comprehensive Coverage** | ✅ PASS | All exported functions of both new modules are exercised: `toLegacyName`, `legacyTokenPattern`, `matchesRenameMapping`, `countLegacyTokens`, `countFileLegacyTokens`, `scanLegacyNames`; the one uncovered branch of each new module is a defensive `??` fallback. |
| **Positive Flows** - Valid inputs | ✅ PASS | Scanner item construction, legacy-path detection, alias exemption with the renamed package, legacy `.gitignore` block replacement, legacy ruleset recognition. |
| **Negative Flows** - Invalid inputs | ✅ PASS | Case variant `Drm-Copilot` not matched; unparseable `.mcp.json` keeps reporting; alias with the old package reported; absent or unrecorded legacy path yields no item. |
| **Edge Cases** - Boundary conditions | ✅ PASS | Longest-first overlap (`mcp__drm-copilot__<tool>`), exemption consumption, quoted TOML header, TOML sub-table, legacy opener without closer, idempotent merge. |
| **Error Handling** - Error paths | ✅ PASS | "propagates a read error on a present scan-set file" in `integration-legacy-names.test.ts`. |
| **Concurrency** - If applicable | N/A | Pure synchronous functions over an in-memory seam. |
| **State Transitions** - If applicable | ✅ PASS | `push-down-legacy-conversion.test.ts` drives an old destination through push-down, a simulated `push-down-integration` resolution, and a second push-down that drops the legacy manifest records. |

### 1.2.1 Per-Language Coverage Comparison

- TypeScript: Baseline: 97.68% lines, 95.18% branches (repo-wide extension, Phase 0 baseline) -> Post-change: 97.73% lines, 95.25% branches. Change: +0.05% lines, +0.07% branches. New/changed-code coverage: new modules 100% lines (94.11% and 98.36% branches); changed modules push-down-ci-workflows.ts 97.18% -> 97.46%, push-down-ci-layer.ts 96.66% -> 96.77%, push-down-apply.ts 98.27% -> 98.41%, claude-gitignore-merge.ts 100% -> 100%, push-down-integration-needed.ts 95.55% -> 97.87%, integration-items.ts 100% -> 100%, integration-detect.ts 99.25% -> 99.29%, integration-validate-artifacts.ts 91.89% -> 93.24% branches, all at 100% lines. Disposition: PASS. Evidence: `evidence/baseline/jest-coverage.2026-12-06T17-45.md`, `evidence/qa-gates/final-qc-jest.2026-12-06T19-30.md`.
- Python: Baseline: 98.03% lines, 95.52% branches (repo-wide) -> Post-change: 98.03% lines, 95.52% branches. Change: 0.00%. New/changed-code coverage: push_down_claude_gitignore_merge.py 100% lines (48/48), 100% branches (14/14). Disposition: PASS. Evidence: `evidence/baseline/pytest-coverage.2026-12-06T18-02.md`, `evidence/qa-gates/final-qc-pytest.2026-12-06T19-30.md`.
- PowerShell: Baseline: 96.92% lines (51360/52992, repo-wide) -> Post-change: 96.92% lines (51361/52993). Change: 0.00% lines (no branch figure; Pester measures no branches). New/changed-code coverage: scripts/ci/Set-CiRequiredChecks.ps1 98.36% (60/61) -> 98.39% (61/62), re-measured by the reviewer. Disposition: PASS. Evidence: `evidence/baseline/pester.2026-12-06T17-58.md`, `evidence/qa-gates/final-qc-pester.2026-12-06T19-30.md`.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Clear Failure Messages** | ✅ PASS | Jest `toEqual` on whole item objects; Pester `Should` with explicit expectations. |
| **Arrange-Act-Assert Pattern** | ✅ PASS | New tests build the destination, call the unit, and assert on its result in that order. |
| **Document Intent** | ✅ PASS | Behavior-named `describe` and `it` blocks grouped by spec rule. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Avoid External Dependencies** | ✅ PASS | No network or process access; the parity test reads one tracked repository file read-only, as the spec permits. |
| **Use Mocks/Stubs** | ✅ PASS | In-memory file-system seams; `Invoke-GhExe` wrapper seam for the PowerShell ruleset tests. |
| **Environment Stability** | ✅ PASS | No temporary files: a search of the five new test files for `tmpdir`, `mkdtemp`, `os.tmpdir`, `writeFileSync`, and `TestDrive` returned no match. |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Pre-submission Review** | ✅ PASS | This audit is the review of record for reviewed head `d1e42989a8672b153d1b1db38a456aa08f35f1cc`; it supersedes the 2026-12-06T19-45 set, which stays unchanged. |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Clarify the objective** | ✅ PASS | `spec.md` B1 to B13 and `## Decisions` (PD1 to PD5a); issue #1253, child of epic #1249. |
| **Read existing change plans** | ✅ PASS | `plan.2026-11-28T21-24.md`, preflight evidence under `evidence/other/preflight-*.md`. |
| **Document the plan** | ✅ PASS | 20 plan tasks, all checked; deviations D1 to D15 in `evidence/other/executor-decisions.2026-12-06T17-39.md`. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Simplicity first** | ✅ PASS | Legacy paths and sentinels are derived from renamed constants with `toLegacyName`; no second literal table. |
| **Reusability** | ✅ PASS | One scanner called from `evaluateDestinationConflicts` serves detect, dry run, and apply. |
| **Extensibility** | ✅ PASS | `MCP_SERVER_KEY_ALIASES` is a data switch; the optional `isPresent` parameter of `buildNextManifest` keeps existing callers unchanged. |
| **Separation of concerns** | ✅ PASS | `legacy-name-mapping.ts` has no imports and no I/O; the scanner reads only through `IntegrationReadFileSystem`. |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Cohesive modules** | ✅ PASS | Data module, scanner module, and call-site additions in existing modules. |
| **At or below the 800-line hard limit** | ✅ PASS | Largest changed covered file: `integration-detect.ts` 573 logical lines; no file at or above 700; `config/file-size-baseline.json` unchanged. |
| **Public vs internal** | ✅ PASS | New exports are the spec's symbols plus `FROZEN_IDENTIFIER_EXEMPTIONS`, `LEGACY_RULESET_NAME`, `LEGACY_SCAN_EXEMPTIONS` (decision D13). |
| **No circular dependencies** | ✅ PASS | `legacy-name-mapping.ts` imports nothing; the scanner imports downward into `push-down/`; TypeScript type check clean. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Descriptive names** | ✅ PASS | `legacyCiPathPairs`, `isLegacyCiPath`, `renamedCiPath`, `scanLegacyNames`. |
| **Docs/docstrings** | ✅ PASS | TSDoc on every new export; module headers state purpose and invariants. |
| **Comment why, not what** | ✅ PASS | Issue-referenced rationale comments in `claude-gitignore-merge.ts` and `Set-CiRequiredChecks.ps1`. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|------------|--------|----------|
| **1. Formatting** | ✅ PASS | **Command:** `npx prettier --check`, `poetry run black --check .`, Invoke-Formatter check<br>**Result:** 0 files needing change (final-QC static artifacts) |
| **2. Linting** | ✅ PASS | **Command:** `npx eslint`, `poetry run ruff check .`, `Invoke-ScriptAnalyzer` with repository settings<br>**Result:** 0 findings |
| **3. Type checking** | ✅ PASS | **Command:** `npx tsc -p ./ --noEmit`, `npx tsc -p tsconfig.jest.json --noEmit`, `poetry run pyright`<br>**Result:** 0 errors; N/A for PowerShell |
| **4. Testing** | ✅ PASS | **Command:** launcher `jest-extension`, `pytest`, `pester` suites<br>**Result:** 0 failures outside the verified pending-integration nodes |
| **Full toolchain loop** | ✅ PASS | Two passes; pass 1 restarted after a per-file branch-ratio drop in `integration-validate-artifacts.ts` (D15); pass 2 clean. |
| **Explicit reporting** | ✅ PASS | `evidence/qa-gates/local-qc.2026-12-06T19-30.md` and six final-QC artifacts. |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Summarize changes** | ✅ PASS | Conventional commit subjects per task with `[Px-Ty]` tags. |
| **Design choices explained** | ✅ PASS | D1 to D15 in the executor decisions file. |
| **Update supporting documents** | ✅ PASS | `push-down-integration` skill rows added through the source and `Invoke-HarnessGeneration.ps1`; generator `-Check` exit 0. |
| **Provide next steps** | ✅ PASS | `local-qc.2026-12-06T19-30.md` `## Pending Integration CI` lists the CI items. |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3A: Python Code Change Policy Compliance

#### 3A.1 Tooling & Baseline

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Formatting with Black** | ✅ PASS | **Command:** `poetry run black --check .`<br>**Result:** 0 files to reformat |
| **Linting with Ruff** | ✅ PASS | **Command:** `poetry run ruff check .`<br>**Result:** 0 findings |
| **Type checking with Pyright** | ✅ PASS | **Command:** `poetry run pyright`<br>**Result:** 0 errors, 0 warnings |
| **Testing with Pytest** | ✅ PASS | **Command:** launcher `pytest` (`-n auto`)<br>**Result:** 17144 passed, 0 failed with the two pending-integration nodes deselected |

#### 3A.2 Python Design & Typing

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Strong typing** | ✅ PASS | Only the two sentinel strings and comments changed (rename sweep); hashes equal the P1-T1 apply values (`evidence/other/surface-checks.2026-12-06T18-57.md`). |
| **Dataclasses for value objects** | N/A | No Python logic change. |
| **Protocols/ABCs for interfaces** | N/A | No Python logic change. |
| **Avoid utility classes** | N/A | No Python logic change. |

#### 3A.3 Python Error Handling

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Specific exceptions** | N/A | No Python logic change. |
| **Logging over print** | N/A | No Python logic change. |
| **Invariants at construction** | N/A | No Python logic change. |

### Section 3B: PowerShell Code Change Policy Compliance

#### 3B.1 Tooling & Baseline

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Formatting with Invoke-Formatter** | ✅ PASS | **Command:** Invoke-Formatter check with `pssa.settings.psd1` over every tracked `.ps1`/`.psm1`<br>**Result:** 0 files needing change |
| **Linting with PSScriptAnalyzer** | ✅ PASS | **Command:** `Invoke-ScriptAnalyzer` per file with repository settings<br>**Result:** 0 findings (one analyzer-internal exception on an unchanged file cleared by a single-file re-run, D11) |
| **Fix all findings** | ✅ PASS | No finding to fix. |
| **PowerShell 5.1 & 7.6+ compatible** | ✅ PASS | The change adds a string comparison with `-ceq`; no version-specific construct. |

#### 3B.2 PowerShell Design & Safety

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Advanced functions** | ✅ PASS | `Invoke-SetCiRequiredChecks` keeps `CmdletBinding(SupportsShouldProcess)`. |
| **Parameter validation** | ✅ PASS | Unchanged parameter block; default ruleset name swept to the renamed form. |
| **Avoid global state** | ✅ PASS | `$legacyRulesetName` is a function-local value. |
| **Error handling** | ✅ PASS | Existing `throw` on non-JSON `gh` output unchanged. |

#### 3B.3 Structure, Naming, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Cohesive and at or below the 800-line hard limit** | ✅ PASS | `Set-CiRequiredChecks.ps1` and its byte-identical bundle copy are well below 700 lines. |
| **Approved verbs** | ✅ PASS | No new function. |
| **Comment why** | ✅ PASS | Issue #1253 rationale comment above the legacy comparison. |

#### 3B.4 Running the Toolchain

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Step 1: Format** | ✅ PASS | 0 files needing change. |
| **Step 2: Analyze** | ✅ PASS | 0 findings. |
| **Step 3: Type check** | N/A | Not applicable for PowerShell. |
| **Step 4: Test** | ✅ PASS | Reviewer targeted run of `tests/scripts/ci/Set-CiRequiredChecks.Tests.ps1`: 33 tests, 0 failures. |
| **Rerun loop if needed** | ✅ PASS | Two-pass final QA loop recorded. |

### Section 3C: TypeScript Code Change Policy Compliance

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Prettier** | ✅ PASS | 0 files needing change. |
| **ESLint** | ✅ PASS | 0 findings; no suppression in any changed file (search for `eslint-disable`, `@ts-expect-error`, `@ts-ignore` returned no match). |
| **TSC** | ✅ PASS | 0 errors in both projects. |
| **Architecture boundary** | ✅ PASS | No dependency-cruiser configuration exists in the repository (D8); no new cross-layer import. |
| **Tier T3 escape hatches** | ✅ PASS | No `any` in changed files; two `as Record<string, unknown>` narrowings after runtime checks in the scanner. |

### Section 3D: JSON Configuration Policy Compliance

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Strict JSON only** | ✅ PASS | `jest.push-down-coverage.json`, `enforced/push-down.json`, `ci-required-checks.json`, `gitignore-merge-parity.json` parse in the tools that read them. |
| **Coverage configuration** | ✅ PASS | The only change to `jest.push-down-coverage.json` adds two threshold entries; no exclusion entry was added. |

---

## 4. Language-Specific Unit Test Policy Compliance

### Section 4A: Python Unit Test Policy Compliance

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Use Pytest** | ✅ PASS | Three gitignore tests changed by the sweep only. |
| **Coverage expectation** | ✅ PASS | Repo-wide total from the final-QC artifact 98.03% lines / 95.52% branches; the CI result of `Enforce Python coverage thresholds` is pending integration CI (see `## CI Cross-check`). |
| **No Alternative Test Runners** | ✅ PASS | Launcher pytest only. |

### Section 4B: PowerShell Unit Test Policy Compliance

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Use Pester v6.x** | ✅ PASS | `Describe`/`It` with `Should`; three new `It` blocks for the legacy-name, renamed-name, and absent cases. |
| **Use PoshQC Configuration** | ✅ PASS | **Command:** `Invoke-PoshQCParallelTest` through the launcher `pester` suite. |
| **Organization** | ✅ PASS | **Test file:** `tests/scripts/ci/Set-CiRequiredChecks.Tests.ps1`<br>**Code file:** `scripts/ci/Set-CiRequiredChecks.ps1` |
| **Mocking Used Sparingly** | ✅ PASS | Only the `Invoke-GhExe` wrapper seam is mocked. |

### Section 4C: TypeScript Unit Test Policy Compliance

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Use Jest** | ✅ PASS | Five new test files under `extensions/drm-harness/test/lib/push-down*/`, mirroring the source tree. |
| **No temporary files** | ✅ PASS | In-memory seams only. |
| **Parameterized alias test** | ✅ PASS | `it.each` over the empty and `["drm-copilot"]` alias lists in `integration-legacy-names.test.ts`. |

---

## 5. Test Coverage Detail

### legacy-name-mapping.ts (parity and mapping tests)

| Test Name | Scenario Type | Lines Covered | Status |
|-----------|--------------|---------------|--------|
| parity with `rename-mapping.json` pairs and order | Positive | `LEGACY_NAME_TOKENS`, `matchesRenameMapping` | ✅ |
| `toLegacyName` longest-first, case-sensitive | Edge Case | `toLegacyName` | ✅ |
| frozen identifier and ruleset-name parity | Positive | `FROZEN_IDENTIFIER_EXEMPTIONS`, `LEGACY_RULESET_NAME` | ✅ |

**Coverage:** 100% lines, 94.11% branches.

**Not covered:** one `??` fallback branch in `toLegacyName` that cannot be reached for a token the pattern matched.

### integration-legacy-names.ts (scanner tests)

| Test Name | Scenario Type | Lines Covered | Status |
|-----------|--------------|---------------|--------|
| counts a prefixed tool name once under the prefix | Edge Case | `countLegacyTokens` | ✅ |
| does not match a case variant that is not in the table | Negative | `countLegacyTokens` | ✅ |
| never reads the push-down state files | Negative | `scanSet` | ✅ |
| propagates a read error on a present scan-set file | Error Handling | `scanLegacyNames` | ✅ |
| reports a present recorded legacy CI path as legacy-path only | Positive | `scanLegacyNames` | ✅ |
| alias exemption cases (`it.each`, TOML header, sub-table, unparseable JSON) | Positive/Negative | `exemptJsonKeys`, `exemptTomlKeys` | ✅ |

**Coverage:** 100% lines, 98.36% branches.

**Not covered:** None of material behavior.

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|--------|-------|--------|
| Total Tests | Jest 7375, pytest 17150, Pester 34007 | ✅ |
| Tests Passed | Jest 7373, pytest 17144, Pester 33687 | ✅ |
| Tests Failed | 0 outside 302 verified pending-integration nodes (2 Jest deselected, 2 pytest deselected, 298 Pester result-level) | ✅ |
| Execution Time | Jest 45 s, pytest 196 s, Pester 712 s | ✅ Fast |
| Test File Size | largest changed test file 553 logical lines | ✅ PASS |
| Code Coverage | TypeScript 97.73% lines / 95.25% branches; Python 98.03% / 95.52%; PowerShell 96.92% lines | ✅ |

---

## 7. Code Quality Checks

**For TypeScript:**

| Check | Command | Result | Status |
|-------|---------|--------|--------|
| Prettier | `npx prettier --check "src/**/*.ts" "test/**/*.ts" "*.json" "*.cjs"` | 0 files | ✅ |
| ESLint | `npx eslint --no-error-on-unmatched-pattern src test` | 0 findings | ✅ |
| TSC | `npx tsc -p ./ --noEmit`; `npx tsc -p tsconfig.jest.json --noEmit` | 0 errors | ✅ |
| Jest | launcher `jest-extension --coverage` | 7373 passed, 0 failed | ✅ |

**For Python:**

| Check | Command | Result | Status |
|-------|---------|--------|--------|
| Black Formatting | `poetry run black --check .` | 0 files | ✅ |
| Ruff Linting | `poetry run ruff check .` | 0 findings | ✅ |
| Pyright Type Checking | `poetry run pyright` | 0 errors | ✅ |
| Pytest Tests | launcher `pytest` (`-n auto`) | 17144 passed, 0 failed | ✅ |

**For PowerShell:**

| Check | Command | Result | Status |
|-------|---------|--------|--------|
| Invoke-Formatter | formatter check, repository settings | 0 files | ✅ |
| PSScriptAnalyzer | per-file analysis, repository settings | 0 findings | ✅ |
| Pester Tests | launcher `pester` (`Invoke-PoshQCParallelTest`) | 33687 passed; 298 failures equal the baseline and pending-integration set | ✅ |

**Contract checks:** `generate_codex_agent_variants --check` exit 0; `Invoke-HarnessGeneration.ps1 -Check` exit 0; rename guard exit 0 and `-Surface push-down` dry run 0 changes at the reviewed head (reviewer re-run).

**Notes:** Pre-existing prettier finding on `extensions/drm-harness/resources/ci-workflows/ci-required-checks.json` (outside the extension `format` globs; the base version fails the same check; D10). Pending-integration verification is recorded in section 8.

---

## CI Cross-check

No CI runs on this child head (`child_ci: integration_only`, fast mode). Each row records the outcome from local final-QC evidence at `a824b30e7`; the commits after it to the reviewed head `d1e42989a` change only feature-folder Markdown files. The guard row was re-run by the reviewer at `d1e42989a`. Every row is pending integration CI, a non-blocking note for this child.

| Check | Claimed outcome | Claimed figure | Head | Source |
|-------|-----------------|----------------|------|--------|
| TypeScript format (prettier) | pass | 0 files | d1e42989a | evidence/qa-gates/final-qc-static-typescript.2026-12-06T19-30.md |
| TypeScript lint (eslint) | pass | 0 findings | d1e42989a | evidence/qa-gates/final-qc-static-typescript.2026-12-06T19-30.md |
| TypeScript type check (tsc) | pass | 0 errors | d1e42989a | evidence/qa-gates/final-qc-static-typescript.2026-12-06T19-30.md |
| drm-harness Extension Tests (jest-extension) | pass | 97.73% lines / 95.25% branches | d1e42989a | evidence/qa-gates/final-qc-jest.2026-12-06T19-30.md |
| Python format (black) | pass | 0 files | d1e42989a | evidence/qa-gates/final-qc-static-python.2026-12-06T19-30.md |
| Python lint (ruff) | pass | 0 findings | d1e42989a | evidence/qa-gates/final-qc-static-python.2026-12-06T19-30.md |
| Python type check (pyright) | pass | 0 errors | d1e42989a | evidence/qa-gates/final-qc-static-python.2026-12-06T19-30.md |
| quality-checks7 / Code Quality & Tests (3.13) | pass | 98.03% lines / 95.52% branches | d1e42989a | evidence/qa-gates/final-qc-pytest.2026-12-06T19-30.md |
| Enforce Python coverage thresholds | pass | 98.03% lines / 95.52% branches | d1e42989a | evidence/qa-gates/final-qc-pytest.2026-12-06T19-30.md |
| PowerShell format and lint (PoshQC) | pass | 0 findings | d1e42989a | evidence/qa-gates/final-qc-static-powershell.2026-12-06T19-30.md |
| PowerShell tests (Pester) | pass | 96.92% lines; 298 pending-integration failures | d1e42989a | evidence/qa-gates/final-qc-pester.2026-12-06T19-30.md |
| Product rename guard (push-down surface) | pass | 0 findings | d1e42989a | evidence/other/guard.push-down.2026-12-06T18-57.md; reviewer re-run at d1e42989a |

---

## Rejected Scope Narrowing

None. The delegation named the full branch diff against `epic/drm-harness-rename-integration` and did not narrow scope. It noted that the commits after the prior reviewed head add only feature-folder Markdown; the reviewer treated that as context and audited the full 123-file diff. The epic context it supplied (integration-only child CI and epic fast mode, the cross-child pending-integration rule, and the #1254 workflow deferral) classifies CI-dependent items as non-blocking pending-integration notes; it does not remove any language or file from the audit, and coverage verdicts for TypeScript, Python, and PowerShell remain explicit PASS.

## Evidence Location Compliance

- `poetry run python scripts/dev_tools/validate_evidence_locations.py --root .`: exit 0.
- No file in the branch diff is under `artifacts/baselines/`, `artifacts/qa/`, `artifacts/evidence/`, or `artifacts/coverage/`.
- All executor evidence is under `.dev/active/1253-drm-harness-push-down-compatibility/evidence/<kind>/`. A scan of the branch log for removed lines in the evidence tree found none (append-only held); the only modified evidence file, `evidence/other/executor-decisions.2026-12-06T17-39.md`, gained lines only. The new addendum `pending-integration.2026-12-06T19-56.md` is a new file and leaves `pending-integration.2026-12-06T19-27.md` unchanged.
- The addendum contains no absolute path: a search for drive-letter and home-directory path forms returned no match; scratch files are named with the `SCRATCH/` placeholder.

## Pending-Integration Verification

Each node in `evidence/other/pending-integration.2026-12-06T19-27.md` was checked against the coordinator rule (test file or a data file it reads owned by another rename surface, and the failure a pre-rename token). Surface ownership was resolved with `Get-ProductRenameSurfaceMap` over the delivered `rename-surfaces.json`; failures were reproduced with targeted launcher runs of the listed files only.

| Test file (surface) | Data file (surface) | Reviewer failing count | Pre-rename token observed | Rule satisfied |
|---|---|---|---|---|
| `extensions/drm-harness/test/lib/validate/orchestration-handoff-authority-service-binding.test.ts` (extension) | `tests/fixtures/orchestration-handoff/contract/valid-ordinary-claude-to-codex.json` (residual) | 2 | fixture `workspace_root` `C:/Users/operator/drm-copilot`; received `HANDOFF_WORKSPACE_MISMATCH` | yes |
| `tests/scripts/dev_tools/test_host_environment_contracts.py` (python) | `.devcontainer/local/devcontainer.json`, `.github/workflows/_drm-copilot-extension-tests.yml` (residual) | 2 | `workspaceFolder` `/workspaces/drm-copilot`; renamed workflow file absent | yes |
| `tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1` (harness) | `config/test-cadence.json` (residual) | 244 | job-name prefix `drm-copilot-extension-tests / drm-copilot Extension Tests (` | yes |
| `tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1` (harness) | `config/test-cadence.json` (residual) | 46 | same prefix | yes |
| `tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1` (residual) | `.dev/engineering/process-reductions/0017-epic-fast-mode.md` (residual) | 3 | revert blocks quote pre-rename skill text | yes |
| `tests/scripts/claude-lib/docs/DocsSchemaContract.Tests.ps1` (harness) | `schemas/docs/v1/` (residual) vs `.claude/lib/docs` (harness) | 3 | residual schema sources still hold the old name | yes |
| `tests/scripts/claude-runtime/runtime-tier-ledger.Tests.ps1` (harness) | `.dev/engineering/process-reductions/0016-runtime-tiered-test-cadence.md` (residual) | 1 | ledger blocks quote pre-rename text | yes |
| `tests/scripts/ci/Wait-PinnedMcpServerVersion.Tests.ps1` (residual) | `.codex/config.toml` (harness) | 1 | test expects `@danmoisan/drm-copilot-mcp@` | yes |

The Pester per-file counts (244 + 46 + 3 + 3 + 1 + 1 = 298) equal the pending-integration list. No listed file is owned by the push-down surface, none is changed by the branch, and no failure involves a file this child owns.

### Re-review: by-id addendum `evidence/other/pending-integration.2026-12-06T19-56.md`

The addendum lists every node by id. The reviewer verified it as follows at head `d1e42989a`:

- Node counts: 2 `jest`, 2 `pytest`, and 298 `pester` lines; no duplicate `pester` line. Per-file Pester tally from the addendum: `TestCadenceTier.Tests.ps1` 244, `Invoke-TestCadence.Tests.ps1` 46, `ProcessReductionChain.Ledger.Tests.ps1` 3, `DocsSchemaContract.Tests.ps1` 3, `runtime-tier-ledger.Tests.ps1` 1, `Wait-PinnedMcpServerVersion.Tests.ps1` 1. These equal the per-file counts of the earlier file and the reviewer's earlier targeted reproduction.
- Surface ownership: `Get-ProductRenameSurfaceMap` over `Import-ProductRenameData` of `rename-mapping.json` and `rename-surfaces.json` (reviewer run at this head) returned `extension` for the Jest test file; `python` for the pytest test file; `harness` for `TestCadenceTier.Tests.ps1`, `Invoke-TestCadence.Tests.ps1`, `DocsSchemaContract.Tests.ps1`, and `runtime-tier-ledger.Tests.ps1`; and `residual` for `Wait-PinnedMcpServerVersion.Tests.ps1`, `ProcessReductionChain.Ledger.Tests.ps1`, `config/test-cadence.json`, `schemas/docs/v1/docs-validation-receipt.schema.json`, both process-reduction ledger entries, `.devcontainer/local/devcontainer.json`, `.github/workflows/_drm-copilot-extension-tests.yml`, and the orchestration-handoff fixture. Each matches the addendum's `test-file surface` and `owning surface` fields. None is `push-down`.
- Pre-rename tokens present in the owning files at this head: `drm-copilot-extension-tests / drm-copilot Extension Tests (` in `config/test-cadence.json`; `drm-copilot-docs` in the residual schema (the harness runtime copy holds `drm-harness-docs`); `mcp__drm-copilot__run_poshqc_test` in entry 0016; `mcp__drm-copilot__resolve_additive_index_conflicts` in entry 0017; `@danmoisan/drm-copilot-mcp@` in the residual Pester test while `.codex/config.toml` names `drm-harness-mcp@`; `drm-copilot` in the handoff fixture and the devcontainer file; the workflow file is still named `_drm-copilot-extension-tests.yml`.
- Overlap with this child: none of the listed test or data files is in the branch diff (`git diff --name-only` filtered for them returned no match).

Result: every one of the 302 nodes satisfies the coordinator rule (test file or data file owned by another rename surface, failure caused by a pre-rename token). No node fails the rule, and no coverage gap exists in files this child owns.

---

## 8. Gaps and Exceptions

### Identified Gaps

No blocking gap. The following are non-blocking pending-integration-CI notes for this child (`child_ci: integration_only`, epic fast mode; the child's gate is the committed local final-QC evidence):

- Pending integration CI (non-blocking): modified-workflow-needs-green-run for `.github/workflows/harness-dotnet.yml`, `harness-powershell.yml`, `harness-python.yml`, `harness-typescript.yml`, modified by the rename sweep, under the epic coordinator deferral recorded for #1254 that applies to every workflow change in this epic. Exit condition: a green run of each of the four workflows on the epic integration pull request into main; that pull request may not merge without them.
- Pending integration CI (non-blocking): the CI product-rename guard job for the push-down surface (spec AC 3, user-story AC 17). The reviewer's local guard run at `d1e42989a` passes. Exit condition: the guard job is green on the integration pull request.
- Pending integration CI (non-blocking): the full CI run on the epic integration pull request (spec AC 25, user-story AC 18). The local final QA loop passes. Exit condition: integration CI green after #1257 merges, with the 302 nodes listed in `evidence/other/pending-integration.2026-12-06T19-56.md` re-run and passing.
- Resolved since the prior review: evidence completeness. The Pester node ids are now committed in `evidence/other/pending-integration.2026-12-06T19-56.md` and verified above.

### Approved Exceptions

- Coordinator deferral of modified-workflow-needs-green-run to the integration pull request (#1254 deferral; executor decision D9).
- Cross-child pending-integration rule applied to the 302 nodes verified above.

### Removed/Skipped Tests

**None.** No test was removed; the pending-integration nodes were deselected in local gates only.

---

## 9. Summary of Changes

The branch renames the push-down surface to the drm-harness names through the rename tool and adds recognition and reporting of legacy-name destinations so that an old destination converts through push-down plus `push-down-integration`.

---

## 10. Compliance Verdict

### Overall Status: ✅ COMPLIANT

All local policy checks pass for TypeScript, Python, and PowerShell, with coverage at or above the governing thresholds and no regression. Every local test failure is a verified cross-child pending-integration node. The CI-dependent items are non-blocking pending-integration notes for this child and are discharged on the epic integration pull request, which still requires green CI before anything reaches main.

---

### Policy-by-Policy Summary

#### General Code Change Policy (Section 2)
- ✅ Before Making Changes: spec, plan, and decisions recorded
- ✅ Design Principles: derived legacy forms, single scanner
- ✅ Module & File Structure: largest file 573 lines
- ✅ Naming, Docs, Comments: TSDoc and rationale comments
- ✅ Toolchain Execution: two-pass loop, clean
- ✅ Summarize & Document: evidence complete

#### Language-Specific Code Change Policy (Section 3)

**For Python:**
- ✅ Tooling & Baseline: clean
- ✅ Python Design & Typing: sweep only
- ✅ Error Handling: no change

**For PowerShell:**
- ✅ Tooling & Baseline: clean
- ✅ PowerShell Design & Safety: function-local legacy name, case-sensitive
- ✅ Structure & Naming: unchanged structure
- ✅ Toolchain: clean

#### General Unit Test Policy (Section 1)
- ✅ Core Principles: met
- ✅ Coverage & Scenarios: thresholds met, no regression
- ✅ Test Structure: AAA, behavior names
- ✅ External Dependencies: in-memory seams
- ✅ Policy Audit: this document

#### Language-Specific Unit Test Policy (Section 4)

**For Python:**
- ✅ Framework & Scope: pytest
- ✅ Test Style & Structure: sweep only
- ✅ Naming & Readability: unchanged
- ✅ Toolchain: launcher pytest

**For PowerShell:**
- ✅ Framework & Scope: Pester 6
- ✅ Test Style & Structure: three focused `It` blocks
- ✅ Naming & Readability: behavior names
- ✅ Toolchain: launcher pester

---

### Metrics Summary

- ✅ 0 failing tests outside 302 verified pending-integration nodes
- ✅ TypeScript 97.73% lines / 95.25% branches; new modules 100% lines
- ✅ Python 98.03% lines / 95.52% branches
- ✅ PowerShell 96.92% lines; Set-CiRequiredChecks.ps1 98.39%
- ✅ All static checks passing
- ✅ No file at or above 700 logical lines

---

### Recommendation

**Ready to merge into the integration branch (review verdict PASS)**

No remediation is required. The item can be merged into `epic/drm-harness-rename-integration` under the epic's fast mode. The pending-integration-CI notes in section 8 are discharged by the CI run on the epic integration pull request, including a green run of the four modified harness workflows and the product-rename guard job; the four CI-dependent acceptance criteria stay unchecked until then.

---

## Appendix A: Test Inventory

New and changed test files on the branch (behavior lists in section 5):

- `extensions/drm-harness/test/lib/push-down/legacy-name-mapping.test.ts` (new)
- `extensions/drm-harness/test/lib/push-down-integration/integration-legacy-names.test.ts` (new)
- `extensions/drm-harness/test/lib/push-down-integration/integration-detect-legacy.test.ts` (new)
- `extensions/drm-harness/test/lib/push-down/push-down-ci-legacy-paths.test.ts` (new)
- `extensions/drm-harness/test/lib/push-down/push-down-legacy-conversion.test.ts` (new)
- `extensions/drm-harness/test/lib/push-down/claude-gitignore-merge.test.ts` (legacy block cases)
- `extensions/drm-harness/test/lib/push-down/push-down-apply.test.ts` (orphaned legacy record cases)
- `extensions/drm-harness/test/lib/push-down-integration/integration-items.test.ts` (new kinds)
- `extensions/drm-harness/test/lib/push-down-integration/integration-validate-artifacts.test.ts` (V4 forms)
- `extensions/drm-harness/test/lib/push-down/push-down-ci-contract.test.ts` (derived data-file token)
- `tests/scripts/ci/Set-CiRequiredChecks.Tests.ps1` (legacy, renamed, absent cases)
- Remaining changed test files: rename-sweep token changes only.

---

## Appendix B: Toolchain Commands Reference

```sh
# Base and diff
git merge-base HEAD origin/epic/drm-harness-rename-integration
git diff --stat 4a3e5c9bcb3875b4cb96c0a0120e7b8232d01cfa..HEAD

# Rename guard and sweep check (reviewer re-run at the reviewed head)
pwsh -NoProfile -File scripts/product-rename/Invoke-ProductRenameGuard.ps1
pwsh -NoProfile -File scripts/product-rename/Invoke-ProductRename.ps1 -Surface push-down -DryRun

# Surface ownership of pending-integration files (re-run at d1e42989a)
$data = Import-ProductRenameData -MappingBytes <rename-mapping.json bytes> -SurfaceBytes <rename-surfaces.json bytes>
Get-ProductRenameSurfaceMap -Config $data.Config -Path <listed test and data files>

# By-id addendum tally (re-review)
grep -c '^- pester |' evidence/other/pending-integration.2026-12-06T19-56.md

# Targeted reproduction of pending-integration nodes (no full suite)
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension test/lib/validate/orchestration-handoff-authority-service-binding.test.ts
env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest tests/scripts/dev_tools/test_host_environment_contracts.py
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <the six listed Pester files>

# Per-file PowerShell coverage of the changed script
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/ci/Set-CiRequiredChecks.Tests.ps1

# Evidence locations
env -u VIRTUAL_ENV poetry run python scripts/dev_tools/validate_evidence_locations.py --root .
```

Executor final-QC commands are recorded verbatim in `evidence/qa-gates/final-qc-*.2026-12-06T19-30.md`.

---

**Audit Completed By:** feature-review agent
**Audit Date:** 2026-12-06
**Policy Version:** Current (as of audit date)
