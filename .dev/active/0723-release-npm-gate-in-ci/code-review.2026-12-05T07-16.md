# Code Review: release-npm-gate-in-ci (#723)

**Review Date:** 2026-12-05
**Reviewer:** feature-review agent
**Feature Folder:** `.dev/active/0723-release-npm-gate-in-ci`
**Feature Folder Selection Rule:** named by the caller; matches issue #723 and the branch name
**Base Branch:** `main` (merge base `19da8dc70f3b196c5fe9d4885634d00ed98ecee8`)
**Head Branch:** `bug/release-npm-gate-in-ci-723` at `72321c70aa3b4407ea9ca68d8764d062a46cb937`
**Review Type:** Re-audit after light remediation cycle 1

---

## Executive Summary

The branch relocates the release ordering guarantee into CI: `publish-extension.yml` runs `scripts/ci/Wait-PinnedMcpServerVersion.ps1` on tag runs before `Publish to Marketplace`; `publish-mcp-npm.yml` publishes idempotently and treats a propagation timeout as a warning; `Invoke-ReleaseTagPush.ps1` pushes both tags without waiting and resumes when only the MCP tag is on origin; the verification library is trimmed.

The earlier review (stamp `2026-12-05T06-04`) raised two blocking findings. Fix commit `72321c70a` resolves both:

- F2 / R1 (resume path): the `ls-remote` argument list now includes `refs/tags/<mcpTag>^{}` and `refs/tags/<extTag>^{}`. Reviewer probe: with the shipped argument list, the script's own `Invoke-GitExe` returned four lines from origin and `ConvertFrom-LsRemoteTagOutput` mapped `mcp-server-v2.0.3` to `a70c40cf` and `v2.0.3` to `fe64e5d9`, which equal `git rev-parse <tag>^{commit}`. The previous argument list, run the same way, still maps `mcp-server-v2.0.3` to the tag object `a806f8ea`, so the fix is the cause of the corrected value. The new Resume test asserts all four patterns in the recorded argv and fails on the previous argument list.
- F1 / R2 (gate npm seam): `Invoke-PinnedMcpNpmView` returns `('' + $firstLine).Trim()`. Reviewer probe: for a command that emits nothing, the new expression returns a `String` of length 0 and the previous expression raises `You cannot call a method on a null-valued expression.`; a padded version still trims to the bare version. The executor's fail-before run of the new seam-body test failed with that `RuntimeException`, and the real-process gate run against an unlisted version exited 1 with an empty stderr.

I re-checked the full branch diff for new defects. The cycle changed two production lines and added two tests; nothing outside them changed in production code or workflows. No new defect was found.

**Top 3 risks:**
1. The tag-only steps have no live execution until the next release; the Marketplace OIDC exchange runs after a wait of up to 244 minutes.
2. The `publish-mcp-npm.yml` poll compares the untrimmed npm output (Info, low risk on Linux).
3. A local tag left by an earlier failed fresh run still fails `git tag -a` (Info, predates the branch).

**PR readiness recommendation:** **Go.** AC12 is checked off at S9 after green PR runs.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Info | `scripts/dev-tools/Invoke-ReleaseTagPush.ps1` | `Invoke-ReleaseTagPushGuarded`, step 4 (line 271) | Closed: earlier F2 / R1. The `ls-remote` call now requests the peeled patterns of both tags, so the parsed commit of an annotated tag is the tagged commit. | None. | Restores the AC9 resume path against a real remote. | Reviewer probe through the dot-sourced script against origin tags `mcp-server-v2.0.3` and `v2.0.3`; `r1-ls-remote-real-git.2026-12-05T06-44.md`; Resume test `requests the direct and peeled ref patterns of both release tags from ls-remote`; coverage line 271 hit 2 times. |
| Info | `scripts/ci/Wait-PinnedMcpServerVersion.ps1` | `Invoke-PinnedMcpNpmView`, line 95 | Closed: earlier F1 / R2. Empty npm output now returns an empty string without an error record. | None. | Matches the seam's `.OUTPUTS` contract and spec R2.2. | Reviewer in-process probe of both expressions; `r2-gate-real-process.2026-12-05T07-00.md` (exit 1, stderr 0 bytes); fail-before in `task-check.P0-T2.2026-12-05T07-11.md`; coverage line 95 hit 2 times. |
| Info | `.github/workflows/publish-mcp-npm.yml` | `Verify the published version resolves on the registry`, mismatch check | The poll compares the untrimmed first output line; output that differs only by whitespace would fail the job instead of retrying. npm on Linux prints the bare version. | Optionally compare `"$observed".Trim()`, as `check-published` does. | Consistency with `check-published`. | Workflow read (carried from the earlier review). |
| Info | `.github/workflows/publish-extension.yml` | `publish` job | `vsce publish --oidc` runs after a wait of up to 244 minutes; token validity over that interval is first exercised at the next release. | Confirm on the next release, as the spec's rollout section states. | First live execution is the next release. | Spec `## Rollout & Follow-up`. |
| Info | `scripts/dev-tools/Invoke-ReleaseTagPush.ps1` | fresh path, tag creation | A local tag left by an earlier failed fresh run makes `git tag -a` fail with exit 1. | None required. | Pre-existing behavior; the message names the tag. | Code read. |
| Info | `.dev/active/0723-release-npm-gate-in-ci/remediation-inputs.2026-12-05T06-04.md` | `## Light Fix Tasks` | The executor ticked both light task boxes after the task-check evidence was written. | None. | Light-path bookkeeping. | Fix commit content; task-check stamps 06-54 and 07-11 precede the commit at 07:12Z. |

No covered file is at or above 700 logical lines (largest 367), so no Warning row. No Blocking or Major row.

---

## Implementation Audit

### PowerShell implementation audit

#### What changed well

- R1 fix: one argument-list change; the parser already preferred the peeled line, so no parser change was needed. Lightweight tags still map through the direct line, and the `RELEASE_ALREADY_TAGGED` check still sees the direct line of the extension tag.
- R2 fix: the expression matches the empty-output form already used for the `rev-parse` reads in the tag-push script, and the inline comment names the reason.
- The new tests sit in the existing `remote state reads` and `seam bodies` groups and use the existing seams.

#### API and safety notes

- No parameter, output type, exit code, or message prefix changed.
- `Invoke-GitExe` merges stderr into the output; the parser ignores non-tag lines, so a git warning cannot be read as a tag.

#### Error handling and logging

- The gate's unlisted-attempt path now writes only the documented attempt lines; stderr is empty in the real-process run.

### Python, TypeScript, and C# implementation audit

N/A - no file in these languages is in the branch diff.

---

## Test Quality Audit

The two new tests close the discrimination gaps the earlier review named. The R2 seam-body test runs the real body with an in-process command that emits nothing and asserts the type, the length, and an empty error variable; its fail-before run is recorded. The R1 test asserts the requested patterns, which is the property that the real remote depends on; the parser tests already covered the peeled output shape, and the reviewer's real-git probe confirms the end-to-end value.

### Reviewed test and QA artifacts

- `tests/scripts/ci/Wait-PinnedMcpServerVersion.Tests.ps1` — new case `npm view seam returns an empty string without an error record when the executable emits no output`.
- `tests/scripts/dev-tools/Invoke-ReleaseTagPush.Resume.Tests.ps1` — new case `requests the direct and peeled ref patterns of both release tags from ls-remote`.
- `.dev/active/0723-release-npm-gate-in-ci/evidence/other/task-check.P0-T1.2026-12-05T06-54.md` and `task-check.P0-T2.2026-12-05T07-11.md`.
- `.dev/active/0723-release-npm-gate-in-ci/evidence/qa-gates/light-remediation-qc.2026-12-05T07-11.md`, `r1-ls-remote-real-git.2026-12-05T06-44.md`, `r2-gate-real-process.2026-12-05T07-00.md`.

### Quality assessment prompts

- **Determinism:** every process, clock, and file seam is mocked or in-process.
- **Isolation:** one behavior per case.
- **Speed:** no real sleeps.
- **Diagnostics:** `-Because` clauses on the R2 assertions; exact argv entries on the R1 assertions.
- **Discrimination against real shapes:** present for both earlier findings.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | ✅ PASS | No token reference in either workflow; token guard pytest 70 passed. |
| No personal data or absolute paths in committed files | ✅ PASS | Cycle evidence cites `SCRATCH/...`; tests use synthetic values. |
| No unsafe subprocess or command construction | ✅ PASS | Arguments passed as arrays; the new patterns are built from the derived tag names. |
| Ordering guarantee: extension publish only after the pinned version is listed | ✅ PASS | Unchanged since the earlier review; gate precedes the publish step under the same tag guard. |
| Idempotent npm publish and warning-only timeout | ✅ PASS | Unchanged since the earlier review. |
| Tag push without waiting, with resume | ✅ PASS | Resume path reads the tagged commit for annotated tags (reviewer real-git probe). |
| Error handling remains explicit | ✅ PASS | Gate npm seam returns an empty string on empty output with no error record. |
| No release tag pushed by this work | ✅ PASS | Probes were read-only; no origin tag points at a branch commit. |
| No new Python; no generated-file hand edit | ✅ PASS | No `.py` file and no generator output in the diff. |

---

## Research Log

No external research was required. Git's `ls-remote` pattern behavior and the PowerShell empty-pipeline behavior were verified directly with read-only probes.

---

## Verdict

PASS. Both blocking findings of the earlier review are closed with real-process evidence, the cycle introduced no new defect, and the full branch meets the spec except AC12, which is pending CI.
