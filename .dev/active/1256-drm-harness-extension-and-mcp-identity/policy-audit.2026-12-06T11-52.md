# Policy Compliance Audit: drm-harness-extension-and-mcp-identity (#1256)

**Audit Date:** 2026-12-06
**Code Under Test:** merge base `e866c466fe6eab1524b2ce60a8773a327213a9ba` of `origin/epic/drm-harness-rename-integration` and reviewed head `1ad990ecf380e5f38d0d0f35b414be546260525b`; the diff between them lists 2699 changed files (20691 insertions, 5637 deletions), of which 2027 are renames under `extensions/` produced by the rename tool.

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|----------|--------------|-------|-------------|-------------------|---------------------|-------------------|
| TypeScript | 5 new production files under `extensions/drm-harness/src/legacy-identity/`, `src/extension.ts` (+29/-17), tool-renamed and tool-rewritten files under `extensions/drm-harness/`, `packages/mcp-server`, root config | jest-extension P3 gate union: 48 suites, 710 tests | PASS at P3 gate (0 failed) | jest-extension 97.7% lines, 95.2% branches (`evidence/baseline/jest-extension.2026-12-06T08-48.md`) | 0% of the six new or changed production files have a recorded head figure (no final-QC artifact; no `extensions/drm-harness/coverage/lcov.info`) | FAIL - 0% of the five new files and `src/extension.ts` measured at the reviewed head (PA-2) |
| Python | 139 files modified (tests under `tests/scripts/dev_tools/`, 16 under `scripts/dev_tools/`), 0 added; every change is an equal-line token substitution (211 lines added, 211 deleted) | P3 gate pytest union: 424 passed | PASS (one node deselected as pending integration) | 98.03% lines, 95.52% branches (`evidence/baseline/pytest.2026-12-06T08-48.md`) | 98.03% lines, 95.52% branches, inferred (no full-suite head run; token substitution adds or removes no line or branch) | PASS - 0% new lines or branches (none exist); no `.py` file added |
| PowerShell | 789 `.ps1`/`.psm1` files renamed or modified; every change is an equal-line token substitution (764 added, 764 deleted) | P3 gate Pester union: 3900 cases | PASS (0 failed) | 97.04% lines (`evidence/baseline/pester.2026-12-06T09-01.md`) | FAIL - no full-suite PowerShell coverage run at the head; the only local file, `artifacts/pester/powershell-coverage.xml`, is from the P3 selection run and reads 25.53% lines over the whole population (PA-3) | PASS - 0% new lines (none exist); no PowerShell production code authored by hand |
| Bash | `.devcontainer/lib/workspace.sh`, `.devcontainer/post-create.sh`, two `.bats` files; each 1 or 2 equal-line token substitutions | covered by CI | not run locally | N/A - no kcov baseline in Phase 0 | N/A - no kcov run at head | N/A - 0 new lines; line structure unchanged; disposition PASS |
| C# | 0 files | N/A | N/A | N/A | N/A | N/A |

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: `.dev/active/1256-drm-harness-extension-and-mcp-identity/evidence/baseline/jest-extension.2026-12-06T08-48.md` and `jest-root.2026-12-06T08-48.md`
- TypeScript post-change coverage artifact: absent at the reviewed head (final QA loop [P4-T1] to [P4-T3] running concurrently; no `evidence/qa-gates/final-*` file existed at 2026-12-06T12-04)
- Python baseline coverage artifact: `.dev/active/1256-drm-harness-extension-and-mcp-identity/evidence/baseline/pytest.2026-12-06T08-48.md`
- PowerShell baseline coverage artifact: `.dev/active/1256-drm-harness-extension-and-mcp-identity/evidence/baseline/pester.2026-12-06T09-01.md`
- PowerShell post-change coverage artifact: `artifacts/pester/powershell-coverage.xml` written by the P3 phase-gate selection run (`evidence/qa-gates/phase-gate.P3.2026-12-06T11-50.md`); per-file figures only, not a repository-wide figure
- Per-language comparison summary: section 1.2.1

---

## Executive Summary

The branch moves `extensions/drm-copilot` to `extensions/drm-harness` and renames the extension, npm package, command and settings identities through `scripts/product-rename/Invoke-ProductRename.ps1 -Surface extension -Apply` (commit `6c5d51b5a`), regenerates three lock files, and adds a hand-written legacy-identity layer: a settings migration, deprecated command aliases, activation wiring, a coverage map, a README deprecation note, and the extension guard marker.

The review confirmed by direct comparison that the 884 non-identical paths of the apply commit equal the 882 paths listed in the apply report plus the report file itself and the `package.json` rename-pairing artifact (ED-9); hand edits outside that commit are confined to the plan's hand-written scope. All 31 pending-integration nodes were re-resolved against the committed surface map and meet the orchestrator's criterion. `Invoke-HarnessGeneration.ps1 -Check` (no drift) and `Invoke-ProductRenameGuard.ps1` (`PRODUCT_RENAME_GUARD_PASS: enforced=extension; full=false`) were re-run by this review and pass.

Three blocking findings remain: the README deprecation note misstates the previous-extension conflict case that the spec requires it to document (PA-1); TypeScript coverage for the new production files has not been measured at the reviewed head (PA-2); and PowerShell repo-wide coverage has no full-suite measurement at the head, so the only local file is a selection run reading 25.53% (PA-3).

**Policy documents evaluated:**
- PARTIAL `general-unit-test.md` (TypeScript coverage not measured at head)
- PASS `general-code-change.md`
- PASS `quality-tiers.md` (extension project is T3; no property-test or mutation obligation)
- PASS `tonality.md`

**Language-specific policies evaluated:**
- PARTIAL TypeScript (`typescript.md`; coverage evidence absent)
- PASS Python (`python.md`; tool token substitutions only, no new Python)
- PARTIAL PowerShell (`powershell.md`; tool token substitutions only; repo-wide coverage FAIL until a full-suite run exists, PA-3)
- PASS Bash (token substitutions only)
- N/A C# (zero changed files)

**Temporary artifacts cleanup:**
- PASS Executor helper scripts are referenced as `SCRATCH/exec/...` and none is in the branch diff.
- PASS No ongoing tooling script was added outside the plan.

## Rejected Scope Narrowing

None. The caller prompt asked for the full range `e866c466f..1ad990ecf` and instructed the review to read phase-gate evidence instead of running test suites, because the final QA loop runs concurrently in the same worktree. That instruction does not narrow the audit scope or exempt any language; every language with changed files carries an explicit PASS or FAIL coverage verdict above.

## Evidence Location Compliance

- Scan of the branch diff for paths under `artifacts/baselines/`, `artifacts/qa/`, `artifacts/evidence/`, and `artifacts/coverage/`: zero paths.
- `poetry run python scripts/dev_tools/validate_evidence_locations.py --root .`: exit 0.
- Every evidence file of this branch is under `.dev/active/1256-drm-harness-extension-and-mcp-identity/evidence/{baseline,other,qa-gates}/`.
- Append-only check: in the feature folder only `plan.2026-11-28T21-25.md`, `spec.md`, and `user-story.md` carry status `M`; every evidence file has status `A`. Superseded evidence (`phase-gate.P1.2026-12-06T10-27.md`, `premise-falsified.*`) is retained unchanged.
- `EVIDENCE_LOCATION_OVERRIDE_REJECTED`: none required.
- Result: PASS.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Independence** | PASS | New tests build in-memory mementos and configuration doubles per test (`test/legacy-identity/activation-test-doubles.ts`); the P3 union ran 710 jest-extension tests in parallel with 0 failures (`phase-gate.P3.2026-12-06T11-50.md`). |
| **Isolation** | PASS | One planner, adapter, registrar, activation, and wiring behavior per `it`. |
| **Fast Execution** | PASS | P2 gate: 9 suites, 67 tests; P3 gate: 48 suites, 710 tests. |
| **Determinism** | PASS | Grep of the new tests for `setTimeout`, `Date.now`, `tmpdir`, `mkdtemp`, `writeFileSync`: no match. The migration promise is awaited, not timed. |
| **Readability and Maintainability** | PASS | Test titles carry the AC id they verify (for example `AC-26 and US-AC-6: ...`). |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Baseline Coverage Documented** | PASS | Phase 0 baselines for jest-extension, jest root, pytest, and Pester carry per-file figures. |
| **No Coverage Regression** | PASS | Python, PowerShell, and Bash changes are equal-line token substitutions; no executable line or branch was added or removed. TypeScript: see the next row. |
| **Changed Files Meet Thresholds** | FAIL | Root `CLAUDE.md` states no coverage threshold, so the defaults govern (85% line, 75% branch). No per-file figure for `src/legacy-identity/*.ts` or `src/extension.ts` exists at the reviewed head. |
| **New Code Coverage** | FAIL | Five new TypeScript production files have per-file thresholds in `jest.legacy-identity-coverage.json` but no recorded coverage run (task checks and phase gates ran without `--coverage`). |
| **Comprehensive Coverage** | PASS | Each planner reason, each adapter outcome, each alias behavior, and both old-extension branches have a named test. |
| **Positive Flows** | PASS | Global and Workspace copy cases (AC-18, AC-19, US-AC-1, US-AC-2); alias forwarding (AC-28). |
| **Negative Flows** | PASS | `new-key-set`, `old-key-unset`, `already-migrated`; `rejects when inspect throws`. |
| **Edge Cases** | PASS | Multi-root folder value (AC-22, US-AC-4); one marker present (`a present Global marker skips only the Global scope`). |
| **Error Handling** | PASS | `update` rejection logged with key and target, marker unset, retried (AC-26, US-AC-6). |
| **Concurrency** | N/A | Sequential awaits inside one activation. |
| **State Transitions** | PASS | Run-once marker transitions pending to migrated and pending to failed (US-AC-5, US-AC-6). |

### 1.2.1 Per-Language Coverage Comparison

- TypeScript: Baseline: jest-extension 97.7% lines (78049/79882), 95.2% branches (12556/13189). Post-change: 0% of the six new or changed production files carry a recorded figure at `1ad990ecf`; no coverage run exists at the head. Change: not computable until a coverage run exists. New/changed-code coverage: 0% of `src/legacy-identity/command-aliases.ts`, `legacy-identity-activation.ts`, `legacy-identity-map.ts`, `settings-migration-plan.ts`, `settings-migration.ts`, and `src/extension.ts` measured. Disposition: FAIL (blocking finding PA-2). Evidence: `evidence/baseline/jest-extension.2026-12-06T08-48.md`; task checks and phase gates P2 and P3 ran Jest without `--coverage`.
- Python: Baseline: 98.03% lines (35429/36140), 95.52% branches (13124/13740). Post-change: 98.03% lines, 95.52% branches, inferred; the branch changes 139 Python files by 211 equal-line token substitutions, adds none, and adds or removes no line or branch. Change: 0.00 points (inferred). New/changed-code coverage: 0% new lines (no new executable line exists). Disposition: PASS. Evidence: `evidence/baseline/pytest.2026-12-06T08-48.md`; `git diff --numstat` 211/211; CI `Enforce Python coverage thresholds` pending integration CI.
- PowerShell: Baseline: 97.04% lines (51409/52978). Post-change: 25.53% lines in the only local coverage file, which the P3 phase-gate selection run wrote and which therefore supplies per-file figures only; no full-suite repo-wide figure exists at the head. 789 files are renamed or modified by 764 equal-line token substitutions with no line added, so no regression is expected, but the repo-wide figure has not been measured. Change: not computable until a full-suite run exists. New/changed-code coverage: 0% new lines (no new executable line exists). Pester measures no branch coverage. Disposition: FAIL (blocking finding PA-3). Evidence: `evidence/baseline/pester.2026-12-06T09-01.md`; `git diff --numstat` 764/764; P3 gate 3900 cases, 0 failed.
- Bash: two `.devcontainer` scripts and two `.bats` files, one or two equal-line token substitutions each; no kcov baseline exists. Disposition: PASS. Evidence: `git diff --numstat` 1/1 and 2/2 per file.
- C#: zero changed files; N/A.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Clear Failure Messages** | PASS | Table-driven planner cases name each case; adapter tests assert exact log lines. |
| **Arrange-Act-Assert Pattern** | PASS | Sampled `settings-migration.test.ts` and `command-aliases.test.ts`. |
| **Document Intent** | PASS | File headers cite issue #1256 and the AC ids. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Avoid External Dependencies** | PASS | The production modules import nothing from `vscode`; the host is injected. |
| **Use Mocks/Stubs** | PASS | Inline `vscode` factories and in-memory mementos. |
| **Environment Stability** | PASS | No temporary-file API in any new or updated test. |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Pre-submission Review** | PASS | This audit. |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Clarify the objective** | PASS | `spec.md` version 1.6 Overview and Behavior. |
| **Read existing change plans** | PASS | Research `research/2026-11-29T02-45-...-research.md` adopted by the spec. |
| **Document the plan** | PASS | `plan.2026-11-28T21-25.md`; P0 to P3 tasks checked. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Simplicity first** | PASS | Five small modules (67 to 156 lines). |
| **Reusability** | PASS | Command and settings pairs derive from one suffix list each (`buildLegacyIdentityPairs`). |
| **Extensibility** | PASS | Pairs are injectable (`pairs?` option) with defaults. |
| **Separation of concerns** | PASS | Pure planner `settings-migration-plan.ts` separated from the adapter `settings-migration.ts`; host injected through `LegacyIdentityHost`. |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Cohesive modules** | PASS | One concern per file. |
| **At or below the 800-line hard limit** | PASS | Logical line counts (`@(Get-Content).Count`) of every added or modified covered file: none above 800. `src/extension.ts` is 460 lines; `extensions/drm-harness/jest.config.cjs` is below 700. Six tool-moved files are at or above 700 (Warning rows in the code review). `config/file-size-baseline.json` is unchanged and its `files` map is empty. |
| **Public vs internal** | PASS | Only `activateLegacyIdentity` is consumed by `extension.ts`. |
| **No circular dependencies** | PASS | `legacy-identity-map` <- planner <- adapter <- activation; `command-aliases` <- activation. |

Tier classification: `quality-tiers.yml` exists; the tool rewrote its project path to `extensions/drm-harness` (T3). No project is unclassified. Result: PASS.

Documentation Surface Check: `docs/documentation-estate/docs-profile.json` is absent on the branch head, so the check is not applicable and produces no finding.

Hand-written scope: commits other than `6c5d51b5a` (apply) and `95c3dfa71` (lock files) touch only `scripts/product-rename/rename-*.json` (X-10 to X-13, D-19), `scripts/product-rename/enforced/extension.json`, `extensions/drm-harness/src/legacy-identity/**`, `src/extension.ts`, `jest.config.cjs` (one `require` and one spread), `jest.legacy-identity-coverage.json`, `README.md`, new tests, the test harness, and the nine activation callers. In `6c5d51b5a`, the non-identical paths equal the apply report's `## Files` and `## Cross-Surface References` lists plus the report itself; the only non-tool edit is the one regenerated ledger line recorded in `ledger-regeneration.2026-12-06T09-53.md`. No file under `tests/scripts/product-rename/` changed. Result: PASS.

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Descriptive names** | PASS | `planSettingsMigration`, `registerLegacyCommandAliases`, `activateLegacyIdentity`. |
| **Docs/docstrings** | PARTIAL | TSDoc on every export. The README deprecation note misstates the previous-extension case (PA-1). |
| **Comment why, not what** | PASS | The only `catch` carries a comment stating why it is narrow. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|------------|--------|----------|
| **1. Formatting** | PASS | P3 gate: Prettier "All matched files use Prettier code style!"; PowerShell FORMAT_WOULD_CHANGE=0; Black unchanged. |
| **2. Linting** | PASS | ESLint 0, PSScriptAnalyzer 0, Ruff clean (P1, P2, P3 gates). |
| **3. Type checking** | PASS | tsc 0 errors; Pyright 0 errors. |
| **4. Architecture boundaries** | N/A | No `.dependency-cruiser.cjs` in the repository (same at Phase 0). |
| **5. Unit tests** | PASS | P3 gate union green; P1 gate green apart from the 31 listed pending-integration nodes, each verified in section 8. |
| **6. Contract checks** | PASS | Reviewer re-ran `Invoke-HarnessGeneration.ps1 -Check` (no drift) and `Invoke-ProductRenameGuard.ps1` (exit 0). |
| **7. Integration tests** | PENDING | Integration CI on the epic integration pull request (`child_ci: integration_only`). |
| **Full toolchain loop** | PARTIAL | The final QA loop ([P4-T1] to [P4-T3]) had not produced evidence at review time. |
| **Explicit reporting** | PASS | Every evidence file carries Command, EXIT_CODE, and Output Summary. |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Summarize changes** | PASS | Commit subjects name each task. |
| **Design choices explained** | PASS | ED-1 to ED-19 and two orchestrator decisions. |
| **Update supporting documents** | PARTIAL | README updated; one sentence inaccurate (PA-1). |
| **Provide next steps** | PASS | Pending-integration list names the owning child of each node. |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3A: TypeScript Code Change Policy Compliance

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Strong typing** | PASS | No `any`, no `as` assertion in the five new modules; `unknown` for values. |
| **ES modules** | PASS | ES imports; the only `require` is in `jest.config.cjs` (CommonJS config file, existing pattern). |
| **Error handling** | PASS | Only the `update` call is caught, logged with key and target, and reported as failure; other failures propagate. |
| **Floating promises** | PASS with note | `void legacyIdentity.migration` and `void showWarningMessage(...)` are spec-mandated; see code review CR-3. |
| **No suppressions** | PASS | No `eslint-disable` or `@ts-` directive in the new files. |
| **No new dependencies** | PASS | Lock-file regeneration changes only the package names (`lock-regeneration.2026-12-06T09-56.md`). |

### Section 3B: PowerShell Code Change Policy Compliance

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Formatting and linting** | PASS | See 2.5. |
| **Hand-written PowerShell** | N/A | No PowerShell file was edited by hand; all changes are tool token substitutions. |

### Section 3C: Python Code Change Policy Compliance

| Requirement | Status | Evidence |
|------------|--------|----------|
| **No new Python** | PASS | `git diff -M --diff-filter=A -- '*.py'`: zero files. |
| **Formatting, lint, types** | PASS | Black, Ruff, Pyright clean at P3. |

### Section 3D: JSON Configuration

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Tool data edits** | PASS | X-10 to X-13 and the D-19 split-form pairs are present in `rename-surfaces.json` and `rename-mapping.json`; the #1250 rule cases R1, R3, R7, R8, R10 passed (`task-check.P1-T1`, `rename-apply-record`). |
| **Guard marker** | PASS | `scripts/product-rename/enforced/extension.json` holds exactly `schema_version` 1 and `surface` `extension`. |

---

## 4. Language-Specific Unit Test Policy Compliance

### Section 4A: TypeScript Unit Test Policy Compliance

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Use Jest** | PASS | `@jest/globals`. |
| **File naming and location** | PASS | `test/legacy-identity/*.test.ts` mirrors `src/legacy-identity/`. |
| **No temporary files** | PASS | Grep confirms. |
| **Coverage** | FAIL | Not measured at head (PA-2). |

### Section 4B: PowerShell Unit Test Policy Compliance

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Pester through PoshQC** | PASS | Launcher `pester` suite; no PowerShell test was hand-edited. |

---

## 5. Test Coverage Detail

### test/legacy-identity/settings-migration-plan.test.ts (212 lines)

Table-driven cases for AC-18 to AC-23 plus a one-marker case, run over every settings pair. Status: PASS at P2 and P3 gates.

### test/legacy-identity/settings-migration.test.ts (346 lines)

US-AC-1 to US-AC-7, AC-24 to AC-26, and `rejects when inspect throws`. Status: PASS.

### test/legacy-identity/command-aliases.test.ts (176 lines)

AC-28 to AC-30, AC-32, and the per-alias registration count. Status: PASS.

### test/legacy-identity/legacy-identity-activation.test.ts, test/extension.legacy-identity-wiring.test.ts, test/extension.test.ts

Activation with the old extension present and absent (AC-33), ordering of registration, disposables pushed to subscriptions, migration promise not awaited by `activate`. Status: PASS.

## 6. Test Execution Metrics

| Metric | Value | Status |
|--------|-------|--------|
| jest-extension tests (P3 union) | 710 passed, 0 failed | PASS |
| pytest (P3 union) | 424 passed, 1 node deselected (pending integration) | PASS |
| Pester (P3 union) | 3900 cases, 0 failed | PASS |
| Pending-integration nodes | 31 (Pester 4, jest-extension 26, pytest 1); all verified against the criterion | PASS |
| Code Coverage (TypeScript new files) | not measured | FAIL |

---

## 7. Code Quality Checks

**For TypeScript:**

| Check | Command | Result | Status |
|-------|---------|--------|--------|
| Prettier | `prettier --check` (extension and root) | all files formatted | PASS |
| ESLint | `eslint` (extension and root) | 0 findings | PASS |
| tsc | `tsc --noEmit` | 0 errors | PASS |
| Jest | launcher `jest-extension` P3 union | 710 passed | PASS |

**For PowerShell, Python:** format, lint, and type stages clean at P3 (see 2.5).

Direct checks made in this review: ownership of all 31 pending-integration test and data files resolved with `Get-ProductRenameSurfaceMap` over the committed data; token presence confirmed in each owning file; apply-commit path set compared with the apply report; harness-generation drift check and rename guard re-run; logical line counts of all changed covered files; zero added `.py` files.

---

## CI Cross-check

| Check | Claimed outcome | Claimed figure | Head | Source |
|-------|-----------------|----------------|------|--------|
| TypeScript format, lint, typecheck | pass | Prettier clean, ESLint 0, tsc 0 | `1ad990ecf` | `evidence/qa-gates/phase-gate.P3.2026-12-06T11-50.md` |
| jest-extension unit (P3 union) | pass | 48 suites, 710 tests, 0 failed | `1ad990ecf` | `evidence/qa-gates/phase-gate.P3.2026-12-06T11-50.md` |
| TypeScript coverage (new files) | fail | not measured at head | `1ad990ecf` | no final-QC artifact at review time |
| PowerShell format and lint | pass | FORMAT_WOULD_CHANGE=0, ANALYZE_FINDINGS=0 | `1ad990ecf` | `evidence/qa-gates/phase-gate.P3.2026-12-06T11-50.md` |
| Pester (P3 union) | pass | 3900 cases, 0 failed | `1ad990ecf` | `evidence/qa-gates/phase-gate.P3.2026-12-06T11-50.md` |
| PowerShell repo-wide coverage | fail | 25.53% lines in the P3 selection-run file; no full-suite figure at head | `1ad990ecf` | `artifacts/pester/powershell-coverage.xml` (selection run); baseline 97.04% in `evidence/baseline/pester.2026-12-06T09-01.md` |
| Python format, lint, typecheck | pass | Black unchanged, Ruff clean, Pyright 0 | `1ad990ecf` | `evidence/qa-gates/phase-gate.P3.2026-12-06T11-50.md` |
| pytest (P3 union) | pass | 424 passed | `1ad990ecf` | `evidence/qa-gates/phase-gate.P3.2026-12-06T11-50.md` |
| Harness generation `-Check` | pass | `harness-generation: no drift` | `1ad990ecf` | re-run by this review |
| Product rename guard | pass | `PRODUCT_RENAME_GUARD_PASS: enforced=extension; full=false` | `1ad990ecf` | re-run by this review; `evidence/other/rename-guard.2026-12-06T11-41.md` |
| Enforce Python coverage thresholds | pass | 98.03% lines, 95.52% branches at Phase 0; CI run pending | `1ad990ecf` | `evidence/baseline/pytest.2026-12-06T08-48.md`; no CI run on this epic-child head |

Integration CI (`vsce package`, `npm pack`, extension test job on Windows and Ubuntu, NPM Audit Gate, and the 31 pending-integration nodes) has not run on this head; it runs on the epic integration pull request under `child_ci: integration_only` and is not relied on by any PASS verdict above.

---

## 8. Gaps and Exceptions

### Identified Gaps

- **PA-1 (blocking):** `extensions/drm-harness/README.md` line 45 states that when the previous extension is installed after the new extension activates, the aliases are not registered. The code checks `getExtension("DanMoisan.drm-copilot")` once at activation (`command-aliases.ts`), so in that session the aliases are already registered and, as `spec.md` `## Constraints & Risks` states, the previous extension's activation fails on its own command ids. The spec requires the README note to document that failure; the note documents the opposite. AC-37's fixed tokens are present, so AC-37 is met literally.
- **PA-3 (blocking):** PowerShell repo-wide line coverage is not measured by a full-suite run at the reviewed head. The only local file, `artifacts/pester/powershell-coverage.xml` (written by the P3 selection run at 11:50 UTC), reads 25.53% lines across the whole population, because the selection exercised a subset of tests. The `validate-feature-review-coverage` stop hook reads that file as the repo-wide figure. Every PowerShell change in the diff is an equal-line token substitution (764/764), so no regression is expected; the final-QC full Pester run must still record the repo-wide figure (baseline 97.04%).
- **PA-2 (blocking):** TypeScript coverage for the five new production files and `src/extension.ts` is not measured at the reviewed head (AC-35). Task checks and phase gates ran Jest without `--coverage`; the extension coverage folder holds only the Phase 0 `coverage-summary.json`.
- Pending-integration verification (non-blocking, verified): each of the 31 nodes in `pending-integration.2026-12-06T10-33.md` meets the criterion of `orchestrator-decision.2026-12-06T10-29.md`:
  - Nodes 1, 2: test files `Invoke-FullRelease.Tests.ps1` and `Invoke-MarketplacePublish.Tests.ps1` resolve to `release`; they hold `extensions[\\/]drm-copilot` at lines 99, 118, 120 and 79.
  - Nodes 3, 4: test file resolves to `extension` (X-13); it reads `scripts/dev-tools/SideloadedExtensionPublish.psm1` (`release`), which holds `drm-copilot-{0}.vsix` at line 407 while the test expects `drm-harness-*.vsix`.
  - Nodes 5 to 16: both test files resolve to `push-down` (extension `exclude` globs `extensions/*/test/*push-down*`) and hold `drmCopilotExtension.` command ids.
  - Nodes 17 to 20: test resolves to `extension` and expects `mcp__drm-harness__`; the four read files resolve to `harness` and hold `mcp__drm-copilot__resolve_additive_index_conflicts`.
  - Nodes 21 to 28: test resolves to `extension`; fixture `semantic-mcp-alias-cases.json` resolves to `harness` and holds `drm-copilot.` semantic ids and `mcp__drm-copilot__` transport ids (not a CC-d protected span, so the harness run rewrites them).
  - Nodes 29, 30: test resolves to `extension` and was rewritten to `C:/Users/operator/drm-harness`; the two fixtures resolve to `residual` and hold `C:/Users/operator/drm-copilot`.
  - Node 31: test resolves to `extension` and names `drm_harness_discovery`; the package directory resolves to `python` and is still `drm_copilot_discovery/`.
  - The owning children (#1251 python, #1252 harness, #1253 push-down, #1254 release, #1257 residual) are recorded in the decision as depending on #1256 or being the python surface. No listed node fails the criterion.
- Non-blocking observation: AC-36 is checked in `spec.md`, but `test/extension.push-down-claude-customizations.test.ts` (an `activate` caller) is excluded locally as pending integration, and the two integration-lane callers run only in CI. AC-36 is therefore fully verifiable only on integration CI; this review records it as pending CI in the feature audit and does not alter the checkbox.
- Non-blocking observation: ED-18 reads AC-37's "no other old-name token" as excluding committed protected spans; the README holds `drmoisan/drm-copilot` (X-1 span) at line 317. The reading is consistent with the Non-Goal of not renaming CC-d identifiers.
- Owner directives: the caller relayed standing repository rules as text outside a recorded `Owner directives:` block with `OD-` ids. Under the `owner-directives` skill they are not directives; no `OWNER-DIRECTIVE-DECISION:` line is required. The review followed them (no code edits, no test-suite runs, no absolute paths, no Python added).

### Approved Exceptions

- Pending-integration deselection of 31 nodes under `orchestrator-decision.2026-12-06T09-28.md` and `orchestrator-decision.2026-12-06T10-29.md`, verified above.

### Removed/Skipped Tests

**None.** No test was removed, edited to pass, or tagged `[expect-fail]`.

---

## 9. Summary of Changes

Moves the extension folder and renames the extension, npm package, command and settings prefixes, MCP server name and provider id through the rename tool with cross-surface follow-through; regenerates lock files and one ledger record; adds a one-time settings migration, deprecated command aliases with old-extension detection, activation wiring, a coverage map, a README deprecation note, and the extension guard marker.

---

## 10. Compliance Verdict

### Overall Status: REMEDIATION REQUIRED

Three blocking findings: PA-1 (README note misstates the conflict case), PA-2 (TypeScript coverage not measured at head), and PA-3 (PowerShell repo-wide coverage FAIL: no full-suite figure at head; selection-run file reads 25.53%).

### Policy-by-Policy Summary

- PASS General Code Change Policy: design, hand-written scope, file sizes, toolchain stages 1 to 6.
- PARTIAL General Unit Test Policy: scenario completeness and determinism PASS; TypeScript coverage not measured.
- PASS Python, Bash: tool token substitutions only; no new Python.
- FAIL PowerShell repo-wide coverage: no full-suite measurement at the head (PA-3); code changes are tool token substitutions only.
- PASS Evidence location and append-only rules.
- PASS Documentation Surface Check: not applicable.

### Recommendation

**Remediate PA-1, PA-2, and PA-3, then re-audit.** Integration-CI-dependent criteria remain pending for the epic integration pull request.

## Appendix A: Test Inventory

- `extensions/drm-harness/test/legacy-identity/legacy-identity-map.test.ts` (new): pairs, prefixes, alias suffix set equals `contributes.commands` suffixes (AC-27).
- `extensions/drm-harness/test/legacy-identity/legacy-identity-coverage.test.ts` (new): coverage map entries and merge.
- `extensions/drm-harness/test/legacy-identity/settings-migration-plan.test.ts` (new): planner.
- `extensions/drm-harness/test/legacy-identity/settings-migration.test.ts` (new): adapter.
- `extensions/drm-harness/test/legacy-identity/command-aliases.test.ts` (new): registrar.
- `extensions/drm-harness/test/legacy-identity/legacy-identity-activation.test.ts` (new): activation entry.
- `extensions/drm-harness/test/legacy-identity/readme-deprecation-note.test.ts` (new): README note.
- `extensions/drm-harness/test/legacy-identity/guard-marker.test.ts` (new): marker key set.
- `extensions/drm-harness/test/legacy-identity/activation-test-doubles.ts` (new): shared doubles.
- `extensions/drm-harness/test/extension.legacy-identity-wiring.test.ts` (new): wiring.
- Nine activation callers and `extension-test-harness.ts` (modified): legacy-identity doubles.

## Appendix B: Toolchain Commands Reference

Commands re-run by this review are marked; the others are as recorded in the evidence artifacts.

```powershell
# Re-run by this review (check-only)
pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check
pwsh -NoProfile -File scripts/product-rename/Invoke-ProductRenameGuard.ps1
env -u VIRTUAL_ENV poetry run python scripts/dev_tools/validate_evidence_locations.py --root .

# Recorded in evidence (phase gates)
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension <union files>
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <union>
env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --deselect <node 31> <union>
```

---

**Audit Completed By:** feature-review agent
**Audit Date:** 2026-12-06
**Policy Version:** Current (as of audit date)
