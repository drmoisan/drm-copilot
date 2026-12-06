# Policy Compliance Audit: Python discovery runtime rename to drm_harness_discovery (#1251)

---

**Audit Date:** 2026-12-06
**Code Under Test:** merge base `e866c466fe6eab1524b2ce60a8773a327213a9ba` of the base branch `origin/epic/drm-harness-rename-integration` and reviewed head `d5e4e3d7a64ef79f450003d82f395a667b13e426`; the diff between them lists the changed files
**Review Type:** Initial review (fast-mode epic child of #1249, `child_ci: integration_only`, `review_mode: concurrent`; no child pull request and no PR-head CI)

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|----------|--------------|-------|-------------|-------------------|---------------------|-------------------|
| Python | 500 `.py` rows (184 renames under `packages/discovery-runtime`, the rest token rewrites in `scripts/dev_tools`, `tests/discovery_runtime`, `tests/scripts/dev_tools`, `tests/schemas/discovery`); 0 new Python files | Full suite: 16811 JUnit cases; selection S at the P1 gate: 8171 | ❌ Full suite: 16348 pass, 337 fail, 120 collection errors (342 distinct node ids, all outside S); ✅ selection S: 8171 pass, 0 fail | 97.96% lines, 95.38% branches (measured packages `drm_copilot_discovery`, `scripts.dev_tools`) | 97.81% lines, 95.10% branches (measured packages `drm_harness_discovery`, `scripts.dev_tools`) | 100% of the changed lines in the three files below baseline (3 of 3 executed; no new Python file) |
| JSON | 3 files (`scripts/product-rename/enforced/python.json` new; `_build_manifest.json` regenerated at the renamed path; 43 `_resources/**` JSON files renamed byte-identical) | N/A | ✅ guard pass; build `--check` exit 0 | N/A (config files) | N/A (config files) | N/A |
| TOML / lock | `pyproject.toml`, `packages/discovery-runtime/pyproject.toml`, `poetry.lock` | N/A | ✅ `poetry check --lock` exit 0 | N/A | N/A | N/A |

PowerShell, TypeScript, C#, and Bash have zero changed files on the branch; their coverage verdicts are N/A for that reason only.

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: N/A - out of scope (no TypeScript file changed on the branch)
- TypeScript post-change coverage artifact: N/A - out of scope (no TypeScript file changed on the branch)
- PowerShell baseline coverage artifact: N/A - out of scope (no PowerShell file changed on the branch)
- PowerShell post-change coverage artifact: N/A - out of scope (no PowerShell file changed on the branch)
- Python baseline coverage artifact: `.dev/active/1251-drm-harness-python-discovery-runtime/evidence/baseline/pytest-baseline.2026-12-06T08-42.md` (per-file table read from the P0-T4 JSON report)
- Python post-change coverage artifact: `.dev/active/1251-drm-harness-python-discovery-runtime/evidence/qa-gates/final-qc-pytest.2026-12-06T09-23.md` (per-file table read from the P2-T2 JSON report)
- Per-language comparison summary: section 1.2.1 and `.dev/active/1251-drm-harness-python-discovery-runtime/evidence/qa-gates/coverage-comparison.2026-12-06T09-28.md`

---

## Executive Summary

The branch renames the Python distribution `drm-copilot-discovery` and the import package `drm_copilot_discovery` to `drm-harness-discovery` and `drm_harness_discovery` through one `-Surface python` apply run of the #1250 rename tool, regenerates `poetry.lock` with Poetry 2.5.1, regenerates `_build_manifest.json` with the existing build module, and adds the python surface guard marker. The scope was verified against the full branch diff from the merge base: every changed path lies in the python surface defined by `scripts/product-rename/rename-surfaces.json` (including `tests/schemas/discovery/**`), the feature folder, or the marker; every `.py` row has equal added and deleted counts; `_resources/**` are 43 `R100` renames; the four D-A identifiers have equal counts at the merge base and the head (722, 6, 1, 2).

**Policy documents evaluated:**
- ✅ `.claude/rules/general-code-change.md`
- ✅ `.claude/rules/general-unit-test.md`
- ✅ `.claude/rules/quality-tiers.md` (`quality-tiers.yml` exists; `packages/discovery-runtime` keeps its entry because the directory name is unchanged)

**Language-specific policies evaluated:**
- ✅ `.claude/rules/python.md` + `.claude/rules/python-suppressions.md`
- N/A `.claude/rules/powershell.md` (no PowerShell file changed)
- N/A Bash (no shell file changed)
- ✅ JSON: guard and build `--check` results

Static checks (Black, Ruff, Pyright) are clean in one pass over the four surface paths and `tests/schemas/discovery`. Selection S passed in one parallel run. The full final-QC suite exited 1 with 342 failing node ids outside S; under spec decision D-E and orchestrator decision OD-1 these are cross-surface failures pending integration CI, which this audit records as a non-blocking deviation tied to the pending acceptance criteria (spec S14, S15; user story U10). Two blocking findings remain:

1. **Coverage (Python, modified files):** in the single final-QC gate run, `scripts/dev_tools/skill_bundle_contract_cli.py` (51.72% lines, 18.18% branches) and `scripts/dev_tools/generate_codex_agent_variants.py` (76.38% lines, 47.73% branches) are below the modified-file thresholds (85% line, 75% branch). The changed line in each file is a module-level constant that still executes; the drop comes from covering tests that read `extensions/drm-harness/**`, which sibling children create. Classified `awaiting_ci` (integration CI).
2. **Acceptance criterion spec S5 (PARTIAL):** the `poetry.lock` diff exceeds the name, content-hash, and `python-versions` lines (generator header, two marker-list reorderings, two constraint respellings). Classified `autonomous`.

**Temporary artifacts cleanup:**
- ✅ No temporary script is committed; scratch scripts (`SCRATCH/issue-1251-*.sh`, `issue-1251-compare.py`, `issue-1251-metadata.py`) live in the session scratch directory and are not in the branch diff.
- ✅ No ongoing tooling script was added.

---

## Rejected Scope Narrowing

None detected. The delegation prompt names the full branch diff against `origin/epic/drm-harness-rename-integration` and does not narrow scope to a plan, task, phase, or file subset, and does not mark any language's coverage as out of scope. The run-context statement that the `## CI Cross-check` section records local final-QC evidence is a statement of where evidence exists, not a narrowing; Python coverage is evaluated with explicit PASS/FAIL verdicts below.

---

## Evidence Location Compliance

- Command: `env -u VIRTUAL_ENV poetry run python scripts/dev_tools/validate_evidence_locations.py --root .` exited 0.
- Branch-diff scan: no path under `artifacts/baselines/`, `artifacts/qa/`, `artifacts/evidence/`, or `artifacts/coverage/` is added or modified. All 31 evidence files lie under `.dev/active/1251-drm-harness-python-discovery-runtime/evidence/{baseline,other,qa-gates}/`.
- A search of the evidence files for absolute host paths (`C:/`, `/Users/`, `/home/`) returned no match; scratch locations are written as `SCRATCH`.
- Verdict: ✅ PASS.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Independence** - Tests run in any order | ✅ PASS | No test was added or changed in substance; the sweep rewrote tokens only. Selection S ran under `pytest -n auto` (24 workers) with 0 failures. |
| **Isolation** - Each test targets single behavior | ✅ PASS | Existing test structure unchanged; equal added and deleted line counts on every changed test file (scope-check P2-T4). |
| **Fast Execution** - Tests complete quickly | ✅ PASS | Selection S: 8171 tests in 44.16 s; full suite 174.70 s. |
| **Determinism** - Consistent results | ✅ PASS | Phase 0 baseline full suite had 0 failures; all 342 new failures are explained by cross-surface paths (section 8), none by nondeterminism. |
| **Readability & Maintainability** - Clear structure | ✅ PASS | No test structure change. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Baseline Coverage Documented** | ✅ PASS | **Baseline:** 97.96% lines, 95.38% branches over the measured packages, read from the `Phase 0 baseline` artifact<br>**Command:** `env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov=drm_copilot_discovery --cov=scripts.dev_tools --cov-branch ...`<br>**Artifact:** `evidence/baseline/pytest-baseline.2026-12-06T08-42.md`<br>**Timestamp:** 2026-12-06 08:38 |
| **No Coverage Regression** | ❌ FAIL | **Post-change coverage:** 97.81% lines, 95.10% branches, read from the single gate run<br>**Change:** -0.15% lines, -0.28% branches<br>**Status:** 365 of 368 matched files are at or above baseline. Three modified files drop: `generate_codex_agent_variants.py` 95.28 -> 76.38 lines, 90.91 -> 47.73 branches; `skill_bundle_contract_cli.py` 93.10 -> 51.72 lines, 77.27 -> 18.18 branches; `push_down_claude_blast_radius_overlay.py` 100.00 -> 98.52 lines, 100.00 -> 95.31 branches. No regression on the changed lines themselves (module-level constant at line 26 and line 42, docstring at line 5). |
| **Changed Files Meet Thresholds** | ❌ FAIL | **Thresholds:** 85% line, 75% branch (repository defaults; the root `CLAUDE.md` states none)<br>**Files below a threshold:** `scripts/dev_tools/skill_bundle_contract_cli.py` (51.72% / 18.18%), `scripts/dev_tools/generate_codex_agent_variants.py` (76.38% / 47.73%). All other matched files meet both thresholds. |
| **New Code Coverage ≥90%** | ✅ PASS | **New/modified files:** no new Python file; 500 changed `.py` rows, each a one-for-one token rewrite or a rename.<br>**New code coverage:** the changed lines are executed in the final-QC run. In the three files whose coverage dropped, the changed line is a module-level constant (line 26, line 42) or a docstring (line 5), and all of them run on import. Every other matched file is at or above its `Phase 0 baseline` figure.<br>**Calculation method:** per-file comparison of the P0-T4 and P2-T2 JSON reports (`coverage-comparison.2026-12-06T09-28.md`) plus `git diff -U0` of each dropped file. File-level threshold failures are recorded under "Changed Files Meet Thresholds" (finding F1). |
| **Comprehensive Coverage** | ✅ PASS | Behavior is unchanged; existing tests cover the renamed package (selection S, 0 failures). |
| **Positive Flows** - Valid inputs | ✅ PASS | Existing positive tests run unchanged in S. |
| **Negative Flows** - Invalid inputs | ✅ PASS | Existing negative tests run unchanged in S. |
| **Edge Cases** - Boundary conditions | ✅ PASS | Stale-package edge cases handled operationally: old directory absent on the file system (P1-T5 (a)), stale `__pycache__` removed before apply (P1-T1), stale distributions removed by `poetry sync` (ED-11). |
| **Error Handling** - Error paths | ✅ PASS | No error path changed. |
| **Concurrency** - If applicable | N/A | No concurrent behavior changed. |
| **State Transitions** - If applicable | N/A | No stateful behavior changed. |

### 1.2.1 Per-Language Coverage Comparison

- Python: Baseline: 97.96% lines, 95.38% branches (from the `Phase 0 baseline` artifact) -> Post-change: 97.81% lines, 95.10% branches. Change: -0.15% lines, -0.28% branches. New/changed-code coverage: changed lines covered (each changed line in the three dropped files is executed on import or is a docstring). Disposition: FAIL (repo-wide PASS above 85% / 75%; two modified files below the modified-file thresholds in the single gate run; no new Python file). Evidence: `evidence/baseline/pytest-baseline.2026-12-06T08-42.md`, `evidence/qa-gates/final-qc-pytest.2026-12-06T09-23.md`, `evidence/qa-gates/coverage-comparison.2026-12-06T09-28.md`.
- PowerShell: N/A - zero changed files on the branch.
- TypeScript: N/A - zero changed files on the branch.
- C#: N/A - zero changed files on the branch.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Clear Failure Messages** | ✅ PASS | No assertion changed except the swept literals. |
| **Arrange-Act-Assert Pattern** | ✅ PASS | Unchanged. |
| **Document Intent** | ✅ PASS | Unchanged. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Avoid External Dependencies** | ✅ PASS | No test added; no new dependency. |
| **Use Mocks/Stubs** | ✅ PASS | Unchanged. |
| **Environment Stability** | ✅ PASS | No temporary files introduced in tests. Environment refresh needs `poetry sync` in an existing virtual environment (ED-11), recorded as Info in the code review. |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Pre-submission Review** | ✅ PASS | This document is the policy review for the branch at the reviewed head. |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Clarify the objective** | ✅ PASS | Spec `## Overview` and owner decision D1 of epic #1249. |
| **Read existing change plans** | ✅ PASS | `plan.2026-11-28T21-23.md`, preflight clearance `evidence/other/preflight-clearance.2026-11-29T18-23.md`. |
| **Document the plan** | ✅ PASS | Plan tasks P0-T1 to P2-T5 checked with evidence per task; deviations ED-1 to ED-13 recorded append-only. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Simplicity first** | ✅ PASS | One tool apply; no hand edit of swept content; no new Python code. |
| **Reusability** | ✅ PASS | Existing build module regenerates the manifest (D-B). |
| **Extensibility** | ✅ PASS | Persisted protocol identifiers pinned (D-A), so existing artifacts and activation records remain valid. |
| **Separation of concerns** | ✅ PASS | Callers outside the surface are handed to their owning children (spec `## Callers Outside the Surface`). |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Cohesive modules** | ✅ PASS | Package layout unchanged apart from the directory rename. |
| **At or below the 800-line hard limit** | ✅ PASS | Logical line counts (`awk 'END{print NR}'`) of every added or modified covered file in the diff: none at or above 700 lines. `config/file-size-baseline.json` is unchanged. |
| **Public vs internal** | ✅ PASS | Public import name changes as specified; console-script names unchanged. |
| **No circular dependencies** | ✅ PASS | Imports change by module prefix only. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Descriptive names** | ✅ PASS | Mechanical rename. |
| **Docs/docstrings** | ✅ PASS | Docstrings swept by the tool. |
| **Comment why, not what** | ✅ PASS | No comment added. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|------------|--------|----------|
| **1. Formatting** | ✅ PASS | **Command:** `env -u VIRTUAL_ENV poetry run black --check packages/discovery-runtime/src scripts/dev_tools tests/discovery_runtime tests/scripts/dev_tools` (and `tests/schemas/discovery` at the P1 gate)<br>**Result:** "992 files would be left unchanged."; "18 files would be left unchanged." |
| **2. Linting** | ✅ PASS | **Command:** `env -u VIRTUAL_ENV poetry run ruff check --no-fix <same paths>`<br>**Result:** "All checks passed!" |
| **3. Type checking** | ✅ PASS | **Command:** `env -u VIRTUAL_ENV poetry run pyright <same paths>`<br>**Result:** "0 errors, 0 warnings, 0 informations" |
| **4. Testing** | ❌ FAIL | **Command:** `env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov=drm_harness_discovery --cov=scripts.dev_tools --cov-branch ...`<br>**Result:** exit 1; 342 failing node ids, all outside S and classified pending integration CI (D-E, OD-1). Selection S: 8171 pass, 0 fail. The test failures are a non-blocking deviation tied to pending criteria S14, S15, U10; the coverage consequence is blocking finding F1. |
| **Full toolchain loop** | ✅ PASS | Static stages clean in one pass without rewrite (`git status --porcelain` identical before and after). |
| **Explicit reporting** | ✅ PASS | Each command recorded in the evidence files with `Timestamp`, `Command`, `EXIT_CODE`, `Output Summary`. |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Summarize changes** | ✅ PASS | Commit subjects per task; self-review `evidence/qa-gates/self-review.2026-12-06T09-31.md`. |
| **Design choices explained** | ✅ PASS | Spec decisions D-A to D-F; executor decisions ED-1 to ED-13; orchestrator decisions OD-1 to OD-3. |
| **Update supporting documents** | ✅ PASS | Plan checkboxes and AC check-offs updated by the executor. |
| **Provide next steps** | ✅ PASS | Pending-integration-CI items listed in `evidence/other/pending-integration-ci.2026-12-06T09-28.md`. |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3A: Python Code Change Policy Compliance

#### 3A.1 Tooling & Baseline

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Formatting with Black** | ✅ PASS | **Command:** `env -u VIRTUAL_ENV poetry run black --check <surface paths>`<br>**Result:** 0 findings, equal to the P0-T3 baseline. |
| **Linting with Ruff** | ✅ PASS | **Command:** `env -u VIRTUAL_ENV poetry run ruff check --no-fix <surface paths>`<br>**Result:** 0 findings, equal to baseline. |
| **Type checking with Pyright** | ✅ PASS | **Command:** `env -u VIRTUAL_ENV poetry run pyright <surface paths>`<br>**Result:** 0 errors, equal to baseline. |
| **Testing with Pytest** | ❌ FAIL | **Command:** `pytest -n auto` through the launcher<br>**Result:** see 2.5 row 4. |

#### 3A.2 Python Design & Typing

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Strong typing** | ✅ PASS | No annotation changed except module prefixes. |
| **Dataclasses for value objects** | N/A | No new type. |
| **Protocols/ABCs for interfaces** | N/A | No new interface. |
| **Avoid utility classes** | N/A | No new class. |

#### 3A.3 Python Error Handling

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Specific exceptions** | ✅ PASS | Unchanged. |
| **Logging over print** | ✅ PASS | Unchanged. |
| **Invariants at construction** | ✅ PASS | `build_identity` still validates the package name read from `packages/discovery-runtime/pyproject.toml` against the swept literal; build `--check` exit 0. |

### Section 3D: JSON Configuration Policy Compliance

#### 3D.1 JSON Tooling

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Formatting with jq** | N/A | The marker `scripts/product-rename/enforced/python.json` follows the #1250 marker format (`{ "schema_version": 1, "surface": "python" }`); `_build_manifest.json` is generator output. |
| **Schema validation** | ✅ PASS | Guard reads the marker: `PRODUCT_RENAME_GUARD_PASS: enforced=python; full=false`; Pester `tests/scripts/product-rename` 457 tests, 0 failures. |
| **Required $schema** | N/A | Neither file is a governed JSON document with a `$schema` requirement. |

#### 3D.2 JSON Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Strict JSON only** | ✅ PASS | Both files parse (guard and build `--check`). |
| **Deterministic key order** | ✅ PASS | Generator output and the #1250 marker format. |

---

## 4. Language-Specific Unit Test Policy Compliance

### Section 4A: Python Unit Test Policy Compliance

#### 4A.1 Framework and Scope

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Use Pytest** | ✅ PASS | All runs through the launcher with `pytest -n auto`. |
| **Coverage expectation** | ❌ FAIL | Repo-wide total of the measured packages is 97.81% lines, 95.10% branches (PASS). The CI result of `Enforce Python coverage thresholds` is not available because this child has no pull request; it is pending integration CI. Two modified files are below the modified-file thresholds in the single gate run (finding F1). |

#### 4A.2 Test Style and Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Focused unit tests** | ✅ PASS | Unchanged. |
| **Mocking sparingly** | ✅ PASS | Unchanged. |
| **Organization** | ✅ PASS | Tests remain under `tests/` mirroring the source layout. |

#### 4A.3 Naming and Readability

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Naming conventions** | ✅ PASS | Unchanged. |
| **Docstrings/comments** | ✅ PASS | Unchanged apart from swept tokens. |

#### 4A.4 Running the Toolchain

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Use Pytest** | ✅ PASS | **Command:** `env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest ...`<br>**Result:** S: 8171 pass; full: 16348 pass, 342 failing node ids outside S. |
| **No Alternative Test Runners** | ✅ PASS | Pytest only (Pester runs only for `tests/scripts/product-rename`, which reads the marker). |

---

## 5. Test Coverage Detail

### Files below a threshold or below baseline (from the single gate run)

| File | Line % base -> final | Branch % base -> final | Changed line | Covering tests | Status |
|------|---------------------|------------------------|--------------|----------------|--------|
| `scripts/dev_tools/skill_bundle_contract_cli.py` | 93.10 -> 51.72 | 77.27 -> 18.18 | line 42, module-level `BUNDLE_ROOT` (executed on import) | `tests/scripts/dev_tools/test_skill_bundle_contract_cli.py`, `test_skill_bundle_contract_repo.py` (4 new failures; read `extensions/drm-harness/resources`) | ❌ |
| `scripts/dev_tools/generate_codex_agent_variants.py` | 95.28 -> 76.38 | 90.91 -> 47.73 | line 26, inside module-level `BUNDLE_ROOT` (executed on import) | `tests/scripts/dev_tools/test_generate_codex_agent_variants.py` (6 new failures) | ❌ |
| `scripts/dev_tools/push_down_claude_blast_radius_overlay.py` | 100.00 -> 98.52 | 100.00 -> 95.31 | line 5, docstring | blast-radius overlay and parity suites (collection errors and failures) | ✅ above thresholds; drop not on changed lines |

**Coverage:** 365 of 368 matched files at or above baseline.

**Not covered:** the lines left unexecuted in the two failing files are the bodies reached only through tests that read `extensions/drm-harness/**`, which does not exist until the extension child (H-1) and harness child (H-3) merge.

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|--------|-------|--------|
| Total Tests | 16811 JUnit cases (full); 8171 (S) | ✅ |
| Tests Passed | 16348 (full); 8171 (S, 100%) | ❌ full / ✅ S |
| Tests Failed | 337 failed + 120 collection errors = 342 distinct node ids (all outside S) | ❌ (pending integration CI, non-blocking deviation) |
| Execution Time | 174.70 s (full); 44.16 s (S) | ✅ Fast |
| Average Time per Test | about 10 ms | ✅ Fast |
| Discovery Time | not separately reported | N/A |
| Functions/Classes Tested | unchanged from baseline | ✅ |
| Test File Size | no changed covered file at or above 700 logical lines | ✅ PASS |
| Code Coverage (if applicable) | 97.81% lines, 95.10% branches (measured packages) | ✅ repo-wide / ❌ two modified files |

---

## 7. Code Quality Checks

**For Python:**

| Check | Command | Result | Status |
|-------|---------|--------|--------|
| Black Formatting | `env -u VIRTUAL_ENV poetry run black --check packages/discovery-runtime/src scripts/dev_tools tests/discovery_runtime tests/scripts/dev_tools` | 992 files unchanged; `tests/schemas/discovery` 18 files unchanged | ✅ |
| Ruff Linting | `env -u VIRTUAL_ENV poetry run ruff check --no-fix <same paths>` | All checks passed | ✅ |
| Pyright Type Checking | `env -u VIRTUAL_ENV poetry run pyright <same paths>` | 0 errors, 0 warnings | ✅ |
| Pytest Tests | launcher `pytest -n auto` | S: 8171 pass; full: 342 failing node ids outside S | ❌ (deviation) |
| Lock consistency | `env -u VIRTUAL_ENV poetry check --lock` | exit 0 | ✅ |
| Build manifest | `env -u VIRTUAL_ENV poetry run python -m scripts.dev_tools.build_discovery_runtime --check` | exit 0 | ✅ |
| Rename guard | `pwsh -NoProfile -File scripts/product-rename/Invoke-ProductRenameGuard.ps1` | `PRODUCT_RENAME_GUARD_PASS: enforced=python; full=false` | ✅ |

**Notes:** Static results are read from `evidence/qa-gates/final-qc-python-static.2026-12-06T09-18.md` and `evidence/qa-gates/phase-gate.P1.2026-12-06T09-17.md` and were not re-run. The 342 full-suite failures did not exist at the Phase 0 baseline (set B is empty); each is classified in `evidence/qa-gates/coverage-comparison.2026-12-06T09-28.md`.

---

## CI Cross-check

No child pull request exists (fast mode, `child_ci: integration_only`), so no PR-head CI run exists. Each row records the local final-QC evidence that the corresponding CI check would evaluate; the integration pull request into `main` runs the CI checks.

| Check | Claimed outcome | Claimed figure | Head | Source |
|-------|-----------------|----------------|------|--------|
| quality-checks / Black format check (Python) | pass | 0 findings, 992 + 18 files unchanged | d5e4e3d7a64ef79f450003d82f395a667b13e426 | `.dev/active/1251-drm-harness-python-discovery-runtime/evidence/qa-gates/final-qc-python-static.2026-12-06T09-18.md` |
| quality-checks / Ruff lint (Python) | pass | 0 findings | d5e4e3d7a64ef79f450003d82f395a667b13e426 | `.dev/active/1251-drm-harness-python-discovery-runtime/evidence/qa-gates/final-qc-python-static.2026-12-06T09-18.md` |
| quality-checks / Pyright type check (Python) | pass | 0 errors | d5e4e3d7a64ef79f450003d82f395a667b13e426 | `.dev/active/1251-drm-harness-python-discovery-runtime/evidence/qa-gates/final-qc-python-static.2026-12-06T09-18.md` |
| quality-checks / Pytest (Python, full suite) | fail | 16348 passed, 342 failing node ids (all outside S, pending integration CI) | d5e4e3d7a64ef79f450003d82f395a667b13e426 | `.dev/active/1251-drm-harness-python-discovery-runtime/evidence/qa-gates/final-qc-pytest.2026-12-06T09-23.md` |
| quality-checks7 / Code Quality & Tests (3.13) — Enforce Python coverage thresholds | pass | 97.81% lines, 95.10% branches (measured packages; per-file: two modified files below threshold, finding F1) | d5e4e3d7a64ef79f450003d82f395a667b13e426 | `.dev/active/1251-drm-harness-python-discovery-runtime/evidence/qa-gates/final-qc-pytest.2026-12-06T09-23.md` |
| Poetry lock check (`poetry check --lock`) | pass | exit 0 under Poetry 2.5.1 | d5e4e3d7a64ef79f450003d82f395a667b13e426 | `.dev/active/1251-drm-harness-python-discovery-runtime/evidence/other/poetry-lock.2026-12-06T09-03.md` |
| product-rename-guard / Product Rename Guard | pass | `enforced=python; full=false` | d5e4e3d7a64ef79f450003d82f395a667b13e426 | `.dev/active/1251-drm-harness-python-discovery-runtime/evidence/other/marker-and-guard.2026-12-06T09-12.md` |

The local evidence was recorded at heads earlier than the reviewed head; every commit after `3d1cf4df4` (P1-T9) changes only paths inside the feature folder (`git log 3d1cf4df4..HEAD` lists evidence-only commits), so the evidence applies to the reviewed head's code.

---

## 8. Gaps and Exceptions

### Identified Gaps

- **F1 (blocking, `awaiting_ci`):** two modified Python files below the modified-file coverage thresholds in the single gate run (section 5). The covering tests read paths created by sibling children H-1 and H-3; the result is judged on the integration pull request (orchestrator decision OD-2). No change inside the python surface can raise the figures without a hand edit of swept content or an edit of another surface, both prohibited by the spec.
- **F2 (blocking, `autonomous`):** spec acceptance criterion S5 is PARTIAL. The `poetry.lock` diff carries the generator header change (2.3.2 -> 2.5.1), two reordered marker lists (`numpy`, `typing-extensions`), and two respelled constraints (`protobuf`, `gast`) in addition to the name, `python-versions`, and content-hash lines. No package version or file hash changed. The base lock was written by Poetry 2.3.2 and passed the CI `poetry check --lock` under the pinned 2.5.1, so regenerating with Poetry 2.3.2 (no `--regenerate`) would produce a diff within the S5 limit while remaining acceptable to CI.

### Approved Exceptions

- **Cross-surface test failures (342 node ids):** accepted as pending integration CI by spec decision D-E and orchestrator decision OD-1. Evaluated on merits: the OD-1 rule is mechanical (each of the 6 affected test files holds a `drm-harness`/`drm_harness` literal written by the sweep, with a zero count at the merge base), and the executor's analysis ties each to `extensions/drm-harness/**` paths that the extension child creates. The fast-mode rule of the orchestrate skill lists CI-dependent criteria as pending integration CI without blocking the child. Recorded as a non-blocking deviation; criteria S14, S15, and U10 remain unchecked.
- **OD-3 (lock serialization):** the orchestrator accepted the Poetry 2.5.1 serialization as a non-blocking deviation. This audit does not uphold that classification for S5 because a lower-impact option that meets the criterion exists (F2); the reasoning about the CI-pinned version is recorded in the code review.

### Removed/Skipped Tests

**None.** `tests/scripts/dev_tools/test_discovery_documentation_contracts.py` is deselected from S (ED-3) because `rename-surfaces.json` assigns it to the extension surface; it is unchanged by this branch and runs in the full suite.

---

## 9. Summary of Changes

The branch renames the Python discovery runtime distribution and import package to `drm-harness-discovery` and `drm_harness_discovery` with the #1250 tool, regenerates the lock and build manifest with their generators, and enables the python surface guard marker.

---

## 10. Compliance Verdict

### Overall Status: ⚠️ PARTIALLY COMPLIANT

Static checks, scope, D-A pins, guard, and selection S pass. Two blocking findings remain: F1 (modified-file coverage, awaiting integration CI) and F2 (spec S5 lock-diff limit, autonomous remediation).

**Fail-closed reminder:** this audit does not mark the branch fully compliant; every required baseline, QA, and comparison artifact is present.

---

### Policy-by-Policy Summary

#### General Code Change Policy (Section 2)
- ✅ Before Making Changes: plan and preflight present
- ✅ Design Principles: tool-only sweep, D-A pins
- ✅ Module & File Structure: no file at or above 700 lines
- ✅ Naming, Docs, Comments: mechanical
- ⚠️ Toolchain Execution: static clean; full suite fails outside S (deviation)
- ✅ Summarize & Document: evidence complete

#### Language-Specific Code Change Policy (Section 3)

**For Python:**
- ✅ Tooling & Baseline: Black, Ruff, Pyright clean
- ✅ Python Design & Typing: unchanged
- ✅ Error Handling: unchanged

#### General Unit Test Policy (Section 1)
- ✅ Core Principles: unchanged tests
- ❌ Coverage & Scenarios: two modified files below threshold (F1)
- ✅ Test Structure: unchanged
- ✅ External Dependencies: unchanged
- ✅ Policy Audit: this document

#### Language-Specific Unit Test Policy (Section 4)

**For Python:**
- ❌ Framework & Scope: coverage expectation fails for two files (F1)
- ✅ Test Style & Structure: unchanged
- ✅ Naming & Readability: unchanged
- ✅ Toolchain: Pytest through the launcher

---

### Metrics Summary

- ✅ 8171/8171 selection S tests passing (100%)
- ❌ 16348 of 16811 full-suite cases passing; 342 failing node ids outside S (pending integration CI)
- ✅ 97.81% line, 95.10% branch coverage over the measured packages
- ❌ 2 modified files below the modified-file thresholds
- ✅ All static checks passing
- ✅ Full suite 174.70 s

---

### Recommendation

**Needs revision**

Regenerate `poetry.lock` with Poetry 2.3.2 to meet spec S5 (F2). F1 resolves only on the integration pull request after the extension and harness children merge; see the remediation inputs for the classification.

---

## Appendix A: Test Inventory

### Complete Test List

Selection S (P1 gate, union of the Phase 1 task selections, adjusted by ED-3 and ED-7):

- `tests/discovery_runtime/**`
- `tests/scripts/dev_tools/discovery/**`
- `tests/schemas/discovery/**`
- the seven named `tests/scripts/dev_tools/` files of the plan conventions, including `test_build_discovery_runtime.py`
- `tests/scripts/product-rename/**` (Pester, 457 tests; reads the marker)

The full-suite failing node ids are listed in `evidence/qa-gates/final-qc-pytest.2026-12-06T09-23.md`.

---

## Appendix B: Toolchain Commands Reference

**For Python:**
```bash
# Formatting (check only)
env -u VIRTUAL_ENV poetry run black --check packages/discovery-runtime/src scripts/dev_tools tests/discovery_runtime tests/scripts/dev_tools

# Linting (no fix)
env -u VIRTUAL_ENV poetry run ruff check --no-fix packages/discovery-runtime/src scripts/dev_tools tests/discovery_runtime tests/scripts/dev_tools

# Type checking
env -u VIRTUAL_ENV poetry run pyright packages/discovery-runtime/src scripts/dev_tools tests/discovery_runtime tests/scripts/dev_tools

# Testing (full suite with coverage, final QC)
env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov=drm_harness_discovery --cov=scripts.dev_tools --cov-branch --cov-report=term-missing

# Lock and build checks
env -u VIRTUAL_ENV poetry check --lock
env -u VIRTUAL_ENV poetry run python -m scripts.dev_tools.build_discovery_runtime --check

# Evidence locations (run by this review)
env -u VIRTUAL_ENV poetry run python scripts/dev_tools/validate_evidence_locations.py --root .
```

**For PowerShell:**
```powershell
# Rename guard (python surface marker)
pwsh -NoProfile -File scripts/product-rename/Invoke-ProductRenameGuard.ps1
```

**Review verification commands (read-only):**
```bash
git diff --name-status -M e866c466fe6eab1524b2ce60a8773a327213a9ba..HEAD
git diff -U0 e866c466fe6eab1524b2ce60a8773a327213a9ba..HEAD -- poetry.lock
git grep -n -e drm_copilot_discovery -e drm-copilot-discovery -- packages/discovery-runtime tests/discovery_runtime scripts/dev_tools tests/scripts/dev_tools pyproject.toml tests/schemas/discovery
git grep -F -c 'urn:drm-copilot:discovery:' <rev> -- <python surface paths>   # base and head counts equal
```

---

**Audit Completed By:** feature-review agent
**Audit Date:** 2026-12-06
**Policy Version:** Current (as of audit date)
