# Feature Audit: drm-harness residual sweep and guard enforcement (#1257)

**Audit Date:** 2026-12-06
**Auditor:** feature-review agent
**Work Mode:** full-feature (AC sources: spec.md and user-story.md)

---

## Scope and Baseline

- Base branch: `epic/drm-harness-rename-integration` (resolved `origin/epic/drm-harness-rename-integration`), supplied by the caller and confirmed in artifacts/pr_context.summary.txt.
- Merge base: `06332e613e1d90897fd2a067253747cfbc2a1348` (committed 2026-12-06T15:08:28-05:00).
- Reviewed head: `ead669680379d3347930efd1397086c6ec9671c3`; PR context generated 2026-12-06 21:53:47 UTC at the same head (not stale).
- Scope: full branch diff, 154 paths, 22 commits. Epic #1249 child, fast mode, `child_ci: integration_only`; CI-dependent criteria are pending integration CI.
- Evidence reviewed: the feature folder `evidence/` tree (baseline, other, regression-testing, qa-gates), the tool data under `scripts/product-rename/`, and coverage files `artifacts/pester/powershell-coverage.xml`, `artifacts/python/lcov.info`, `extensions/drm-harness/coverage/coverage-summary.json`.

---

## Acceptance Criteria Inventory

spec.md `## Acceptance Criteria`: 16 items (14 checked at review start). user-story.md `## Acceptance Criteria`: 9 items (7 checked at review start).

| ID | Source | Criterion (short) |
|----|--------|-------------------|
| S1 | spec.md | Whole-tree dry-run report recorded before the apply, listing every file and path rename |
| S2 | spec.md | Report lists each `.dev/active` folder with run-time issue state and decision |
| S3 | spec.md | Precondition check passes before the apply |
| S4 | spec.md | Apply with `-Surface residual` produces the sweep diff with `git mv`; no hand change |
| S5 | spec.md | Open-issue folders rewritten; finished-work records unchanged; no issue body edit |
| S6 | spec.md | Epic records, children folders, potentials, evidence, runbook unchanged |
| S7 | spec.md | No rewrite of an X-1 identifier or the repository slug |
| S8 | spec.md | No old extension folder path form outside exclusions before the apply |
| S9 | spec.md | X-6 set renamed together; workflow tests pass |
| S10 | spec.md | Brief CI section updated in every copy; byte identity passes |
| S11 | spec.md | Discovery resources regenerated when needed; check mode passes |
| S12 | spec.md | `Invoke-HarnessGeneration.ps1 -Check` reports no drift |
| S13 | spec.md | Renamed test files keep consistent config keys; suites pass |
| S14 | spec.md | Whole-tree dry run after the apply reports no remaining changes |
| S15 | spec.md | Residual then full marker added after the no-change run; guard PASS full=true locally |
| S16 | spec.md | Every suite that reads residual content passes in final QA; integration CI pending |
| U1 | user-story.md | Dry-run report lists each `.dev/active` folder with state and decision |
| U2 | user-story.md | Open folders rewritten; finished and epic records, evidence, runbook unchanged |
| U3 | user-story.md | Run halts before the apply on a precondition defect |
| U4 | user-story.md | No X-1 rewrite and no slug rewrite |
| U5 | user-story.md | Old extension folder path forms already rewritten (X-3) |
| U6 | user-story.md | X-6 set renamed together; brief updated in every copy |
| U7 | user-story.md | Discovery check mode passes; generator `-Check` no drift |
| U8 | user-story.md | Whole-tree run after the apply reports no changes; guard passes locally |
| U9 | user-story.md | Every residual-reading suite passes in final QA; integration CI pending |

---

## Acceptance Criteria Evaluation

| ID | Verdict | Evidence | Notes |
|----|---------|----------|-------|
| S1 | PASS | evidence/other/rename-dry-run.2026-12-06T20-44.md (116 files, 4 renames) | Every file is listed; one row's occurrence count is understated by the tool (CR-4, F-1257-1). |
| S2 | PASS | rename-dry-run.2026-12-06T20-44.md `## .dev/active Folders` (125 rows; 5 unresolved excluded) | |
| S3 | PASS | evidence/other/halt-check.2026-12-06T20-49.md (conditions 1-7 PASS) | Tool data verified: X-2 rows and X-1 spans present in rename-mapping.json; exclusions present in rename-surfaces.json `permanent_exclusions`. |
| S4 | PASS | evidence/other/apply-run.2026-12-06T20-56.md; commit 2b5f0cf4f | 4 renames recorded as R in the diff. |
| S5 | PASS | apply-run (1069 and 1082 rewritten); evidence/regression-testing/exclusion-invariants.2026-12-06T21-04.md | Branch diff contains no path under `.dev/completed/`, `.dev/archive/`, `.dev/potential/promoted/`. |
| S6 | PASS | exclusion-invariants.2026-12-06T21-04.md | Branch diff contains no path under `.dev/epics/drm-harness-rename/` or `.dev/active/*/evidence/` other than this item's own new evidence. |
| S7 | PASS | halt-check condition 3; exclusion-invariants X-1 count table | |
| S8 | PASS | rename-dry-run-extension-reference.2026-12-06T20-44.md | |
| S9 | PASS | brief-parity.2026-12-06T21-05.md; phase-gate.P2.2026-12-06T21-17.md | Reviewer grep: no `drm-copilot` string remains under `.github/`. |
| S10 | PASS | brief-parity.2026-12-06T21-05.md | Brief copies already name `drm-harness-extension-tests` (rewritten by #1252); byte identity passes. |
| S11 | PASS | generation-checks.2026-12-06T21-02.md | No discovery source changed; check mode exit 0. |
| S12 | PASS | generation-checks.2026-12-06T21-02.md; phase-gate.P2 and P3 | |
| S13 | PASS | apply-run; phase-gate.P2.2026-12-06T21-17.md | config/poshqc-shard-weights.json key renamed by the tool; file-size, shard-weight, leak suites pass. |
| S14 | FAIL | zero-change-run.2026-12-06T21-18.md and zero-change-assessment.2026-12-06T21-18.md | 1 file, 10 occurrences (`extensions/drm-harness/CHANGELOG.md`); tool data lacks the exclusion (CR-3, F-1257-3). |
| S15 | PARTIAL | marker-commit.2026-12-06T21-20.md; guard-full-enforcement.2026-12-06T21-20.md | Guard PASS full=true locally. The markers followed a run that was not zero-change; the criterion's precondition is met only after CR-3 is fixed. The source checkbox was checked by the executor and is left as is (reviewers do not uncheck); re-verify after remediation. |
| S16 | FAIL | final-gate-pester.2026-12-06T21-49.md (2 failures); final-gate-pytest and final-gate-jest pass | CR-1 (F-1257-2); integration CI pending. |
| U1 | PASS | rename-dry-run.2026-12-06T20-44.md | |
| U2 | PASS | apply-run; exclusion-invariants | |
| U3 | PASS | halt-check.2026-12-06T20-49.md | Halt conditions evaluated before the apply; none triggered. |
| U4 | PASS | halt-check condition 3; exclusion-invariants | |
| U5 | PASS | rename-dry-run-extension-reference.2026-12-06T20-44.md | |
| U6 | PASS | brief-parity.2026-12-06T21-05.md | |
| U7 | PASS | generation-checks.2026-12-06T21-02.md | |
| U8 | FAIL | zero-change-assessment.2026-12-06T21-18.md; guard-full-enforcement.2026-12-06T21-20.md | Guard part passes; zero-change part fails (CR-3). |
| U9 | FAIL | final-gate-pester.2026-12-06T21-49.md | CR-1; integration CI pending. |

Additional review findings outside the AC text: CR-2 (Enter-DrmHarnessShell.ps1 0% line coverage), CR-4 (tool count defect), CR-5 (Codespaces workspace path in `.devcontainer/post-create.sh`), CR-6 and CR-7 (awaiting integration CI). See code-review.2026-12-06T22-00.md.

---

## Summary

20 of 25 criteria PASS, 1 PARTIAL (S15), 4 FAIL (S14, S16, U8, U9). The sweep itself is tool-produced and its invariants (exclusions, X-1 identifiers, slug, X-3, X-6) hold. The open items are the zero-change boundary for the release-owned changelog, the ledger chain replay deferred from #1252 and #1253, one changed file at 0% coverage, a tool report count defect, a Codespaces workspace path, and integration CI. Verdict: REMEDIATION_REQUIRED.

### Acceptance Criteria Status
- Source: .dev/active/1257-drm-harness-residual-sweep-and-guard-enforcement/spec.md, .dev/active/1257-drm-harness-residual-sweep-and-guard-enforcement/user-story.md
- Total AC items: 25
- Checked off (delivered): 21 (spec 14, user story 7)
- Remaining (unchecked): 4
- Items remaining: spec "A whole-tree tool dry run after the apply reports no remaining changes."; spec "Every test suite that reads residual content passes in the final QA run ..."; user story "A whole-tree tool run after the apply reports no remaining changes, and the guard in full-enforcement mode passes locally; ..."; user story "Every test suite that reads residual content passes in the final QA run (parallel runs only); ..."

---

## Acceptance Criteria Check-off

No new check-off in this review: every PASS item was already checked in its source file, and the four FAIL items stay unchecked. S15 stays checked as the executor left it; this audit records it as PARTIAL pending re-verification after CR-3.
