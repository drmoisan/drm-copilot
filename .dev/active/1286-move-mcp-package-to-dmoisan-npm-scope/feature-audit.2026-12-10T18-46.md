# Feature Audit: move the MCP package to the @dmoisan npm scope (#1286), re-audit after light remediation cycle 1

- Reviewer: feature-review agent
- Audit date: 2026-12-10 (UTC)
- Work mode: `full-feature` (from `issue.md`); acceptance-criteria sources are `spec.md` and `user-story.md`

## Scope and Baseline

- Base branch: `main`, resolved as `origin/main` at `aeaae31df95f9bc2d728f4801a7fda9184dbe2b1`.
- Head: `3de12e9bcb7cbd71013b9d3354f4b741006cb9b4`, PR #1297, CI running concurrently.
- Scope: the full branch diff. The cycle delta `c5324504e..HEAD` changes only Markdown (two runbooks, AC sources, review artifacts, evidence). Criteria whose evidence lies in unchanged files carry forward from `feature-audit.2026-12-10T18-20.md`.

## Acceptance Criteria Inventory

### Acceptance criteria

- Spec AC-1 to AC-22 (22 items).
- User story: 17 items (US-1 to US-17, in file order).
- Total: 39 items.

## Acceptance Criteria Evaluation

| ID | Criterion (short) | Status | Evidence |
|---|---|---|---|
| AC-1 to AC-15 | Package rename, mapping, scripts, manifests, generator, release runbook content, nothing published, toolchains, division of work | PASS | Carried forward from the first review; the cycle changed none of their files except the runbook lines graded below, which do not affect these criteria |
| AC-16 | Identical `Start here` section first in both files; Pester gate in CI | PENDING-CI | Reviewer byte comparison: identical (22 lines); cycle selection run 12 of 12 OwnerRunbookStartHere tests pass. PowerShell QC shards pending in CI at review time |
| AC-17 | Every step and cross-reference consistent with the table; terms defined | PASS | R1 fixed (owner step 3 item 6 waits for step 4); `<pack>` now defined; zero-match searches 0 hits (executor twelve, reviewer six) |
| AC-18 | Repository rename only in rename Stage 2 | PASS | Unchanged; release step 12 and owner step 12 remain pointers |
| AC-19 | Stale statements removed | PASS | Zero-match searches 0 hits; the superseded manual-publish alternative removed from step 4 `Check` |
| AC-20 | Rename Stage 1 step 8 per the migration code | PASS | Unchanged in the cycle |
| AC-21 | Rename Stage 0 `dist-tags.latest` check | PASS | Unchanged in the cycle |
| AC-22 | End-to-end reading finds no contradiction and no stale state | PASS | Executor evidence runbook-consistency.2026-12-10T18-40.md and the reviewer reading below |
| US-1 to US-10 | As AC-1 to AC-14 | PASS | Carried forward |
| US-11 | Identical `Start here`, test in CI | PENDING-CI | As AC-16 |
| US-12 | Cross-references and order agree with the table | PASS | As AC-17 |
| US-13 to US-16 | As AC-18 to AC-21 | PASS | As above |
| US-17 | End-to-end reading by task and review | PASS | As AC-22 |

### End-to-end runbook reading (AC-22)

The reviewer read both runbooks at `3de12e9bc` in the order of the `Start here` table, then the remaining sections.

- Row 1 (release steps 1-2, owner step 2): both carry completed status lines. Owner step 2 item 6 now agrees with item 7, the status paragraph, ordered step 2 `Check`, and H5 that `latest` is the placeholder.
- Row 2 (merge of #1286): no runbook step; the package name is `@dmoisan/drm-harness-mcp` throughout. Its `Complete` status describes the state after this pull request merges, which is when the runbooks become current.
- Row 3 (release steps 3-4): ordered steps 3 and 4 and owner steps 3 and 4 agree. Owner step 3 item 6 waits for step 4 before step 5. The step 4 fallback and `Check` follow the owner step 4 order (policy first; manual upload only after an authorization failure in step 6).
- Row 4 (release steps 5-9): version `2.0.5` matches `packages/mcp-server/package.json` at `2.0.4`; step 6 needs the owner's instruction; step 9 points to rename Stages 0-1 and then step 11, with step 10 deferred.
- Row 5 (rename Stages 0-1): the preconditions cite row 5 and release step 9; Stage 0 step 2 and Verify use `dist-tags.latest`.
- Row 6 (release step 11, step 10 deferred): step 11 and owner step 11 start after rename Stage 1 Verify; owner step 10 is deferred and does not block.
- Row 7 (rename Stage 2): the only repository-rename procedure; release step 12 and owner step 12 point to it; the 2-day period starts at Stage 2 step 3.
- Row 8 (rename Stages 3-5): Stage 4 follows Stage 3 Verify and Stage 5 now follows Stage 4 Verify, which matches "in stage order".
- Contradictions: none found. Completed or obsolete state as pending: none. Undefined terms: none found (release `## Terms` covers agent, owner, dist-tag, trusted publisher, OIDC, provenance, Trusted Publishing policy, epic, decision labels; rename `## Terms` and legend cover the rest, including `<pack>`). Every sequence-table row names an existing step or stage.
- Non-blocking observations (code review): the step 6 `Check` does not restate the fallback outcome; rename Stage 2 step 7 precedes the step that triggers it.
- Result: PASS.

## Summary

- PASS: 37 (AC-1 to AC-15, AC-17 to AC-22; US-1 to US-10, US-12 to US-17)
- PENDING-CI: 2 (AC-16, US-11)
- PARTIAL: 0
- FAIL: 0
- Recommendation: ready for the CI green gate. AC-16 and US-11 close when the PowerShell QC test shards pass at the final head; the item orchestrator checks them off at S9.

## Acceptance Criteria Check-off

- Already checked at the head by the cycle executor and confirmed PASS by this review: spec AC-17 and AC-22, and the user-story criteria for cross-references (US-12) and the end-to-end reading (US-17). No further check-off was needed.
- Left unchecked: spec AC-16 and the user-story `Start here` criterion (US-11), pending CI.
- Reverted by this review: none.

### AC Status Summary

- Source: `.dev/active/1286-move-mcp-package-to-dmoisan-npm-scope/spec.md` and `.dev/active/1286-move-mcp-package-to-dmoisan-npm-scope/user-story.md`
- Total AC items: 39
- Checked off (delivered): 37
- Remaining (unchecked): 2
- Items remaining: spec AC-16; user story "A first-time owner who opens either runbook first reads an identical `Start here` section as the first section ..."
