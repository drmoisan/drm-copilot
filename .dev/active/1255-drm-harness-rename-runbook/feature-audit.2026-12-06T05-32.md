# Feature Audit: drm-harness rename runbook (#1255)

**Audit Date:** 2026-12-06
**Feature Folder:** `.dev/active/1255-drm-harness-rename-runbook`
**Base Branch:** `origin/epic/drm-harness-rename-integration`
**Head Branch:** `feature/drm-harness-rename-runbook-1255`
**Work Mode:** `full-feature`
**Audit Type:** Initial acceptance review

---

## Scope and Baseline

- **Base branch:** `origin/epic/drm-harness-rename-integration` (merge base `a32688eb8b176b651635ff7989016ea2827de470`)
- **Head branch/commit:** `feature/drm-harness-rename-runbook-1255` (commit `7c8b22d7fbd1d029d4e97626201a17c4cd123c02`)
- **Merge base:** `a32688eb8b176b651635ff7989016ea2827de470`
- **Evidence sources:**
  - Primary: `git diff --stat` and `git diff` against the merge base (21 files, 502 insertions, 24 deletions)
  - Feature evidence: `.dev/active/1255-drm-harness-rename-runbook/evidence/**`
  - Additional evidence: the runbook `docs/drm-harness-rename-runbook.md`, read in full
- **Feature folder used:** `.dev/active/1255-drm-harness-rename-runbook`
- **Requirements source:** `spec.md` and `user-story.md` (full-feature)
- **Work mode resolution note:** the caller named `full-feature`.
- **Scope note:** the audit covers the full branch diff. `spec.md` holds seven checkbox criteria under `## Acceptance Criteria`; `user-story.md` holds five. The `## Definition of Done` checkboxes in `spec.md` are not the acceptance-criteria source.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `.dev/active/1255-drm-harness-rename-runbook/spec.md`
- `.dev/active/1255-drm-harness-rename-runbook/user-story.md`

### Acceptance criteria

1. spec AC 1: the runbook exists at the exact path, is non-empty, and covers the six stages each with Steps, Verify, Rollback.
2. spec AC 2: no absolute host path and no host user name; only the allowed placeholders; verified by searches with positive controls recorded under `evidence/`.
3. spec AC 3: fact table for the Claude Code memory path encoding and the Codex equivalent, with status and basis per fact.
4. spec AC 4: verified statements on `remote.origin.url` and `extensions.worktreeConfig`; items 9.2, 9.3, 9.4, 9.5, 9.7, 9.8 labeled unverified.
5. spec AC 5: tonality read-through of the runbook, spec, and user story.
6. spec AC 6: cross-child dependency, pending integration: exact path present in the permanent exclusion list.
7. spec AC 7: pending integration CI: docs-validation green on the integration PR.
8. user-story AC 1: stages covered each with verification and rollback.
9. user-story AC 2: no absolute host path and no host user name.
10. user-story AC 3: fact table with status and verification basis.
11. user-story AC 4: exclusion-list entry, pending integration.
12. user-story AC 5: docs-validation CI, pending integration.

---

## Acceptance Criteria Evaluation

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|-----------|--------|----------|--------------------------|-------|
| 1 | spec AC 1: runbook and six stages with Steps, Verify, Rollback | PASS | File exists, 261 lines; headings `Stage 0 Steps` through `Stage 5 Rollback` each present (18 headings); `git remote set-url origin <new-url>` in Stage 2 step 4; `git worktree repair <repo-root>/.claude/worktrees/<name>` in Stage 3 step 3 | read of `docs/drm-harness-rename-runbook.md`; `evidence/qa-gates/final-qc-static.2026-12-06T05-28.md` | Stage order matches the spec |
| 2 | spec AC 2: no host path or host user name | PASS | Independent search of the runbook for drive-letter patterns, `/Users/`, `/home/` found none; only public identifiers `DanMoisan.drm-*` and `@danmoisan/*` appear, as the spec requires; positive controls in `evidence/other/pattern-controls.2026-12-06T05-24.md` | `git diff --name-only` plus text search | The evidence folder holds no host path either |
| 3 | spec AC 3: fact table | PASS | 18 rows, each with one status; verified rows name host listing or file read on 2026-11-29 with Claude Code 2.1.332; documented rows name the page; unknown rows state the runbook behavior | read of Fact Table section | Covers the Claude Code encoding and the Codex trust and session rows |
| 4 | spec AC 4: verified facts and unverified items | PASS | Verified Facts section states the `remote.origin.url` and `extensions.worktreeConfig` facts and `codex mcp list`; the Unverified Items section labels 9.2, 9.3, 9.4, 9.5, 9.7, 9.8, each with a safe action | read of the two sections | Each item is also cross-referenced in the stage that uses it |
| 5 | spec AC 5: tonality read-through | PASS | `evidence/other/tone-review.2026-12-06T05-26.md` (no FAIL row) and the reviewer's own read of the runbook, spec, and user story: no humor, hyperbole, or metaphor | read against `.claude/rules/tonality.md` | Independent reading agrees with the executor record |
| 6 | spec AC 6: exclusion-list entry | UNVERIFIED (pending integration) | The owning children (#1250 or the residual child) add the entry; this child does not edit the tool or guard; recorded in `evidence/other/pending-integration.2026-12-06T05-27.md` | none possible on this branch | Non-blocking by design; checked at fan-in |
| 7 | spec AC 7: docs-validation CI on the integration PR | UNVERIFIED (pending CI) | Runs only on the integration PR (`child_ci: integration_only`); the job does not read files under `docs/` | none possible on this branch | Non-blocking by design |
| 8 | user-story AC 1 | PASS | Same evidence as criterion 1; each stage has `Verify` and `Rollback` | read of the runbook | |
| 9 | user-story AC 2 | PASS | Same evidence as criterion 2 | text search | |
| 10 | user-story AC 3 | PASS | Same evidence as criterion 3 | read of Fact Table | |
| 11 | user-story AC 4 | UNVERIFIED (pending integration) | Same as criterion 6 | none possible on this branch | Non-blocking by design |
| 12 | user-story AC 5 | UNVERIFIED (pending CI) | Same as criterion 7 | none possible on this branch | Non-blocking by design |

CI-dependent verification: criteria 7 and 12 require CI on the integration PR head and stay pending-CI until it runs. Criteria 6 and 11 require the fan-in check of the exclusion list. The caller instructed that these are non-blocking pending items, and the spec states the same ("the criterion is checked at fan-in"). They are not FAIL.

---

## Summary

**Overall Feature Readiness:** PASS (with four criteria pending integration)

**Criteria summary:**
- **PASS:** 8 criteria
- **PARTIAL:** 0 criteria
- **UNVERIFIED:** 4 criteria (all pending integration or integration CI by design)
- **FAIL:** 0 criteria

**Top gaps preventing PASS:**

1. The exclusion-list entry for `docs/drm-harness-rename-runbook.md` is not present on this branch by design. Confirm it at fan-in before the integration PR is accepted.
2. `docs-validation / Documentation Validation` has not run on the integration PR. It does not read `docs/`, so a green result confirms only that root `README.md` and `LICENSE` remain.

**Recommended follow-up verification steps:**

1. At fan-in, search the rename tool's and guard's permanent exclusion list for the exact string `docs/drm-harness-rename-runbook.md`.
2. After the integration PR opens, confirm the docs-validation job result on the final head.

---

## Acceptance Criteria Check-off

Per the acceptance-criteria tracking rules:
- Criteria evaluated as PASS may be checked off in the authoritative source file(s) if they are represented as markdown checkboxes and are not already checked.
- Criteria evaluated as PARTIAL, FAIL, or UNVERIFIED must remain unchecked.

I verified the five checked items in `spec.md` and the three checked items in `user-story.md` against the evidence above and found the check-off consistent. The four pending items stay unchecked. I made no change to either source file.

### AC Status Summary

- Source: `.dev/active/1255-drm-harness-rename-runbook/spec.md`, `.dev/active/1255-drm-harness-rename-runbook/user-story.md`
- Total AC items: 12 (spec 7, user story 5)
- Checked off (delivered): 8
- Remaining (unchecked): 4
- Items remaining: spec exclusion-list entry (pending integration); spec docs-validation CI (pending integration CI); user-story exclusion-list entry (pending integration); user-story docs-validation CI (pending integration CI)

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `.dev/active/1255-drm-harness-rename-runbook/spec.md` | 7 | 5 | 2 | Two items pending integration by design |
| `.dev/active/1255-drm-harness-rename-runbook/user-story.md` | 5 | 3 | 2 | Two items pending integration by design |

No source-file checkbox change was made by this review.
