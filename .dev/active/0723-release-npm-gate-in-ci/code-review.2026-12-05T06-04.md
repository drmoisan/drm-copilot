# Code Review: release-npm-gate-in-ci (#723)

**Review Date:** 2026-12-05
**Reviewer:** feature-review agent
**Feature Folder:** `.dev/active/0723-release-npm-gate-in-ci`
**Feature Folder Selection Rule:** named by the caller; matches issue #723 and the branch name
**Base Branch:** `main` (merge base `19da8dc70f3b196c5fe9d4885634d00ed98ecee8`)
**Head Branch:** `bug/release-npm-gate-in-ci-723` at `489e77bf57192b2b80be19426c2ec8f5a2f7f865`
**Review Type:** Initial review

---

## Executive Summary

The branch relocates the release ordering guarantee into CI. `publish-extension.yml` gains a tag-only step that runs `scripts/ci/Wait-PinnedMcpServerVersion.ps1` before `Publish to Marketplace`; `publish-mcp-npm.yml` gains an idempotent-publish check and a warning-only propagation timeout; `Invoke-ReleaseTagPush.ps1` pushes both tags without waiting and adds a resume path; `Invoke-ReleaseVerification.ps1` is reduced to a six-function library and its helpers file is deleted. I read every production hunk, the new gate script and tag-push script in full, the new and rewritten tests, and the final-QC, baseline, decision, and self-review evidence. Static and test results are read from the recorded evidence.

The ordering guarantee holds in the workflow: the gate step has the same tag guard as the publish step, the publish step has no `always()` or `failure()` condition, so a non-zero gate exit stops the job before the Marketplace publish. A real-process run of the gate against the bundled configuration read pin `2.0.3`, resolved it on npm, and exited 0; with an absent configuration it printed one `::error::PIN_CONFIG_MISSING` line and exited 1.

Two real-process probes found defects that the mocked tests do not reach:

- F1: on every attempt where npm prints nothing (every attempt before the version is listed), `Invoke-PinnedMcpNpmView` raises `InvalidOperation: You cannot call a method on a null-valued expression.` The poll still reaches the correct result because the error is statement-terminating, but the seam breaks its documented contract and a release log would carry up to 244 error records.
- F2: `git ls-remote --tags origin refs/tags/<mcpTag> refs/tags/<extTag>` returns only the direct lines; git does not include the `^{}` peeled lines for exact ref patterns. For the annotated tags the script creates with `git tag -a`, the parsed commit is the tag object id, never HEAD, so the resume path always stops with `MCP_TAG_COMMIT_MISMATCH`. The resume path required by AC9 does not work against a real remote.

**Top 3 risks:**
1. F2: the operator recovery that the issue targets (re-run the script after only the MCP tag was pushed) fails, and the operator must push the extension tag by hand, which is the behavior issue #723 reports.
2. F1: a gate log of several hours of red error records may be read as a gate malfunction during a release.
3. The tag-only steps have no live execution until the next release; the Marketplace OIDC exchange runs after a wait of up to 244 minutes, and its token lifetime over that interval was not verified.

**PR readiness recommendation:** **No-Go** until F1 and F2 are fixed; both are contained and autonomous.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Blocking | `scripts/dev-tools/Invoke-ReleaseTagPush.ps1` | `Invoke-ReleaseTagPushGuarded`, step 4 (`ls-remote` call, line 271) and resume decision (lines 296 to 301) | F2: `git ls-remote --tags origin refs/tags/<mcpTag> refs/tags/<extTag>` does not return the peeled `refs/tags/<name>^{}` lines, so for an annotated tag `ConvertFrom-LsRemoteTagOutput` maps the tag to the tag object id. The script creates annotated tags (`git tag -a`), so `$remoteMcpCommit -ne $headCommit` is always true and the resume path always ends in `MCP_TAG_COMMIT_MISMATCH`. The Resume tests pass only because the mocked `ls-remote` returns a peeled line that the real command does not emit. | Request the peeled refs explicitly: add `"refs/tags/$mcpTag^{}"` and `"refs/tags/$extTag^{}"` to the `ls-remote` argument list. Add an assertion on the `ls-remote` argv that includes both peeled patterns, and keep the parser tests. | Breaks AC9 and the spec R6.5 resume path against a real remote; reproduces the manual-push recovery the issue reports. | Reviewer probe: `git ls-remote --tags origin refs/tags/mcp-server-v2.0.3 refs/tags/v2.0.3` printed 2 lines with ids `a806f8ea` and `314d8593`; `git cat-file -t a806f8ea` is `tag`; the same command without patterns, and with the added `^{}` patterns, prints the peeled lines `a70c40cf` and `fe64e5d9`, which equal `git rev-parse <tag>^{commit}`. Dot-sourced `ConvertFrom-LsRemoteTagOutput` over the real output mapped both tags to the tag object ids. |
| Blocking | `scripts/ci/Wait-PinnedMcpServerVersion.ps1` | `Invoke-PinnedMcpNpmView`, line 95 | F1: `([string]$firstLine).Trim()` throws `InvalidOperation: You cannot call a method on a null-valued expression.` when npm writes nothing to stdout, because the cast of an empty pipeline result stays `$null` (the same defect ED4 fixed in the tag-push script). The function then returns nothing instead of the documented empty string; the caller treats `$null` as not listed, so the poll result is correct, but one error record is written per unlisted attempt (up to 244 per release run), and the result depends on the error being non-terminating. | Use `('' + $firstLine).Trim()` (or `"$firstLine".Trim()`), as `Invoke-ReleaseTagPush.ps1` does. Add a real-body test that invokes the seam with an in-process command that emits no output and asserts an empty string and no error record. | Violates the seam's `.OUTPUTS` contract and spec R2.2 ("empty output is not listed"); the error-handling rule forbids silently absorbed errors; the empty-output path is the main path of the gate. | Reviewer probe: `pwsh -NoProfile -File ./scripts/ci/Wait-PinnedMcpServerVersion.ps1 -IntervalSeconds 1 -MaxAttempts 2 -ConfigPath <scratch config pinning 99.99.97>` exited 1 with the expected `::error::` exhaustion line on stdout and two `InvalidOperation` records at line 95 on stderr. In-process stub with npm printing only to stderr reproduced the same record. |
| Info | `.github/workflows/publish-mcp-npm.yml` | `Verify the published version resolves on the registry`, mismatch check | The poll compares the untrimmed first output line; with the new mismatch branch, output that differs from the version only by whitespace would now fail the job instead of retrying. npm on Linux prints the bare version, so the risk is low. | Optionally compare `"$observed".Trim()`, as `check-published` does. | Consistency with the `check-published` step. | Workflow read. |
| Info | `.github/workflows/publish-extension.yml` | `publish` job | The Marketplace publish runs `vsce publish --oidc` after a wait of up to 244 minutes. The OIDC request token's validity over that interval was not verified. | Confirm on the next release, as the spec's rollout section states. | First live execution is the next release. | Spec `## Rollout & Follow-up`. |
| Info | `scripts/dev-tools/Invoke-ReleaseTagPush.ps1` | fresh path, tag creation | A local tag left by an earlier failed fresh run (created but not pushed) makes `git tag -a` fail with exit 1; the resume reuse logic covers only the extension tag on the resume path. | None required; behavior predates the branch and the failure message names the tag. | Pre-existing behavior. | Code read. |

No covered file is at or above 700 logical lines (largest 367), so no Warning row.

---

## Implementation Audit

### PowerShell implementation audit

#### What changed well

- The gate script isolates file read, npm, sleep, and output behind four seams; the pin parser is pure and rejects absent, empty, unpinned, ambiguous, and malformed pins before any npm call. A real-process probe confirmed the pin parser reads the bundled configuration (`2.0.3`), accepts CRLF text and extra spacing, and rejects an entry with a third argument as `PIN_MISSING`.
- The tag-push script keeps its parameter, its exit contract (0, 1, 2), the `VERSION_CONSUMED_ELSEWHERE` text, and the confirmation guard; it no longer waits on npm or the publish step.
- `Wait-ForWorkflowRun` returns the run URL with a fallback to the run id.

#### API and safety notes

- F2: the remote-state read depends on peeled lines that the chosen `ls-remote` form does not return.
- The `ConvertFrom-LsRemoteTagOutput` regex accepts any `refs/tags/<name>` line and prefers the peeled commit, which is correct once the peeled lines are requested.

#### Error handling and logging

- F1: the npm seam raises an uncaught statement error on empty output.
- Every other failure path writes one message with a stable prefix and returns 1.

### Python, TypeScript, and C# implementation audit

N/A - no file in these languages is in the branch diff.

---

## Test Quality Audit

The tests are deterministic and isolated and cover each specified branch. Both findings are cases where the mocked seam returns a shape the real process does not produce: the Resume tests feed a peeled `ls-remote` line that the script's real command omits, and the real-body seam test of `Invoke-PinnedMcpNpmView` uses `Write-Output`, which always emits output, so the empty-output path of the real body is never run.

### Reviewed test and QA artifacts

- `tests/scripts/ci/Wait-PinnedMcpServerVersion.Tests.ps1` — pin, poll, seam-body, and entry-guard cases.
- `tests/scripts/dev-tools/Invoke-ReleaseTagPush.Resume.Tests.ps1` — parser, remote-state failures, abort cases, resume path, run confirmation.
- `tests/scripts/dev-tools/Invoke-ReleaseTagPush.Tests.ps1` and `Invoke-ReleaseTagPushCallSiteBudgets.Tests.ps1` — fresh path, ordering, pre-check, budgets.
- `tests/scripts/workflows/PublishExtensionWorkflow.Tests.ps1` and `PublishMcpNpmWorkflow.Tests.ps1` — structural workflow assertions, including "lets a gate failure fail the job before the publish step".
- `.dev/active/0723-release-npm-gate-in-ci/evidence/regression-testing/fail-before.P2-T1.2026-12-05T02-55.md` and `fail-before.P3-T1.2026-12-05T04-15.md` — fail-before records for the workflow and resume tests.

### Quality assessment prompts

- **Determinism:** every process, clock, and file seam is mocked.
- **Isolation:** one behavior per case.
- **Speed:** no real sleeps.
- **Diagnostics:** assertions name the push lines, prefixes, and operands.
- **Discrimination against real shapes:** absent for `ls-remote` output and empty npm output (F1, F2).

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | ✅ PASS | No `secrets.`, `NPM_TOKEN`, `NODE_AUTH_TOKEN`, or `_authToken` in either workflow; token guard pytest 70 passed. |
| No personal data or absolute paths in committed files | ✅ PASS | Added lines hold only the existing package name and issue URL; tests use synthetic values. |
| No unsafe subprocess or command construction | ✅ PASS | Arguments passed as arrays; npm operand built from the validated pin or the verified tag version. |
| Ordering guarantee: extension publish only after the pinned version is listed | ✅ PASS | Gate immediately precedes `Publish to Marketplace` under the same tag guard; the publish step has the default success condition; real-process gate exit codes 0 and 1 verified. |
| Idempotent npm publish and warning-only timeout | ✅ PASS | `check-published` sets `alreadyPublished`; publish condition includes `!= 'true'`; poll exhaustion writes one `::warning::` and `exit 0`; mismatch writes `::error::` and `exit 1`. |
| Tag push without waiting, with resume | ❌ FAIL | Both tags pushed without a wait; resume path non-functional against a real remote (F2). |
| Error handling remains explicit | ❌ FAIL | Uncaught statement error in the gate npm seam (F1). |
| No release tag pushed by this work | ✅ PASS | No origin tag points at a branch commit. |
| No new Python; no generated-file hand edit | ✅ PASS | No `.py` file and no generator output in the diff. |

---

## Research Log

No external research was required. Git's `ls-remote` pattern behavior was verified directly against origin with read-only commands.

---

## Verdict

Remediation required. The workflow changes and the documentation meet the spec, and the ordering guarantee is enforced in CI. F2 disables the resume path that AC9 requires, and F1 breaks the gate seam's output contract on its main path. Both fixes are one-line production changes plus one test each.
