# Feature Audit: Runtime-tiered test cadence, epic fast mode, and derived CI bundle workflows (#1244)

---

**Audit Date:** 2026-11-30
**Feature Folder:** `.dev/active/1244-runtime-tiered-test-cadence`
**Base Branch:** `main`
**Head Branch:** `feature/runtime-tiered-test-cadence-1244`
**Work Mode:** `full-feature` (all three members)
**Audit Type:** Re-audit (R4) after light remediation cycle 1; prior audit `feature-audit.2026-11-30T14-47.md` at head `4ee7a17ac`

---

## Scope and Baseline

- **Base branch:** `main` (merge base `787593cf3b2d108d1781645ee1ee6dd35c748bd1`, still equal to `origin/main`)
- **Head branch/commit:** `feature/runtime-tiered-test-cadence-1244` (commit `e93a31c643af5991412786d4d23bc42dcb06cec1`)
- **Merge base:** `787593cf3b2d108d1781645ee1ee6dd35c748bd1`
- **Change since the prior audit:** commit `e93a31c64` changes line 1 of the four test-cadence files in their 16 copies to `#Requires -Version 7.0` (finding R1) and adds the prior review artifacts and `evidence/qa-gates/light-remediation.cycle-1.2026-11-30T15-06.md`. No AC source file changed; the checkbox counts of the six sources are identical to the prior audit (123 checked, 19 unchecked).
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt` (generated 2026-11-30 15:08 UTC at head `e93a31c64`)
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt`
  - Feature evidence: `.dev/active/1244-runtime-tiered-test-cadence/evidence/**` (baseline, qa-gates, other, regression-testing), `.dev/active/1247-bundled-ci-workflows-generated-and-exercised/evidence/qa-gates/pending-ci.2026-11-30T12-46.md`
  - Additional evidence: direct inspection of the branch diff and of commit `e93a31c64`, `cmp` mirror checks, `git ls-files`, `validate_evidence_locations` (exit 0 at `e93a31c64`), checkbox counts of the six AC sources
- **Feature folder used:** `.dev/active/1244-runtime-tiered-test-cadence` (canonical); member folders `.dev/active/1246-epic-fast-mode-direct-child-merge` and `.dev/active/1247-bundled-ci-workflows-generated-and-exercised`
- **Requirements source:** `spec.md` and `user-story.md` of each of the three member folders (six files)
- **Work mode resolution note:** each `issue.md` carries `- Work Mode: full-feature` (line 11 of #1244, line 10 of #1246 and #1247).
- **Scope note:** combined item of parallel run #1013. Each member spec is normative for its own rules; the combined decisions are CD-1 to CD-11 of `plan.2026-11-28T20-37.md` and `## Combined Scope` (CS-1 to CS-6) of the #1244 and #1246 specs. The 19 unchecked criteria are CI-dependent, pull-request dependent, or not applicable; per the coordinator instruction they are verified and checked off by the item's orchestrator at S9 and are not checked off by this review.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `.dev/active/1244-runtime-tiered-test-cadence/spec.md` — primary for #1244 and #1095 (46 checkbox items: AC-1 to AC-35, 7 Definition of Done items, 4 seeded test conditions)
- `.dev/active/1244-runtime-tiered-test-cadence/user-story.md` — #1244 (10 items)
- `.dev/active/1246-epic-fast-mode-direct-child-merge/spec.md` — #1246 (37 items: AC-1 to AC-28, 7 Definition of Done items, 2 seeded test conditions)
- `.dev/active/1246-epic-fast-mode-direct-child-merge/user-story.md` — #1246 (US-1 to US-10)
- `.dev/active/1247-bundled-ci-workflows-generated-and-exercised/spec.md` — #1247 (31 items: 26 criteria under `### Single source`, `### Harness contract`, `### Self-test`, `### Documentation and harness surfaces`, and 5 Definition of Done items)
- `.dev/active/1247-bundled-ci-workflows-generated-and-exercised/user-story.md` — #1247 (8 items)

### Acceptance criteria

The criteria are checkbox items in the six source files; their full text is in those files and is not rewritten here. The evaluation below references each by its source id (AC-n, US-n) or, for un-numbered #1247 items, by its subsection and a quoted opening phrase.

---

## Acceptance Criteria Evaluation

### #1244 spec (`.dev/active/1244-runtime-tiered-test-cadence/spec.md`)

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|-----------|--------|----------|--------------------------|-------|
| 1 | AC-1 (Closes): PR description closes #1244 and #1095 | UNVERIFIED | No PR exists yet | `gh pr view` at S9 | Pull-request dependent; unchecked |
| 2 | AC-2, AC-3, AC-32 (refresh record, fallback exit 3, job-mapping and run-selection tables) | PASS | `Invoke-TestCadence.Tests.ps1` passes in `final-qc-pester.2026-11-30T14-29.md`; `Invoke-TestCadenceRefresh` writes only through `Write-TestCadenceText` and records no path or host value | launcher `pester` (final gate) | Already checked |
| 3 | AC-4, AC-5, AC-6, AC-31, AC-33 (tier table, diagnostic seam not invoked below 180 s, result objects and exit codes, data files, SRN table) | PASS | `TestCadenceTier.Tests.ps1`, data files under `tests/scripts/claude-skills/test-execution-policy/data/`; scope check (f) shows no test reads the spec | launcher `pester`; `scope-checks.2026-11-30T13-41.md` | Already checked |
| 4 | AC-7 to AC-10 (diagnostic parallel, lanes, outliers, not-run) | PASS | `TestCadenceDiagnostic.Tests.ps1` passes; module 98.21% lines | launcher `pester` | Already checked |
| 5 | AC-11 (diagnostic recorded; potential file exists; no CI lane change) | PASS | `evidence/baseline/test-cadence-tier.2026-11-29T06-29.md`; `.dev/potential/2026-11-28-ci-lane-separation-and-outlier-tests.md` exists; scope check (a4): `_poshqc.yml` unchanged | `ls`; scope check (a4) | Already checked |
| 6 | AC-12, AC-13 (CI baseline selection and fallbacks; compare reasons) | PASS | `TestCadenceCoverage.Tests.ps1`, `Invoke-TestCadence.Tests.ps1` pass; `TestCadenceCoverage.psm1` 100% | launcher `pester` | Already checked |
| 7 | AC-14 (BL-6): `_quality-checks.yml` uploads `python-coverage`; contract pin; branch-head CI green | PARTIAL | Step "Upload combined Python coverage" (`if: ${{ inputs.run-heavy }}`, `actions/upload-artifact@v7`, `coverage.xml` and `artifacts/python/coverage.json`) is present in the diff; branch-head CI not yet run | `git diff 787593cf3..HEAD -- .github/workflows/_quality-checks.yml` | Pending CI (pending-CI record row 8); unchecked |
| 8 | AC-15 to AC-18, AC-20, AC-21, AC-24, AC-34 (T6 wording, orchestrate paragraphs, feature-review sentence, final QA wording, plan templates, per-surface wording table) | PASS | `runtime-tier-wording.Tests.ps1` and the existing wording suites pass in the final Pester gate; generator `-Check` no drift | launcher `pester`; `final-qc-static-powershell.2026-11-30T14-29.md` | Already checked |
| 9 | AC-19 (restart-decision triggers, 10/11 boundary, path rejection) | PASS | `TestCadenceTier.Tests.ps1` SRN and SR-4 rows | launcher `pester` | Already checked |
| 10 | AC-22, AC-27, AC-35 (ledger 0016 sections, revert signals, README index, ledger suites) | PASS | `0016-runtime-tiered-test-cadence.md` has `## Summary`, `## Reason and Evidence`, `## Files Changed`, `## Prior Text`; README rows 0016 and 0017; five ledger suites and `runtime-tier-ledger.Tests.ps1` pass after the second sync (`sync-check.2026-11-30T14-39.md`) | `grep -n '^## '`; launcher `pester` selection | Already checked |
| 11 | AC-23 (generator no drift; parity and pack-manifest contract tests) | PASS | Harness generation `-Check` no drift; Codex generator `--check` exit 0; contract suites pass | final static artifacts | Already checked |
| 12 | AC-25, AC-26 (frozen epic surfaces untouched by the #1244 change set; insertions only in shared files) | PASS | Scope checks (a1) and (c), read with CS-1 and CS-2 | `scope-checks.2026-11-30T13-41.md` | Already checked |
| 13 | AC-28, AC-30 (PowerShell only, no new Python, tests under `tests/scripts/claude-skills/test-execution-policy/`, no temporary file, no host path; below 500 lines; coverage) | PASS | Ten new #1244 PowerShell files each below 500 lines (largest `TestCadenceTier.psm1` 496); new modules 93.85% to 100%; scope checks (a3), (g), (h) | awk logical line count; final Pester gate | Already checked. The cycle-1 fix (line 1 only) leaves every line count unchanged (408, 496, 214, 260) and keeps the scripts PowerShell-only |
| 14 | AC-29 (parallel launcher; full suite only at baseline and final QA; no edited or deleted evidence) | PASS | `orchestrator-post-commit-checks.2026-11-30T14-41.md` (no M or D evidence path since `53dcdd2b1`); `git log --diff-filter=MD 4ee7a17ac..HEAD` over the evidence folders lists nothing (this review); final gates and the cycle-1 selection (8 workers) through the launcher | `git log --diff-filter=MD` | Already checked |
| 15 | DoD: documented and mapped; tests added; edge cases; docs updated; toolchain pass | PASS | Final-QC artifacts; skills, README, CHANGELOG | final artifacts | Already checked (5 items) |
| 16 | DoD: behavior in all documented environments | UNVERIFIED | Requires the PR-head CI run (Linux and Windows legs) | S9 | Unchecked |
| 17 | DoD: telemetry/logging (if applicable) | UNVERIFIED | No telemetry surface exists for this harness; the scripts emit JSON results and evidence bodies | n/a | Not applicable; left unchecked per coordinator instruction |
| 18 | Seeded test conditions (tier boundaries, stale record fallback, diagnostic failures, wording contracts) | PASS | TRS-14, TRS-15, TRS-27, TRS-36 rows; DG cases; wording suites | launcher `pester` | Already checked (4 items) |

### #1244 user story (`.dev/active/1244-runtime-tiered-test-cadence/user-story.md`)

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|-----------|--------|----------|--------------------------|-------|
| 19 | Story criteria 1 to 4 and 6 to 10 (refresh, resolve, diagnose, potential file, T6, #1095 restart, generator and scope, ledger, PowerShell and evidence rules) | PASS | Rows 2 to 15 above | as above | Already checked |
| 20 | Story criterion 5 ("At the 4-minute tier ... (spec AC-12, AC-13, AC-14)") | PARTIAL | AC-12 and AC-13 PASS; the CI part of AC-14 is pending | as row 7 | Already checked in the source; reconcile at S9 (code-review Info row) |

### #1246 spec (`.dev/active/1246-epic-fast-mode-direct-child-merge/spec.md`)

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|-----------|--------|----------|--------------------------|-------|
| 21 | AC-1 to AC-3, AC-20 to AC-23 (toggle parsing, `--fast` flags, checkpoint recording, skill, rule, brief, and template units) | PASS | `fast-mode-skill-contract.Tests.ps1` passes; generator no drift | final Pester gate | Already checked |
| 22 | AC-4 (leg exists in both runtimes, byte-identical to each other and to bundle copies, listed in both `core.json`, dot-sourced) | PASS | `cmp` of the four copies: identical; `enforce-epic-merge-gate-direct.Parity.Tests.ps1` passes | `cmp` (this review) | Already checked |
| 23 | AC-5 to AC-10 (236-entry decision table, stage order, deny strings, leaf reuse, error deny, unchanged decisions) | PASS | Both direct-leg suites pass; leg 99.54% lines; code inspection confirms stage order T, X, A, F, S, O, M, P, C, R, L1, L2, L3, no `gh` call, and the catch-all deny (lines 625-639) | final Pester gate; code inspection | Already checked |
| 24 | AC-11 to AC-15 (validators in three languages, fast-mode corpus, unchanged non-fast errors, Jest threshold entry, no new Python) | PASS | Shared corpus readers pass in pytest, Jest, Pester; `jest.config.cjs` threshold entry; scope check (a3) | final gates; `git diff` of `jest.config.cjs` | Already checked |
| 25 | AC-16, AC-17 (completion helpers and fan-in) | PASS | Rows in the named hook suites pass; helper copies byte-identical to bundles | final Pester gate; `cmp` | Already checked |
| 26 | AC-18, AC-19 (integration PR still needs green CI; no main push in fast mode) | PASS | Rows D21, D23, D24, D32 and the existing gate tests pass unchanged | final Pester gate | Already checked |
| 27 | AC-24, AC-25 (one generator run, no drift; frozen-surface digest re-baselined after the final rebase) | PASS | `digest-rederivation.2026-11-29T19-14.md`; both main syncs changed no epic-orchestrate content (`sync-check.2026-11-30T12-44.md`, `sync-check.2026-11-30T14-39.md`); `test_parallel_orchestrator_surface_contracts.py` passes in the final pytest gate | final pytest gate | Already checked |
| 28 | AC-26 (ledger 0017) | PASS | Entry present; README row 0017; ledger suites pass after the second sync | launcher `pester` selection | Already checked |
| 29 | AC-27 (UA-1 recorded) | PASS | `evidence/other/ua-1-verification.2026-11-29T03-35.md` with `Plan record: AC-27` | read | Already checked |
| 30 | AC-28 (toolchain, coverage, below 700 lines, parallel, full suite cadence) | PASS | Largest edited code file 697 (`jest.config.cjs`); coverage comparison PASS | awk logical line count | Already checked |
| 31 | DoD (5 checked items) and seeded test conditions (2) | PASS | As above | as above | Already checked |
| 32 | DoD: behavior in all documented environments | UNVERIFIED | PR-head CI | S9 | Unchecked |
| 33 | DoD: telemetry/logging (if applicable) | UNVERIFIED | Not applicable to the harness | n/a | Left unchecked per coordinator instruction |

### #1246 user story

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|-----------|--------|----------|--------------------------|-------|
| 34 | US-1 to US-10 | PASS | Rows 21 to 31 | as above | Already checked |

### #1247 spec (`.dev/active/1247-bundled-ci-workflows-generated-and-exercised/spec.md`)

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|-----------|--------|----------|--------------------------|-------|
| 35 | Single source: "`git ls-files extensions/drm-copilot/resources/ci-workflows/workflows/` returns no path ..." | PASS | 0 tracked paths; `.gitignore` adds `/extensions/drm-copilot/resources/ci-workflows/workflows/` | `git ls-files ... \| wc -l` -> 0 | Already checked |
| 36 | Single source: "`extensions/drm-copilot/package.json` scripts `compile`, `build`, and `vscode:prepublish` each run `sync:ci-workflows` ..." | PASS | `package.json` lines 244-247 | `grep` | Already checked |
| 37 | Single source: missing source error; drift contract case; `CI_DERIVED_BUNDLE_FILES` mapping and `DERIVED_FILES` parity; tests read through `readCiBundleResource` | PASS | `push-down-ci-bundle-sync.test.ts` lines 128, 221, 235; `mcp-server-prepack.test.ts` lines 105, 142; final Jest gate | final Jest gate | Already checked (4 items) |
| 38 | Single source (pending-CI): "Verify packaged harness workflows" succeeds on `ubuntu-latest` | UNVERIFIED | Step present at `.github/workflows/_drm-copilot-extension-tests.yml:68`; not yet run | S9 | Unchecked |
| 39 | Single source (pending-CI): Dependabot-style source-only change passes CI | UNVERIFIED | PR-head CI | S9 | Unchecked |
| 40 | Single source: "No committed bundle workflow copy can drift from its source undetected: each drift case ... has its named test or CI job present on the PR head." | PARTIAL | Every named test and job is present on the reviewed head: the two `push-down-ci-bundle-sync.test.ts` cases, `mcp-server-prepack.test.ts` list parity, the VSIX step, `HarnessSelfTest.Tests.ps1` zip-reader cases, and `harness-self-test` in `ci.yml` (lines 117, 138) | `grep -n` of each named case | Verified on the branch head; the criterion names the PR head, which does not exist yet. Left unchecked per coordinator instruction; eligible for check-off at S9 when the PR head equals the reviewed head |
| 41 | Harness contract (3 items: inputs and defaults, copy and reference modes, byte-identical push-down) | PASS | `push-down-ci-harness-inputs.test.ts`, `push-down-ci-contract.test.ts`, push-down suites pass | final Jest gate | Already checked |
| 42 | Self-test: fixtures and MSTest; self-test jobs match the normative table; tables W, I, S, C, O, P, G, K asserted; stem selection and artifact verification; `harness-self-test` in `ci.yml` and the skippable set; legacy cadence documented | PASS | `HarnessSelfTestWorkflow.Tests.ps1`, `HarnessSelfTest.Tests.ps1`, `CiRequiredGate*.Tests.ps1`, `package-sync-ci-workflows-script.test.ts` pass; `.github/workflows/README.md` updated | final Pester and Jest gates | Already checked (6 items) |
| 43 | Self-test (pending-CI, 5 items): self-test jobs succeed; `verify` confirms `dotnet-coverage` counters; all stems selected; setup-dotnet v6 and setup-msbuild v3 evidence; `modified-workflow-needs-green-run` | UNVERIFIED | PR-head CI | S9 | Unchecked |
| 44 | Documentation and harness surfaces (3 items) and DoD (5 items) | PASS | Brief and README updates; CHANGELOG; toolchain clean; no new Python; no host path (scope check (g)) | final artifacts | Already checked |

### #1247 user story

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|-----------|--------|----------|--------------------------|-------|
| 45 | Push-down byte-identical; input defaults keep destination behavior; no undetected drift (3 items) | PASS | Rows 40 and 41 | as above | Already checked; the drift item is checked while spec row 40 is unchecked (reconcile at S9) |
| 46 | Dependabot change passes CI; modern .NET variant coverage; legacy variant run; v6 and v3 evidence; packaged VSIX and npm package byte-identical (5 items) | UNVERIFIED | PR-head CI and packaging run | S9 | Unchecked |

---

## Summary

**Overall Feature Readiness:** READY (pending CI at S9)

Every criterion that can be verified before the pull request exists is satisfied. Code-review finding F-1 (remediation input R1), which affected no acceptance criterion, is resolved by `e93a31c64`, and the fix introduced no new finding. The remaining unchecked criteria depend on the pull request or the PR-head CI run and are owned by the S9 check-off.

**Criteria summary (by source checkbox):**
- **PASS:** 122 criteria (every checked item except #1244 story criterion 5, verified against the final-QC evidence and spot checks in this review)
- **PARTIAL:** 3 criteria (#1244 AC-14; #1247 spec drift-case presence; #1244 story criterion 5, which is checked and cites pending AC-14)
- **UNVERIFIED:** 17 criteria (PR description, PR-head CI, two not-applicable telemetry items)
- **FAIL:** 0 criteria

**Top gaps preventing PASS:**

1. 19 unchecked CI-dependent or pull-request-dependent criteria, owned by the S9 orchestrator check-off. No branch defect blocks them.

**Recommended follow-up verification steps:**

1. At S9, verify the pending-CI rows from the PR-head `CI` run, write the `ci-run.<timestamp>.md` artifact named by the pending-CI record, and reconcile the two user-story items that cite pending spec items.

---

## Acceptance Criteria Check-off

Per the acceptance-criteria tracking rules and the coordinator instruction, this re-audit made no source-file checkbox change: every PASS item was already checked, and the remaining 19 unchecked items are CI-dependent, pull-request dependent, or not applicable and are checked off by the item's orchestrator at S9.

### AC Status Summary

- Source: the six files listed in `## Acceptance Criteria Inventory`
- Total AC items: 142
- Checked off (delivered): 123
- Remaining (unchecked): 19
- Items remaining: #1244 spec AC-1, AC-14, DoD "Behavior matches acceptance criteria in all documented environments", DoD "Telemetry/logging added or updated (if applicable)"; #1246 spec DoD "Behavior matches acceptance criteria in all documented environments", DoD "Telemetry/logging added or updated (if applicable)"; #1247 spec: the six **(pending-CI)** items and "No committed bundle workflow copy can drift from its source undetected"; #1247 user story: the Dependabot, modern .NET, legacy .NET, setup-dotnet v6 and setup-msbuild v3 evidence, and packaged VSIX and npm package items.

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `.dev/active/1244-runtime-tiered-test-cadence/spec.md` | 46 | 42 | 4 | Checkbox-backed |
| `.dev/active/1244-runtime-tiered-test-cadence/user-story.md` | 10 | 10 | 0 | Checkbox-backed; criterion 5 cites pending AC-14 |
| `.dev/active/1246-epic-fast-mode-direct-child-merge/spec.md` | 37 | 35 | 2 | Checkbox-backed |
| `.dev/active/1246-epic-fast-mode-direct-child-merge/user-story.md` | 10 | 10 | 0 | Checkbox-backed |
| `.dev/active/1247-bundled-ci-workflows-generated-and-exercised/spec.md` | 31 | 23 | 8 | Checkbox-backed; six pending-CI items |
| `.dev/active/1247-bundled-ci-workflows-generated-and-exercised/user-story.md` | 8 | 3 | 5 | Checkbox-backed |

No source-file checkbox was changed by this review.
