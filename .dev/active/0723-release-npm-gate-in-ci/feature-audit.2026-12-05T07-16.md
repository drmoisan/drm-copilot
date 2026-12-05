# Feature Audit: release-npm-gate-in-ci (#723)

**Audit Date:** 2026-12-05
**Feature Folder:** `.dev/active/0723-release-npm-gate-in-ci`
**Base Branch:** `main`
**Head Branch:** `bug/release-npm-gate-in-ci-723`
**Work Mode:** `full-bug`
**Audit Type:** Re-audit after light remediation cycle 1

---

## Scope and Baseline

- **Base branch:** `main` (commit `19da8dc70f3b196c5fe9d4885634d00ed98ecee8`; `origin/main` has not moved since the branch point, confirmed after a fresh fetch)
- **Head branch/commit:** `bug/release-npm-gate-in-ci-723` (commit `72321c70aa3b4407ea9ca68d8764d062a46cb937`, pushed to origin)
- **Merge base:** `19da8dc70f3b196c5fe9d4885634d00ed98ecee8`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt` (Head SHA equals the reviewed head)
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt`
  - Feature evidence: `.dev/active/0723-release-npm-gate-in-ci/evidence/` (baseline, other, qa-gates, regression-testing), including the cycle records `task-check.P0-T1.2026-12-05T06-54.md`, `task-check.P0-T2.2026-12-05T07-11.md`, `light-remediation-qc.2026-12-05T07-11.md`, `r1-ls-remote-real-git.2026-12-05T06-44.md`, and `r2-gate-real-process.2026-12-05T07-00.md`
  - Additional evidence: reviewer real-process probes of the shipped `ls-remote` argument list through the dot-sourced script and of the R2 expression, a parse of `artifacts/pester/powershell-coverage.xml`, the evidence-location validator, and `git merge-tree`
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
3. AC3: gate fails with `::error::` naming the version on exhaustion and on an absent or malformed pin, with the safe recovery.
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
| 1 | AC1 gate step before publish | PASS | Gate step immediately precedes `Publish to Marketplace` with `startsWith(github.ref, 'refs/tags/v')`; earlier reviewer real-process run read pin `2.0.3` and resolved it on npm with exit 0 | Workflow read; earlier gate probe | Workflow unchanged by the cycle |
| 2 | AC2 schedule and timeouts | PASS | 244 waits of 60 s; step 300, job 330, both at most 360 | Workflow read; `PublishExtensionWorkflow.Tests.ps1` | |
| 3 | AC3 gate errors with recovery | PASS | Exhaustion line names the operand and the recovery; the R2 real-process run shows the exhaustion annotation with an empty stderr | `r2-gate-real-process.2026-12-05T07-00.md` | |
| 4 | AC4 PR runs skip gate and publish | PASS | Both steps carry the tag guard | Workflow read; guard tests | Live PR run pending (AC12) |
| 5 | AC5 idempotent npm publish | PASS | `check-published` writes `alreadyPublished` and `::notice::`; publish condition adds `!= 'true'` | Diff read; `PublishMcpNpmWorkflow.Tests.ps1` | |
| 6 | AC6 warning on timeout, error on mismatch | PASS | Exhaustion writes `::warning::` and `exit 0`; mismatch writes `::error::` and `exit 1` | Diff read; poll tests | |
| 7 | AC7 exit-code handling | PASS | Resets and explicit exits in each `pwsh` step that runs `npm view` | Diff read; exit-code test | |
| 8 | AC8 push both tags without waiting | PASS | Fresh path pushes both tags, then confirms each run; no npm or publish wait | Code read; ordering and budget tests | |
| 9 | AC9 resume path and pre-check | PASS | The `ls-remote` call requests the peeled patterns; through the script's own seam and parser, origin tags `mcp-server-v2.0.3` and `v2.0.3` map to `a70c40cf` and `fe64e5d9`, equal to `git rev-parse <tag>^{commit}`, so the resume comparison with HEAD reads the tagged commit. The `VERSION_CONSUMED_ELSEWHERE` pre-check is unchanged | Reviewer probe dot-sourcing `scripts/dev-tools/Invoke-ReleaseTagPush.ps1` and calling `Invoke-GitExe` and `ConvertFrom-LsRemoteTagOutput`; `r1-ls-remote-real-git.2026-12-05T06-44.md`; Resume tests | Earlier FAIL closed by R1; checked in `spec.md` at the head |
| 10 | AC10 trim, coverage, actionlint | PASS | Helpers file and tests deleted; library 100% lines; tag-push 98.13%; gate 92.73%; actionlint 0 findings; both earlier untested paths now tested | `final-qc-pester`, `light-remediation-qc`, `actionlint` artifacts; reviewer coverage parse | |
| 11 | AC11 documentation | PASS | `README.md` and `PUBLISHING.md` describe both tags, idempotent publish, warning-only poll, the gate, the recovery, and the resume behavior | Diff read | The resume text is now accurate against a real remote |
| 12 | AC12 CI green, PR closes #723 | UNVERIFIED | No PR exists; no CI run for the branch | `gh pr list`, `gh run list` for the branch | Pending-CI; checked off at S9 |

---

## Summary

**Overall Feature Readiness:** READY (AC12 pending CI)

**Criteria summary:**
- **PASS:** 11 criteria
- **PARTIAL:** 0 criteria
- **UNVERIFIED:** 1 criterion (AC12, pending-CI)
- **FAIL:** 0 criteria

**Top gaps preventing PASS:**

1. None blocking. AC12 requires the PR and its CI runs.

**Recommended follow-up verification steps:**

1. Open the pull request, confirm green PR runs of `publish-extension.yml`, `publish-mcp-npm.yml`, and the full CI, then check off AC12 at S9.
2. At the next release, confirm the Marketplace OIDC exchange succeeds after the gate wait (spec rollout section).

---

## Acceptance Criteria Check-off

Per the acceptance-criteria tracking rules:
- Criteria evaluated as **PASS** may be checked off in the authoritative source file(s) if they are represented as markdown checkboxes and are not already checked.
- Criteria evaluated as **PARTIAL**, **FAIL**, or **UNVERIFIED** must remain unchecked.

### AC Status Summary

- Source: `.dev/active/0723-release-npm-gate-in-ci/spec.md`
- Total AC items: 12
- Checked off (delivered): 11
- Remaining (unchecked): 1
- Items remaining: AC12 (CI on the PR head is green; the PR closes #723), pending CI.

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `.dev/active/0723-release-npm-gate-in-ci/spec.md` | 12 | 11 | 1 | Checkbox-backed |

Source-file change made by this review: none. The eleven PASS items, including AC9 re-checked by the remediation cycle, are already checked at the head; AC12 stays unchecked for the orchestrator at S9.
