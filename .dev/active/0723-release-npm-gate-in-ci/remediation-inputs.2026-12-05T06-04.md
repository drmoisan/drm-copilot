# Remediation Inputs — Issue 723 (initial review)

Timestamp: 2026-12-05T06-04
Review-Verdict: REMEDIATION_REQUIRED
Remediation-Path: light
Issue: 723
Base: main
Merge-Base: 19da8dc70f3b196c5fe9d4885634d00ed98ecee8
Reviewed-Head: 489e77bf57192b2b80be19426c2ec8f5a2f7f865
Source review artifacts:
- `.dev/active/0723-release-npm-gate-in-ci/policy-audit.2026-12-05T06-04.md`
- `.dev/active/0723-release-npm-gate-in-ci/code-review.2026-12-05T06-04.md`
- `.dev/active/0723-release-npm-gate-in-ci/feature-audit.2026-12-05T06-04.md`

## Disposition

Format, lint, actionlint, the full Pester gate, the token-guard pytest selection, coverage (repo-wide 96.97%, gate 92.73%, changed files 98.13% and 100%), file size, evidence locations, and privacy all pass. Two correctness defects found by real-process probes require a fix before PR authoring.

The path is light: two findings, both autonomous and contained; each fix changes one line of a production file already in the branch diff and adds one test in a test file already in the branch diff; no spec acceptance criterion, public interface, validator contract, or hook decision changes; the cycle is opened by this review, and no prior cycle exists.

## Finding R1 (code review F2)

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: the script and its tests are on this branch and the fix is a change to one argument list verified with a read-only git command against existing origin tags, so it needs no external dependency or owner input.
Finding-Scope: contained

- Location: `scripts/dev-tools/Invoke-ReleaseTagPush.ps1`, `Invoke-ReleaseTagPushGuarded`, the `ls-remote` call in step 4.
- Observed: `git ls-remote --tags origin refs/tags/<mcpTag> refs/tags/<extTag>` returns only the direct lines; git omits the `refs/tags/<name>^{}` peeled lines for exact ref patterns. The script creates annotated tags, so the parsed MCP commit is the tag object id, never HEAD, and the resume path always stops with `MCP_TAG_COMMIT_MISMATCH`. Verified against origin tags `mcp-server-v2.0.3` and `v2.0.3`: direct ids `a806f8ea` and `314d8593` (object type `tag`); peeled ids `a70c40cf` and `fe64e5d9` appear only without patterns or with explicit `^{}` patterns.
- Required: the argument list is `@('ls-remote', '--tags', 'origin', "refs/tags/$mcpTag", "refs/tags/$mcpTag^{}", "refs/tags/$extTag", "refs/tags/$extTag^{}")`. A test in `tests/scripts/dev-tools/Invoke-ReleaseTagPush.Resume.Tests.ps1` asserts the recorded `ls-remote` argv contains both peeled patterns. Record a real-git check (read-only `git ls-remote` with the new argument list against an existing release tag pair, parsed commits equal `git rev-parse <tag>^{commit}`) as an evidence artifact. Re-check AC9 in `spec.md` after verification.

## Finding R2 (code review F1)

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: the gate script and its test file are on this branch, the corrected expression is the one the tag-push script already uses, and the probe runs locally with a scratch configuration, so no external dependency or owner input is involved.
Finding-Scope: contained

- Location: `scripts/ci/Wait-PinnedMcpServerVersion.ps1`, `Invoke-PinnedMcpNpmView`, line 95.
- Observed: `([string]$firstLine).Trim()` raises `InvalidOperation: You cannot call a method on a null-valued expression.` when npm writes nothing to stdout, so the seam returns nothing instead of the documented empty string and writes one error record per unlisted attempt.
- Required: the return expression is `('' + $firstLine).Trim()`. A real-body test in `tests/scripts/ci/Wait-PinnedMcpServerVersion.Tests.ps1` invokes `Invoke-PinnedMcpNpmView` with an in-process command that emits no output and asserts the result is an empty string and no error record is produced. Record a real-process run of the gate against a scratch configuration naming an unlisted version with an empty stderr.

## Light Fix Tasks

- [x] [P0-T1] Fix finding R1 in `scripts/dev-tools/Invoke-ReleaseTagPush.ps1`: add the `refs/tags/<tag>^{}` patterns for both tags to the `ls-remote` argument list, add the argv assertion to `tests/scripts/dev-tools/Invoke-ReleaseTagPush.Resume.Tests.ps1`, record the read-only real-git check under `evidence/qa-gates/`, and re-check AC9 in `spec.md`.
- [x] [P0-T2] Fix finding R2 in `scripts/ci/Wait-PinnedMcpServerVersion.ps1`: change the `Invoke-PinnedMcpNpmView` return expression to `('' + $firstLine).Trim()`, add the empty-output real-body test to `tests/scripts/ci/Wait-PinnedMcpServerVersion.Tests.ps1`, then run the PowerShell static loop over the changed files and the parallel Pester selection of the five release test files plus `tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1`, and record the results and the real-process gate run under `evidence/qa-gates/`.

## Non-remediation notes

- Info: the `publish-mcp-npm.yml` poll compares the untrimmed output; low risk on Linux.
- Info: the Marketplace OIDC exchange after a long gate wait is first exercised at the next release.
- Info: a local tag left by an earlier failed fresh run still fails `git tag -a`; behavior predates the branch.
- Pending-CI: AC12 is verified and checked off by the item's orchestrator at S9, including green PR runs of both publish workflows.
- The reviewer changed AC9 in `spec.md` from checked to unchecked (uncommitted); commit it with the remediation.
- These items do not gate the PR.

## Context Package

- Canonical primary context: `artifacts/pr_context.summary.txt` (generated at the reviewed head).
- Canonical baseline appendix: `artifacts/pr_context.appendix.txt`.
