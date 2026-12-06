# Feature Audit: release-npm-gate-in-ci (#723)

**Audit Date:** 2026-12-05
**Feature Folder:** `.dev/active/0723-release-npm-gate-in-ci`
**Base Branch:** `main`
**Head Branch:** `bug/release-npm-gate-in-ci-723`
**Work Mode:** `full-bug`
**Audit Type:** Initial acceptance review

---

## Scope and Baseline

- **Base branch:** `main` (commit `19da8dc70f3b196c5fe9d4885634d00ed98ecee8`; `origin/main` has not moved since the branch point)
- **Head branch/commit:** `bug/release-npm-gate-in-ci-723` (commit `489e77bf57192b2b80be19426c2ec8f5a2f7f865`)
- **Merge base:** `19da8dc70f3b196c5fe9d4885634d00ed98ecee8`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt` (Head SHA equals the reviewed head)
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt`
  - Feature evidence: `.dev/active/0723-release-npm-gate-in-ci/evidence/` (baseline, other, qa-gates, regression-testing)
  - Additional evidence: reviewer real-process probes of the gate script and of `git ls-remote` parsing, a parse of `artifacts/pester/powershell-coverage.xml`, the evidence-location validator, and a privacy scan of added lines
- **Feature folder used:** `.dev/active/0723-release-npm-gate-in-ci`
- **Requirements source:** `spec.md` only
- **Work mode resolution note:** `issue.md` carries `- Work Mode: full-bug`, so `spec.md` is the only acceptance-criteria source.
- **Scope note:** the full branch diff against the merge base; no caller narrowing was detected. AC12 is CI-dependent and is evaluated as pending-CI.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `.dev/active/0723-release-npm-gate-in-ci/spec.md` — only source (12 checkbox items under `## Acceptance Criteria`)

### Acceptance criteria

The verbatim text of each criterion is in `spec.md`; the labels below are faithful abbreviations.

1. AC1: tag-run gate step before "Publish to Marketplace" reads the bundled Codex pin and polls npm for that exact version.
2. AC2: poll schedule at least 4 hours; step and job timeouts above the schedule and at most 360.
3. AC3: gate fails with `::error::` naming the version on exhaustion and on a missing or malformed pin, with the safe recovery.
4. AC4: on a pull-request run the gate and the publish step do not run.
5. AC5: `publish-mcp-npm.yml` skips `npm publish` with `::notice::` when the version resolves; otherwise publishes as before.
6. AC6: npm verify poll warns and exits 0 on timeout; a different resolved version errors and exits 1.
7. AC7: every `pwsh` step running an expected-failing `npm view` resets `$LASTEXITCODE` or exits explicitly.
8. AC8: the tag-push script pushes both tags without waiting, confirms each run, and exits 0 when both started.
9. AC9: the resume path pushes only `v<ver>` when `mcp-server-v<ver>` is on origin at the same commit; the pre-check still aborts a fresh release whose version resolves.
10. AC10: unused verification code and tests removed or fully covered; Pester covers the script and workflow structure; actionlint passes.
11. AC11: `README.md` and `PUBLISHING.md` describe the new flow and the gate-timeout recovery.
12. AC12: CI on the PR head is green; the PR closes #723.

---

## Acceptance Criteria Evaluation

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|-----------|--------|----------|--------------------------|-------|
| 1 | AC1 gate step before publish | PASS | Step `Wait for the pinned MCP server version on npm` immediately precedes `Publish to Marketplace` with `startsWith(github.ref, 'refs/tags/v')`; reviewer real-process run read pin `2.0.3` from the bundled config and resolved it on npm with exit 0 | `pwsh -NoProfile -File ./scripts/ci/Wait-PinnedMcpServerVersion.ps1 -IntervalSeconds 0 -MaxAttempts 1` from the worktree root | Code review F1 (error record per unlisted attempt) does not change the poll result |
| 2 | AC2 schedule and timeouts | PASS | 245 attempts and 60 s give 244 waits = 244 minutes; step 300, job 330, both at most 360; workflow test asserts the bounds | Workflow read; `PublishExtensionWorkflow.Tests.ps1` | |
| 3 | AC3 gate errors with recovery | PASS | Exhaustion line names the operand and the re-run recovery (reviewer probe with an unlisted version, exit 1); pin errors name the code and "Nothing was published" (probe with an absent config, exit 1) | Reviewer real-process probes | |
| 4 | AC4 PR runs skip gate and publish | PASS | Both steps carry the tag guard; PR ref is `refs/pull/...` | Workflow read; guard tests | Live PR run pending (AC12) |
| 5 | AC5 idempotent npm publish | PASS | `check-published` writes `alreadyPublished`, emits `::notice::` when true; publish condition adds `!= 'true'`; `run:` line unchanged | Diff read; `PublishMcpNpmWorkflow.Tests.ps1` | |
| 6 | AC6 warning on timeout, error on mismatch | PASS | Exhaustion writes one `::warning::` and `exit 0`; mismatch writes `::error::` and `exit 1` | Diff read; rewritten poll tests | |
| 7 | AC7 exit-code handling | PASS | `check-published` resets and ends `exit 0`; poll resets per call; gate step propagates the child's explicit exit | Diff read; pwsh exit-code test | |
| 8 | AC8 push both tags without waiting | PASS | Fresh path creates and pushes both tags, then confirms each run with `Wait-ForWorkflowRun`; no npm or publish wait after the pushes | Code read; ordering and call-site budget tests | |
| 9 | AC9 resume path and pre-check | FAIL | The pre-check clause holds. The resume clause fails against a real remote: `git ls-remote --tags origin refs/tags/<mcp> refs/tags/<ext>` omits the peeled lines, so an annotated MCP tag maps to its tag object id and the script stops with `MCP_TAG_COMMIT_MISMATCH` | Reviewer `git ls-remote` probe against origin tags `mcp-server-v2.0.3` and `v2.0.3`; `git cat-file -t` | Code review F2; reviewer reverted the AC9 checkbox to unchecked |
| 10 | AC10 trim, coverage, actionlint | PASS | Helpers file and its tests deleted; library 100% lines; tag-push 98.13%; gate 92.73%; actionlint 0 findings | `final-qc-pester`, `actionlint` artifacts; reviewer coverage parse | Coverage of the two defect paths is absent from the tests (F1, F2) |
| 11 | AC11 documentation | PASS | `README.md` npm and extension sections and `PUBLISHING.md` `## CI/CD` describe both tags, idempotent publish, warning-only poll, the gate, its timeouts, the recovery, and the resume behavior | Diff read | The resume text will be accurate once F2 is fixed |
| 12 | AC12 CI green, PR closes #723 | UNVERIFIED | No PR or CI run exists for the branch | `gh pr list`, `gh run list` for the branch | Pending-CI; checked off at S9 |

---

## Summary

**Overall Feature Readiness:** REMEDIATION REQUIRED

**Criteria summary:**
- **PASS:** 10 criteria
- **PARTIAL:** 0 criteria
- **UNVERIFIED:** 1 criterion (AC12, pending-CI)
- **FAIL:** 1 criterion (AC9)

**Top gaps preventing PASS:**

1. AC9: the resume path cannot match HEAD for annotated tags because the `ls-remote` call does not request peeled refs (code review F2).
2. Code review F1: the gate's npm seam raises an error record on every unlisted attempt.

**Recommended follow-up verification steps:**

1. After the F2 fix, run `git ls-remote --tags origin` with the new argument list against an existing release tag pair and record that the parsed commits equal `git rev-parse <tag>^{commit}`.
2. After the F1 fix, run the gate in a real process against a scratch configuration naming an unlisted version and record that stderr is empty.
3. Open the pull request, confirm green PR runs of both publish workflows and the full CI, then check off AC12 at S9.

---

## Acceptance Criteria Check-off

Per the acceptance-criteria tracking rules:
- Criteria evaluated as **PASS** may be checked off in the authoritative source file(s) if they are represented as markdown checkboxes and are not already checked.
- Criteria evaluated as **PARTIAL**, **FAIL**, or **UNVERIFIED** must remain unchecked.

### AC Status Summary

- Source: `.dev/active/0723-release-npm-gate-in-ci/spec.md`
- Total AC items: 12
- Checked off (delivered): 10
- Remaining (unchecked): 2
- Items remaining: AC9 (resume path, FAIL, code review F2) and AC12 (CI green and PR closes #723, pending CI).

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `.dev/active/0723-release-npm-gate-in-ci/spec.md` | 12 | 10 | 2 | Checkbox-backed |

Source-file change made by this review: AC9 was checked by the executor and is evaluated FAIL, so the reviewer changed it from `[x]` to `[ ]` in `spec.md` (uncommitted in the worktree). The ten PASS items were already checked. AC9 is re-checked by the remediation cycle after the F2 fix is verified; AC12 stays unchecked for the orchestrator at S9.
