# Remediation Inputs — Issue 1286 (initial review)

Timestamp: 2026-12-10T18-20
Review-Verdict: REMEDIATION_REQUIRED
Remediation-Path: light
Remediation-Mode: light
Issue: 1286
Base: main
Merge-Base: aeaae31df95f9bc2d728f4801a7fda9184dbe2b1
Reviewed-Head: c5324504eedd62c35589d899dd492f4b4667ece0
Source review artifacts:
- `.dev/active/1286-move-mcp-package-to-dmoisan-npm-scope/policy-audit.2026-12-10T18-20.md`
- `.dev/active/1286-move-mcp-package-to-dmoisan-npm-scope/code-review.2026-12-10T18-20.md`
- `.dev/active/1286-move-mcp-package-to-dmoisan-npm-scope/feature-audit.2026-12-10T18-20.md`

## Disposition

Code, tests, coverage, static checks, the product rename guard, the generator check, and the green runs of the three modified workflows meet policy. The reviewer's end-to-end reading of both owner runbooks (AC-22) found three instruction conflicts in the release runbook. Each requires a text correction before PR merge.

The path is light: three findings, each autonomous and contained, all in one file already in the branch diff (`.dev/active/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md`), outside its `## Start here` section. No spec acceptance criterion, public interface, validator contract, hook decision, or production logic changes. The cycle is opened by this review, and no prior cycle exists.

## Finding R1 (code review CR-1)

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: the release runbook is a tracked file on this branch and the correction is one sentence of owner-step text, so no external dependency, owner decision, or CI result is involved.
Finding-Scope: contained

- Location: release runbook, `### Owner step 3: add the npm trusted publisher`, item 6.
- Observed: "Tell the agent that step 3 is done. The agent then starts step 5." Row 4 of `## Start here` starts when row 3 (steps 3-4) is complete, and `Order and timing` says steps 3 and 4 are done before the agent starts step 5.
- Required: item 6 says the agent starts step 5 after the owner has also reported step 4 done. Keep the 2-day expiry sentence. Do not edit `## Start here`.

## Finding R2 (code review CR-2)

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: the correction rewrites one bullet of a tracked runbook on this branch to match the existing owner step 4 text, so it needs no external dependency or owner input.
Finding-Scope: contained

- Location: release runbook, `## Ordered procedure` step 4, `Fallback` bullet.
- Observed: "the owner performs a manual first publish of the packaged extension with an interactive publisher login, then creates the policy before the next release." `### Owner step 4` creates the policy first (items 3 to 5) and uploads manually only when the step 6 extension publish fails with an authorization error; "Later releases use the policy."
- Required: the bullet states the owner step 4 order: the policy is created in this step; if the step 6 extension publish job fails with an authorization error, the owner uploads the packaged extension manually (`### Owner step 4`), and later releases use the existing policy.

## Finding R3 (code review CR-3)

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: the correction changes one clause of the completed owner step 2 record in a tracked runbook on this branch to agree with the registry state already recorded there, so no external dependency or registry query is needed.
Finding-Scope: contained

- Location: release runbook, `### Owner step 2: publish the placeholder package`, item 6.
- Observed: "`--tag bootstrap` labels the version so that it is not offered as the normal version." The status paragraph, ordered step 2 `Check`, item 7, and H5 record that `latest` also points to `2.0.5-bootstrap.0`.
- Required: the clause states that `--tag bootstrap` adds the `bootstrap` label and that, because this was the first publish of the package, npm also set `latest` to the placeholder (see item 7). Keep the completed-status line and every other item unchanged.

## Light Fix Tasks

- [x] [P0-T1] Fix finding R1 in `.dev/active/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md` (`### Owner step 3`, item 6): the agent starts step 5 only after step 4 is also reported done.
- [x] [P0-T2] Fix finding R2 in `.dev/active/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md` (ordered step 4 `Fallback`): state the owner step 4 order (policy first, manual upload only after an authorization failure in step 6, later releases use the policy).
- [x] [P0-T3] Fix finding R3 in `.dev/active/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md` (`### Owner step 2`, item 6): correct the `--tag bootstrap` clause to agree with item 7; then run the product rename guard and the parallel Pester selection `tests/scripts/docs/OwnerRunbookStartHere.Tests.ps1`, repeat the end-to-end reading of both runbooks in the `Start here` order, record it as a new `evidence/qa-gates/runbook-consistency.<timestamp>.md`, and re-check spec AC-17 and the matching user-story criterion.

## Non-remediation notes

- Minor, optional: add `<pack>` to the rename `## Placeholder Legend`; change the rename Ordering Table Stage 5 precondition to Stage 4 Verify; fold rename Stage 2 step 7 into step 8. These do not gate the PR; applying them is acceptable only if the end-to-end reading is repeated.
- Pending-CI: AC-16 and the user-story `Start here` criterion close when the PowerShell QC test shards pass at the final head; the item's orchestrator checks them off at S9.
- The reviewer changed `spec.md` (AC-4 and AC-6 checked; AC-17 unchecked) and `user-story.md` (the cross-reference criterion unchecked), and added `evidence/qa-gates/review-jest-root.2026-12-10T18-17.md`. These edits are uncommitted; commit them with the remediation.

## Context Package

- Canonical primary context: `artifacts/pr_context.summary.txt` (generated at the reviewed head).
- Canonical baseline appendix: `artifacts/pr_context.appendix.txt`.
