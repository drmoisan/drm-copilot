# Code Review: move the MCP package to the @dmoisan npm scope (#1286), re-audit after light remediation cycle 1

- Base: `origin/main` at merge base `aeaae31df95f9bc2d728f4801a7fda9184dbe2b1`
- Head: `3de12e9bcb7cbd71013b9d3354f4b741006cb9b4` (PR #1297)
- Prior review head: `c5324504e` (artifacts `*.2026-12-10T18-20.md`)
- Reviewer: feature-review agent, 2026-12-10 (UTC)
- Sources: `git diff c5324504e..HEAD`, the prior review artifacts, `artifacts/pr_context.summary.txt` and `artifacts/pr_context.appendix.txt` (generated at `c5324504e`; the delta is Markdown only), and the cycle evidence

## Executive Summary

The cycle changes six lines across the two owner runbooks and adds evidence. Each of the three blocking findings of the first review is corrected with text that agrees with the `Start here` table and with the other steps it previously contradicted. The executor also removed the obsolete alternative from the ordered step 4 `Check`, defined `<pack>`, and set the rename Stage 5 precondition to Stage 4 Verify; each of these is correct and consistent. The `## Start here` sections were not edited and remain byte-identical. The reviewer's repeated end-to-end reading found no new contradiction. No code, test, or configuration file changed.

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Info | `.dev/active/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md` | `### Owner step 3`, item 6 | R1 resolved: "The agent starts step 5 only after you have also reported step 4 done." The 2-day expiry sentence is kept. | None. | Agrees with `Start here` row 4, `Order and timing`, and owner step 4 item 6. | Cycle diff line 236 |
| Info | `.dev/active/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md` | Ordered step 4, `Fallback` and `Check` | R2 resolved: the policy is created in step 4; a manual upload follows only an authorization failure of the step 6 extension publish job; later releases use the existing policy. The `Check` now reads "the publisher page lists the policy." | None. | Matches `### Owner step 4` items 3 to 6 and its closing upload procedure; the token-scope table reference to "the manual first-publish fallback in step 4" still names the correct location. | Cycle diff lines 100 and 102 |
| Info | `.dev/active/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md` | `### Owner step 2`, item 6 | R3 resolved: `--tag bootstrap` adds the `bootstrap` label; npm also set `latest` to the placeholder because this was the first publish. | None. | Agrees with item 7, the status paragraph, ordered step 2 `Check`, and H5. | Cycle diff line 205 |
| Info | `docs/drm-harness-rename-runbook.md` | `## Placeholder Legend`; `## Ordering Table` Stage 5 row | `<pack>` is defined, and the Stage 5 precondition is "Row 8: Stage 4 Verify passed." | None. | Closes two non-blocking observations of the first review; consistent with row 8 "in stage order" and the stage-order rule in `## Purpose and Audience`. | Cycle diff lines 65 and 78 |
| Minor | `.dev/active/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md` | Ordered step 6 `Check` | "both workflow runs finish green" has no stated outcome for the Marketplace fallback path, in which the extension publish run ends red and the owner uploads manually (`### Owner step 4`). Step 7 then verifies the listing. Text predates the cycle. | Optional: add "or, after the owner step 4 manual upload, the Marketplace page shows the version." | Not a contradiction: the fallback is the documented response to the failed check, and step 7 verifies the result. | Release runbook lines 100, 110, 261-266 |
| Minor | `docs/drm-harness-rename-runbook.md` | Stage 2 steps 7 and 8 | Unchanged from the first review: step 7 (owner approves the tag push) precedes step 8, in which the agent asks for that approval during release step 6. | Optional: say "during step 8". | Readability only; the order of actions is correct. | Rename runbook lines 157-158 |
| Info | `.dev/active/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md` | `## Token-scope findings`, `VSCE_PAT` row | Unchanged from the first review: the deletion timing is stated by a condition, not a table row. | None required. | Not a conflict. | Release runbook line 68 |

## Implementation Audit

### Python implementation audit (if applicable)

#### What changed well

No Python file changed in the cycle. The branch's single Python test literal is unchanged since the first review.

#### Typing and API notes

None.

#### Error handling and logging

Not affected.

### TypeScript implementation audit (if applicable)

#### What changed well

No TypeScript file changed in the cycle; CI extension and root TypeScript jobs pass at the head.

#### Type safety and maintainability

Unchanged.

#### Error handling and logging

Not affected.

### PowerShell implementation audit (if applicable)

#### What changed well

No PowerShell file changed in the cycle. The prior review's assessment of `ProductRename.Mapping.psm1` and the release scripts stands.

#### API and safety notes

Unchanged.

#### Error handling and logging

Unchanged.

### C# implementation audit (if applicable)

#### What changed well

No C# file changed.

#### Type safety and API notes

Not applicable.

#### Error handling and logging

Not applicable.

## Test Quality Audit

### Reviewed test and QA artifacts

- `evidence/qa-gates/runbook-consistency.2026-12-10T18-40.md` (row-by-row reading, fixes, twelve zero-match searches, guard exit 0, Pester selection 266 passed)
- `evidence/other/task-check.P0-T1`, `P0-T2`, `P0-T3` (2026-12-10T18-27 to 18-40)
- Reviewer checks: byte comparison of the two `## Start here` sections (identical), spot zero-match searches, CI status at the head

### Quality assessment prompts

- The cycle selection covered every test that reads a changed path: `OwnerRunbookStartHere.Tests.ps1` and the four product-rename suites that read the rename runbook.
- The consistency evidence lists the additional instances the executor fixed and states the selection rule; it agrees with the reviewer's reading.

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No token use in workflows | PASS | No workflow changed in the cycle |
| Nothing published, tagged, or deprecated | PASS | Markdown-only cycle; pull_request runs are verification runs |
| `## Start here` not edited | PASS | Cycle hunks are at release lines 100, 102, 205, 236 and rename lines 65, 78; extracted sections are identical |

## Research Log

- Compared each corrected sentence with every other statement on the same subject: owner step 3 item 6 with row 4 and `Order and timing`; ordered step 4 with owner step 4 and the token-scope table; owner step 2 item 6 with item 7, the status paragraph, ordered step 2, H5, and rename Stage 0 rationale.
- Confirmed `packages/mcp-server/package.json` is `2.0.4`, matching the step 5 and owner step 2 version statements.

## Verdict

PASS. R1 to R3 are resolved, and the cycle introduced no defect. The two Minor rows are optional and non-blocking.
