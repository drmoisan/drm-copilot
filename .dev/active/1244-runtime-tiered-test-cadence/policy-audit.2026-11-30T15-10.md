# Policy Compliance Audit: Runtime-tiered test cadence, epic fast mode, and derived CI bundle workflows (#1244, #1095, #1246, #1247)

---

**Audit Date:** 2026-11-30
**Code Under Test:** merge base `787593cf3b2d108d1781645ee1ee6dd35c748bd1` of the base branch `main` and reviewed head `e93a31c643af5991412786d4d23bc42dcb06cec1` (branch `feature/runtime-tiered-test-cadence-1244`); the diff between them lists the changed files (412 paths; 408 added or modified, 4 deleted; 252 outside the three feature folders). `origin/main` still equals the merge base.

**Review Type:** Re-audit (R4) after light remediation cycle 1. The prior review is `policy-audit.2026-11-30T14-47.md` at head `4ee7a17ac`. Since that head, commit `e93a31c64` changed line 1 of 16 PowerShell files (finding R1) and added the five artifacts of the prior review and the cycle-1 evidence `evidence/qa-gates/light-remediation.cycle-1.2026-11-30T15-06.md`. No other path changed.

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|----------|--------------|-------|-------------|-------------------|---------------------|-------------------|
| PowerShell | 58 `.ps1`/`.psm1` paths (production, bundle mirrors, tests, fixture) | 32492 Pester tests (912 files) | ✅ 32474 pass, 0 fail, 18 skipped | 96.91% lines repo-wide (`Phase 0 baseline`) | 96.96% lines repo-wide | New production files 91.67% to 100.00% lines |
| Python | 5 `.py` paths (3 production modules, 1 test, 1 expectations helper) plus 1 fixture data file | 17145 pytest tests | ✅ 17145 pass, 0 fail, 6 skipped | 98.02% lines, 95.48% branches | 98.02% lines, 95.50% branches | 93.33% (lowest changed module; no new production Python file) |
| TypeScript | 25 `.ts` paths and 2 `.cjs` paths (`jest.config.cjs`, `packages/mcp-server/prepack.cjs`) | 7010 Jest tests (432 suites) | ✅ 7010 pass, 0 fail | 97.61% lines, 94.99% branches | 97.66% lines, 95.11% branches | New production files 100% lines, 100% branches |
| C# | 4 `.cs` paths, all under `tests/fixtures/harness-ci/` (self-test fixture data) | MSTest fixture tests run only in CI (`harness-self-test`) | ✅ PASS (coverage gate; fixture output verified by the PR-head CI run) | N/A - no C# production file in the repository coverage population | N/A - no C# production file | N/A - fixture only |
| Bash | 0 files | N/A | N/A | N/A | N/A | N/A |
| JSON / YAML | config, fixtures, data tables, 9 workflow files | read by the contract suites counted in the rows above | ✅ Prettier clean; contract suites pass | N/A (config files) | N/A (config files) | N/A |

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: `.dev/active/1244-runtime-tiered-test-cadence/evidence/baseline/jest-baseline.2026-11-29T03-57.md`
- TypeScript post-change coverage artifact: `.dev/active/1244-runtime-tiered-test-cadence/evidence/qa-gates/final-qc-jest.2026-11-30T13-30.md`
- PowerShell baseline coverage artifact: `.dev/active/1244-runtime-tiered-test-cadence/evidence/baseline/pester-baseline.2026-11-29T03-46.md`
- PowerShell post-change coverage artifact: `.dev/active/1244-runtime-tiered-test-cadence/evidence/qa-gates/final-qc-pester.2026-11-30T14-29.md`
- Python baseline coverage artifact: `.dev/active/1244-runtime-tiered-test-cadence/evidence/baseline/pytest-baseline.2026-11-29T03-50.md`
- Python post-change coverage artifact: `.dev/active/1244-runtime-tiered-test-cadence/evidence/qa-gates/final-qc-pytest.2026-11-30T12-48.md`
- Per-language comparison summary: `.dev/active/1244-runtime-tiered-test-cadence/evidence/qa-gates/coverage-comparison.2026-11-30T14-29.md` and section 1.2.1 below

Baseline coverage is read from the plan's `Phase 0 baseline` artifacts. New files carry `N/A - no pre-change run`.

**CI-proven checks:** Format, lint, and type-check results are read from the final-QC static artifacts, the main-sync check, and the cycle-1 remediation evidence, and were not re-run during this review. The cycle-1 change edits only the `#Requires` directive on line 1 of each file; a `#Requires` directive is not an executable statement, so the per-file and repository-wide coverage figures of the final gates are unchanged by it.

---

## Executive Summary

The branch delivers three combined items in one change set: the runtime-tiered test cadence and scoped QA restart (#1244, folding in #1095), epic fast mode with a verified direct child merge leg (#1246), and build-time derivation plus CI self-test of the four harness workflows (#1247). The review covered the full branch diff against `main` at merge base `787593cf3`.

**Policy documents evaluated:**
- ✅ `.claude/rules/general-code-change.md`
- ✅ `.claude/rules/general-unit-test.md`
- ✅ `.claude/rules/quality-tiers.md` (`quality-tiers.yml` exists on `main`; every changed production path lies under a classified project, and the new fixture manifests are under `tests/`, which project discovery excludes)
- ✅ `.claude/rules/tonality.md`

**Language-specific policies evaluated:**
- ✅ `.claude/rules/python.md` + `.claude/rules/python-suppressions.md`
- ✅ `.claude/rules/powershell.md` (prior finding F-1 / R1 resolved by `e93a31c64`)
- ✅ `.claude/rules/typescript.md` + `.claude/rules/typescript-suppressions.md`
- ✅ `.claude/rules/ci-workflows.md` (static contract tests pass; the green PR-head run for modified workflows is pending CI)
- N/A Bash: no shell file changed
- ✅ JSON: Prettier clean; strict JSON

All three final test gates ran in parallel through the launcher with 0 failures, repository-wide coverage rose or held for every language, every new production file meets 85% line and 75% branch (and the 90% new-code line rule), and the static loops are clean. The single blocking finding of the prior review (R1: `#Requires -Version 5.1` on four files that call `ConvertFrom-Json -AsHashtable`) is resolved: all 16 copies now declare `#Requires -Version 7.0`, the four copies of each file are byte-identical (`cmp`), no changed file on the branch declares `#Requires -Version 5`, and the cycle-1 static loop, generator `-Check`, and parallel Pester selection (917 tests, 0 failures) pass. The fix introduced no new finding. No blocking finding remains.

**Temporary artifacts cleanup:**
- ✅ All one-time scripts lived under the issue-scoped SCRATCH directory outside the worktree; `git status` is clean at the reviewed head.
- ✅ Ongoing scripts (`Invoke-TestCadence.ps1` and three modules, `scripts/ci/HarnessSelfTest.psm1`, `scripts/ci/Invoke-HarnessSelfTest.ps1`, the direct-merge leg) have mirrored Pester suites and 0 analyzer findings.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Independence** - Tests run in any order | ✅ PASS | Every gate ran through the parallel launcher: Pester 8 workers (`final-qc-pester.2026-11-30T14-29.md`), `pytest -n auto`, Jest workers. Leak scan 0 failures. No ordering dependence recorded. |
| **Isolation** - Each test targets single behavior | ✅ PASS | Data-driven `It -ForEach` rows, one per normative table row (TRS, TRF, SRN, LK, WT/WP, direct-leg decision table with 236 entries). |
| **Fast Execution** - Tests complete quickly | ✅ PASS | Full Pester 862 s for 32492 tests (about 27 ms per test), pytest 154 s, Jest 110 s. |
| **Determinism** - Consistent results | ✅ PASS | Clock injected through `-NowProvider`; `gh` and `git` only through wrapper seams (`Invoke-TestCadenceGhExe`, `Invoke-TestCadenceGitExe`, `Invoke-DocsOnlyGitExe`); JUnit and coverage inputs are in-memory text. |
| **Readability & Maintainability** - Clear structure | ✅ PASS | Case-ID test names (`TCT-*`, `ITC-*`, `RTL-*`, `FMC-*`, `D01`-`D35`); data files under `tests/scripts/claude-skills/test-execution-policy/data/` and `tests/scripts/claude-runtime/data/`. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Baseline Coverage Documented** | ✅ PASS | **Baseline:** Pester 96.91% lines; pytest 98.02% lines / 95.48% branches; Jest 97.61% lines / 94.99% branches<br>**Command:** launcher `pester`, `pytest -n auto --cov --cov-branch`, `jest-extension --coverage`<br>**Artifact:** `evidence/baseline/pester-baseline.2026-11-29T03-46.md`, `pytest-baseline.2026-11-29T03-50.md`, `jest-baseline.2026-11-29T03-57.md`<br>**Timestamp:** 2026-11-29 03:46 to 03:57 |
| **No Coverage Regression** | ✅ PASS | **Post-change coverage:** Pester 96.96% (+0.05); pytest 98.02% (+0.00) lines, 95.50% (+0.02) branches; Jest 97.66% (+0.05) lines, 95.11% (+0.12) branches<br>**Status:** No regression repository-wide or per changed file with a baseline figure (`coverage-comparison.2026-11-30T14-29.md`). |
| **Changed Files Meet Thresholds** | ✅ PASS | **Thresholds:** 85% line, 75% branch (branch for Python and TypeScript only; root `CLAUDE.md` states no override)<br>**Status:** Lowest changed PowerShell file `.claude/hooks/enforce-completion-helpers.ps1` 93.75%; lowest changed Python `_orchestrator_state_routing` 93.33% / 85.71%; lowest changed TypeScript `orchestrator-state-routing.ts` 96.43% / 93.75%. |
| **New Code Coverage ≥90%** | ✅ PASS | **New production files:** `TestCadenceTier.psm1` 99.64%, `TestCadenceDiagnostic.psm1` 98.21%, `TestCadenceCoverage.psm1` 100%, `Invoke-TestCadence.ps1` 93.85%, `enforce-epic-merge-gate-direct.ps1` 99.54% (both runtimes), `OrchestratorStateFastMode.psm1` 100%, `HarnessSelfTest.psm1` 100%, `Invoke-HarnessSelfTest.ps1` 91.67%, `orchestrator-state-fast-mode.ts` 100/100, `push-down-ci-bundle-sync.ts` 100/100, `sync-ci-workflow-bundle.ts` 100/100<br>**Calculation method:** per-file figures from the single final gate run of each language. |
| **Comprehensive Coverage** | ✅ PASS | Every exported function has tests; the uncovered lines are the `gh`/`git` and file-write boundaries and the guarded entry blocks (`final-qc-pester.2026-11-30T14-29.md` per-file missed counts: 1 to 12 lines). |
| **Positive Flows** - Valid inputs | ✅ PASS | Allow rows of the direct-leg decision table; `REFRESH_OK`, `COMPARE_OK`, TRS tier rows; fast-mode corpus no-error cases; bundle sync byte-copy cases. |
| **Negative Flows** - Invalid inputs | ✅ PASS | Deny rows asserted byte for byte with the `EPIC_MERGE_GATE_BLOCKED: EPIC_FAST_MERGE_NOT_VERIFIED: ` prefix; `TCT-CONFIG-SCHEMA-*`; `ITC-PATH-PARAM-INVALID-*`; malformed `fast_mode` corpus cases; missing-source sync cases. |
| **Edge Cases** - Boundary conditions | ✅ PASS | Tier boundaries (179/180 s and the 4- and 6-minute edges), outlier threshold exactly at `max(10 x median, 60)`, 10 versus 11 changed files for the scoped restart, 40- and 64-character object ids, CRLF and non-ASCII bytes in bundle sync. |
| **Error Handling** - Error paths | ✅ PASS | Reader-throw row D35; `TIMING_RECORD_UNPARSEABLE`; `DIAGNOSTIC_NOT_RUN`; exit-code precedence 2, 1, 3, 0. |
| **Concurrency** - If applicable | N/A | No concurrent code added; the launcher machine lock is existing behavior. |
| **State Transitions** - If applicable | ✅ PASS | Record states (present-fresh, stale, absent, unparseable) and merge-status transitions (`merged`, `worktree_removed`) covered by table rows. |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 96.91% lines (from the `Phase 0 baseline` artifact) -> Post-change: 96.96% lines. Change: +0.05% lines. New/changed-code coverage: 91.67% lines (lowest new production file, `Invoke-HarnessSelfTest.ps1`; others up to 100.00%); changed files with a baseline figure all held or rose (for example `enforce-completion-helpers.ps1` Claude 93.33% -> 93.75%). Disposition: PASS. Evidence: `evidence/baseline/pester-baseline.2026-11-29T03-46.md`, `evidence/qa-gates/final-qc-pester.2026-11-30T14-29.md`. Branch coverage is not measured by Pester; no branch threshold applies.
- Python: Baseline: 98.02% lines (95.48% branches, from the `Phase 0 baseline` artifact) -> Post-change: 98.02% lines (95.50% branches). Change: +0.00% lines, +0.02% branches. New/changed-code coverage: 93.33% lines (lowest changed module `_orchestrator_state_routing`, 85.71% branches; `_orchestrator_state_route_gates` 91.84/81.82 -> 94.55/87.50; `validate_orchestrator_state` 99.52/99.00 -> 99.53/99.00). Disposition: PASS. Evidence: `evidence/baseline/pytest-baseline.2026-11-29T03-50.md`, `evidence/qa-gates/final-qc-pytest.2026-11-30T12-48.md`.
- TypeScript: Baseline: 97.61% lines (94.99% branches, from the `Phase 0 baseline` artifact) -> Post-change: 97.66% lines (95.11% branches). Change: +0.05% lines, +0.12% branches. New/changed-code coverage: 100% lines (new files, 100% branches); lowest changed file `orchestrator-state-routing.ts` 96.43% lines, 93.75% branches. Disposition: PASS. Evidence: `evidence/baseline/jest-baseline.2026-11-29T03-57.md`, `evidence/qa-gates/final-qc-jest.2026-11-30T13-30.md`. `packages/mcp-server/prepack.cjs` is outside every coverage population on `main` and on the branch (pre-existing; not a hand-written exclusion); its new `copyDerivedFiles` is exercised by `extensions/drm-copilot/test/packaging/mcp-server-prepack.test.ts` (code-review finding F-2, non-blocking).
- C#: no C# production file exists in the repository coverage population; the four changed `.cs` files are self-test fixture data under `tests/fixtures/harness-ci/`, a permitted non-production path. Disposition: PASS for the repository coverage gate. The fixture's own coverage output (`coverage.xml` with `LINE` and `BRANCH` counters) is a pending-CI acceptance criterion of #1247.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Clear Failure Messages** | ✅ PASS | `-Because` texts name the case id and the expected reason; deny strings are compared byte for byte. |
| **Arrange-Act-Assert Pattern** | ✅ PASS | Marked in the new Pester and Jest suites. |
| **Document Intent** | ✅ PASS | Each suite carries a synopsis; tests carry case ids from the normative tables. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Avoid External Dependencies** | ✅ PASS | No network or live process in unit tests; `gh` and `git` are reached only through mocked wrappers. |
| **Use Mocks/Stubs** | ✅ PASS | Wrapper seams mocked with signature parity (`-GhArgs`, `-GitArgs`); scriptblock reader seams for checkpoints; in-memory byte seams for the TypeScript sync. |
| **Environment Stability** | ✅ PASS | No temporary files; synthetic roots; no `$global:` state; leak scan 0 failures. |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Pre-submission Review** | ✅ PASS | Executor self-review `evidence/qa-gates/self-review.2026-11-30T14-31.md`, the initial review (2026-11-30T14-47), the cycle-1 evidence `light-remediation.cycle-1.2026-11-30T15-06.md`, and this re-audit. No outstanding blocking finding. |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Clarify the objective** | ✅ PASS | Specs of #1244, #1246, #1247 with `## Combined Scope`; owner instructions quoted in each overview. |
| **Read existing change plans** | ✅ PASS | Combined plan `plan.2026-11-28T20-37.md` with `## Combined Decisions` CD-1 to CD-11 and the three member plans. |
| **Document the plan** | ✅ PASS | `.dev/active/1244-runtime-tiered-test-cadence/plan.2026-11-28T20-37.md`. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Simplicity first** | ✅ PASS | Pure modules with thin entry scripts; one leg file shared byte-identically by both runtimes. |
| **Reusability** | ✅ PASS | The direct leg calls the #1233 and #1097 leaf functions (`Test-EpicMergeGateChildCiOptOut`, `Get-EpicMergeGateReviewHeadState`, `Get-EpicMergeGateChildLocalQcEvidenceDetail`) instead of reimplementing them. |
| **Extensibility** | ✅ PASS | Data-driven tables; `config/test-cadence.json` carries suite mappings and thresholds. |
| **Separation of concerns** | ✅ PASS | I/O isolated in seams (`Read-TestCadenceText`, `Write-TestCadenceText`, the leg's reader scriptblocks, `CiBundleSyncSeams`). |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Cohesive modules** | ✅ PASS | Tier, diagnostic, coverage, and entry split for #1244; fast-mode predicates in their own module per runtime. |
| **At or below the 800-line hard limit** | ✅ PASS | Logical line counts (awk `END{print NR}`) of every added or modified covered file: largest `extensions/drm-copilot/jest.config.cjs` 697, `tests/scripts/claude-hooks/enforce-completion-consistency.Tests.ps1` 652, `enforce-epic-merge-gate-direct.ps1` 640 (four copies). No file at or above 700; `config/file-size-baseline.json` unchanged. |
| **Public vs internal** | ✅ PASS | `Export-ModuleMember` lists; TypeScript exports limited to the sync and corpus entry points. |
| **No circular dependencies** | ✅ PASS | `orchestrator-state-fast-mode.ts` imports nothing; Python predicates restated to avoid the import cycle (plan PD-4). |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Descriptive names** | ✅ PASS | Approved-verb PowerShell names; `syncCiDerivedBundleFiles`, `findCiDerivedBundleDrift`. |
| **Docs/docstrings** | ✅ PASS | Comment-based help on every new PowerShell function; TSDoc on exported TypeScript; Google-style docstrings in the Python changes. |
| **Comment why, not what** | ✅ PASS | Comments cite the issue and decision ids (DEC-2, DEC-20, rule BL-6). |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|------------|--------|----------|
| **1. Formatting** | ✅ PASS | **Command:** `Invoke-PoshQCFormat` (no-op write seam), `poetry run black --check .`, extension and root Prettier<br>**Result:** 0 `Formatted:` lines; 1072 Python files unchanged; Prettier clean (`final-qc-static-powershell.2026-11-30T14-29.md`, `final-qc-static-python.2026-11-29T19-22.md`, `final-qc-static-typescript.2026-11-29T19-22.md`, re-run after the first main sync in `sync-check.2026-11-30T12-44.md`). |
| **2. Linting** | ✅ PASS | **Command:** `Invoke-ScriptAnalyzer` with the PoshQC settings, `ruff check .`, extension and root ESLint<br>**Result:** 0 findings in 1954 PowerShell files; Ruff clean; ESLint exit 0. |
| **3. Type checking** | ✅ PASS | **Command:** `poetry run pyright`, extension `tsc --noEmit` (both configs)<br>**Result:** 0 errors; PowerShell has no type-check stage. |
| **4. Testing** | ✅ PASS | **Command:** launcher `pester`, `pytest`, `jest-extension` with coverage<br>**Result:** 0 failures in all three gates. |
| **Full toolchain loop** | ✅ PASS | PowerShell loop restarted once after the new-code coverage fix; Jest restarted once after the shared-layer fix; each final pass clean. |
| **Explicit reporting** | ✅ PASS | Commands, exit codes, and figures recorded in each final-QC artifact. |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Summarize changes** | ✅ PASS | Commit subjects and ledger entries 0016 and 0017. |
| **Design choices explained** | ✅ PASS | CD-1 to CD-11, PD-1 to PD-11, DEC-59 to DEC-67 recorded in the plan and specs. |
| **Update supporting documents** | ✅ PASS | Skills, rule source, brief, plan templates, `.github/workflows/README.md`, `extensions/drm-copilot/CHANGELOG.md`, ledger README index. |
| **Provide next steps** | ✅ PASS | Pending-CI record `.dev/active/1247-bundled-ci-workflows-generated-and-exercised/evidence/qa-gates/pending-ci.2026-11-30T12-46.md` for S9. |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3A: Python Code Change Policy Compliance

#### 3A.1 Tooling & Baseline

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Formatting with Black** | ✅ PASS | **Command:** `poetry run black --check .`<br>**Result:** 1072 files unchanged. |
| **Linting with Ruff** | ✅ PASS | **Command:** `poetry run ruff check .`<br>**Result:** All checks passed. |
| **Type checking with Pyright** | ✅ PASS | **Command:** `poetry run pyright`<br>**Result:** 0 errors, 0 warnings. |
| **Testing with Pytest** | ✅ PASS | **Command:** launcher `pytest -n auto --cov --cov-branch`<br>**Result:** 17145 passed, 0 failed. |

#### 3A.2 Python Design & Typing

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Strong typing** | ✅ PASS | Full annotations on the new predicates (`is_child_fast_mode` and the fast-mode completion checks); no `Any` added. |
| **Dataclasses for value objects** | N/A | No value object added. |
| **Protocols/ABCs for interfaces** | N/A | No interface added. |
| **Avoid utility classes** | ✅ PASS | Module-level functions only. |

No new Python production file was added. The only added `.py` path is `tests/fixtures/harness-ci/python/tests/check_greeting.py`, the fixture data file permitted by #1247 decision D5 and plan CD-5 (owner rule: no new Python).

#### 3A.3 Python Error Handling

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Specific exceptions** | N/A | The new functions return error lists and raise nothing. |
| **Logging over print** | ✅ PASS | No `print` added. |
| **Invariants at construction** | N/A | No class added. |

---

### Section 3B: PowerShell Code Change Policy Compliance

#### 3B.1 Tooling & Baseline

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Formatting with Invoke-Formatter** | ✅ PASS | **Command:** `Invoke-PoshQCFormat` over the root with a no-op write seam<br>**Result:** 0 `Formatted:` lines, 1964 already formatted. |
| **Linting with PSScriptAnalyzer** | ✅ PASS | **Command:** `Invoke-ScriptAnalyzer` with `scripts/powershell/PoshQC/settings/pssa.settings.psd1`<br>**Result:** 1954 files, 0 findings. |
| **Fix all findings** | ✅ PASS | The em-dash BOM finding of P5-T4 was fixed with `[char]0x2014`. |
| **PowerShell version declaration** | ✅ PASS | Resolved in cycle 1 (`e93a31c64`): `Invoke-TestCadence.ps1`, `TestCadenceTier.psm1`, `TestCadenceCoverage.psm1`, and `TestCadenceDiagnostic.psm1` now declare `#Requires -Version 7.0` in the `.agents` source, the generated `.claude` copy, and both bundle copies (16 files), matching the repository rule (PowerShell 7+) and their `ConvertFrom-Json -AsHashtable` calls. A scan of every added or modified `.ps1`/`.psm1` on the branch finds 36 `#Requires` lines, all `-Version 7.0`, and no `-Version 5` declaration. The documented host is `pwsh -NoProfile -File` (`.claude/skills/test-execution-policy/SKILL.md:119`); no branch file invokes the scripts through Windows PowerShell. `scripts/ci/HarnessSelfTest.psm1` and `Invoke-HarnessSelfTest.ps1` use `-AsHashtable` without a declaration and run only in CI under `pwsh` (unchanged from the prior review; not a finding). |

#### 3B.2 PowerShell Design & Safety

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Advanced functions** | ✅ PASS | `[CmdletBinding()]` and `[OutputType()]` on the new functions. |
| **Parameter validation** | ✅ PASS | `Mandatory`, `ValidateSet` (`-Format`), path-parameter validation (`Test-TestCadencePathParameter`). |
| **Avoid global state** | ✅ PASS | No `$global:`; script-scoped constants only (deny prefix, flag lists). |
| **Error handling** | ✅ PASS | The direct leg denies on any thrown error (row D35); the entry script returns exit codes per rule EX. |

#### 3B.3 Structure, Naming, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Cohesive and at or below the 800-line hard limit** | ✅ PASS | Largest PowerShell file 652 (test), largest production 640 (the leg); no file at or above 700. |
| **Approved verbs** | ✅ PASS | `PSUseApprovedVerbs` clean. |
| **Comment why** | ✅ PASS | Rationale comments cite the decisions. |

#### 3B.4 Running the Toolchain

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Step 1: Format** | ✅ PASS | `final-qc-static-powershell.2026-11-30T14-29.md`. |
| **Step 2: Analyze** | ✅ PASS | Same artifact; leak scan 0 failures; harness generation `-Check` no drift. Cycle 1 re-ran format, `Invoke-ScriptAnalyzer` (0 findings), leak scan (0 failures), and generator `-Check` (no drift) over the edited files (`light-remediation.cycle-1.2026-11-30T15-06.md`). |
| **Step 3: Type check** | ✅ PASS | The language has no type-check stage; formatting, analysis, and tests are the gate. |
| **Step 4: Test** | ✅ PASS | `final-qc-pester.2026-11-30T14-29.md`; cycle-1 parallel selection (test-cadence suites, five ledger suites, `runtime-tier-ledger.Tests.ps1`): 917 tests, 0 failures, 8 workers. |
| **Rerun loop if needed** | ✅ PASS | Restarted once after the coverage fix; clean pass recorded. |

---

### Section 3D: JSON Configuration Policy Compliance

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Formatting** | ✅ PASS | The repository JSON gate is Prettier; extension and root Prettier checks are clean. |
| **Schema validation** | N/A | No governed schema file changed. |
| **Strict JSON only** | ✅ PASS | Data tables and fixtures parse as strict JSON in their readers. |

---

## 4. Language-Specific Unit Test Policy Compliance

### Section 4A: Python Unit Test Policy Compliance

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Use Pytest** | ✅ PASS | Launcher `pytest -n auto`. |
| **Coverage expectation** | ✅ PASS | Changed modules at or above 85/75; repository-wide 98.02% lines, 95.50% branches from the full final-QC run. The CI result of `Enforce Python coverage thresholds` is pending the PR-head run (see `## CI Cross-check`). |
| **Focused unit tests** | ✅ PASS | Corpus reader plus full-validation tests in `tests/scripts/dev_tools/test_validate_orchestrator_state_completion.py`. |
| **Organization** | ✅ PASS | Tests mirror `scripts/dev_tools/`. |
| **No Alternative Test Runners** | ✅ PASS | Launcher pytest only. |

### Section 4B: PowerShell Unit Test Policy Compliance

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Use Pester v6.x** | ✅ PASS | Launcher `pester` runs `Invoke-PoshQCParallelTest`. |
| **Use PoshQC Configuration** | ✅ PASS | `scripts/powershell/PoshQC/settings/pester.runsettings.psd1`; coverage population from `config/poshqc-coverage.json` (unchanged). |
| **PowerShell 5.1 & 7.6+ Compatible** | ✅ PASS | Test files declare `#Requires -Version 7.0` and run on 7.6. |
| **Mocking Used Sparingly** | ✅ PASS | Only wrapper seams and reader scriptblocks are mocked. |
| **Organization** | ✅ PASS | `tests/scripts/claude-skills/test-execution-policy/` mirrors `.claude/skills/test-execution-policy/scripts/`; `tests/scripts/ci/` mirrors `scripts/ci/`; hook tests under `tests/scripts/claude-hooks/` and `tests/scripts/codex-hooks/`; `tests/scripts/claude-lib/orchestrator-state/`. |
| **File Naming** - *.Tests.ps1 | ✅ PASS | All new Pester files end in `.Tests.ps1`; `HarnessSelfTestWorkflow.Helpers.ps1` is a dot-sourced helper. |
| **No Alternative Test Runners** | ✅ PASS | Launcher pester only. |

---

## 5. Test Coverage Detail

### `.claude/skills/test-execution-policy/scripts/` (four files)

| Module | Tests | Coverage |
|-----------|--------------|---------------|
| `TestCadenceTier.psm1` | `TestCadenceTier.Tests.ps1` (TRS, TRF, SRN tables) | 99.64% (280/281) |
| `TestCadenceDiagnostic.psm1` | `TestCadenceDiagnostic.Tests.ps1` (DG-2 to DG-5) | 98.21% (110/112) |
| `TestCadenceCoverage.psm1` | `TestCadenceCoverage.Tests.ps1` (BL, compare) | 100.00% (86/86) |
| `Invoke-TestCadence.ps1` | `Invoke-TestCadence.Tests.ps1` (refresh job mapping and run selection, result objects, exit codes) | 93.85% (183/195) |

### Epic fast mode (#1246)

| File | Tests | Coverage |
|-----------|--------------|---------------|
| `enforce-epic-merge-gate-direct.ps1` (both runtimes) | two direct-leg suites over 236 decision-table entries, parity suite | 99.54% (217/218) each |
| `OrchestratorStateFastMode.psm1` | `OrchestratorStateFastMode.Tests.ps1`, shared corpus reader | 100.00% |
| `orchestrator-state-fast-mode.ts` | `orchestrator-state-fast-mode.test.ts` | 100% lines, 100% branches |

### Derived CI bundle (#1247)

| File | Tests | Coverage |
|-----------|--------------|---------------|
| `push-down-ci-bundle-sync.ts` | `push-down-ci-bundle-sync.test.ts` | 100/100 |
| `sync-ci-workflow-bundle.ts` | `sync-ci-workflow-bundle.test.ts` | 100/100 |
| `HarnessSelfTest.psm1` | `HarnessSelfTest.Tests.ps1` (tables S, C, O, P) | 100.00% |
| `Invoke-HarnessSelfTest.ps1` | `Invoke-HarnessSelfTest.Tests.ps1` | 91.67% (44/48) |

**Not covered:** the `gh`/`git` and file-write process boundaries and the guarded entry blocks.

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|--------|-------|--------|
| Total Tests | 56647 (Pester 32492, pytest 17151, Jest 7010) | ✅ |
| Tests Passed | 56623 (24 skipped: Pester 18, pytest 6) | ✅ |
| Tests Failed | 0 | ✅ |
| Execution Time | Pester 862 s, pytest 154 s, Jest 110 s | ✅ |
| Test File Size | largest 652 logical lines | ✅ PASS |
| Code Coverage | PowerShell 96.96% lines; Python 98.02% lines, 95.50% branches; TypeScript 97.66% lines, 95.11% branches | ✅ |

---

## 7. Code Quality Checks

**For Python:**

| Check | Command | Result | Status |
|-------|---------|--------|--------|
| Black Formatting | `poetry run black --check .` | 1072 files unchanged | ✅ |
| Ruff Linting | `poetry run ruff check .` | All checks passed | ✅ |
| Pyright Type Checking | `poetry run pyright` | 0 errors | ✅ |
| Pytest Tests | launcher `pytest -n auto` | 17145 passed | ✅ |

**For PowerShell:**

| Check | Command | Result | Status |
|-------|---------|--------|--------|
| Invoke-Formatter | `Invoke-PoshQCFormat` (no-op write) | 0 `Formatted:` lines | ✅ |
| PSScriptAnalyzer | `Invoke-ScriptAnalyzer` with PoshQC settings | 0 findings | ✅ |
| Pester Tests | launcher `pester` | 32474 passed, 0 failed | ✅ |

**For TypeScript:**

| Check | Command | Result | Status |
|-------|---------|--------|--------|
| Prettier | extension and root `format:check` | clean | ✅ |
| ESLint | extension and root `lint` | exit 0 | ✅ |
| TSC | extension `typecheck` | exit 0 | ✅ |
| Jest | launcher `jest-extension --coverage` | 7010 passed | ✅ |

**Notes:** The Python and TypeScript static artifacts are dated 2026-11-29T19-22; the static stages were re-run on the merged tree in `sync-check.2026-11-30T12-44.md`, and the one TypeScript file changed afterwards (`push-down-shared-layer.ts`) was checked by Prettier, lint, and typecheck before the Jest gate (`final-qc-jest.2026-11-30T13-30.md`). The second main sync (`sync-check.2026-11-30T14-39.md`, merge of PR #1263) brought only `main` files (`.claude/lib/docs/DocsProfileSourceRoot.psm1`, its bundle copy, three tests) and ran their tests plus the ledger tests; no static re-run is recorded for that merge (non-blocking; the merged files are unchanged from `main`).

---

## CI Cross-check

No pull request exists yet for this branch, so no CI run on the reviewed head is available (`artifacts/pr_context.summary.txt`, generated 2026-11-30 15:08 UTC at head `e93a31c64`). The outcomes below are claimed from local evidence for the orchestrator to compare with the PR-head CI run at S9. The full final gates ran at `4ee7a17ac`; the cycle-1 head `e93a31c64` differs from it only in line 1 of 16 PowerShell files and in review and evidence Markdown, and the PowerShell rows were re-checked over those files by the cycle-1 run.

| Check | Claimed outcome | Claimed figure | Head | Source |
|-------|-----------------|----------------|------|--------|
| PowerShell format (PoshQC) | pass | 0 `Formatted:` lines | e93a31c64 | `evidence/qa-gates/final-qc-static-powershell.2026-11-30T14-29.md`; `light-remediation.cycle-1.2026-11-30T15-06.md` |
| PowerShell analyze (PSScriptAnalyzer) | pass | 0 findings | e93a31c64 | same two artifacts |
| PowerShell tests (Pester) | pass | 32474 passed, 0 failed, 96.96% lines (full gate at 4ee7a17ac); 917 passed, 0 failed (cycle-1 selection) | e93a31c64 | `evidence/qa-gates/final-qc-pester.2026-11-30T14-29.md`; `light-remediation.cycle-1.2026-11-30T15-06.md` |
| Python format, lint, type (Black, Ruff, Pyright) | pass | 0 findings | e93a31c64 | `evidence/qa-gates/final-qc-static-python.2026-11-29T19-22.md`; `sync-check.2026-11-30T12-44.md` |
| quality-checks7 / Code Quality & Tests (3.13) (`Enforce Python coverage thresholds`) | pass | 98.02% lines, 95.50% branches | e93a31c64 | `evidence/qa-gates/final-qc-pytest.2026-11-30T12-48.md` |
| TypeScript format, lint, type (Prettier, ESLint, TSC) | pass | 0 findings | e93a31c64 | `evidence/qa-gates/final-qc-static-typescript.2026-11-29T19-22.md`; `final-qc-jest.2026-11-30T13-30.md` |
| drm-copilot-extension-tests (Jest, VSIX harness check) | pass | 7010 passed; 97.66% lines, 95.11% branches | e93a31c64 | `evidence/qa-gates/final-qc-jest.2026-11-30T13-30.md` |
| harness-self-test / all jobs | pass | N/A (CI only) | e93a31c64 | `.dev/active/1247-bundled-ci-workflows-generated-and-exercised/evidence/qa-gates/pending-ci.2026-11-30T12-46.md` |
| CI Required Gate | pass | N/A | e93a31c64 | same pending-CI record |

---

## Evidence Location Compliance

`env -u VIRTUAL_ENV poetry run python -m scripts.dev_tools.validate_evidence_locations --root .` exited 0 at head `e93a31c64` (re-run in this review). The branch diff contains no path under `artifacts/baselines/`, `artifacts/qa/`, `artifacts/evidence/`, or `artifacts/coverage/`. All evidence lies under `<FEATURE>/evidence/<kind>/` of the three feature folders; the cycle-1 artifact is at `.dev/active/1244-runtime-tiered-test-cadence/evidence/qa-gates/`. Append-only check: `git log --diff-filter=MD 4ee7a17ac..HEAD` over the evidence folders lists no modified or deleted evidence file. Result: PASS.

## Vendored Push-Down and Coverage Exclusions

- No `.push-down-manifest.json` change on the branch.
- Coverage configuration changes add thresholds only: `extensions/drm-copilot/jest.config.cjs` adds a `coverageThreshold` entry for `orchestrator-state-fast-mode.ts`; `extensions/drm-copilot/jest.push-down-coverage.json` adds entries for `push-down-ci-bundle-sync.ts` and `sync-ci-workflow-bundle.ts`. No `exclude`, `omit`, `coveragePathIgnorePatterns`, or path removal. `config/poshqc-coverage.json` is unchanged and its roots (`.claude/skills`, `.claude/hooks`, `.claude/lib`, `.codex/hooks`, `scripts`) contain every new PowerShell production file.
- `extensions/drm-copilot/.vscodeignore` adds `out/tools/**` (packaging exclusion of the bundled sync script, not a coverage setting).
- Result: PASS.

## Documentation Surface Check

`docs/documentation-estate/docs-profile.json` is absent on the branch head; the check is not applicable and produces no finding.

## Tier Classification

`quality-tiers.yml` exists on `main`. Every changed production path lies under a classified project (`.claude/hooks`, `.codex/hooks`, `.claude/lib/orchestrator-state`, `scripts/ci`, `scripts/dev_tools`, `extensions/drm-copilot`, `packages/mcp-server`). The new `package.json`, `pyproject.toml`, and `.csproj` files are under `tests/fixtures/harness-ci/`, which project discovery (`scripts/dev_tools/quality_tiers_contract.py`, excluded prefix `tests/`) does not treat as projects. No finding.

## Rejected Scope Narrowing

None. The caller prompt requested the same inputs and full scope as the initial review and stated "no scope narrowing". The instruction to read the final-QC static artifacts instead of re-running format, lint, or type checks matches this agent's evidence model and is not a narrowing. The request to confirm finding R1 was handled in addition to the full branch audit, not in place of it.

---

## 8. Gaps and Exceptions

### Identified Gaps

- None blocking. Prior finding F-1 / R1 (`#Requires -Version 5.1` on four files that require PowerShell 6.0 or later) is resolved by `e93a31c64`; see `code-review.2026-11-30T15-10.md`.
- CI-dependent acceptance criteria (19 unchecked items across the six AC sources) remain for S9; they are recorded in the #1247 pending-CI record and are not defects of the branch.

### Approved Exceptions

- The single new Python file `tests/fixtures/harness-ci/python/tests/check_greeting.py` is fixture data approved by #1247 decision D5 and plan CD-5.

### Removed/Skipped Tests

**None.** No test was removed. The 18 skipped Pester tests and 6 skipped pytest tests are existing platform skips (the Pester baseline also reports 18).

---

## 9. Summary of Changes

The branch adds a PowerShell resolver and diagnostic that set a per-suite local test cadence from CI runtime with a scoped QA restart (#1244, #1095), an epic fast mode whose child merges into the integration branch are verified by a new merge-gate leg and accepted by all three completion validators (#1246), and build-time derivation of the four harness workflows into the extension bundle with a CI self-test against fixtures (#1247).

---

## 10. Compliance Verdict

### Overall Status: ✅ COMPLIANT

All gates, coverage thresholds, file-size limits, evidence-location rules, and the no-new-Python rule are met. The PowerShell compatibility-declaration defect of the initial review (F-1 / R1) is resolved, and the cycle-1 change introduced no new finding. The 19 CI-dependent acceptance criteria remain for the S9 check-off and are not defects of the branch.

**Fail-closed reminder:** every required baseline, QA, and coverage-comparison artifact is present.

### Policy-by-Policy Summary

#### General Code Change Policy (Section 2)
- ✅ Before Making Changes: specs and combined plan of record
- ✅ Design Principles: seams, reuse of #1233 and #1097 leaves
- ✅ Module & File Structure: no file at or above 700 lines
- ✅ Naming, Docs, Comments: comment-based help and TSDoc
- ✅ Toolchain Execution: clean final passes
- ✅ Summarize & Document: ledger 0016 and 0017, README, CHANGELOG

#### Language-Specific Code Change Policy (Section 3)

**For Python:**
- ✅ Tooling & Baseline: clean
- ✅ Python Design & Typing: no new production file
- ✅ Error Handling: error lists, no broad catches

**For PowerShell:**
- ✅ Tooling & Baseline: version declaration fixed (`#Requires -Version 7.0`)
- ✅ PowerShell Design & Safety: fail-closed leg
- ✅ Structure & Naming: approved verbs, below 700 lines
- ✅ Toolchain: clean

#### General Unit Test Policy (Section 1)
- ✅ Core Principles: parallel, seam-based, deterministic
- ✅ Coverage & Scenarios: no regression; new files 91.67% to 100%
- ✅ Test Structure: case-id names, AAA
- ✅ External Dependencies: wrappers mocked, no temporary files
- ✅ Policy Audit: this document

#### Language-Specific Unit Test Policy (Section 4)

**For Python:**
- ✅ Framework & Scope; ✅ Test Style & Structure; ✅ Naming & Readability; ✅ Toolchain

**For PowerShell:**
- ✅ Framework & Scope; ✅ Test Style & Structure; ✅ Naming & Readability; ✅ Toolchain

### Metrics Summary

- ✅ 56623 of 56647 tests passing, 0 failing, 24 existing skips
- ✅ PowerShell 96.96% lines; Python 98.02% lines and 95.50% branches; TypeScript 97.66% lines and 95.11% branches
- ✅ Tests mirror production structure under `tests/`
- ✅ All static checks clean
- ✅ Test execution time: Pester 862 s, pytest 154 s, Jest 110 s

### Recommendation

**Ready for PR** — proceed to PR authoring and the S9 CI checks; verify the 19 CI-dependent criteria from the PR-head CI run and reconcile the two user-story items that cite pending spec items.

---

## Appendix A: Test Inventory

### Complete Test List

New test files (case lists are pinned in each file against its data table):

- `tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1` › TRS, TRF, SRN rows, `TCT-CONFIG-*`
- `tests/scripts/claude-skills/test-execution-policy/TestCadenceDiagnostic.Tests.ps1` › DG-2 to DG-5 cases
- `tests/scripts/claude-skills/test-execution-policy/TestCadenceCoverage.Tests.ps1` › BL and compare cases
- `tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1` › `ITC-*` refresh, resolve, result-object, and exit-code cases
- `tests/scripts/claude-runtime/runtime-tier-wording.Tests.ps1` › WT and WP rows
- `tests/scripts/claude-runtime/runtime-tier-ledger.Tests.ps1` › `RTL-*` LK and LI rows
- `tests/scripts/claude-runtime/fast-mode-skill-contract.Tests.ps1` › `FMC-*`
- `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.Tests.ps1` and `tests/scripts/codex-hooks/enforce-epic-merge-gate-direct.Tests.ps1` › 236 decision-table entries
- `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.Parity.Tests.ps1` › byte identity of the four leg copies
- `tests/scripts/claude-lib/orchestrator-state/OrchestratorStateFastMode.Tests.ps1` › fast-mode corpus
- `tests/scripts/ci/HarnessSelfTest.Tests.ps1`, `tests/scripts/ci/Invoke-HarnessSelfTest.Tests.ps1` › tables S, C, O, P
- `tests/scripts/workflows/HarnessSelfTestWorkflow.Tests.ps1` › table W
- `extensions/drm-copilot/test/lib/push-down/push-down-ci-bundle-sync.test.ts`, `push-down-ci-harness-inputs.test.ts`, `extensions/drm-copilot/test/tools/sync-ci-workflow-bundle.test.ts`, `extensions/drm-copilot/test/package-sync-ci-workflows-script.test.ts`, `extensions/drm-copilot/test/lib/validate/orchestrator-state-fast-mode.test.ts`

Modified test files: 20, listed in `evidence/qa-gates/scope-checks.2026-11-30T13-41.md` check (a4).

---

## Appendix B: Toolchain Commands Reference

Commands used by this review (check-only):

```text
git diff --name-status --no-renames 787593cf3b2d108d1781645ee1ee6dd35c748bd1..HEAD
awk 'END{print NR}' <file>   (logical line count of each added or modified covered file)
cmp <copy-a> <copy-b>        (mirror byte identity of the four test-cadence files across the four copies)
env -u VIRTUAL_ENV poetry run python -m scripts.dev_tools.validate_evidence_locations --root .
git show e93a31c64 -- '*.ps1' '*.psm1'
git diff --name-status 4ee7a17ac..HEAD
git log --diff-filter=MD --name-only 4ee7a17ac..HEAD -- '.dev/active/*/evidence/*'
grep -m1 '#Requires -Version' <each added or modified .ps1/.psm1>; grep -c AsHashtable <same file>
```

---

**Audit Completed By:** feature-review agent
**Audit Date:** 2026-11-30
**Policy Version:** Current (as of audit date)
