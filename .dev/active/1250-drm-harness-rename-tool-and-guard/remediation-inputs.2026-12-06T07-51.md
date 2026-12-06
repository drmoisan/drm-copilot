# Remediation Inputs: #1250 feature review (initial review)

- Timestamp: 2026-12-06T07-51
- Branch: `feature/drm-harness-rename-tool-and-guard-1250` at `bdf2a4bed343ad1496f811a4eed1b3a173219e65`
- Base: `epic/drm-harness-rename-integration`, merge base `a32688eb8b176b651635ff7989016ea2827de470`
- Run context: epic #1249 child, `child_ci: integration_only`, fast mode, `review_mode: concurrent`; no child pull request and no child CI run.

Review-Verdict: AWAITING_CI

## Source audit artifacts

- `.dev/active/1250-drm-harness-rename-tool-and-guard/policy-audit.2026-12-06T07-51.md` (PA-B1 awaiting CI; every local policy check passes)
- `.dev/active/1250-drm-harness-rename-tool-and-guard/code-review.2026-12-06T07-51.md` (the PA-B1 row; two Minor, two Nit, and two Info rows, all non-blocking)
- `.dev/active/1250-drm-harness-rename-tool-and-guard/feature-audit.2026-12-06T07-51.md` (27 of 29 criteria PASS; AC-18 and US-10 pending CI: FA-B1)
- PR context: `artifacts/pr_context.summary.txt`, `artifacts/pr_context.appendix.txt` (head `bdf2a4bed`)

## Pending-CI findings

### PA-B1 - modified workflows have no green run at the head

- Severity: Blocking
- Remediability: awaiting_ci
- Remediability-Evidence: the branch changes `.github/workflows/ci.yml`, `.github/workflows/_product-rename-guard.yml`, and `.github/workflows/README.md`, and `gh run list --branch feature/drm-harness-rename-tool-and-guard-1250` returns no run; under `child_ci: integration_only` the awaited workflow is `ci.yml` on the integration PR (or a `workflow_dispatch` of `ci.yml` at this head), and no code change on the branch can produce that result.
- Finding-Scope: contained
- File/location: `.github/workflows/ci.yml` (job `product-rename-guard`, `ci-required-gate` `needs:`), `.github/workflows/_product-rename-guard.yml`.
- Action (owning orchestrator run): wait for the integration PR CI run that contains this child's head, or dispatch `ci.yml` against this branch head; confirm `product-rename-guard / Product Rename Guard` and `CI Required Gate` conclude `success`.
- Verification: a `ci.yml` run whose head SHA equals the final head, or satisfies the predecessor-head conditions of `modified-workflow-needs-green-run`, with conclusion `success`. The orchestrator's S9 CI green gate remains responsible for `ci_gate.conclusion == "success"` with `ci_gate.head_sha` equal to the final PR head before DONE.

### FA-B1 - AC-18 and US-10 pending integration CI

- Severity: Blocking
- Remediability: awaiting_ci
- Remediability-Evidence: AC-18 in `spec.md` and US-10 in `user-story.md` require the guard job to report success on the integration PR; that PR has not run CI for this head, and every local criterion has passing evidence.
- Finding-Scope: contained
- File/location: `spec.md` `## Acceptance Criteria` item AC-18; `user-story.md` `## Acceptance Criteria` item US-10.
- Action (item's own orchestrator run, after CI success): change the AC-18 and US-10 boxes to checked in both files from the item worktree, push, and re-run the CI gate so that `ci_gate.head_sha` equals the final head.
- Verification: the integration CI run reports `success` for `product-rename-guard / Product Rename Guard`, and both files show the two items checked.

## Non-blocking items

- Code review Minor: `spec.md` lines 481 and 506 state that WG02 expects 12 jobs, while the correct delivered count is 13 (decision TG-D28). Align the spec text in this item if a spec revision is made; it does not affect the verdict.
- Code review Minor: `ProductRename.Mapping.psm1` lines 106-109 call the non-exported `ConvertTo-GlobRegexText` inside the `BlastRadiusGlob` module scope (TG-D24); the parity test guards it.
- Code review Nit: `Invoke-GitExe` and the repository-root helper are duplicated in the two entry scripts; `Invoke-ProductRename.ps1` lines 234-235 repeat one condition in two `if` statements.
- Code review Info: the `ci.yml` caller job declares no `permissions:` block (the called workflow restricts its job to `contents: read`); the repository gate test reads the local tracked list through `git` read-only by design.

## Do not do

- Do not check off AC-18 or US-10 before CI succeeds on the integration head.
- Do not add a marker file under `scripts/product-rename/enforced/` in this child.
- Do not run the full test suite again for this item; the final QA evidence at `bdf2a4bed` is the gate record.
