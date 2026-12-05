# release-npm-gate-in-ci (Spec)

- **Issue:** #723
- **Parent (optional):** none
- **Owner:** repository owner
- **Last Updated:** 2026-12-04
- **Status:** Draft
- **Version:** 0.2
- **Work Mode:** full-bug (acceptance criteria are tracked in this file only)
- **Inputs:** `.dev/active/0723-release-npm-gate-in-ci/issue.md` (scope, AC1-AC12, owner decision of 2026-12-04); `.dev/active/0723-release-npm-gate-in-ci/research/research.2026-12-04.md` (design in section 6, existing-test impact in section 2, risks in section 9)

All anchors in this document are file paths, function names, step names, and headings. No line numbers or commit identifiers are cited.

## Context

- Summary: the npm release path for `@danmoisan/drm-copilot-mcp` turns a successful publish red, and the local tag-push script stops before it creates the extension tag, because npm can take far longer to list a new version than either poll allows. The ordering guarantee that the extension is published only after npm lists the MCP version it pins is enforced in the operator's local script today; the owner decision moves that guarantee into `publish-extension.yml`.
- Observed environment(s): GitHub-hosted `ubuntu-latest` runners for `.github/workflows/publish-mcp-npm.yml`; the operator's local PowerShell session for `scripts/dev-tools/Invoke-ReleaseTagPush.ps1`.
- Customer impact and severity: the release operator is affected on every release whose npm listing takes longer than about 10 minutes. The npm workflow run is reported as failed although the package was published, a re-run fails with `You cannot publish over the previously published versions`, and the extension tag must be pushed by hand. End users are not affected while the manual step is performed correctly; an extension published before npm lists the pinned version would ship a Codex MCP configuration that cannot start the server.
- First observed: release 2.0.0 (workflow run 44856771393, about 20 minutes to list) and release 2.0.3 (workflow run 47189975260, accepted at 19:56Z and listed at 21:46:36Z, about 1 hour 50 minutes). Issue reopened 2026-11-21.

## Repro & Evidence

- Steps to reproduce: push `mcp-server-v<ver>` through `Invoke-ReleaseTagPush.ps1` at a time when the npm registry needs more than about 10 minutes to list a newly published version.
- Expected behavior: the npm workflow is green once `npm publish` succeeds; both release tags are pushed; the extension is published to the Marketplace only after `npm view @danmoisan/drm-copilot-mcp@<ver> version` returns `<ver>`.
- Actual behavior:
  1. `publish-mcp-npm.yml` step `Verify the published version resolves on the registry` exhausts its schedule (13 waits totalling 630 seconds) and exits 1 after a successful publish.
  2. `Invoke-ReleaseTagPush.ps1` waits up to 20 minutes for the publish step and up to 10 minutes for the registry listing (`Invoke-TagPublishVerification` check c), then returns 1 before it creates `v<ver>`.
  3. A re-run of the script aborts with `VERSION_CONSUMED_ELSEWHERE` because the version now resolves; a re-run of the npm job fails at `Publish to npm`.
- Frequency: data-dependent; occurs whenever npm listing latency exceeds the poll schedules. Observed on two of the recent releases.

## Scope & Non-Goals

- In scope:
  - A tag-only npm gate step in `.github/workflows/publish-extension.yml`, implemented by a new extracted script `scripts/ci/Wait-PinnedMcpServerVersion.ps1`.
  - Idempotent publish and warning-only propagation timeout in `.github/workflows/publish-mcp-npm.yml`.
  - Push-both-tags flow, resume path, and run-existence confirmation in `scripts/dev-tools/Invoke-ReleaseTagPush.ps1`.
  - Trimming `scripts/dev-tools/Invoke-ReleaseVerification.ps1` to the functions still used and deleting `scripts/dev-tools/Invoke-ReleaseVerificationHelpers.ps1` with its tests.
  - Documentation: `README.md`, `extensions/drm-copilot/PUBLISHING.md`, `.vscode/tasks.json` task `detail`.
- Out of scope / non-goals:
  - Pushing any release tag or publishing any package or extension. This change is verified by tests, actionlint, and the PR runs only.
  - Cross-checking the bundled pin against `packages/mcp-server/package.json` (no AC requires it; `Set-CodexMcpVersionPin` keeps them aligned).
  - Changes to `scripts/dev-tools/Invoke-FullReleaseFlow.ps1`, `scripts/dev-tools/Invoke-FullRelease.ps1`, `scripts/dev-tools/Invoke-ReleaseReconciliation.ps1`, `.github/workflows/verify-published-releases.yml`, or the unpinned Claude `.mcp.json`.
  - A separate gate job in `publish-extension.yml` (rejected in research section 5.2).
- Explicitly excluded systems: the npm registry, the VS Code Marketplace, and the GitHub API are never called by tests.

## Root Cause Analysis

- Confirmed root cause:
  1. Fixed short poll budgets (630 seconds in the workflow, 10 minutes in the local script) are applied to a registry whose observed listing latency reaches nearly two hours.
  2. The npm workflow treats a listing delay as a publish failure, and its publish step is not idempotent, so a re-run cannot recover.
  3. The guarantee "extension published only after the pinned MCP version is listed" is enforced by ordering tag pushes in a local process with a bounded wait, instead of in the workflow that performs the Marketplace publish.
  4. `Invoke-ReleaseTagPush.ps1` has no resume path; its `VERSION_CONSUMED_ELSEWHERE` pre-check also blocks the legitimate re-run after the MCP tag was pushed.
- Signals: the two workflow runs cited in Context; the script behavior described in research section 1.4.
- Affected components: `.github/workflows/publish-mcp-npm.yml`, `.github/workflows/publish-extension.yml`, `scripts/dev-tools/Invoke-ReleaseTagPush.ps1`, `scripts/dev-tools/Invoke-ReleaseVerification.ps1`, `scripts/dev-tools/Invoke-ReleaseVerificationHelpers.ps1`.

## Proposed Fix

### Design summary (what changes where):

1. `publish-extension.yml` gains a tag-guarded step immediately before `Publish to Marketplace` that runs `scripts/ci/Wait-PinnedMcpServerVersion.ps1`. The script reads the pin from the bundled Codex configuration (the file packaged into the VSIX), validates it, and polls npm for up to 244 minutes. The `publish` job and the gate step receive explicit `timeout-minutes`.
2. `publish-mcp-npm.yml` gains a pre-publish step `Check whether the version is already published` (id `check-published`) that skips `npm publish` with `::notice::` when the tag version already resolves. The propagation poll reports a timeout as `::warning::` and exits 0; a resolved version that differs from the tag version stays `::error::` and exit 1.
3. `Invoke-ReleaseTagPush.ps1` reads the remote tag state, then follows a fresh path (pre-check, push both tags without waiting), a resume path (push only `v<ver>`), or an abort case, and confirms that each pushed tag's workflow run exists.
4. `Invoke-ReleaseVerification.ps1` is reduced to a library of the seams, the registry pre-check, and the run-existence wait; the helpers file and its test file are deleted.
5. Documentation describes the new flow and the gate-timeout recovery.

### Boundaries and invariants to preserve:

- The Marketplace publish never runs before `npm view @danmoisan/drm-copilot-mcp@<pinned> version` returns the pinned version on the same job run.
- Pull-request runs and branch `workflow_dispatch` runs never run the gate or either publish step.
- `Publish to Marketplace` step text, job permissions (`contents: read`, `id-token: write`), triggers, and the absence of a top-level `permissions:` key are unchanged.
- `Publish to npm` keeps its `run:` line `npm publish --provenance --access public` unchanged.
- `Invoke-ReleaseTagPush.ps1` keeps its file name, its mandatory `-ConfirmToken` parameter, and its exit-code contract (0 success, 1 failure, 2 unconfirmed) that `Invoke-FullReleaseFlow.ps1` consumes.
- The `VERSION_CONSUMED_ELSEWHERE` message text and its abort behavior for a fresh release are unchanged.
- No workflow YAML text, including comments, contains `secrets.NPM_TOKEN`, `vars.NPM_TOKEN`, `NODE_AUTH_TOKEN`, `_authToken`, or an `NPM_TOKEN` assignment.

### Dependencies or blocked work:

- None. No harness generator run, bundle mirror, pack manifest, or `config/harness-parity-matrix.json` entry is affected (research section 3).

### Implementation strategy (what changes, not sequencing):

#### Files/modules to change:

See `## File Inventory`.

#### Functions/classes/CLI commands impacted:

- New in `scripts/ci/Wait-PinnedMcpServerVersion.ps1`: seams `Get-PinnedMcpConfigText`, `Invoke-PinnedMcpNpmView`, `Invoke-PinnedMcpSleep`, `Write-PinnedMcpLine`; pure function `Get-PinnedMcpServerVersion`; loop `Wait-PinnedMcpServerVersion`; entry function `Invoke-PinnedMcpServerVersionGate` (returns 0 or 1).
- New in `scripts/dev-tools/Invoke-ReleaseTagPush.ps1`: pure function `ConvertFrom-LsRemoteTagOutput` (remote tag name to commit map); the remote-state decision inside `Invoke-ReleaseTagPushGuarded`.
- Changed: `Invoke-ReleaseTagPushGuarded`; `Wait-ForWorkflowRun` (adds `url` to the `--json` field list and returns the run URL).
- Moved: `ConvertFrom-JsonSafely` from the helpers file into `Invoke-ReleaseVerification.ps1`.
- Removed: `Resolve-PublishStepConclusion`, `Test-PublishStepConclusion`, `Invoke-TagPublishVerification`, `Get-RecoveryInstruction`, `ConvertTo-VerificationResult`, `Get-CodexPinnedMcpVersion`, the script `param` block and standalone entry point of `Invoke-ReleaseVerification.ps1`, and its dot-source of the helpers file.

#### Data flow and validation changes:

Specified as testable requirements in `## Requirements`.

#### Error handling and logging updates:

- Gate script: every failure is one `::error::` line with a recovery sentence, then exit 1.
- npm workflow: `::notice::` for a skipped publish, `::warning::` for a propagation timeout, `::error::` for a version mismatch.
- Tag-push script: failures write one stderr line with a stable prefix (`VERSION_CONSUMED_ELSEWHERE:`, `RELEASE_ALREADY_TAGGED:`, `MCP_TAG_COMMIT_MISMATCH:`, `RUN_NOT_FOUND:`) and return 1.

#### Rollback/feature-flag considerations (if applicable):

- No feature flag. Rollback is a revert of the PR. Until the next release no tag-only path executes, so a revert before that release has no runtime effect.

### Technical specifications (interfaces/contracts):

#### Inputs/outputs and formats:

- Gate script parameters: `-ConfigPath` (default `extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/config.toml`, resolved against the working directory, which is the checkout root on the runner), `-PackageName` (default `@danmoisan/drm-copilot-mcp`), `-IntervalSeconds`, `-MaxAttempts`.
- Pin line shape (shared with `Set-CodexMcpVersionPin` in `scripts/dev-tools/Invoke-FullRelease.ps1`): `args = ["-y", "@danmoisan/drm-copilot-mcp@<ver>"]`.
- Version shape: `^\d+\.\d+\.\d+(?:-[0-9A-Za-z.-]+)?(?:\+[0-9A-Za-z.-]+)?$`.
- `check-published` output: `alreadyPublished=true` or `alreadyPublished=false` in `GITHUB_OUTPUT`.
- `git ls-remote` line format: `<commit>\trefs/tags/<name>` and, for annotated tags, `<commit>\trefs/tags/<name>^{}`.

#### Required configuration keys and defaults:

- Gate invocation: `-IntervalSeconds 60 -MaxAttempts 245`, passed explicitly in the workflow step.
- Gate step `timeout-minutes: 300`; `publish` job `timeout-minutes: 330`.

#### Backward-compatibility expectations:

- `Invoke-FullReleaseFlow.ps1` and its tests continue to work without change.
- `Invoke-ReleaseVerification.ps1` is no longer runnable as a standalone tool. No README, `PUBLISHING.md`, `docs/`, `.vscode/tasks.json`, workflow, or skill references it as an operator tool (research section 1.5).

#### Performance constraints (latency/throughput/memory):

- The gate may hold one `ubuntu-latest` runner for up to the step timeout on a release; accepted by the issue.
- `Invoke-ReleaseTagPush.ps1` completes after the two run-existence confirmations (default budget 10 seconds by 18 attempts each) instead of waiting up to about 30 minutes.

## Requirements

Each requirement states the rule, its parameters and boundaries, and the test that fails if the rule is broken. Test file paths are relative to the repository root. Requirement ids map to acceptance criteria in parentheses.

### R1. Gate script: pin reading (AC1, AC3)

- R1.1 `Get-PinnedMcpServerVersion -ConfigText <text>` returns an object with `Version` and `Error`. Exactly one valid pin yields `Version` equal to the pinned value and `Error` `$null`. Fails if broken: `tests/scripts/ci/Wait-PinnedMcpServerVersion.Tests.ps1` cases for a release pin (`2.0.3`-shaped synthetic value) and a prerelease pin.
- R1.2 `$null` config text (the read seam reports the file as absent) yields `Error` `PIN_CONFIG_MISSING`. Fails if broken: the missing-file case in the same file, with `Get-PinnedMcpConfigText` mocked to return `$null`.
- R1.3 Empty text, text without an `args` entry naming the package, and an entry naming the package without `@<value>` yield `PIN_MISSING`. Fails if broken: the empty-text, absent-entry, and unpinned-entry cases.
- R1.4 More than one `args` entry naming the package yields `PIN_AMBIGUOUS`, regardless of whether the values agree. Fails if broken: the two-entry case.
- R1.5 A value that fails the version shape (for example `latest`) yields `PIN_MALFORMED`. Fails if broken: the `latest` case.
- R1.6 Any pin error ends the gate before any npm call: one `::error::` line naming the repository-relative bundled path, the error code, and the recovery "Nothing was published. Restore an exact pin with the release bump (`Set-CodexMcpVersionPin` in `scripts/dev-tools/Invoke-FullRelease.ps1`), merge it, and push a new release tag."; return value 1. Fails if broken: pin-error cases assert `Invoke-PinnedMcpNpmView` is called zero times, the `::error::` line contains the code and `Nothing was published`, and the entry function returns 1.

### R2. Gate script: polling (AC1, AC2, AC3)

- R2.1 Each attempt calls `Invoke-PinnedMcpNpmView` with the exact-version operand `<package>@<version>`; the bare package name is never queried. Fails if broken: an operand assertion with `-ParameterFilter`.
- R2.2 Success is trimmed first-line output equal to the pinned version; the exit code of `npm view` is ignored, and empty output is "not listed". The seam discards stderr and resets `$LASTEXITCODE` to 0. Fails if broken: match-on-attempt-1 case (zero sleeps, return 0) and match-on-attempt-N case (N-1 sleeps).
- R2.3 Sleep occurs only between attempts (`attempt -lt MaxAttempts`), each of `IntervalSeconds`. Fails if broken: exhaustion case asserts `Invoke-PinnedMcpSleep` is called exactly `MaxAttempts - 1` times with the interval value.
- R2.4 Exhaustion emits exactly one `::error::` line naming `@danmoisan/drm-copilot-mcp@<ver>`, the elapsed schedule, and the recovery: "The Marketplace publish did not run. When `npm view @danmoisan/drm-copilot-mcp@<ver> version` prints <ver>, re-run the failed job of this workflow run; the re-run is safe because nothing was published."; return value 1. Fails if broken: exhaustion case asserts one `::error::` line containing the package operand and `re-run`.
- R2.5 Non-empty output different from the pinned version emits one `::error::` line naming both values and returns 1 without further attempts. Fails if broken: unexpected-version case asserts one npm call and zero sleeps.
- R2.6 The entry block is guarded by `$MyInvocation.InvocationName -ne '.'` and ends with explicit `exit 0` or `exit 1` from `Invoke-PinnedMcpServerVersionGate`. Fails if broken: entry-function return-value cases, and a text assertion that the script file contains the guard and both explicit exits.
- R2.7 The sleep cmdlet appears only inside `Invoke-PinnedMcpSleep`. Tests never sleep; test text that searches for the cmdlet assembles the token (`'Start' + '-Sleep'`).

### R3. `publish-extension.yml` gate step (AC1, AC2, AC4)

- R3.1 A step named `Wait for the pinned MCP server version on npm` exists in job `publish` and is the step immediately before `Publish to Marketplace`. Fails if broken: new It in `tests/scripts/workflows/PublishExtensionWorkflow.Tests.ps1` asserting the step order.
- R3.2 The step has `if: startsWith(github.ref, 'refs/tags/v')`, the same exact form as the publish step. Fails if broken: exact-line regex It on the gate step.
- R3.3 The step has `shell: pwsh` and its `run:` block is `pwsh -NoProfile -File ./scripts/ci/Wait-PinnedMcpServerVersion.ps1 -IntervalSeconds 60 -MaxAttempts 245` followed by `exit $LASTEXITCODE`. It does not override `-ConfigPath`, so the bundled default applies. Fails if broken: It asserting the script path and both arguments; It asserting the explicit exit line.
- R3.4 Schedule: `(MaxAttempts - 1) * IntervalSeconds >= 14400` seconds (245 attempts, 244 waits of 60 seconds = 244 minutes). Fails if broken: It that parses both values from the step text and computes the product.
- R3.5 Step `timeout-minutes` (300) is greater than the schedule in minutes and at most 360; job `publish` `timeout-minutes` (330) is at least the step value and at most 360. Fails if broken: Its parsing both values and asserting the bounds.
- R3.6 Existing assertions continue to pass unchanged: publish step command and tag guard, permissions, no top-level `permissions:`, Node version, vsce pins, no `--pat`/`VSCE_PAT`, no job `environment:`.

### R4. `publish-mcp-npm.yml` idempotent publish (AC5, AC7)

- R4.1 A step named `Check whether the version is already published` with `id: check-published` sits between `Verify tag version matches the mcp-server manifest` and `Publish to npm`, has `if: startsWith(github.ref, 'refs/tags/mcp-server-v')`, and `shell: pwsh`. Fails if broken: Its in `tests/scripts/workflows/PublishMcpNpmWorkflow.Tests.ps1` for order and guard.
- R4.2 The step runs `npm view "@danmoisan/drm-copilot-mcp@$version" version 2>$null | Select-Object -First 1`, then `$LASTEXITCODE = 0`; writes `alreadyPublished=true` when the trimmed output equals the tag version and `alreadyPublished=false` otherwise; emits one `::notice::` naming the version when true; ends with `exit 0`. Fails if broken: Its asserting the reset, the output name, the `::notice::` line, and the trailing `exit 0`.
- R4.3 `Publish to npm` has `if: startsWith(github.ref, 'refs/tags/mcp-server-v') && steps.check-published.outputs.alreadyPublished != 'true'` and its `run:` line is unchanged. Fails if broken: It asserting both clauses and the unchanged `run:` line.
- R4.4 Every `shell: pwsh` step in both workflows that runs `npm view` resets `$LASTEXITCODE` after each call or exits explicitly. Fails if broken: the existing pwsh exit-code It in `PublishMcpNpmWorkflow.Tests.ps1` (retained), and R3.3 for the gate step.

### R5. `publish-mcp-npm.yml` propagation poll (AC6, AC7)

- R5.1 The poll step `Verify the published version resolves on the registry` keeps its schedule (14 attempts, 10-second initial interval, 60-second cap), exact operand, per-call `$LASTEXITCODE = 0`, single sleep behind the final-attempt guard, and single inline `if:` without `always()`, `failure()`, or `cancelled()`.
- R5.2 Non-empty output different from the tag version emits one `::error::` line naming both values and `exit 1`. Fails if broken: rewritten It asserting the mismatch block contains `::error::` and `exit 1`.
- R5.3 Exhaustion emits one `::warning::` line stating that the version is not yet listed after about 10 minutes, that the publish step ran or was skipped because the version already resolved, that `publish-extension.yml` waits for this version before it publishes the extension, and that a re-run is safe; then `exit 0`. The step ends with `exit 0`. Fails if broken: rewritten Its replacing "fails the job on budget expiry" and the timeout `::error::` message It; they assert exactly one `::warning::` line and `exit 0` in the exhaustion block.
- R5.4 Test step selection is by step name, not by the first step matching `npm view`, because `check-published` also runs `npm view`. Fails if broken: the poll-step selector It would select `check-published` and the schedule Its would fail.

### R6. `Invoke-ReleaseTagPush.ps1` (AC8, AC9)

- R6.1 Unchanged preamble: token check (`-cne 'yes'`, stderr, return 2, no git call), manifest checks (return 1), `git pull origin main` (return 1 on failure), version reads, tag derivation (`mcp-server-v<ver>`, `v<ver>`). Fails if broken: retained contexts in `tests/scripts/dev-tools/Invoke-ReleaseTagPush.Tests.ps1`.
- R6.2 Remote state: the script runs `git ls-remote --tags origin refs/tags/<mcpTag> refs/tags/<extTag>` and `git rev-parse HEAD` through `Invoke-GitExe`; either failing returns 1 with nothing created or pushed. `ConvertFrom-LsRemoteTagOutput` maps each tag name to the commit of its peeled `^{}` line when present, else the direct line; empty output yields an empty map. Fails if broken: parse cases (annotated, lightweight, empty) and seam-failure cases in `tests/scripts/dev-tools/Invoke-ReleaseTagPush.Resume.Tests.ps1`.
- R6.3 `extTag` already on origin: stderr `RELEASE_ALREADY_TAGGED: ...`, return 1, no tag created or pushed, no npm call. Fails if broken: abort case in the Resume test file.
- R6.4 `mcpTag` on origin at a commit other than HEAD: stderr `MCP_TAG_COMMIT_MISMATCH: ...` naming both commits and the manual recovery, return 1, nothing pushed. Fails if broken: mismatch case in the Resume test file.
- R6.5 Resume path (`mcpTag` on origin at HEAD, `extTag` absent): skip the `VERSION_CONSUMED_ELSEWHERE` pre-check (`Invoke-NpmExe` called zero times); create `extTag` unless a local `extTag` already resolves to HEAD (read with `git rev-parse -q --verify refs/tags/<extTag>^{commit}`); if a local `extTag` resolves to another commit, return 1 without pushing; push only `extTag`; confirm its run; return 0. Fails if broken: Resume cases asserting the push lines equal exactly `push origin v<ver>`, zero npm calls, local-tag reuse without `git tag -a`, and local-tag mismatch abort.
- R6.6 Fresh path (neither tag on origin): `VERSION_CONSUMED_ELSEWHERE` pre-check unchanged (aborts with nothing created when the version resolves); create and push `mcpTag`, then create and push `extTag`, with no npm or publish-step wait between or after the pushes. Fails if broken: retained pre-check It (last assertion replaced by "no push"), retained ordering It (push lines exactly `push origin mcp-server-v<ver>` then `push origin v<ver>`), and `tests/scripts/dev-tools/Invoke-ReleaseTagPushCallSiteBudgets.Tests.ps1` asserting `Invoke-NpmExe` runs exactly once.
- R6.7 Run confirmation: after the pushes, for each pushed tag, `Wait-ForWorkflowRun -TagName <tag> -WorkflowFileName <file>` with `publish-mcp-npm.yml` for `mcpTag` and `publish-extension.yml` for `extTag`, using its default budget; each returned run URL is printed; `NO_RUN` writes `RUN_NOT_FOUND: <tag> <workflow>` to stderr and returns 1. Return 0 only when every pushed tag's run was found. Fails if broken: confirmed-run Its asserting the workflow names per tag and URL output; `NO_RUN` case in the Resume test file; call-site budget It asserting the run-existence budget.
- R6.8 `Wait-ForWorkflowRun` requests `databaseId,headBranch,status,conclusion,url`, matches `headBranch -eq <tag>`, sleeps only between attempts, and returns the run `url`, falling back to `databaseId` when `url` is empty, or `NO_RUN`. Fails if broken: updated check (a) Its in `tests/scripts/dev-tools/Invoke-ReleaseVerification.Tests.ps1`.

### R7. Verification library trim (AC10)

- R7.1 `Invoke-ReleaseVerification.ps1` contains only `Invoke-GhExe`, `Invoke-NpmExe`, `Invoke-Sleep`, `ConvertFrom-JsonSafely`, `Test-NpmVersionResolved`, and `Wait-ForWorkflowRun`, with library help text, no script `param` block, no entry point, and no dot-source of the helpers file. Fails if broken: a module-surface It asserting the defined function set.
- R7.2 `Invoke-ReleaseVerificationHelpers.ps1` and `tests/scripts/dev-tools/Invoke-ReleaseVerificationHelpers.Tests.ps1` are deleted; the two `ConvertFrom-JsonSafely` Its move to `Invoke-ReleaseVerification.Tests.ps1`.
- R7.3 The keys of deleted test files are removed from `config/poshqc-shard-weights.json` (hygiene; not consumed by the shard-completeness check).

### R8. Documentation (AC11)

- R8.1 `README.md` `### npm publish release procedure` and `### VS Code extension release procedure` describe: both tags pushed without waiting, idempotent npm publish, warning-only npm propagation, the extension gate (reads the bundled Codex pin, waits up to about four hours), the gate-timeout recovery (wait until `npm view @danmoisan/drm-copilot-mcp@<ver> version` prints the version, then re-run the failed job; the Marketplace publish never ran), and the tag-push resume behavior.
- R8.2 `extensions/drm-copilot/PUBLISHING.md` `## CI/CD` describes the gate step, its timeouts, and the same recovery. New text adds no personal data.
- R8.3 `.vscode/tasks.json` task `Release: Push Release Tags (post-merge)` `detail` states that the task does not wait for npm and that `publish-extension.yml` waits for the pinned MCP version. Decision (autonomous mode, recommended option): make this edit rather than leave it optional.

## Assumptions, Constraints, Dependencies

- Assumptions: `npm view <pkg>@<ver> version` prints the version when listed and prints nothing (exit 0 or a non-zero E404) when not listed. The npm 11 exit code for an absent version was not verified; all comparisons use output only.
- Assumptions: the job's checkout of the tag commit contains the same bundled `config.toml` that `vsce package` packs (research section 5.2).
- Constraints: GitHub-hosted job limit of 360 minutes; no new Python; tests use no temporary files, network, processes, or real sleeps; Pester runs in parallel through the test-execution launcher; the full suite runs only at the Phase 0 baseline and in the final QA loop.
- Constraints: direct-mode PowerShell production write budget. The non-test PowerShell files written are `Invoke-ReleaseTagPush.ps1`, `Invoke-ReleaseVerification.ps1`, and `Wait-PinnedMcpServerVersion.ps1`; any additional PowerShell production file (for example a split helper) requires the `large` route.
- External dependencies: npm registry and GitHub Actions at release time only; actionlint 1.7.x locally through `scripts/dev-tools/run-actionlint.ps1`.

## Data / API / Config Impact

- User-facing: release operators see both tags pushed in one script run, with run URLs printed; the npm workflow stays green when listing is slow; the extension workflow may run for up to several hours on a release.
- Data or migration: none.
- Logging: workflow annotations `::notice::`, `::warning::`, `::error::` as specified; stable stderr prefixes in the tag-push script.
- Compatibility: `Invoke-ReleaseTagPush.ps1` parameters and exit codes unchanged; `Invoke-ReleaseVerification.ps1` loses its standalone CLI (no consumers).

## Test Impact

Dispositions are taken from research section 2 and refined by the requirements above.

| Test file | Disposition |
|---|---|
| `tests/scripts/workflows/PublishExtensionWorkflow.Tests.ps1` | Edit: keep all existing Its; add Its for R3.1-R3.5. |
| `tests/scripts/workflows/PublishMcpNpmWorkflow.Tests.ps1` | Edit: select the poll step by name (R5.4); rewrite "fails the job on budget expiry" and the timeout `::error::` message It for R5.2-R5.3; correct the rationale comment of "runs the registry poll step only after a successful publish step" (publish can be skipped; assertions unchanged); add Its for R4.1-R4.3; keep schedule, sleep, operand, guard, and pwsh exit-code Its. |
| `tests/scripts/dev-tools/Invoke-ReleaseTagPush.Tests.ps1` | Edit: in `BeforeEach`, remove the `Invoke-TagPublishVerification`, `Get-CodexPinnedMcpVersion`, and `Get-Content` mocks and mock `Wait-ForWorkflowRun`; delete the "inter-push verification gate" context and the second "confirmed run" It; add run-existence assertions; replace the last assertion of the pre-check It; keep guard, ordering, manifest, derivation, git-seam, reader, writer, and entry-point Its. No new resume Its here (file is at the 500-line guidance tier). |
| `tests/scripts/dev-tools/Invoke-ReleaseTagPush.Resume.Tests.ps1` | Create: R6.2-R6.5 and R6.7 cases (resume, abort cases, peeled-line parse, local-tag reuse and mismatch, URL output, `NO_RUN`). |
| `tests/scripts/dev-tools/Invoke-ReleaseTagPushCallSiteBudgets.Tests.ps1` | Rewrite: each pushed tag reaches `Wait-ForWorkflowRun` with the run-existence budget; `Invoke-NpmExe` runs exactly once; no publish-step or npm poll after the pushes. |
| `tests/scripts/dev-tools/Invoke-ReleaseVerification.Tests.ps1` | Edit: keep seams, registry resolution check, and check (a) budget Its (update for the URL return, R6.8); add the moved `ConvertFrom-JsonSafely` Its and the module-surface It (R7.1); delete state-machine, classification, check (b)/(c) budget, Codex pin guard, and per-check budget Its. |
| `tests/scripts/dev-tools/Invoke-ReleaseVerificationHelpers.Tests.ps1` | Delete. |
| `tests/scripts/ci/Wait-PinnedMcpServerVersion.Tests.ps1` | Create: R1 and R2 cases. |
| `tests/scripts/dev_tools/test_workflow_npm_token_guard.py` (with `npm_token_guard_test_support.py`) | No edit; must stay green against the new YAML text. |
| `tests/scripts/dev-tools/Invoke-FullReleaseFlow.Tests.ps1`, `Invoke-FullReleaseFlow.AdditionalFailurePaths.Tests.ps1` | No edit; name and exit contract preserved. |
| `tests/scripts/dev_tools/test_ci_gate_all_checks_contracts.py` | No edit. |
| `tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1` | No edit; new sibling It names must stay case-distinct. |

## Test Strategy

- Regression tests: the rewritten poll Its (R5.3) and the Resume test file (R6.5) are the direct regressions for the two reported failures; the gate tests (R1, R2, R3) cover the relocated guarantee.
- Unit tests: Pester, with every executable behind a mocked seam (`Invoke-GitExe`, `Invoke-GhExe`, `Invoke-NpmExe`, `Invoke-Sleep`, and the gate's `Invoke-PinnedMcp*` seams). No `Mock git`, `Mock gh`, temporary files, `$env:TEMP`, network cmdlets, `Start-Process`, or literal sleep cmdlet in test files. Config text is supplied in memory. All values are synthetic.
- Structural workflow tests read the workflow file relative to `$PSScriptRoot` and partition jobs and steps with regular expressions, as the existing tests do.
- Edge cases: listed under R1-R6 (absent, empty, unpinned, duplicated, and malformed pins; match on first and last attempt; exhaustion; unexpected version; annotated and lightweight remote tags; empty `ls-remote`; local tag present at HEAD or elsewhere; `NO_RUN`).
- Coverage: `scripts/ci/Wait-PinnedMcpServerVersion.ps1`, `scripts/dev-tools/Invoke-ReleaseTagPush.ps1`, and `scripts/dev-tools/Invoke-ReleaseVerification.ps1` are in the PoshQC coverage roots and must reach at least 85% line coverage; changed lines must not lose coverage.
- Toolchain: PowerShell formatting (Invoke-Formatter), PSScriptAnalyzer, Pester (task checks run their selected files through `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <files>`, parallel only), the Python token-guard test in the pytest selection, and actionlint on both workflows through `scripts/dev-tools/run-actionlint.ps1` launched from a `sh` file under the issue scratch directory. actionlint evidence is recorded under `.dev/active/0723-release-npm-gate-in-ci/evidence/qa-gates/`, append-only, with clock-read timestamps.
- Full suites run only at the Phase 0 baseline and in the final QA loop; feature review uses targeted tests.
- Manual validation: none. No tag is pushed and nothing is published. The first live execution of the tag-only steps is the next release.

## Acceptance Criteria

- [x] AC1: On a tag run, `publish-extension.yml` runs an npm gate step before "Publish to Marketplace" that reads the pinned MCP version from the bundled Codex `config.toml` and polls npm until that exact version resolves.
- [x] AC2: The gate's poll schedule covers at least 4 hours; the step and job `timeout-minutes` exceed the schedule and do not exceed 360.
- [x] AC3: The gate fails with `::error::` naming the version when the poll ends without a match, and when the pin is missing or malformed; the error text states the safe recovery.
- [x] AC4: On a pull-request run the gate and the publish step do not run.
- [x] AC5: `publish-mcp-npm.yml` skips `npm publish` with `::notice::` when the tag version already resolves, and otherwise publishes exactly as before.
- [x] AC6: The npm verify poll emits `::warning::` and exits 0 on timeout; a resolved version that differs from the tag version emits `::error::` and exits 1.
- [x] AC7: Every `pwsh` step that runs an expected-failing `npm view` resets `$LASTEXITCODE` or exits explicitly.
- [x] AC8: `Invoke-ReleaseTagPush.ps1` pushes both tags without waiting for npm or the publish step, confirms each workflow run exists, and exits 0 when both runs started.
- [x] AC9: The script's resume path pushes only `v<ver>` when `mcp-server-v<ver>` already exists on origin at the same commit, and the `VERSION_CONSUMED_ELSEWHERE` pre-check still aborts a fresh release whose version already resolves.
- [x] AC10: Unused verification code and its tests are removed or the remaining code is fully covered; Pester tests cover the script and the structural workflow assertions; `actionlint` passes.
- [x] AC11: `README.md` and `extensions/drm-copilot/PUBLISHING.md` describe the new flow, including the recovery for a gate timeout.
- [ ] AC12: CI on the PR head is green; the PR closes #723.

AC12 is a CI-dependent criterion: it stays unchecked until the CI green gate records success on the PR head, and the item's own orchestrator run checks it off at S9. The PR runs of `publish-extension.yml` and `publish-mcp-npm.yml` must also be green at the branch head (`modified-workflow-needs-green-run`).

## Numeric Derivation Note

No acceptance criterion asserts a count, enumeration, or population of repository members. AC2's values (4 hours, 360 minutes) are thresholds from the issue. The values 245 attempts, 60 seconds, 300 minutes, and 330 minutes are design parameters chosen to satisfy those thresholds; the arithmetic is stated in R3.4 and R3.5. The research record's `## Numeric Derivation Evidence` section records the same conclusion.

## File Inventory

- Created (production): `scripts/ci/Wait-PinnedMcpServerVersion.ps1`.
- Edited (production): `.github/workflows/publish-extension.yml`, `.github/workflows/publish-mcp-npm.yml`, `scripts/dev-tools/Invoke-ReleaseTagPush.ps1`, `scripts/dev-tools/Invoke-ReleaseVerification.ps1`.
- Deleted (production): `scripts/dev-tools/Invoke-ReleaseVerificationHelpers.ps1`.
- Edited (documentation and configuration): `README.md`, `extensions/drm-copilot/PUBLISHING.md`, `.vscode/tasks.json`, `config/poshqc-shard-weights.json`.
- Created (tests): `tests/scripts/ci/Wait-PinnedMcpServerVersion.Tests.ps1`, `tests/scripts/dev-tools/Invoke-ReleaseTagPush.Resume.Tests.ps1`.
- Edited (tests): `tests/scripts/workflows/PublishExtensionWorkflow.Tests.ps1`, `tests/scripts/workflows/PublishMcpNpmWorkflow.Tests.ps1`, `tests/scripts/dev-tools/Invoke-ReleaseTagPush.Tests.ps1`, `tests/scripts/dev-tools/Invoke-ReleaseTagPushCallSiteBudgets.Tests.ps1`, `tests/scripts/dev-tools/Invoke-ReleaseVerification.Tests.ps1`.
- Deleted (tests): `tests/scripts/dev-tools/Invoke-ReleaseVerificationHelpers.Tests.ps1`.
- Read only: `extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/config.toml`, `scripts/dev-tools/Invoke-FullRelease.ps1` (pin shape source).

## Risks & Mitigations

- File size: `Invoke-ReleaseTagPush.Tests.ps1` is at the 500-line guidance tier; resume Its go in the new Resume test file. No production file in scope approaches 700 lines after the change, and none is in `config/file-size-baseline.json`.
- Batch budget: the PowerShell production writes are at the direct-mode cap; a split helper requires the `large` route.
- CI-only behavior: the gate runs on `ubuntu-latest` while its Pester tests run on Windows shards. Mitigation: forward-slash repository-relative paths, `Join-Path`, exact file-name case, no drive letters, child `pwsh -NoProfile -File` invocation with explicit exits, and output comparison that ignores npm's exit code.
- Tag-only steps are proven by text and unit tests; the first live execution is the next release.
- A warning-only npm timeout could hide a publish npm silently dropped; the extension gate refuses to publish until the pinned version resolves.
- A multi-hour gate holds a runner; accepted for a release job. A step or job timeout fails without the script's message; the schedule is sized so the script ends first.
- Test-name uniqueness and the npm token guard constrain new It names and YAML text.
- Rollback: revert the PR; no data or published artifact is changed by this work.

## Rollout & Follow-up

- Release/rollout: merge to `main`. The next release exercises the new tag-push flow and both tag-only workflow paths.
- Post-fix monitoring: on the next release, confirm that `publish-mcp-npm.yml` is green, that `publish-extension.yml` gates and then publishes, and that the tag-push script printed both run URLs.
- Links: issue #723; research `.dev/active/0723-release-npm-gate-in-ci/research/research.2026-12-04.md`.
