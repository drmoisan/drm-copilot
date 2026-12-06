# Policy Compliance Audit: drm-harness-extension-and-mcp-identity (#1256)

**Audit Date:** 2026-12-06
**Code Under Test:** merge base `e866c466fe6eab1524b2ce60a8773a327213a9ba` of `origin/epic/drm-harness-rename-integration` and reviewed code head `2d2e7c6531e571143bba475517bbce624a0af6ba`; branch tip `29cb957b044bfda121064978ea8373fc67764398` adds only feature-folder evidence after the code head (`git diff --name-status 2d2e7c653 29cb957b0`: every path is an added file under `.dev/active/1256-drm-harness-extension-and-mcp-identity/` or a modified `plan`, `spec.md`, or `user-story.md`). The diff from the merge base lists 2699 changed files, of which 2027 are renames under `extensions/` produced by the rename tool.
**Review Type:** Re-audit after remediation cycle 1 (light) of `remediation-inputs.2026-12-06T11-52.md` (findings F1, F2, F3).

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|----------|--------------|-------|-------------|-------------------|---------------------|-------------------|
| TypeScript | 5 new production files under `extensions/drm-harness/src/legacy-identity/`, `src/extension.ts` (+29/-17), tool-renamed and tool-rewritten files under `extensions/drm-harness/`, `packages/mcp-server`, root config; README test updated by `2d2e7c653` | jest-extension final QC: 443 suites, 7280 tests; root jest final QC: 446 suites, 7297 tests | PASS apart from the 14 listed pending-integration nodes 17 to 30 (raw exit 1, accounted for) | jest-extension 97.7% lines, 95.2% branches (`evidence/baseline/jest-extension.2026-12-06T08-48.md`) | jest-extension 97.68% lines, 95.18% branches; root jest 98.48% lines, 94.85% branches (`evidence/qa-gates/final-qc-jest-extension.2026-12-06T13-04.md`, `final-qc-jest-root.2026-12-06T13-04.md`) | PASS - 100% lines of the five new modules (branches 100%, `settings-migration.ts` 96%); `src/extension.ts` 97.17% lines, 88.46% branches |
| Python | 139 files modified (tests under `tests/scripts/dev_tools/`, 16 under `scripts/dev_tools/`), 0 added; every change is an equal-line token substitution (211 lines added, 211 deleted) | pytest final QC: 17145 passed, 6 skipped, 0 failed | PASS (node 31 deselected as pending integration) | 98.03% lines, 95.52% branches (`evidence/baseline/pytest.2026-12-06T08-48.md`) | 98.03% lines, 95.52% branches (`evidence/qa-gates/final-qc-pytest.2026-12-06T13-04.md`) | PASS - 0% new lines or branches (none exist); no `.py` file added |
| PowerShell | 789 `.ps1`/`.psm1` files renamed or modified; every change is an equal-line token substitution (764 added, 764 deleted) | Pester final QC full suite: 33934 cases, 33912 passed, 4 failed, 18 skipped | PASS apart from the 4 listed pending-integration nodes 1 to 4 (raw exit 1, accounted for) | 97.04% lines (`evidence/baseline/pester.2026-12-06T09-01.md`) | 97.04% lines (51409/52978), full-suite run (`evidence/qa-gates/final-qc-pester.2026-12-06T13-04.md`; reviewer re-read the report-level `LINE` counter of `artifacts/pester/powershell-coverage.xml`) | PASS - 0% new lines (none exist); no PowerShell production code authored by hand |
| Bash | `.devcontainer/lib/workspace.sh`, `.devcontainer/post-create.sh`, two `.bats` files; each 1 or 2 equal-line token substitutions | covered by CI | not run locally | N/A - no kcov baseline in Phase 0 | N/A - no kcov run at head | N/A - 0 new lines; line structure unchanged; disposition PASS |
| C# | 0 files | N/A | N/A | N/A | N/A | N/A |

### Coverage Evidence Checklist

- TypeScript baseline coverage artifact: `.dev/active/1256-drm-harness-extension-and-mcp-identity/evidence/baseline/jest-extension.2026-12-06T08-48.md` and `jest-root.2026-12-06T08-48.md`
- TypeScript post-change coverage artifact: `.dev/active/1256-drm-harness-extension-and-mcp-identity/evidence/qa-gates/final-qc-jest-extension.2026-12-06T13-04.md` and `final-qc-jest-root.2026-12-06T13-04.md`; reviewer cross-read `coverage/coverage-summary.json` (root run, 13:03 UTC) for the six files
- Python baseline coverage artifact: `.dev/active/1256-drm-harness-extension-and-mcp-identity/evidence/baseline/pytest.2026-12-06T08-48.md`
- Python post-change coverage artifact: `.dev/active/1256-drm-harness-extension-and-mcp-identity/evidence/qa-gates/final-qc-pytest.2026-12-06T13-04.md`
- PowerShell baseline coverage artifact: `.dev/active/1256-drm-harness-extension-and-mcp-identity/evidence/baseline/pester.2026-12-06T09-01.md`
- PowerShell post-change coverage artifact: `.dev/active/1256-drm-harness-extension-and-mcp-identity/evidence/qa-gates/final-qc-pester.2026-12-06T13-04.md`; `artifacts/pester/powershell-coverage.xml` (merged from the eight shards of the full run; `artifacts/test-execution/run-scope.pester.json` records `scope: full`, 12:47:58 to 12:59:41 UTC)
- Per-language comparison summary: section 1.2.1 and `.dev/active/1256-drm-harness-extension-and-mcp-identity/evidence/qa-gates/coverage-comparison.2026-12-06T13-04.md`

---

## Executive Summary

The branch moves `extensions/drm-copilot` to `extensions/drm-harness` and renames the extension, npm package, command and settings identities through `scripts/product-rename/Invoke-ProductRename.ps1 -Surface extension -Apply`, regenerates three lock files, and adds a hand-written legacy-identity layer: a settings migration, deprecated command aliases, activation wiring, a coverage map, a README deprecation note, and the extension guard marker.

This re-audit verified the three findings of `remediation-inputs.2026-12-06T11-52.md`:

- F1 (README conflict sentence): resolved by commit `2d2e7c653`. The section now states both cases, and the README test requires the failure statement. It matches `spec.md` `## Constraints & Risks` and `command-aliases.ts` line 49 (single `getExtension` check at activation).
- F2 (TypeScript per-file coverage): resolved. The final-QC jest-extension run at `2d2e7c653` records all six files at or above threshold, and every `coverageThreshold` entry passed.
- F3 (PowerShell repo-wide coverage): resolved. The final-QC full Pester run records 97.04% lines, equal to the baseline, and the reviewer re-read the same figure from the merged coverage file.

Every non-zero raw launcher exit is accounted for by listed pending-integration nodes. Pester's 4 failures were re-derived by the reviewer from `artifacts/pester/pester-junit.xml` and are exactly nodes 1 to 4. No finding requires remediation.

**Policy documents evaluated:**
- PASS `general-unit-test.md`
- PASS `general-code-change.md`
- PASS `quality-tiers.md` (extension project is T3; no property-test or mutation obligation)
- PASS `tonality.md`

**Language-specific policies evaluated:**
- PASS TypeScript (`typescript.md`)
- PASS Python (`python.md`; tool token substitutions only, no new Python)
- PASS PowerShell (`powershell.md`; tool token substitutions only)
- PASS Bash (token substitutions only)
- N/A C# (zero changed files)

**Temporary artifacts cleanup:**
- PASS Executor helper scripts are referenced as `SCRATCH/exec/...` and none is in the branch diff.
- PASS No ongoing tooling script was added outside the plan.

## Rejected Scope Narrowing

None. The caller prompt named the reviewed head `2d2e7c653` and the merge base, and asked the review to read final-QC evidence instead of running test suites. That instruction does not narrow the audit scope or exempt any language. The audit covers the full range `e866c466f..2d2e7c653` plus the evidence-only commits to `29cb957b0`, and every language with changed files carries an explicit coverage verdict above.

## Evidence Location Compliance

- Scan of the branch diff for paths under `artifacts/baselines/`, `artifacts/qa/`, `artifacts/evidence/`, and `artifacts/coverage/`: zero paths.
- `env -u VIRTUAL_ENV poetry run python scripts/dev_tools/validate_evidence_locations.py --root .`: exit 0 (re-run by this review).
- Every evidence file of this branch is under `.dev/active/1256-drm-harness-extension-and-mcp-identity/evidence/{baseline,other,qa-gates}/`.
- Append-only check: `git diff --name-status e866c466f 29cb957b0 -- .dev/active/1256-drm-harness-extension-and-mcp-identity/` shows status `M` only for `plan.2026-11-28T21-25.md`, `spec.md`, and `user-story.md`; every evidence file has status `A`. Superseded evidence, including the pass-1 to pass-3 final-QC files stamped `2026-12-06T12-31`, `12-32`, `12-33`, and `12-36`, is retained unchanged. The prior review set `*.2026-12-06T11-52.md` is unchanged.
- `EVIDENCE_LOCATION_OVERRIDE_REJECTED`: none required.
- Result: PASS.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Independence** | PASS | New tests build in-memory mementos and configuration doubles per test (`test/legacy-identity/activation-test-doubles.ts`). The final QC ran 7280 jest-extension tests in parallel; the only failures were the listed pending nodes. |
| **Isolation** | PASS | One planner, adapter, registrar, activation, and wiring behavior per `it`. The updated README test isolates the single conflict line before asserting on it. |
| **Fast Execution** | PASS | jest-extension final QC: 18 s; the README test file is a pure string check. |
| **Determinism** | PASS | No `setTimeout`, `Date.now`, `tmpdir`, `mkdtemp`, or `writeFileSync` in the new tests (prior review grep; `2d2e7c653` adds none). |
| **Readability and Maintainability** | PASS | Test titles carry the AC id they verify. The new README assertion carries a comment that cites the spec section it enforces. |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Baseline Coverage Documented** | PASS | Phase 0 baselines for jest-extension, jest root, pytest, and Pester carry per-file figures. |
| **No Coverage Regression** | PASS | `coverage-comparison.2026-12-06T13-04.md`: 846 compared rows. Every row is unchanged or higher apart from two production files whose drop comes only from listed pending nodes 5 to 16 (section 8). Repo-wide figures for Python and PowerShell equal the baseline. |
| **Changed Files Meet Thresholds** | PASS | Root `CLAUDE.md` states no coverage threshold, so the defaults govern (85% line, 75% branch). `src/extension.ts` is at 97.17% lines and 88.46% branches. `repo-automation-command-registration-admin.ts` is at 91.11% lines and 81.66% branches. |
| **New Code Coverage** | PASS | `command-aliases.ts` 100/100, `legacy-identity-activation.ts` 100/100, `legacy-identity-map.ts` 100/100, `settings-migration-plan.ts` 100/100, `settings-migration.ts` 100/96. |
| **Comprehensive Coverage** | PASS | Each planner reason, each adapter outcome, each alias behavior, and both old-extension branches have a named test. |
| **Positive Flows** | PASS | Global and Workspace copy cases (AC-18, AC-19, US-AC-1, US-AC-2); alias forwarding (AC-28). |
| **Negative Flows** | PASS | `new-key-set`, `old-key-unset`, `already-migrated`; `rejects when inspect throws`. |
| **Edge Cases** | PASS | Multi-root folder value (AC-22, US-AC-4); one marker present. |
| **Error Handling** | PASS | `update` rejection logged with key and target, marker unset, retried (AC-26, US-AC-6). |
| **Concurrency** | N/A | Sequential awaits inside one activation. |
| **State Transitions** | PASS | Run-once marker transitions pending to migrated and pending to failed (US-AC-5, US-AC-6). |

### 1.2.1 Per-Language Coverage Comparison

- TypeScript: Baseline: jest-extension 97.7% lines (78049/79882), 95.2% branches (12556/13189). Post-change: jest-extension 97.68% lines, 95.18% branches at `2d2e7c653`. Change: -0.02 lines and -0.02 branches; `coverage-comparison.2026-12-06T13-04.md` attributes both to the file exclusion of pending nodes 5 to 16. Root jest: 98.52% to 98.48% lines, 94.82% to 94.85% branches. New/changed-code coverage: 100% lines of the five new modules; `src/extension.ts` 97.09% to 97.17% lines, 88.46% branches unchanged. Disposition: PASS. Evidence: `final-qc-jest-extension.2026-12-06T13-04.md`, `final-qc-jest-root.2026-12-06T13-04.md`; reviewer cross-read `coverage/coverage-summary.json` and found the same six per-file figures.
- Python: Baseline: 98.03% lines (35429/36140), 95.52% branches (13124/13740). Post-change: 98.03% lines, 95.52% branches (36140 statements, 711 missed), from the final-QC full pytest run. Change: 0.00 points. New/changed-code coverage: 0% new lines (no new executable line exists). Disposition: PASS. Evidence: `final-qc-pytest.2026-12-06T13-04.md`.
- PowerShell: Baseline: 97.04% lines (51409/52978). Post-change: 97.04% lines (51409/52978), from the final-QC full Pester run. The reviewer read the report-level counter `<counter type="LINE" missed="1569" covered="51409" />` of `artifacts/pester/powershell-coverage.xml`, which is the merged output of that run. Change: 0.00 points. New/changed-code coverage: 0% new lines (no new executable line exists). Pester measures no branch coverage. Disposition: PASS. Evidence: `final-qc-pester.2026-12-06T13-04.md`.
- Bash: two `.devcontainer` scripts and two `.bats` files, one or two equal-line token substitutions each; no kcov baseline exists. Disposition: PASS. Evidence: `git diff --numstat` 1/1 and 2/2 per file.
- C#: zero changed files; N/A.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Clear Failure Messages** | PASS | Table-driven planner cases name each case. The README test's `toHaveLength(1)` and `toContain` give a direct failure message. |
| **Arrange-Act-Assert Pattern** | PASS | Sampled `settings-migration.test.ts`, `command-aliases.test.ts`, and `readme-deprecation-note.test.ts`. |
| **Document Intent** | PASS | File headers cite issue #1256 and the AC ids. |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Avoid External Dependencies** | PASS | The production modules import nothing from `vscode`; the host is injected. |
| **Use Mocks/Stubs** | PASS | Inline `vscode` factories and in-memory mementos. |
| **Environment Stability** | PASS | No temporary-file API in any new or updated test. The README test reads the committed README only. |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Pre-submission Review** | PASS | This audit. |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Clarify the objective** | PASS | `spec.md` Overview and Behavior. |
| **Read existing change plans** | PASS | Research artifact adopted by the spec. |
| **Document the plan** | PASS | `plan.2026-11-28T21-25.md`; [P4-T1] to [P4-T3] recorded with evidence. |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Simplicity first** | PASS | Five small modules (67 to 156 lines). |
| **Reusability** | PASS | Command and settings pairs derive from one suffix list each. |
| **Extensibility** | PASS | Pairs are injectable with defaults. |
| **Separation of concerns** | PASS | Pure planner separated from the adapter; host injected through `LegacyIdentityHost`. |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Cohesive modules** | PASS | One concern per file. |
| **At or below the 800-line hard limit** | PASS | No added or modified covered file exceeds 800 logical lines (prior review measurement; `2d2e7c653` changes only `README.md`, which is not a covered type, and `readme-deprecation-note.test.ts`, 162 lines). Six tool-moved files are at or above 700 lines (Warning rows in the code review). `config/file-size-baseline.json` is unchanged (`git diff e866c466f 29cb957b0 -- config/file-size-baseline.json`: empty). |
| **Public vs internal** | PASS | Only `activateLegacyIdentity` is consumed by `extension.ts`. |
| **No circular dependencies** | PASS | `legacy-identity-map` <- planner <- adapter <- activation; `command-aliases` <- activation. |

Tier classification: `quality-tiers.yml` exists; the tool rewrote its project path to `extensions/drm-harness` (T3). No project is unclassified. Result: PASS.

Documentation Surface Check: `docs/documentation-estate/docs-profile.json` is absent on the branch head, so the check is not applicable and produces no finding.

Hand-written scope: the only code commit since the prior review, `2d2e7c653`, changes `extensions/drm-harness/README.md` (2 lines added, 1 deleted, inside `## Deprecated command ids`) and `extensions/drm-harness/test/legacy-identity/readme-deprecation-note.test.ts` (one test body). It also adds two evidence files. The post-fix `-Surface extension` dry run (`rename-dry-run-post-apply.2026-12-06T12-43.md`) reports 0 files changed, so the README edit does not enter the tool's rewrite set. Result: PASS.

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Descriptive names** | PASS | `planSettingsMigration`, `registerLegacyCommandAliases`, `activateLegacyIdentity`. |
| **Docs/docstrings** | PASS | TSDoc on every export. The README deprecation note now states both previous-extension cases, as `spec.md` `## Constraints & Risks` requires (F1 resolved). |
| **Comment why, not what** | PASS | The new README-test comment states why the assertion exists. |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|------------|--------|----------|
| **1. Formatting** | PASS | Final QC pass 4: Prettier 0 files changed; PowerShell format 0 files to change; Black "1072 files would be left unchanged." |
| **2. Linting** | PASS | ESLint 0, PSScriptAnalyzer 0, Ruff "All checks passed!". |
| **3. Type checking** | PASS | tsc 0 errors (extension, including `typecheck:test`, and root); Pyright 0 errors. |
| **4. Architecture boundaries** | N/A | No `.dependency-cruiser.cjs` in the repository (same at Phase 0). |
| **5. Unit tests** | PASS | Full suites at `2d2e7c653`; every failure is a listed pending-integration node (section 8). |
| **6. Contract checks** | PASS | Reviewer re-ran `Invoke-HarnessGeneration.ps1 -Check` (`harness-generation: no drift`) and `Invoke-ProductRenameGuard.ps1` (`PRODUCT_RENAME_GUARD_PASS: enforced=extension; full=false`) at the branch tip. |
| **7. Integration tests** | PENDING | Integration CI on the epic integration pull request (`child_ci: integration_only`). |
| **Full toolchain loop** | PASS | `final-qc-summary.2026-12-06T13-06.md`: one clean pass 4 at `2d2e7c653` after the [P4-T3] fix restart. |
| **Explicit reporting** | PASS | Every evidence file carries Command, EXIT_CODE, and Output Summary; the launcher-exit-1 files also carry `ExpectedExitCode: 1`. |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Summarize changes** | PASS | Commit subjects name each task. |
| **Design choices explained** | PASS | ED-1 to ED-23 and two orchestrator decisions. |
| **Update supporting documents** | PASS | README section accurate after `2d2e7c653`. |
| **Provide next steps** | PASS | Pending-integration list names the owning child of each node. |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3A: TypeScript Code Change Policy Compliance

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Strong typing** | PASS | No `any`, no `as` assertion in the five new modules. |
| **ES modules** | PASS | ES imports; the only `require` is in `jest.config.cjs`. |
| **Error handling** | PASS | Only the `update` call is caught, logged, and reported as failure. |
| **Floating promises** | PASS with note | `void legacyIdentity.migration` and `void showWarningMessage(...)` are spec-mandated (code review Info row). |
| **No suppressions** | PASS | No `eslint-disable` or `@ts-` directive in the new or changed files. |
| **No new dependencies** | PASS | Lock-file regeneration changes only package names. |

### Section 3B: PowerShell Code Change Policy Compliance

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Formatting and linting** | PASS | See 2.5. |
| **Hand-written PowerShell** | N/A | No PowerShell file was edited by hand. |

### Section 3C: Python Code Change Policy Compliance

| Requirement | Status | Evidence |
|------------|--------|----------|
| **No new Python** | PASS | Zero `.py` files added in the diff. |
| **Formatting, lint, types** | PASS | Black, Ruff, Pyright clean at final QC. |

### Section 3D: JSON Configuration

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Tool data edits** | PASS | X-10 to X-13 and D-19 pairs present; #1250 rule cases passed. |
| **Guard marker** | PASS | `scripts/product-rename/enforced/extension.json` holds `schema_version` 1 and `surface` `extension`. |

---

## 4. Language-Specific Unit Test Policy Compliance

### Section 4A: TypeScript Unit Test Policy Compliance

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Use Jest** | PASS | `@jest/globals`. |
| **File naming and location** | PASS | `test/legacy-identity/*.test.ts` mirrors `src/legacy-identity/`. |
| **No temporary files** | PASS | Confirmed. |
| **Coverage** | PASS | All six files above threshold at `2d2e7c653` (F2 resolved). |

### Section 4B: PowerShell Unit Test Policy Compliance

| Requirement | Status | Evidence |
|------------|--------|----------|
| **Pester through PoshQC** | PASS | Launcher `pester` suite, full run, eight shards merged. |

---

## 5. Test Coverage Detail

### test/legacy-identity/readme-deprecation-note.test.ts (162 lines)

`readme states the previous-extension conflict case` now selects the single section line holding `installed after the new extension activates` and requires it to contain `activation fails on its own command ids`. Status: PASS in the P4-T3 task check and in final QC pass 4.

### test/legacy-identity/settings-migration-plan.test.ts, settings-migration.test.ts, command-aliases.test.ts, legacy-identity-activation.test.ts, test/extension.legacy-identity-wiring.test.ts, test/extension.test.ts

Unchanged since the prior review. Status: PASS in final QC; per-file coverage of the covered production modules recorded above.

## 6. Test Execution Metrics

| Metric | Value | Status |
|--------|-------|--------|
| jest-extension (final QC) | 7266 passed, 14 failed (nodes 17 to 30), 2 files excluded (nodes 5 to 16) | PASS |
| root jest (final QC) | 7283 passed, 14 failed (nodes 17 to 30) | PASS |
| pytest (final QC) | 17145 passed, 6 skipped, 0 failed; node 31 deselected | PASS |
| Pester (final QC, full) | 33934 cases, 33912 passed, 4 failed (nodes 1 to 4), 18 skipped | PASS |
| Pending-integration nodes | 31; every raw failure matched to a listed node | PASS |
| Code Coverage (TypeScript new files) | 100% lines; branches 96% to 100% | PASS |
| Code Coverage (PowerShell repo-wide) | 97.04% lines | PASS |

---

## 7. Code Quality Checks

**For TypeScript:**

| Check | Command | Result | Status |
|-------|---------|--------|--------|
| Prettier | `prettier --check` (extension and root) | all files formatted | PASS |
| ESLint | `eslint` (extension and root) | 0 findings | PASS |
| tsc | `tsc --noEmit` | 0 errors | PASS |
| Jest | launcher `jest-extension --coverage` | thresholds passed; 14 listed failures | PASS |

**For PowerShell, Python:** format, lint, and type stages clean at final QC pass 4 (see 2.5).

Direct checks made in this review: Pester failure names re-derived from `artifacts/pester/pester-junit.xml` (33934 testcases, 4 failures, 18 skipped); repo-wide PowerShell line counter read from `artifacts/pester/powershell-coverage.xml`; six TypeScript per-file figures cross-read from `coverage/coverage-summary.json`; README section read against `spec.md` line 138 and `command-aliases.ts` line 49; harness-generation drift check, rename guard, and evidence-location validator re-run; code-path diff `1ad990ecf..29cb957b0` confirmed to touch only the README and its test.

---

## CI Cross-check

| Check | Claimed outcome | Claimed figure | Head | Source |
|-------|-----------------|----------------|------|--------|
| TypeScript format, lint, typecheck | pass | Prettier 0 changed, ESLint 0, tsc 0 | `2d2e7c653` | `evidence/qa-gates/final-qc-typescript-static.2026-12-06T13-04.md` |
| jest-extension unit and coverage | pass | 7266 passed, 14 listed failures; 97.68% lines, 95.18% branches; every coverageThreshold entry passed | `2d2e7c653` | `evidence/qa-gates/final-qc-jest-extension.2026-12-06T13-04.md` |
| root jest unit and coverage | pass | 7283 passed, 14 listed failures; 98.48% lines, 94.85% branches | `2d2e7c653` | `evidence/qa-gates/final-qc-jest-root.2026-12-06T13-04.md` |
| PowerShell format and lint | pass | 0 files to change, 0 analyzer findings | `2d2e7c653` | `evidence/qa-gates/final-qc-powershell-static.2026-12-06T13-04.md` |
| Pester full suite | pass | 33912 passed, 4 listed failures, 18 skipped | `2d2e7c653` | `evidence/qa-gates/final-qc-pester.2026-12-06T13-04.md`; reviewer re-read `artifacts/pester/pester-junit.xml` |
| PowerShell repo-wide coverage | pass | 97.04% lines (51409/52978) | `2d2e7c653` | `evidence/qa-gates/final-qc-pester.2026-12-06T13-04.md`; reviewer re-read `artifacts/pester/powershell-coverage.xml` |
| Python format, lint, typecheck | pass | Black unchanged, Ruff clean, Pyright 0 | `2d2e7c653` | `evidence/qa-gates/final-qc-python-static.2026-12-06T13-04.md` |
| pytest full suite and coverage | pass | 17145 passed, 0 failed; 98.03% lines, 95.52% branches | `2d2e7c653` | `evidence/qa-gates/final-qc-pytest.2026-12-06T13-04.md` |
| Enforce Python coverage thresholds | pass | 98.03% lines, 95.52% branches in the final-QC full run; CI job not run on this epic-child head | `2d2e7c653` | `evidence/qa-gates/final-qc-pytest.2026-12-06T13-04.md`; CI runs on the epic integration pull request |
| Harness generation `-Check` | pass | `harness-generation: no drift` | `29cb957b0` | re-run by this review |
| Product rename guard | pass | `PRODUCT_RENAME_GUARD_PASS: enforced=extension; full=false` | `29cb957b0` | re-run by this review |

Integration CI (`vsce package`, `npm pack`, extension test job on Windows and Ubuntu, NPM Audit Gate, and the 31 pending-integration nodes) has not run on this head. It runs on the epic integration pull request under `child_ci: integration_only`, and no PASS verdict above relies on it.

---

## 8. Gaps and Exceptions

### Identified Gaps

- Prior finding PA-1 / F1: resolved. `extensions/drm-harness/README.md` lines 45 and 46 now state (a) that the aliases are not registered when the previous extension is already installed at activation, and (b) that the previous extension's activation fails on its own command ids in that session when it is installed after the new extension activates, with the remedy. This matches `spec.md` line 138 and the single activation-time check at `command-aliases.ts` line 49. AC-37 constraints still hold: the tokens `removed in the next release` and `installed after the new extension activates` are in the section; the only lines naming `drmCopilotExtension.` (lines 40 and 42) are in the section and contain `deprecated`. The post-fix dry run lists no README rewrite, and the guard exits 0.
- Prior finding PA-2 / F2: resolved. See 1.2.1.
- Prior finding PA-3 / F3: resolved. See 1.2.1. The full run is recorded as `scope: full` in `artifacts/test-execution/run-scope.pester.json`. No Pester selection ran after it: the jest and pytest run-scope files are later, and the Pester file is not.
- Launcher-exit accounting (verified): pester raw exit 1 comes from exactly nodes 1 to 4 (reviewer-derived failure names: `AC05-PUBLISH-WHATIF-NOSEAMS`, `AC15-PUBLISH-INHERITED-WHATIF-NOSEAMS`, `Invoke-MarketplacePublishGuarded ... bumps only the extension manifest and opens a PR against main`, `Invoke-FullReleaseGuarded ... bumps both manifests and opens a PR against main`). jest-extension and root jest raw exit 1: 14 failures in 3 suites. That count is consistent with nodes 17 to 20 (one file, 4 tests), 21 to 28 (one file, 8 tests), and 29 to 30 (one file, 2 tests). No local Jest JUnit file exists, so the per-name match rests on the final-QC artifact and the matching failure-to-list table of `phase-gate.P1.2026-12-06T10-56.md` ("Unmatched failures: none"). pytest exit 0 with node 31 deselected. No failing node outside the list was found.
- Observation, no remediation required (coverage attributed to pending nodes): `extensions/drm-harness/src/repo-automation-command-registration-admin.ts` moved from 98.17/90 to 91.11/81.66 (lines/branches). Some of its tool-substituted lines (push-down command ids and titles) sit in handlers that only the push-down tests of nodes 5 to 16 drive. Those tests are push-down-owned and excluded or failing under the approved exception. The file remains above 85/75, and the drop is caused only by listed nodes. Recovering coverage requires the push-down child (#1253) to rewrite its own tests, which this item may not edit. Recorded as accepted under the approved exception; confirm on integration CI that the file returns to at least its baseline figures. `push-down-apply.ts` (branches 98.30 to 98.27, content unchanged) has the same cause.
- Observation, no remediation required (evidence labeling): `coverage-comparison.2026-12-06T13-04.md` prints the footer `FAIL rows: 5` while its Output Summary and table show no row with result `FAIL`. The 5 counted rows are the four PENDING-INTEGRATION rows and one N/A row. The footer is a counter label, not a failing result; the evidence is append-only and needs no change.
- Observation, no remediation required (run-scope label): `artifacts/test-execution/run-scope.jest-extension.json`, `run-scope.jest.json`, and `run-scope.pytest.json` record `scope: selection`, because the final-QC commands passed the pending-node exclusions (`--testPathIgnorePatterns`, `--deselect`). The runs covered the whole suite minus the listed nodes, and the final-QC artifacts record pass type full. The repo-wide figures above are read from those final-QC artifacts. Excluding tests can only lower coverage, so each figure is a lower bound and is above threshold.
- AC-36: checked by the executor; one `activate` caller is pending integration and two integration-lane callers run only in CI. Confirm on integration CI (unchanged from the prior review).
- Owner directives: the caller relayed standing repository rules as text outside a recorded `Owner directives:` block with `OD-` ids. Under the `owner-directives` skill they are not directives, so no `OWNER-DIRECTIVE-DECISION:` line is required. The review followed them: no code edits, no test-suite runs, no absolute paths, no Python added, evidence untouched.

### Approved Exceptions

- Pending-integration handling of 31 nodes under `orchestrator-decision.2026-12-06T09-28.md` and `orchestrator-decision.2026-12-06T10-29.md`, verified in the prior review and above.

### Removed/Skipped Tests

**None.** No test was removed, edited to pass, or tagged `[expect-fail]`. The one test edit (`readme-deprecation-note.test.ts`) strengthens an assertion.

---

## 9. Summary of Changes

Moves the extension folder and renames the extension, npm package, command and settings prefixes, MCP server name and provider id through the rename tool with cross-surface follow-through; regenerates lock files and one ledger record; adds a one-time settings migration, deprecated command aliases with old-extension detection, activation wiring, a coverage map, a README deprecation note covering both previous-extension cases, and the extension guard marker.

---

## 10. Compliance Verdict

### Overall Status: PASS

F1, F2, and F3 of `remediation-inputs.2026-12-06T11-52.md` are resolved, and no new finding requires remediation.

### Policy-by-Policy Summary

- PASS General Code Change Policy.
- PASS General Unit Test Policy: per-file and repo-wide coverage measured at the code head for every changed coverage language.
- PASS TypeScript, Python, PowerShell, Bash.
- PASS Evidence location and append-only rules.
- PASS Documentation Surface Check: not applicable.

### Recommendation

**Proceed.** Integration-CI-dependent criteria (AC-40 to AC-43, US-AC-15, US-AC-16, the CI part of AC-36) and the 31 pending-integration nodes remain for the epic integration pull request.

## Appendix A: Test Inventory

- `extensions/drm-harness/test/legacy-identity/legacy-identity-map.test.ts` (new)
- `extensions/drm-harness/test/legacy-identity/legacy-identity-coverage.test.ts` (new)
- `extensions/drm-harness/test/legacy-identity/settings-migration-plan.test.ts` (new)
- `extensions/drm-harness/test/legacy-identity/settings-migration.test.ts` (new)
- `extensions/drm-harness/test/legacy-identity/command-aliases.test.ts` (new)
- `extensions/drm-harness/test/legacy-identity/legacy-identity-activation.test.ts` (new)
- `extensions/drm-harness/test/legacy-identity/readme-deprecation-note.test.ts` (new; conflict-case assertion strengthened in `2d2e7c653`)
- `extensions/drm-harness/test/legacy-identity/guard-marker.test.ts` (new)
- `extensions/drm-harness/test/legacy-identity/activation-test-doubles.ts` (new)
- `extensions/drm-harness/test/extension.legacy-identity-wiring.test.ts` (new)
- Nine activation callers and `extension-test-harness.ts` (modified)

## Appendix B: Toolchain Commands Reference

```powershell
# Re-run by this review (check-only)
pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check
pwsh -NoProfile -File scripts/product-rename/Invoke-ProductRenameGuard.ps1
env -u VIRTUAL_ENV poetry run python scripts/dev_tools/validate_evidence_locations.py --root .

# Recorded in evidence (final QC pass 4)
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch --deselect <node 31>
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension --coverage --testPathIgnorePatterns <pending push-down files>
sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest --coverage --testPathIgnorePatterns <pending push-down files>
```

---

**Audit Completed By:** feature-review agent
**Audit Date:** 2026-12-06
**Policy Version:** Current (as of audit date)
