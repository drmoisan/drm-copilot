# Feature Audit: move the MCP package to the @dmoisan npm scope (#1286)

- Reviewer: feature-review agent
- Audit date: 2026-12-10 (UTC)
- Work mode: `full-feature` (from `issue.md`); acceptance-criteria sources are `spec.md` and `user-story.md`

## Scope and Baseline

- Base branch: `main`, resolved as `origin/main` at `aeaae31df95f9bc2d728f4801a7fda9184dbe2b1` (`git merge-base origin/main HEAD` after `git fetch origin`). The delegation named `333a59903`; `origin/main` advanced by pull request #1295 (eight `.dev/potential/promoted/` files), which the head contains through its sync merge.
- Head: `c5324504eedd62c35589d899dd492f4b4667ece0`, PR #1297, CI running concurrently.
- Scope: the full branch diff, 67 paths. Production changes: generator source and four generated MCP configurations, the MCP package manifest and lock file, three workflows, three release scripts, the product rename mapping and module, three extension sources, README files, and the two owner runbooks. Tests: seven updated, one added.
- Evidence: `artifacts/pr_context.summary.txt` and `artifacts/pr_context.appendix.txt` (fresh at the head), feature folder evidence, and reviewer runs listed in the policy audit.

## Acceptance Criteria Inventory

### Acceptance criteria

- Spec AC-1 to AC-22 (22 items).
- User story: 17 items, each mapped to spec criteria (US-1 to US-17 below, in file order).
- Total: 39 items.

## Acceptance Criteria Evaluation

| ID | Criterion (short) | Status | Evidence |
|---|---|---|---|
| AC-1 | No live `@danmoisan/drm-harness-mcp`; generated files via generator | PASS | scope-verification.2026-12-10T17-55.md (git grep exit 1, rg 0 matches); reviewer generator `-Check` exit 0 |
| AC-2 | Old package, bin name, publisher ids, GitHub owner unchanged | PASS | scope-verification.2026-12-10T17-55.md hit lists; `manifest.bin` Jest assertion passes |
| AC-3 | Mapping `to`, `scope_moves`, M7, M2 scope move, coupled tables | PASS | Diff of rename-mapping.json and ProductRename.Mapping.psm1; reviewer Pester run: Mapping 149 and RepoGate 46 tests, 0 failures; guard exit 0; Jest parity test passes |
| AC-4 | New old-package prose only in guard-excluded paths | PASS | Reviewer guard run exit 0; CI `product-rename-guard / Product Rename Guard` pass at c5324504e. Checked off by this review |
| AC-5 | Release scripts and workflows use the new name; floor unchanged | PASS | Diff; four Pester suites pass in the final gate; `config/release-reconciliation-floor.json` not in the diff |
| AC-6 | MCP manifest and lock names; root lock unchanged | PASS | `npm --prefix packages/mcp-server ci --dry-run` exit 0 (scope-verification); CI `NPM Audit Gate / npm audit (packages/mcp-server)` pass; root `package-lock.json` not in the diff. Checked off by this review |
| AC-7 | Generator no drift; push-down contract tests pass | PASS | Reviewer `-Check` exit 0; final Pester and pytest gates 0 failures |
| AC-8 | Release runbook names `dmoisan` and the new package throughout | PASS | Reviewer reading: intro, H5, token table, steps 1, 2, 3, 7, 10, `### Before you start`, owner instructions; remaining `danmoisan` hits are the old package, step 10, and the scope-move record |
| AC-9 | Steps 1 and 2 complete; owner step 2 status lines and items (a) to (h) | PASS | Step 1 status (2026-12-09, evidence path), step 2 status and registry facts with the consequence; owner step 2 opens with the completed-status line and the status paragraph; items 1 to 8 match (a) to (h) in order, including email verification, authenticator app, passkey fallback, recovery codes, the README command, the dry run, `npm login`/`npm whoami`, the approval note, `dist-tags`, and the hand-off. The inaccurate clause in item 6 is CR-3, graded under AC-22 |
| AC-10 | Owner step 3 on `@dmoisan` under `dmoisan`; owner step 4 replacement note | PASS | Release runbook lines 217-257 |
| AC-11 | Step 10 deferred; message names the new package; step 9 and `Order and timing` | PASS | Release runbook lines 119-128, 143-148, 268-281 |
| AC-12 | Decisions record the 2026-12-10 scope move and reasons | PASS | `## Decisions and context`, last bullet |
| AC-13 | Nothing published, tagged, deprecated, or renamed | PASS | scope-verification.2026-12-10T17-55.md; pull_request run 48611889549 skipped the publish steps |
| AC-14 | Toolchains pass; Mapping module at least 85%; size limits | PASS | Final static and test gates; Mapping 221/221 (also in the reviewer run); largest covered file 624 lines |
| AC-15 | Division of work in the scope table; opening prose names the other runbook | PASS | `Start here` scope table; release `## About this runbook`; rename `## Purpose and Audience` with the 2026-12-09 merge and #1283 |
| AC-16 | Identical `Start here` section first in both files; Pester gate in CI | PENDING-CI | Content matches elements 1 to 4 and rows 1 to 8; reviewer diff of lines 3 to 23 identical; test 12/12 locally; guard exit 0. The PowerShell QC test shards were still running in CI at review time |
| AC-17 | Every step and cross-reference consistent with the table; terms defined | PARTIAL | Zero-match searches pass (reviewer run) and terms are defined, but `### Owner step 3` item 6 sends the agent to step 5 before step 4 (CR-1). Reverted to unchecked by this review |
| AC-18 | Repository rename only in rename Stage 2, in the D-1286-10 order | PASS | Rename Stage 2 precondition, steps 1 to 9, Verify, and Rollback; release step 12 and owner step 12 are pointers only |
| AC-19 | Stale statements removed | PASS | Reviewer zero-match searches (14 strings, 0 hits in both files) and reading of the RL and RN corrections |
| AC-20 | Rename Stage 1 step 8 per the migration code | PASS | Matches `settings-migration.ts` (log tag, `copied`, `failed to copy`, run-once marker per scope, old keys untouched) and `settings-migration-plan.ts` (folder-level message) |
| AC-21 | Rename Stage 0 `dist-tags.latest` check | PASS | Stage 0 step 2, first Verify bullet, rationale; `npm view` only in the `dist-tags.latest` form (3 lines); step 3 points to release step 7 by path; step 8 records rulesets |
| AC-22 | End-to-end reading finds no contradiction and no stale state | FAIL | The reviewer's reading (below) found CR-1, CR-2, and CR-3 in the release runbook; the executor evidence `runbook-consistency.2026-12-10T17-56.md` reported none |
| US-1 | No live old new-name; generator only | PASS | As AC-1 |
| US-2 | Unchanged identities | PASS | As AC-2 |
| US-3 | Mapping with scope move; guard passes | PASS | As AC-3 and AC-4 |
| US-4 | Release scripts and workflows | PASS | As AC-5 |
| US-5 | Manifest and lock names | PASS | As AC-6 |
| US-6 | Generator and push-down contracts | PASS | As AC-7 |
| US-7 | Release runbook account, status, record | PASS | As AC-8 and AC-9 |
| US-8 | Owner steps 3, 4, 10; decisions | PASS | As AC-10 to AC-12 |
| US-9 | Nothing published | PASS | As AC-13 |
| US-10 | Toolchains and coverage | PASS | As AC-14 |
| US-11 | Identical `Start here`, test in CI | PENDING-CI | As AC-15 and AC-16 |
| US-12 | Cross-references and order agree with the table | PARTIAL | As AC-17 (CR-1). Reverted to unchecked by this review |
| US-13 | Repository rename once, in Stage 2 | PASS | As AC-18 |
| US-14 | No stale statement | PASS | As AC-19 |
| US-15 | Stage 1 step 8 migration | PASS | As AC-20 |
| US-16 | Stage 0 `dist-tags.latest` | PASS | As AC-21 |
| US-17 | End-to-end reading by task and review | FAIL | As AC-22 |

### End-to-end runbook reading (AC-22)

The reviewer read both runbooks in the order of the `Start here` table: row 1 (release steps 1-2 and owner step 2), row 2 (the merge of #1286), row 3 (release steps 3-4, owner steps 3 and 4), row 4 (release steps 5-9), row 5 (rename Stages 0-1), row 6 (release step 11 and owner step 11, step 10 deferred), row 7 (rename Stage 2, release step 12, owner step 12), row 8 (rename Stages 3-5), then the remaining sections of both files.

- Contradictions with the table or another instruction:
  - CR-1: `### Owner step 3` item 6 ("The agent then starts step 5") conflicts with row 4 "Row 3 is complete" and with `Order and timing`.
  - CR-2: ordered step 4 `Fallback` ("then creates the policy before the next release") conflicts with `### Owner step 4`, which creates the policy first.
  - CR-3: `### Owner step 2` item 6 says `--tag bootstrap` keeps the placeholder from being offered as the normal version; the status paragraph, ordered step 2, item 7, and H5 state that `latest` is the placeholder.
- Completed or obsolete state presented as pending: none. Release steps 1 and 2 and owner step 2 carry status lines; rename Stage 0 step 1 states the merge as done; sequence rows 1 and 2 are `Complete`.
- Every sequence-table row names an existing step or stage: confirmed (release steps 1 to 12, owner step headings 2, 3, 4, 10, 11, 12; rename Stages 0 to 5).
- Searches and test: the AC-17 and AC-19 zero-match searches return 0 in both files (reviewer run); the `Start here` sections are identical; the Pester gate passes locally.
- Non-blocking observations (code review): `<pack>` absent from the placeholder legend; the Stage 5 precondition names Stage 3 Verify while row 8 runs Stages 3-5 in order; Stage 2 step 7 precedes the step that triggers it; the `VSCE_PAT` deletion has no table row.
- Result: FAIL until CR-1 to CR-3 are corrected and the reading is repeated.

## Summary

- PASS: 33 (AC-1 to AC-15, AC-18 to AC-21; US-1 to US-10, US-13 to US-16)
- PENDING-CI: 2 (AC-16, US-11)
- PARTIAL: 2 (AC-17, US-12)
- FAIL: 2 (AC-22, US-17)
- Recommendation: not ready to merge. Apply the three light fixes in `remediation-inputs.2026-12-10T18-20.md`, then re-run the `Start here` Pester gate and repeat the end-to-end reading. AC-16 and US-11 close when the PowerShell QC CI jobs pass at the final head.

## Acceptance Criteria Check-off

- Newly checked off in `spec.md` by this review: AC-4 (guard local exit 0 and CI pass) and AC-6 (CI npm audit pass for `packages/mcp-server`, dry-run evidence, root lock file unchanged).
- Reverted to unchecked by this review: spec AC-17 and the user-story criterion "Every cross-reference between the runbooks names a repository-relative path ...", both PARTIAL because of CR-1.
- Left unchecked: AC-16 and the user-story `Start here` criterion (pending CI), AC-22 and the user-story end-to-end reading criterion (FAIL).

### AC Status Summary

- Source: `.dev/active/1286-move-mcp-package-to-dmoisan-npm-scope/spec.md` and `.dev/active/1286-move-mcp-package-to-dmoisan-npm-scope/user-story.md`
- Total AC items: 39
- Checked off (delivered): 33
- Remaining (unchecked): 6
- Items remaining: spec AC-16, AC-17, AC-22; user story "A first-time owner who opens either runbook first reads an identical `Start here` section ...", "Every cross-reference between the runbooks names a repository-relative path ...", "A final-phase task and the feature review read both runbooks end to end ..."
