# Feature Audit: Product rename tool and guard (#1250)

---

**Audit Date:** 2026-12-06
**Feature Folder:** `.dev/active/1250-drm-harness-rename-tool-and-guard`
**Base Branch:** `epic/drm-harness-rename-integration`
**Head Branch:** `feature/drm-harness-rename-tool-and-guard-1250`
**Work Mode:** `full-feature`
**Audit Type:** Re-review after the awaited CI result (prior audit `feature-audit.2026-12-06T07-51.md`)

---

## Scope and Baseline

- **Base branch:** `epic/drm-harness-rename-integration` (resolved `origin/epic/drm-harness-rename-integration` at `c46262719c80dabd053b62292f6fc5ac3bb49c87`)
- **Head branch/commit:** `feature/drm-harness-rename-tool-and-guard-1250` (commit `bd72c35d23a5853a8fff89e0fe8872ffe20eec89`, pushed)
- **Merge base:** `a32688eb8b176b651635ff7989016ea2827de470`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt` (regenerated 2026-12-06 08:19:17 UTC; `Head SHA: bd72c35d23a5853a8fff89e0fe8872ffe20eec89`, matching the appendix timestamp and the reviewed head)
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt`
  - Feature evidence: `.dev/active/1250-drm-harness-rename-tool-and-guard/evidence/**`
  - CI evidence: run 47625310934 of `CI` (`ci.yml`), `workflow_dispatch` at head `bd72c35d2`, conclusion `success` (read with `gh run view 47625310934`)
  - Additional evidence: `artifacts/pester/powershell-coverage.xml` of the final run; reviewer spot checks listed per row
- **Feature folder used:** `.dev/active/1250-drm-harness-rename-tool-and-guard`
- **Requirements source:** `spec.md` and `user-story.md`
- **Work mode resolution note:** `issue.md` carries the explicit marker `- Work Mode: full-feature`.
- **Scope note:** epic child with `child_ci: integration_only`, fast mode, and `review_mode: concurrent`; there is no child pull request. Since the prior review the only commit is `bd72c35d2`, which adds review records under the feature folder; no production, test, workflow, or data file changed, so every prior PASS row stands. Under the child CI opt-out, AC-18 and US-10 are listed as pending integration CI and do not block the child.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `.dev/active/1250-drm-harness-rename-tool-and-guard/spec.md` — primary source (19 checkbox items, AC-01 to AC-19)
- `.dev/active/1250-drm-harness-rename-tool-and-guard/user-story.md` — secondary source (10 checkbox items, US-01 to US-10)

### From spec.md

1. AC-01 Mapping: committed `rename-mapping.json` passes M1 to M6 and contains every entry and span; fixtures breaking M1 to M6 fail with `PRODUCT_RENAME_MAPPING_INVALID`; rows rewritten longest-first, case-sensitive; unqualified protected spans neither rewritten nor counted.
2. AC-02 Bytes: BOM and line endings preserved byte for byte; binary, non-UTF-8, UTF-16, and symlink inputs skipped and reported.
3. AC-03 Determinism: two dry runs give byte-identical reports; a run after apply reports zero changes and writes nothing.
4. AC-04 Collision: a doubly claimed path exits 4 with `PRODUCT_RENAME_SURFACE_COLLISION`; unclaimed paths are `residual`.
5. AC-05 Committed surface table passes S1 to S6, zero collisions before and after the extension folder move, reassigned paths resolve to their surfaces.
6. AC-06 Exclusions X1 to X7 never rewritten or moved; X3 path under a marker gives no guard finding.
7. AC-07 Issue state resolution, lookup outcomes, one lookup per issue ascending, read-only gh argument lists.
8. AC-08 Dry-run report lists each `.dev/active` folder with issue state and decision.
9. AC-09 Report format: section order, `None.`, no absolute path forms, dry run writes nothing.
10. AC-10 CLI contract: each parameter rule and exit code, including `PRODUCT_RENAME_SURFACE_NOT_INVOCABLE`, dry run default.
11. AC-11 Apply: dirty tree exit 5; `git mv -- <old> <new>` deepest-first; deferred units; failing move exit 6 with applied list.
12. AC-12 Reference scope and X-3 follow-through; hash-coupled advisories in every report.
13. AC-13 Guard modes and finding format; no `.dev/**` findings; no gh call.
14. AC-14 Markers: each invalid marker form exits 2 with `PRODUCT_RENAME_MARKER_INVALID`.
15. AC-15 No product rename: `enforced/` holds only `.gitkeep`; guard exits 0 on the tree; no rename entries and no out-of-scope file changes.
16. AC-16 CI wiring: workflow test, WG02 passes with 12, tier entry passes, brief copies byte-identical.
17. AC-17 Coverage: line coverage >= 85% for each new PowerShell production file in the final QA parallel run.
18. AC-18 Guard CI job runs on pull requests and reports `success` on the integration PR.
19. AC-19 Qualified protected spans (X-5) for spans 16 and 17.

### From user-story.md

1. US-01 Identical reports on repeated runs; zero changes after apply (AC-03).
2. US-02 Collision stop, residual classification, X-6 reassignments, no collision before or after the folder move, X-3 follow-through (AC-04, AC-05, AC-12).
3. US-03 Exclusions, lock files, frozen identifiers, line-scoped literals; `.dev/active` folder inclusion rules (AC-01, AC-06, AC-07, AC-19).
4. US-04 Issue state read only through `gh issue view <N> --json state`; no mutating gh call (AC-07).
5. US-05 Dry-run report lists folders with state and decision (AC-08).
6. US-06 `git mv` deepest-first; dry run writes nothing (AC-09, AC-11).
7. US-07 Guard behavior across marked, unmarked, invalid, and full modes (AC-13, AC-14).
8. US-08 No product rename, no marker shipped, guard passes on the current tree (AC-15).
9. US-09 Line coverage >= 85% for each new PowerShell production file (AC-17).
10. US-10 The guard CI job runs on pull requests and reports success on the integration PR (AC-18).

---

## Acceptance Criteria Evaluation

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|-----------|--------|----------|--------------------------|-------|
| 1 | AC-01 Mapping | PASS | `ProductRename.Mapping.Tests.ps1` (47 It blocks; committed load, M1 to M6, per-entry rewrite, spans); `evidence/other/committed-mapping-check.2026-12-06T07-42.md` 38 rows PASS | `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester` (final run, 0 failed); CI PowerShell shards `success` | Unchanged since prior review |
| 2 | AC-02 Bytes | PASS | Mapping byte cases; `Invoke-ProductRename.Tests.ps1` skip reasons; TG-D22 ordering | final Pester run; CI shards | |
| 3 | AC-03 Determinism | PASS | "produces byte-identical reports on two runs"; Apply test "reports zero changes on a run after an apply" | final Pester run; CI shards | |
| 4 | AC-04 Collision | PASS | Surface collision and residual cases; tool and guard exit 4 cases | final Pester run; source inspection (prior review) | |
| 5 | AC-05 Committed surface table | PASS | `ProductRename.RepoGate.Tests.ps1` R7, R8, R10; `committed-surfaces-check.2026-12-06T07-42.md` 80 rows PASS | final Pester run; CI shards | TG-D26 and TG-D27 recorded |
| 6 | AC-06 Exclusions | PASS | Surface X1 to X7 and X-4 rows; Apply "leaves X1 to X7 paths unwritten and unmoved"; guard X-4 rows | final Pester run | |
| 7 | AC-07 Issue state | PASS | Surface resolution cases; tool lookup cases; `Resolve-ProductRenameFolder` argument list inspected | final Pester run; source inspection | |
| 8 | AC-08 Folder listing | PASS | `ProductRename.Report.Tests.ps1` folder rows; tool folder listing cases | final Pester run | |
| 9 | AC-09 Report format | PASS | Report section-order and path-safety cases; "records zero store writes and zero git mv" | final Pester run | |
| 10 | AC-10 CLI contract | PASS | Parameter rules and exit codes 2 to 7 in `Invoke-ProductRename.Tests.ps1` | final Pester run | |
| 11 | AC-11 Apply | PASS | Tool dirty-tree exit 5; Apply deepest-first, deferred unit, exit 6 with applied lines | final Pester run | |
| 12 | AC-12 Reference scope | PASS | Apply reference-scope and X-3 rows; Report advisory rows | final Pester run | |
| 13 | AC-13 Guard modes | PASS | Guard modes context; guard script has no gh call site; CI guard step passed on Linux | final Pester run; CI job `product-rename-guard / Product Rename Guard` | |
| 14 | AC-14 Markers | PASS | Guard exit 2 cases; Surface marker cases | final Pester run | |
| 15 | AC-15 No product rename | PASS | `git ls-files scripts/product-rename/enforced/` lists only `.gitkeep` (reviewer re-run at `bd72c35d2`); `git diff --name-only --diff-filter=AM a32688eb..HEAD` lists only Implementation Strategy paths and this child's records; RepoGate R10 and the CI guard job pass on the tree | `git ls-files scripts/product-rename/enforced/`; `git diff --name-only --diff-filter=AM a32688eb8b176b651635ff7989016ea2827de470..HEAD` | |
| 16 | AC-16 CI wiring | PASS | `ProductRenameGuardWorkflow.Tests.ps1`; WG02 passes with 13; tier entry present; four brief copies byte-identical (prior review re-run); CI `CI Required Gate` `success` | final Pester and pytest runs; CI run 47625310934 | Recorded deviation: the AC text says "passes with 12"; the delivered count of 13 is correct (TG-D28). Non-blocking code-review Minor asks for the spec text to be aligned. |
| 17 | AC-17 Coverage | PASS | JaCoCo `LINE` counters in `artifacts/pester/powershell-coverage.xml`: 100%, 100%, 99.22%, 96.82%, 98.44% | prior-review `awk` extraction of the `scripts/product-rename` package counters; file unchanged | |
| 18 | AC-18 Guard job success on the integration PR | UNVERIFIED | CI run 47625310934 (`workflow_dispatch` at the child head) shows `product-rename-guard / Product Rename Guard` `success`; the pull-request trigger is asserted by `ProductRenameGuardWorkflow.Tests.ps1`. The criterion names the integration PR, which has not yet run CI for this head. | `gh run view 47625310934 --json jobs` | Pending integration CI under `child_ci: integration_only`; non-blocking for this child. The owning orchestrator run checks it off at S9. |
| 19 | AC-19 Qualified spans | PASS | Mapping X-5 cases; guard X-5 cases | final Pester run | |
| 20 | US-01 | PASS | AC-03 | final Pester run | |
| 21 | US-02 | PASS | AC-04, AC-05, AC-12 | final Pester run | |
| 22 | US-03 | PASS | AC-01, AC-06, AC-07, AC-19 | final Pester run | |
| 23 | US-04 | PASS | AC-07 | final Pester run | |
| 24 | US-05 | PASS | AC-08 | final Pester run | |
| 25 | US-06 | PASS | AC-09, AC-11 | final Pester run | |
| 26 | US-07 | PASS | AC-13, AC-14 | final Pester run | |
| 27 | US-08 | PASS | AC-15 | reviewer re-run commands of row 15 | |
| 28 | US-09 | PASS | AC-17 | coverage file | |
| 29 | US-10 | UNVERIFIED | AC-18; child-head dispatch run green | `gh run view 47625310934 --json jobs` | Pending integration CI; non-blocking for this child |

---

## Summary

**Overall Feature Readiness:** READY (child merge into the integration branch); AC-18 and US-10 pending integration CI

**Criteria summary:**
- **PASS:** 27 criteria
- **PARTIAL:** 0 criteria
- **UNVERIFIED:** 2 criteria (AC-18, US-10; CI-dependent, pending integration CI, non-blocking under `child_ci: integration_only`)
- **FAIL:** 0 criteria

**Top gaps preventing PASS:**

1. AC-18 and US-10 name the integration PR. The child-head `workflow_dispatch` run shows the guard job green, which is strong supporting evidence, but the criterion is confirmed only by the integration PR CI run.

**Changes since the prior audit:**

- Prior gap 2 (`modified-workflow-needs-green-run`) is closed by CI run 47625310934 at the reviewed head.
- Prior finding FA-B1 is reclassified as non-blocking pending integration CI, per the run context (`child_ci: integration_only`), which states that CI-dependent criteria do not block the child.

**Recommended follow-up verification steps:**

1. After the integration PR CI completes, confirm `product-rename-guard / Product Rename Guard` and `CI Required Gate` report `success` on the integration head.
2. The owning orchestrator run checks off AC-18 and US-10 per the CI-dependent criteria rule.

---

## Acceptance Criteria Check-off

Per the acceptance-criteria tracking rules:
- Criteria evaluated as **PASS** may be checked off in the authoritative source file(s) if they are represented as markdown checkboxes and are not already checked.
- Criteria evaluated as **PARTIAL**, **FAIL**, or **UNVERIFIED** must remain unchecked.

### AC Status Summary

- Source: `.dev/active/1250-drm-harness-rename-tool-and-guard/spec.md`, `.dev/active/1250-drm-harness-rename-tool-and-guard/user-story.md`
- Total AC items: 29
- Checked off (delivered): 27
- Remaining (unchecked): 2
- Items remaining: AC-18 "The guard CI job `product-rename-guard / Product Rename Guard` runs on pull requests and reports `success` on the integration PR (pending integration CI, `child_ci: integration_only`)."; US-10 "The guard CI job runs on pull requests and reports success on the integration PR (spec AC-18; pending integration CI, `child_ci: integration_only`)."

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `spec.md` | 19 | 18 | 1 | Checkbox-backed; AC-18 pending integration CI |
| `user-story.md` | 10 | 9 | 1 | Checkbox-backed; US-10 pending integration CI |

No source-file checkbox change was made by this review: every PASS item was already checked by the executor, and the two CI-dependent items remain unchecked for the owning orchestrator run to check off at S9.
