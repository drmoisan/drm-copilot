# Policy Compliance Audit: Python discovery runtime rename to drm_harness_discovery (#1251)

---

**Audit Date:** 2026-12-06
**Head reviewed:** `f68a2c3a18f3a43b34a35cc40d714b2df38149ed`
**Code Under Test:** base `origin/epic/drm-harness-rename-integration` at `9c174e78a545781ddd76a1835ca65cd977c701ab` (merged into this branch by merge commit `88146674a`, so it is also the merge base) and reviewed head `f68a2c3a18f3a43b34a35cc40d714b2df38149ed`; the diff between them lists the changed files
**Review Type:** Re-audit after remediation cycle 2 (integration sync F3 and carried finding F1). Fast-mode epic child of #1249, `child_ci: integration_only`, `review_mode: concurrent`; no child pull request and no PR-head CI. Prior review sets: `2026-12-06T09-40`, `2026-12-06T10-10`; latest inputs `remediation-inputs.2026-12-06T13-20.md`.

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|----------|--------------|-------|-------------|-------------------|---------------------|-------------------|
| Python | 395 `.py` rows in the branch diff (173 production files under `packages/discovery-runtime` and `scripts/dev_tools`, the rest tests); 184 renames; 0 new Python production files; remediation cycle 2 changed no Python file beyond the merge resolution, which equals the ours parent | Final QC full suite: 17152 JUnit cases, one `pytest -n auto` run, no node deselected | ❌ 17125 pass, 21 fail, 6 skipped; all 21 failures verified as pending integration (section 8) | 97.96% lines, 95.38% branches (Phase 0 baseline) | 97.96% lines, 95.38% branches (final QC JSON report, recomputed by this review) | Changed lines are module-prefix and token rewrites; every changed production file is at or above 90.00% line and 80.00% branch |
| JSON | surface marker `scripts/product-rename/enforced/python.json`; regenerated `_build_manifest.json`; renamed `_resources/**` | N/A | ✅ guard pass; build `--check` exit 0 (both re-run by this review) | N/A (config files) | N/A (config files) | N/A |
| TOML / lock | `pyproject.toml`, `packages/discovery-runtime/pyproject.toml`, `poetry.lock` | N/A | ✅ `poetry check --lock` exit 0 (re-run by this review) | N/A | N/A | N/A |

PowerShell, TypeScript, C#, and Bash have zero changed files on the branch; their coverage verdicts are N/A for that reason only.

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: N/A - out of scope (no TypeScript file changed on the branch)
- TypeScript post-change coverage artifact: N/A - out of scope (no TypeScript file changed on the branch)
- PowerShell baseline coverage artifact: N/A - out of scope (no PowerShell file changed on the branch)
- PowerShell post-change coverage artifact: N/A - out of scope (no PowerShell file changed on the branch)
- Python baseline coverage artifact: `.dev/active/1251-drm-harness-python-discovery-runtime/evidence/baseline/pytest-baseline.2026-12-06T08-42.md`
- Python post-change coverage artifact: `.dev/active/1251-drm-harness-python-discovery-runtime/evidence/qa-gates/final-qc-pytest.2026-12-06T14-43.md` (full-suite final QC on the synced tree; its JSON report was re-read by this review)
- Per-language comparison summary: section 1.2.1 and `.dev/active/1251-drm-harness-python-discovery-runtime/evidence/qa-gates/coverage-comparison.2026-12-06T14-44.md`

---

## Executive Summary

Remediation cycle 2 synced the integration branch into the child and re-measured the coverage finding.

- **F3 (integration-sync conflicts): resolved.** Merge commit `88146674a` has two parents, `33c2c2381` (ours) and `9c174e78a` (the integration tip). `git show --remerge-diff 88146674a` lists exactly two paths, `scripts/dev_tools/codex_native_converter/README.md` and `tests/scripts/dev_tools/test_host_environment_contracts.py`, and in both the only change against the automatic merge is the removal of the conflict markers and the theirs lines; the kept text is the ours side. `git diff 88146674a^1 88146674a` over those two paths is empty. No other path differs from the automatic merge, so there is no other hand edit. The two commits after the merge change only feature-folder files.
- **F1 (per-file coverage of two owned files): resolved.** In the final full-suite gate run (`final-qc-pytest.2026-12-06T14-43.md`), `scripts/dev_tools/skill_bundle_contract_cli.py` is at 93.10% line / 77.27% branch and `scripts/dev_tools/generate_codex_agent_variants.py` at 95.28% / 90.91%. This review recomputed both figures from the run's JSON report (covered lines over statements, covered branches over branches). They are not taken from the F1 selection run alone.
- **Pending integration:** each of the 21 failing nodes satisfies the owner rule (section 8). The JUnit failing set of the final run equals the 21-node list of `pending-integration.2026-12-06T14-12.md` (sorted diff empty, computed by this review).
- **D-R1:** `generate_codex_agent_variants --check` exits 0 on the synced head. **D-R2:** `check_quality_tiers` reports `quality-tiers: OK (41 entries, 41 discovered projects)`, no QT008 finding; it stays an epic-level residual and is non-blocking.

No blocking finding remains.

**Policy documents evaluated:**
- ✅ `.claude/rules/general-code-change.md`
- ✅ `.claude/rules/general-unit-test.md`
- ✅ `.claude/rules/quality-tiers.md` (`quality-tiers.yml` exists; classification check exits 0)

**Language-specific policies evaluated:**
- ✅ `.claude/rules/python.md` + `.claude/rules/python-suppressions.md`
- N/A `.claude/rules/powershell.md` (no PowerShell file changed)
- N/A Bash (no shell file changed)
- ✅ JSON: guard and build `--check` results

**Temporary artifacts cleanup:**
- ✅ No temporary script is committed; cycle scripts live under `SCRATCH` and are not in the branch diff.
- ✅ No ongoing tooling script was added.

---

## Rejected Scope Narrowing

None detected. The delegation prompt names the full branch diff from `origin/epic/drm-harness-rename-integration` to the head and does not narrow it to a plan, task, phase, or file subset. The instruction to read format, lint, and type results from the final-QC static artifact is an evidence-source instruction, not a scope narrowing; the Python toolchain verdicts below are explicit. The statement that CI-dependent criteria do not block under `child_ci: integration_only` concerns blocking classification, not coverage scope. Python coverage carries an explicit verdict.

---

## Evidence Location Compliance

- Command: `env -u VIRTUAL_ENV poetry run python scripts/dev_tools/validate_evidence_locations.py --root .` (run by this review in the worktree) exited 0 with no reported path.
- Branch-diff scan: `git diff --name-only 9c174e78a f68a2c3a1` contains no path under `artifacts/`; nothing is added or modified under `artifacts/baselines/`, `artifacts/qa/`, `artifacts/evidence/`, or `artifacts/coverage/`. Every evidence file lies under `.dev/active/1251-drm-harness-python-discovery-runtime/evidence/{baseline,other,qa-gates}/`.
- Append-only check: `git diff --stat 88146674a f68a2c3a1` shows 23 files, all additions (5086 insertions, 0 deletions), all inside the feature folder.
- Verdict: ✅ PASS.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Independence** - Tests run in any order | ✅ PASS | Final full run is one `pytest -n auto` run with arbitrary worker distribution; 17125 pass and every failure is data-driven (section 8). |
| **Isolation** - Each test targets single behavior | ✅ PASS | No test added in cycle 2; the merge-resolved test node keeps one behavior (the mount list contract). |
| **Fast Execution** - Tests complete quickly | ✅ PASS | Full suite 185.39 s (baseline 201.64 s). |
| **Determinism** - Consistent results | ✅ PASS | The sync-check failing set (14-12) and the final-run failing set (14-44) are the same 21 node ids; each failure names a pre-rename token. |
| **Readability & Maintainability** - Clear structure | ✅ PASS | No test structure change. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Baseline Coverage Documented** | ✅ PASS | **Baseline:** 97.96% lines, 95.38% branches<br>**Command:** `env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov=drm_copilot_discovery --cov=scripts.dev_tools --cov-branch ...`<br>**Artifact:** `evidence/baseline/pytest-baseline.2026-12-06T08-42.md`<br>**Timestamp:** 2026-12-06 08:42 |
| **No Coverage Regression** | ✅ PASS | **Post-change coverage:** 97.96% lines, 95.38% branches from the single gate run<br>**Change:** 0.00% lines, 0.00% branches<br>**Status:** 368 matched files, 0 line or branch drops (`coverage-comparison.2026-12-06T14-44.md`). |
| **Changed Files Meet Thresholds** | ✅ PASS | **Thresholds:** 85% line, 75% branch (defaults; the root `CLAUDE.md` states none)<br>This review recomputed every one of the 173 changed production `.py` files from the final run's JSON report: none below a threshold; lowest line `packages/discovery-runtime/src/drm_harness_discovery/gateway_host_store.py` 90.00%, lowest branch `scripts/dev_tools/codex_native_converter/rewrites.py` 80.00%. F1 files: 93.10% / 77.27% and 95.28% / 90.91%. |
| **New Code Coverage ≥90%** | ✅ PASS | **New/modified files:** no new production file; changed lines are module-prefix and token rewrites.<br>**New code coverage:** every changed production file is at or above 90.00% line.<br>**Calculation method:** per-file figures from the final-QC JSON report over the branch diff file list. |
| **Comprehensive Coverage** | ✅ PASS | Behavior unchanged; F1 files covered by their mirrored tests in the full run. |
| **Positive Flows** - Valid inputs | ✅ PASS | Existing positive tests pass unchanged. |
| **Negative Flows** - Invalid inputs | ✅ PASS | Existing negative tests pass unchanged. |
| **Edge Cases** - Boundary conditions | ✅ PASS | Old package directory absent on the file system (re-checked by this review). |
| **Error Handling** - Error paths | ✅ PASS | No error path changed. |
| **Concurrency** - If applicable | N/A | No concurrent behavior changed. |
| **State Transitions** - If applicable | N/A | No stateful behavior changed. |

### 1.2.1 Per-Language Coverage Comparison

- Python: Baseline: 97.96% lines, 95.38% branches (from the `Phase 0 baseline` artifact) -> Post-change: 97.96% lines, 95.38% branches. Change: 0.00% lines, 0.00% branches. New/changed-code coverage: every changed production file at or above 90.00% line and 80.00% branch. Disposition: PASS (0 per-file drops of 368 matched files; F1 files above 85% / 75% in the final gate run). Evidence: `evidence/baseline/pytest-baseline.2026-12-06T08-42.md`, `evidence/qa-gates/final-qc-pytest.2026-12-06T14-43.md`, `evidence/qa-gates/coverage-comparison.2026-12-06T14-44.md`.
- PowerShell: N/A - zero changed files on the branch.
- TypeScript: N/A - zero changed files on the branch.
- C#: N/A - zero changed files on the branch.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Clear Failure Messages** | ✅ PASS | Each pending failure message names the expected `drm-harness` value and the actual pre-rename value. |
| **Arrange-Act-Assert Pattern** | ✅ PASS | Unchanged. |
| **Document Intent** | ✅ PASS | Unchanged. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Avoid External Dependencies** | ✅ PASS | No test added; no temporary files; no new dependency. |
| **Use Mocks/Stubs** | ✅ PASS | Unchanged. |
| **Environment Stability** | ✅ PASS | Gates ran through the launcher; lock check exit 0. |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Pre-submission Review** | ✅ PASS | `evidence/qa-gates/self-review.2026-12-06T14-47.md` and this document. |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Clarify the objective** | ✅ PASS | `remediation-inputs.2026-12-06T13-20.md` (F3, F1, D-R1, D-R2). |
| **Read existing change plans** | ✅ PASS | `plan.2026-11-28T21-23.md`; `remediation-plan.2026-12-06T13-20.md`; `evidence/other/preflight-fixes.2026-12-06T13-28.md`. |
| **Document the plan** | ✅ PASS | Remediation plan tasks with one evidence file each. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Simplicity first** | ✅ PASS | Conflict resolution is marker removal to the ours side only. |
| **Reusability** | ✅ PASS | Existing build module and rename tool used. |
| **Extensibility** | ✅ PASS | D-A identifiers pinned. |
| **Separation of concerns** | ✅ PASS | No path owned by another surface is changed (`scope-check.2026-12-06T14-46.md`). |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Cohesive modules** | ✅ PASS | Layout unchanged apart from the package directory rename. |
| **At or below the 800-line hard limit** | ✅ PASS | Logical line counts of all 395 added, modified, or renamed covered files in the branch diff, measured by this review (split on line terminators, trailing terminator not counted): largest `tests/scripts/dev_tools/test_execution_environment_brief_contracts.py` at 676; none at or above 700. `config/file-size-baseline.json` unchanged. |
| **Public vs internal** | ✅ PASS | Import name changes as specified. |
| **No circular dependencies** | ✅ PASS | Pyright 0 errors; imports change by prefix only. |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Descriptive names** | ✅ PASS | Mechanical rename. |
| **Docs/docstrings** | ✅ PASS | README names the registered command `drmHarnessExtension.runCodexNativeConverter`. |
| **Comment why, not what** | ✅ PASS | No comment added. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|------------|--------|----------|
| **1. Formatting** | ✅ PASS | **Command:** `env -u VIRTUAL_ENV poetry run black --check packages/discovery-runtime/src scripts/dev_tools tests/discovery_runtime tests/scripts/dev_tools`<br>**Result:** exit 0, 992 files unchanged (`final-qc-python-static.2026-12-06T14-38.md`) |
| **2. Linting** | ✅ PASS | **Command:** `env -u VIRTUAL_ENV poetry run ruff check --no-fix <same paths>`<br>**Result:** exit 0, all checks passed |
| **3. Type checking** | ✅ PASS | **Command:** `env -u VIRTUAL_ENV poetry run pyright <same paths>`<br>**Result:** 0 errors, 0 warnings, 0 informations |
| **4. Testing** | ✅ PASS | **Command:** `env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov=drm_harness_discovery --cov=scripts.dev_tools --cov-branch ...`<br>**Result:** exit 1 with 21 failures, each verified as pending integration under the owner rule (section 8); no other failure. Under `child_ci: integration_only` these are pending integration CI (spec S14, user story U10) and are not a child defect. |
| **Full toolchain loop** | ✅ PASS | Static stages in one pass without rewrite; contract stages D-R1 exit 0, tier classification exit 0, lock check exit 0, build `--check` exit 0. |
| **Explicit reporting** | ✅ PASS | Each command recorded with `Timestamp`, `Command`, `EXIT_CODE`, `Output Summary`. |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Summarize changes** | ✅ PASS | Merge commit message; `push.2026-12-06T14-21.md`; self-review. |
| **Design choices explained** | ✅ PASS | `executor-decisions.2026-12-06T13-57.md`; scope-check disposition of `tests/schemas/discovery/`. |
| **Update supporting documents** | ✅ PASS | Plan check-offs and evidence. |
| **Provide next steps** | ✅ PASS | The 21 pending nodes clear when the harness and residual surfaces merge; S14, S15, U10 verified on the integration PR. |

### 2.7 Repository Process Rules

| Requirement | Status | Evidence |
|------------|--------|----------|
| **modified-workflow-needs-green-run** | N/A | No path under `.github/workflows`, `.github/actions`, or `scripts/benchmarks` in the branch diff. |
| **Process-reduction ledger** | ✅ PASS | The branch changes no evidence, gate, or review rule. |
| **Documentation surface check** | N/A | `docs/documentation-estate/docs-profile.json` is absent at the reviewed head. |
| **Coverage exclusion entries** | ✅ PASS | No coverage configuration changed; no `.push-down-manifest.json` in the diff; no `vendored-coverage-exemptions.json` applies. |
| **Tier classification** | ✅ PASS | `check_quality_tiers` exit 0, `41 entries, 41 discovered projects` (D-R2). |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3A: Python Code Change Policy Compliance

#### 3A.1 Tooling & Baseline

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Formatting with Black** | ✅ PASS | **Command:** `env -u VIRTUAL_ENV poetry run black --check <surface paths>`<br>**Result:** 0 findings (baseline had 1 marker-caused finding, now absent). |
| **Linting with Ruff** | ✅ PASS | **Command:** `env -u VIRTUAL_ENV poetry run ruff check --no-fix <surface paths>`<br>**Result:** 0 findings. |
| **Type checking with Pyright** | ✅ PASS | **Command:** `env -u VIRTUAL_ENV poetry run pyright <surface paths>`<br>**Result:** 0 errors. |
| **Testing with Pytest** | ✅ PASS | **Command:** `pytest -n auto` through the launcher<br>**Result:** see 2.5 row 4. |

#### 3A.2 Python Design & Typing

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Strong typing** | ✅ PASS | Annotations change by module prefix only. |
| **Dataclasses for value objects** | N/A | No new type. |
| **Protocols/ABCs for interfaces** | N/A | No new interface. |
| **Avoid utility classes** | N/A | No new class. |

#### 3A.3 Python Error Handling

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Specific exceptions** | ✅ PASS | Unchanged. |
| **Logging over print** | ✅ PASS | Unchanged. |
| **Invariants at construction** | ✅ PASS | Build `--check` exit 0 (re-run by this review). |

### Section 3D: JSON Configuration Policy Compliance

#### 3D.1 JSON Tooling

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Formatting with jq** | N/A | Marker follows the #1250 format; manifest is generator output. |
| **Schema validation** | ✅ PASS | Guard re-run by this review: `PRODUCT_RENAME_GUARD_PASS: enforced=extension,python; full=false`. |
| **Required $schema** | N/A | Neither file requires `$schema`. |

#### 3D.2 JSON Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Strict JSON only** | ✅ PASS | Both files parse (guard, build `--check`). |
| **Deterministic key order** | ✅ PASS | Generator output and marker format. |

---

## 4. Language-Specific Unit Test Policy Compliance

### Section 4A: Python Unit Test Policy Compliance

#### 4A.1 Framework and Scope

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Use Pytest** | ✅ PASS | All runs through the launcher with `pytest -n auto`. |
| **Coverage expectation** | ✅ PASS | Final full run total 97.96% lines, 95.38% branches over the measured packages; every changed production file meets 85% / 75%. The CI result of `Enforce Python coverage thresholds` is pending integration CI (no child PR). |

#### 4A.2 Test Style and Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Focused unit tests** | ✅ PASS | Unchanged. |
| **Mocking sparingly** | ✅ PASS | Unchanged. |
| **Organization** | ✅ PASS | Tests mirror the source layout under `tests/`. |

#### 4A.3 Naming and Readability

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Naming conventions** | ✅ PASS | Unchanged. |
| **Docstrings/comments** | ✅ PASS | Unchanged apart from swept tokens. |

#### 4A.4 Running the Toolchain

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Use Pytest** | ✅ PASS | **Command:** `env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest ...`<br>**Result:** 17125 pass, 21 pending-integration failures, 6 skipped. |
| **No Alternative Test Runners** | ✅ PASS | Pytest only. |

---

## 5. Test Coverage Detail

### F1 files and lowest changed production files (single final gate run)

| File | Line % base -> final | Branch % base -> final | Status |
|------|---------------------|------------------------|--------|
| `scripts/dev_tools/skill_bundle_contract_cli.py` | 93.10 -> 93.10 | 77.27 -> 77.27 | ✅ (prior gate 51.72 / 18.18) |
| `scripts/dev_tools/generate_codex_agent_variants.py` | 95.28 -> 95.28 | 90.91 -> 90.91 | ✅ (prior gate 76.38 / 47.73) |
| `packages/discovery-runtime/src/drm_harness_discovery/gateway_host_store.py` | 90.00 -> 90.00 | 83.33 -> 83.33 | ✅ lowest line |
| `scripts/dev_tools/codex_native_converter/rewrites.py` | 90.24 -> 90.24 | 80.00 -> 80.00 | ✅ lowest branch |

**Coverage:** 368 of 368 matched files at or above baseline; 173 of 173 changed production files at or above 85% line and 75% branch.

**Not covered:** no changed production file is below a threshold.

---

## 6. Test Execution Metrics

| Metric | Value | Status |
|--------|-------|--------|
| Total Tests | 17152 JUnit cases (full) | ✅ |
| Tests Passed | 17125 | ✅ |
| Tests Failed | 21, each pending integration (section 8) | ⚠️ pending integration CI |
| Execution Time | 185.39 s | ✅ Fast |
| Average Time per Test | about 11 ms | ✅ Fast |
| Discovery Time | not separately reported | N/A |
| Functions/Classes Tested | unchanged from baseline | ✅ |
| Test File Size | no changed covered file at or above 700 logical lines (largest 676) | ✅ PASS |
| Code Coverage (if applicable) | 97.96% lines, 95.38% branches | ✅ |

---

## 7. Code Quality Checks

**For Python:**

| Check | Command | Result | Status |
|-------|---------|--------|--------|
| Black Formatting | `env -u VIRTUAL_ENV poetry run black --check packages/discovery-runtime/src scripts/dev_tools tests/discovery_runtime tests/scripts/dev_tools` | 992 files unchanged | ✅ |
| Ruff Linting | `env -u VIRTUAL_ENV poetry run ruff check --no-fix <same paths>` | All checks passed | ✅ |
| Pyright Type Checking | `env -u VIRTUAL_ENV poetry run pyright <same paths>` | 0 errors, 0 warnings | ✅ |
| Pytest Tests | launcher `pytest -n auto` full suite | 17125 pass, 21 pending integration | ⚠️ pending integration CI |
| Lock consistency | `env -u VIRTUAL_ENV poetry check --lock` | exit 0 (re-run by this review) | ✅ |
| Lock diff limit | `git diff -U0 9c174e78a f68a2c3a1 -- poetry.lock` | 3 changed lines: name, `python-versions`, content hash | ✅ |
| Build manifest | `env -u VIRTUAL_ENV poetry run python -m scripts.dev_tools.build_discovery_runtime --check` | exit 0 (re-run by this review) | ✅ |
| Codex profiles (D-R1) | `env -u VIRTUAL_ENV poetry run python -m scripts.dev_tools.generate_codex_agent_variants --check` | exit 0 | ✅ |
| Tier classification (D-R2) | `env -u VIRTUAL_ENV poetry run python -m scripts.dev_tools.check_quality_tiers` | exit 0, 41 entries | ✅ |
| Rename guard | `pwsh -NoProfile -File scripts/product-rename/Invoke-ProductRenameGuard.ps1` | `PRODUCT_RENAME_GUARD_PASS: enforced=extension,python; full=false` (re-run by this review) | ✅ |

**Notes:** Format, lint, and type results are read from `evidence/qa-gates/final-qc-python-static.2026-12-06T14-38.md` and were not re-run. This review re-ran the lock check, the lock diff, the build `--check`, the guard, and the evidence-location validator, and re-read the final run's JUnit and JSON reports.

---

## CI Cross-check

No child pull request exists (fast mode, `child_ci: integration_only`), so no PR-head CI run exists. Each row compares with the local final-QC evidence for the check that CI would run; the integration pull request runs the CI checks themselves. Head column: the reviewed head. The final-QC runs executed on the tree of merge commit `88146674a`; the two later commits (`1316001c5`, `f68a2c3a1`) add only feature-folder files (`git diff --stat 88146674a f68a2c3a1`: 23 files, all under the feature folder), so the code under test is identical.

| Check | Claimed outcome | Claimed figure | Head | Source |
|-------|-----------------|----------------|------|--------|
| quality-checks / Black format check (Python) | pass | 0 findings, 992 files unchanged | f68a2c3a18f3a43b34a35cc40d714b2df38149ed | `.dev/active/1251-drm-harness-python-discovery-runtime/evidence/qa-gates/final-qc-python-static.2026-12-06T14-38.md` |
| quality-checks / Ruff lint (Python) | pass | 0 findings | f68a2c3a18f3a43b34a35cc40d714b2df38149ed | `.dev/active/1251-drm-harness-python-discovery-runtime/evidence/qa-gates/final-qc-python-static.2026-12-06T14-38.md` |
| quality-checks / Pyright type check (Python) | pass | 0 errors | f68a2c3a18f3a43b34a35cc40d714b2df38149ed | `.dev/active/1251-drm-harness-python-discovery-runtime/evidence/qa-gates/final-qc-python-static.2026-12-06T14-38.md` |
| quality-checks / Pytest (Python, full suite) | fail | 17125 passed, 21 failed (all pending integration), 6 skipped | f68a2c3a18f3a43b34a35cc40d714b2df38149ed | `.dev/active/1251-drm-harness-python-discovery-runtime/evidence/qa-gates/final-qc-pytest.2026-12-06T14-43.md` |
| quality-checks / Enforce Python coverage thresholds | pass | 97.96% lines, 95.38% branches; no changed production file below 85% / 75% | f68a2c3a18f3a43b34a35cc40d714b2df38149ed | `.dev/active/1251-drm-harness-python-discovery-runtime/evidence/qa-gates/coverage-comparison.2026-12-06T14-44.md` |
| Poetry lock check (`poetry check --lock`) | pass | exit 0; lock diff 3 lines | f68a2c3a18f3a43b34a35cc40d714b2df38149ed | re-run by this review; `.dev/active/1251-drm-harness-python-discovery-runtime/evidence/other/poetry-lock.remediation.2026-12-06T09-57.md` |
| Codex agent profile check (`generate_codex_agent_variants --check`) | pass | exit 0 | f68a2c3a18f3a43b34a35cc40d714b2df38149ed | `.dev/active/1251-drm-harness-python-discovery-runtime/evidence/other/executor-decisions.2026-12-06T13-57.md` |
| Tier classification (`check_quality_tiers`) | pass | 41 entries, 41 discovered projects | f68a2c3a18f3a43b34a35cc40d714b2df38149ed | `.dev/active/1251-drm-harness-python-discovery-runtime/evidence/other/executor-decisions.2026-12-06T13-57.md` |
| product-rename-guard / Product Rename Guard | pass | `enforced=extension,python; full=false` | f68a2c3a18f3a43b34a35cc40d714b2df38149ed | re-run by this review; `.dev/active/1251-drm-harness-python-discovery-runtime/evidence/other/marker-and-guard.2026-12-06T09-12.md` |

---

## 8. Gaps and Exceptions

### Identified Gaps

None blocking.

- **F3 (resolved):** see the executive summary.
- **F1 (resolved):** see section 5.

### Pending-integration verification (owner rule)

Rule: a failing node is pending integration only when its test file, or a data file it reads, is owned by another surface (resolved with `Get-ProductRenameSurfaceMap`), and the failure is a pre-rename token. This review:

1. Extracted the failing set from the final run's JUnit report (17152 cases, 21 failures, 0 errors) and diffed the sorted node ids against `pending-integration.2026-12-06T14-12.md`: identical.
2. Re-ran the surface classification (`Get-ProductRenameSurfaceMap` over the data loaded from `scripts/product-rename/rename-mapping.json` and `rename-surfaces.json`): every test file is `python`; every data file is `harness` or `residual`.
3. Read each failure message and the test source that loads the data file, and counted the pre-rename token in each data file.

| Node group (count) | Data file (surface) | Failure message | Token count | Verdict |
|---|---|---|---|---|
| `test_host_environment_contracts.py::test_local_workspace_uses_live_source_and_isolated_linux_dependencies` (1) | `.devcontainer/local/devcontainer.json` (residual) | `'/workspaces/drm-copilot' == '/workspaces/drm-harness'` | 8 | pending |
| `test_host_environment_contracts.py::test_development_node_workflow_matches_host_baseline[_drm-harness-extension-tests.yml]` (1) | `.github/workflows/_drm-copilot-extension-tests.yml` (residual) | `FileNotFoundError` for the renamed workflow name; the file exists only under its pre-rename name | file name | pending |
| `test_completion_gate_documentation_contracts.py` (2) | `.claude/agents/feature-review.md` (harness) | expects `mcp__drm-harness__validate_orchestration_artifacts`, finds `mcp__drm-copilot__...` | 2 | pending |
| `test_discovery_agent_contracts.py` (4 roles) | `.github/agents/<role>.agent.md` (harness) | `drmcopilotextension/...` != `drmharnessextension/...` | 6, 5, 5, 4 | pending |
| `test_discovery_publication_contracts.py` (4 roles) | `.github/agents/<role>.agent.md` (harness) | `declares no Copilot tools`; the test pattern matches `drmharnessextension/` and the files carry `drmcopilotextension/` | 6, 5, 5, 4 | pending |
| `test_orchestration_guardrail_contracts.py` (1) | `.claude/skills/feature-promotion-lifecycle/SKILL.md` (harness) | expects the `` `drm-harness` MCP tools `` sentence | 1 | pending |
| `test_execution_environment_brief_contracts.py` (1) | `.claude/skills/execution-environment/SKILL.md` (harness) | CI section lacks the `drm-harness-extension-tests` contexts | 3 | pending |
| `test_parallel_planner_surface_contracts.py` (1) | `.claude/agents/parallel-planner.md` (harness) | frontmatter lacks `mcp__drm-harness__validate_orchestration_artifacts` | 3 | pending |
| `test_orchestrator_direct_command_contracts.py` (4) | `.github/agents/orchestrator.agent.md` and its bundle mirror (harness) | expects `drmHarnessExtension.*` commands | 2, 2 | pending |
| `test_push_down_codex_and_agents_customizations.py::test_every_selected_pack_generates_identical_handoff_runtime_files` (1) | `extensions/drm-harness/resources/config/orchestration-handoff-registry.json` (harness) | expected `drm-harness.*` semantic tools are not a subset of the installed `drm-copilot.*` set | 2 | pending |
| `test_push_down_codex_and_agents_resource_contracts.py::test_codex_config_files_retain_full_drm_harness_transport` (1) | `.codex/config.toml` (harness) | `mcp_servers.drm-harness` table absent (`isinstance(None, dict)`); the file carries `mcp_servers.drm-copilot` | 17 | pending |

All 21 nodes satisfy the rule. No node fails for a reason other than a pre-rename token in another surface's file, and no covering node of a file this child owns is among them (the F1 covering tests pass: `f1-coverage.2026-12-06T14-33.md`, 31 passed).

### Approved Exceptions

- **21 pending-integration nodes:** non-blocking for the child under `child_ci: integration_only`; verified on the integration PR (S14, U10).
- **D-R2:** epic-level residual; zero QT008 findings on the synced head; not this item's defect.

### Removed/Skipped Tests

**None.** The final run deselected no node; 6 skips are the same as the baseline.

---

## 9. Summary of Changes

The branch uses the #1250 tool to rename the Python discovery runtime distribution and import package to `drm-harness-discovery` and `drm_harness_discovery`, regenerates the lock and the build manifest with their generators, and enables the python surface guard marker. Remediation cycle 1 regenerated the lock to meet spec S5. Remediation cycle 2 merged the integration branch (carrying #1256), resolved two conflicts to the ours side, and re-measured coverage.

---

## 10. Compliance Verdict

### Overall Status: ✅ COMPLIANT

Static checks, scope, the D-A pins, the guard, the lock diff limit, the build check, per-file coverage, and the pending-integration classification pass. No blocking finding remains. CI-dependent criteria S14, S15, and U10 stay pending integration CI and do not block the child.

---

### Policy-by-Policy Summary

#### General Code Change Policy (Section 2)
- ✅ Before Making Changes: plan, remediation plan, preflight present
- ✅ Design Principles: tool-only sweep; ours-side conflict resolution
- ✅ Module & File Structure: no file at or above 700 lines
- ✅ Naming, Docs, Comments: mechanical
- ✅ Toolchain Execution: static clean; full-suite failures limited to pending integration
- ✅ Summarize & Document: evidence complete

#### Language-Specific Code Change Policy (Section 3)

**For Python:**
- ✅ Tooling & Baseline: Black, Ruff, Pyright clean
- ✅ Python Design & Typing: unchanged
- ✅ Error Handling: unchanged

#### General Unit Test Policy (Section 1)
- ✅ Core Principles
- ✅ Coverage & Scenarios: 0 drops; no changed file below threshold
- ✅ Test Structure
- ✅ External Dependencies
- ✅ Policy Audit

#### Language-Specific Unit Test Policy (Section 4)

**For Python:**
- ✅ Framework & Scope
- ✅ Test Style & Structure
- ✅ Naming & Readability
- ✅ Toolchain

---

### Metrics Summary

- ✅ 17125 of 17152 full-suite cases passing; 21 failures, all pending integration; 6 skipped
- ✅ 97.96% line, 95.38% branch coverage over the measured packages
- ✅ 0 changed production files below 85% line / 75% branch
- ✅ All static checks passing
- ✅ Lock diff limited to 3 lines; `poetry check --lock` exit 0

---

### Recommendation

**Ready for merge into the integration branch.** Verify S14, S15, and U10 on the integration pull request.

---

## Appendix A: Test Inventory

### Complete Test List

Final QC full suite (all collected tests, 17152 cases, no deselection). The 21 pending-integration node ids are listed in `evidence/other/pending-integration.2026-12-06T14-12.md` and `pending-integration.2026-12-06T14-44.md`.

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

# Lock, build, and contract checks
env -u VIRTUAL_ENV poetry check --lock
env -u VIRTUAL_ENV poetry run python -m scripts.dev_tools.build_discovery_runtime --check
env -u VIRTUAL_ENV poetry run python -m scripts.dev_tools.generate_codex_agent_variants --check
env -u VIRTUAL_ENV poetry run python -m scripts.dev_tools.check_quality_tiers

# Evidence locations (run by this review)
env -u VIRTUAL_ENV poetry run python scripts/dev_tools/validate_evidence_locations.py --root .
```

**For PowerShell:**
```powershell
# Rename guard
pwsh -NoProfile -File scripts/product-rename/Invoke-ProductRenameGuard.ps1
```

**Review verification commands (read-only):**
```bash
git rev-list --parents -n1 88146674a
git show --remerge-diff 88146674a
git diff 88146674a^1 88146674a -- scripts/dev_tools/codex_native_converter/README.md tests/scripts/dev_tools/test_host_environment_contracts.py
git diff --stat 88146674a f68a2c3a1
git diff -U0 9c174e78a f68a2c3a1 -- poetry.lock
git diff --name-status -M 9c174e78a f68a2c3a1
```

---

**Audit Completed By:** feature-review agent
**Audit Date:** 2026-12-06
**Policy Version:** Current (as of audit date)
