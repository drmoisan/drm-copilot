# Research: npm dependency gate in the extension workflow (#723)

Canonical issue: #723. Branch: `bug/release-npm-gate-in-ci-723`. Scope source: `.dev/active/0723-release-npm-gate-in-ci/issue.md` (AC1-AC12, owner decision of 2026-12-04).

All anchors below are files, symbols, step names, and headings. No line numbers or commit identifiers are used. Every finding was read from the worktree for this branch.

## 1. Current State

### 1.1 `.github/workflows/publish-extension.yml`

- Workflow name `Publish Extension to VS Code Marketplace`. Triggers: `push` on tags `v*`; `workflow_dispatch`; `pull_request` with `paths` `extensions/drm-copilot/**` and `.github/workflows/publish-extension.yml` (no branch filter). A comment states that PR runs never publish and exist to give the `modified-workflow-needs-green-run` rule a green branch-head run.
- No top-level `permissions:` key (pinned by test), and no `timeout-minutes` anywhere (job default 360 applies).
- Job `drm-copilot-extension-tests` (name `Extension Tests (${{ matrix.os }})`, matrix `ubuntu-latest`, `windows-latest`): checkout, Node 20, `npm --prefix extensions/drm-copilot ci`, `npm --prefix extensions/drm-copilot run test`.
- Job `publish` (name `Publish to Marketplace`, `needs: drm-copilot-extension-tests`, `runs-on: ubuntu-latest`, job permissions `contents: read`, `id-token: write`). Steps in order:
  1. `Checkout repository` (`actions/checkout@v7`, default depth).
  2. `Set up Node.js` (`node-version: "22"`; no `registry-url`).
  3. `Install extension dependencies`.
  4. `Build extension bundle` (`npm --prefix extensions/drm-copilot run compile`).
  5. `Package extension` (`working-directory: extensions/drm-copilot`, `npx --yes @vscode/vsce@^4.1.1 package`).
  6. `Publish to Marketplace`: `if: startsWith(github.ref, 'refs/tags/v')`, `working-directory: extensions/drm-copilot`, `run: npx --yes @vscode/vsce@^4.1.1 publish --oidc`.
- Tag run vs PR run: both jobs run on both events; the only difference is that step 6 is skipped when `github.ref` is not a `refs/tags/v...` ref. A `workflow_dispatch` against a `v*` tag ref also publishes; a dispatch from a branch does not. An `mcp-server-v*` tag never matches `refs/tags/v` because the ref is `refs/tags/mcp-server-v...`.
- No shell is declared on any step; all existing steps use the default `bash` on `ubuntu-latest`.

### 1.2 The pinned MCP version in the bundled Codex configuration

- File: `extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/config.toml`, table `[mcp_servers.drm-copilot]`. Exact shape of the pin line:
  `args = ["-y", "@danmoisan/drm-copilot-mcp@2.0.3"]`
  followed by `required = true` and an `enabled_tools = [` list. `command = "npx"` sits on the line above.
- The repository root `.codex/config.toml` carries the identical pin line. `Invoke-ReleaseTagPushGuarded` currently reads the ROOT copy (`.codex/config.toml`), not the bundled copy; the issue requires the gate to read the bundled copy (the file packaged into the VSIX).
- The bundled file ships in the VSIX: `extensions/drm-copilot/.vscodeignore` excludes `src/**`, `test/**`, `resources/scripts/**`, `out/tools/**`, `PUBLISHING.md`, Python files, and similar, but nothing under `resources/codex-and-agents-customizations/`.
- The pin is written by `Set-CodexMcpVersionPin` in `scripts/dev-tools/Invoke-FullRelease.ps1`, which rewrites both Codex configurations during the release bump. Its pattern is the authoritative shape:
  `(?m)^(?<prefix>\s*args\s*=\s*\[\s*"-y"\s*,\s*")@danmoisan/drm-copilot-mcp(?:@[^"\r\n]+)?(?<suffix>"\s*\]\s*)$`
  It requires exactly one match per file, and its `-Version` parameter is validated by `^\d+\.\d+\.\d+(?:-[0-9A-Za-z.-]+)?(?:\+[0-9A-Za-z.-]+)?$`.
- The existing reader `Get-CodexPinnedMcpVersion` (`scripts/dev-tools/Invoke-ReleaseVerificationHelpers.ps1`) uses the looser pattern `<escaped package>@([^"']+)` on the first match only, returns `$null` when unpinned, and does not detect a malformed value (for example `@latest`) or a second entry. It is not sufficient for AC3.

### 1.3 `.github/workflows/publish-mcp-npm.yml`

- Workflow name `Publish MCP Server to npm`. Triggers: `push` tags `mcp-server-v*`; `workflow_dispatch`; `pull_request` paths `packages/mcp-server/**` and `.github/workflows/publish-mcp-npm.yml`.
- Job `drm-copilot-extension-tests` (same as above). Job `publish` (name `Publish to npm`, `needs` the test job, `ubuntu-latest`, `contents: read`, `id-token: write`, no `timeout-minutes`). Steps:
  1. `Checkout repository`; 2. `Set up Node.js` (Node 24, `registry-url: "https://registry.npmjs.org"`); 3. `Upgrade npm for trusted publishing` (`npm install -g npm@11.18.0`); 4. `Install MCP server dependencies`; 5. `Copy resources (prepack)`; 6. `Build MCP server bundle`.
  7. `Verify tag version matches the mcp-server manifest` (`id: resolve-publish-version`, `shell: pwsh`, ref guard `startsWith(github.ref, 'refs/tags/mcp-server-v')`): compares `GITHUB_REF_NAME` minus the prefix with `packages/mcp-server/package.json` `.version`, `::error::` plus `exit 1` on mismatch, writes `publishVersion=<v>` to `GITHUB_OUTPUT`, ends with `exit 0`.
  8. `Publish to npm` (ref guard, `working-directory: packages/mcp-server`, `run: npm publish --provenance --access public`, default bash shell).
  9. `Verify the published version resolves on the registry` (ref guard, `shell: pwsh`): `$maxAttempts = 14`, `$initialIntervalSeconds = 10`, `$maxIntervalSeconds = 60`; each attempt runs `npm view $packageOperand version 2>$null | Select-Object -First 1`, then `$LASTEXITCODE = 0`; success when the output equals `$version`; wait `[Math]::Min($initialIntervalSeconds * $attempt, $maxIntervalSeconds)` behind `if ($attempt -lt $maxAttempts)`; 13 waits total 630 seconds; on exhaustion one `::error::` line (text includes "not yet resolvable", "publish step succeeded", "Check the registry", "re-publishing an existing version fails") and `exit 1`; ends with `exit 0`.
- `$LASTEXITCODE` handling today: step 9 resets it after every `npm view`; step 7 runs no failing native command and exits explicitly. Step 8 has no `npm view`.
- The poll compares exact output equality. With an exact-version operand, `npm view <pkg>@<ver> version` returns either that version or nothing, so "a resolved version different from the tag version" (AC6) can arise only from a non-empty, unequal output. Whether npm 11 returns exit 0 with empty output or a non-zero E404 for an absent version of an existing package was NOT verified; both the inline poll and the proposed gate must treat both forms as "not listed" (exit code ignored, output compared).

### 1.4 `scripts/dev-tools/Invoke-ReleaseTagPush.ps1` (278 lines)

- Script `param` `-ConfirmToken` (mandatory). Dot-sources `Invoke-ReleaseVerification.ps1` (which dot-sources `Invoke-ReleaseVerificationHelpers.ps1`). Entry point guarded by `$MyInvocation.InvocationName -ne '.'`, repo root = two levels above `$PSScriptRoot`.
- Functions: `Write-StderrLine`, `Invoke-GitExe` (seam; returns `@{ Output; ExitCode }`), `Get-NpmVersion` (manifest JSON read), `Get-ExtensionTagName` (`v<ver>`), `Get-McpServerTagName` (`mcp-server-v<ver>`), `Invoke-ReleaseTagPushGuarded -ConfirmToken -RepoRoot`.
- `Invoke-ReleaseTagPushGuarded` flow: token check (`-cne 'yes'` -> stderr, return 2); manifest existence (return 1); `git pull origin main` (return 1 on failure); read both versions; derive tags; pre-push check `Test-NpmVersionResolved -Version $mcpVersion` -> `VERSION_CONSUMED_ELSEWHERE:` message, return 1, nothing created; then a `foreach` over two entries (mcp first, extension second): `git tag -a <tag> -m <msg>`, `git push origin <tag>`, `Invoke-TagPublishVerification` (mcp: workflow `publish-mcp-npm.yml`, job and step `Publish to npm`, registry check on; extension: `publish-extension.yml`, job and step `Publish to Marketplace`, `-SkipRegistryResolutionCheck`), return 1 unless state `RESOLVED`; for the mcp entry also read root `.codex/config.toml`, `Get-CodexPinnedMcpVersion`, and require `Test-NpmVersionResolved` on the pinned value. Returns 0.
- No resume path exists: a re-run after the mcp tag was pushed and published aborts at `VERSION_CONSUMED_ELSEWHERE`, and `git tag -a` would also fail because the local tag exists.

### 1.5 `scripts/dev-tools/Invoke-ReleaseVerification.ps1` (421 lines) and `Invoke-ReleaseVerificationHelpers.ps1` (156 lines)

- `Invoke-ReleaseVerification.ps1`: script `param` block (TagName, WorkflowFileName, JobName, StepName, Version, PackageName, six per-check budget parameters, `-SkipRegistryResolutionCheck`); dot-sources the helpers; functions `Invoke-GhExe`, `Invoke-NpmExe`, `Invoke-Sleep` (seams), `Test-NpmVersionResolved` (exact-version operand; true only for exit 0 AND trimmed output equal), `Wait-ForWorkflowRun` (`gh run list --workflow=<file> --limit 20 --json databaseId,headBranch,status,conclusion`, matches `headBranch -eq <tag>`, default 10 s x 18, sleeps only between attempts, returns `databaseId` string or `NO_RUN`), `Resolve-PublishStepConclusion`, `Test-PublishStepConclusion` (10 s x 18 defaults at function level; 20 s x 60 from the composer), `Invoke-TagPublishVerification` (composer, check (c) 15 s x 40); standalone entry point printing `State:`/`Instruction:` and exiting with the result code.
- Helpers: `ConvertFrom-JsonSafely`, `Get-RecoveryInstruction` (state-to-text table including `VERSION_CONSUMED_ELSEWHERE`, `NO_RUN`, `RUN_FAILED`, `RUN_INCOMPLETE`, `STEP_SKIPPED`, `STEP_MISSING`, `UNRESOLVED`), `ConvertTo-VerificationResult`, `Get-CodexPinnedMcpVersion`. No entry point.
- After the change, `Invoke-ReleaseTagPush.ps1` still needs only: `Invoke-NpmExe`, `Test-NpmVersionResolved` (pre-check), `Invoke-GhExe`, `Invoke-Sleep`, `Wait-ForWorkflowRun` (run-existence confirmation), and `ConvertFrom-JsonSafely`. No longer used: `Resolve-PublishStepConclusion`, `Test-PublishStepConclusion`, `Invoke-TagPublishVerification`, `Get-RecoveryInstruction`, `ConvertTo-VerificationResult`, `Get-CodexPinnedMcpVersion`, the script `param` block, and the standalone entry point. No README, `PUBLISHING.md`, `docs/`, `.vscode/tasks.json`, workflow, or skill references `Invoke-ReleaseVerification.ps1` as an operator tool (searched the whole worktree excluding `.dev/`; only scripts, tests, and two historical blast-radius fixtures under `tests/fixtures/blast_radius/historical-runs/` mention it, and those fixtures are data, not consumers).
- `scripts/dev-tools/Invoke-ReleaseReconciliation.ps1` (Layer C, used by `.github/workflows/verify-published-releases.yml`) does not dot-source either file and is unaffected.

### 1.6 Other consumers

- `scripts/dev-tools/Invoke-FullReleaseFlow.ps1` (`Invoke-FullReleaseFlowGuarded`) runs `Invoke-ReleaseTagPush.ps1 -ConfirmToken <token>` as a child process through `Invoke-ChildPowerShellScript` and reads only its exit code. Its `.DESCRIPTION` step 5 names the script; no text there describes the npm wait. Unaffected if the file name, parameter, and exit-code contract (0 success, 1 failure, 2 unconfirmed) stay.
- `scripts/dev-tools/Invoke-FullRelease.ps1`: `.DESCRIPTION` names the post-merge tag-push task; `Set-CodexMcpVersionPin` writes the pin. Unaffected.
- `scripts/powershell/Publish-DrmCopilotExtension.ps1`: comments and `Write-Information` text name `publish-extension.yml`; unaffected.
- `.vscode/tasks.json`: inputs `ReleaseTagPushConfirm` ("Confirm pushing the v* and mcp-server-v* release tags ... This triggers the CI publish workflows."), `AutomatedFullReleaseFlowConfirm`; task `Release: Push Release Tags (post-merge)` (`detail`: "Post-merge: pushes the v<version> and mcp-server-v<version> release tags ... Performs no version bump and no upload."), task `Release: Automate Full Release Flow`. The texts remain accurate after the change; an optional `detail` addition ("does not wait for npm; publish-extension.yml waits for the pinned MCP version") is the only candidate edit. `tests/scripts/workflows/VsCodeQualityTasks.Tests.ps1` reads `tasks.json`; it does not assert the release task texts (no `Release` match in that file).
- `README.md` `## CI and release workflows`: bullets for `publish-mcp-npm.yml` and `publish-extension.yml`, subsections `### npm publish release procedure` and `### VS Code extension release procedure`. Neither describes the tag-push script, the ordering, the gate, or recovery.
- `extensions/drm-copilot/PUBLISHING.md` `## CI/CD`: describes `publish-extension.yml` (trigger `v*`, test matrix, compile, package, `vsce publish --oidc`, Trusted Publishing). No gate or recovery text. The file contains an existing publisher login example; new text must not add personal data.
- `.github/workflows/README.md`: no section on the two publish workflows; its harness-workflow paragraph notes that destinations call reusable harness workflows at the release tag `v<payload_version>`. Pushing `v<ver>` earlier (before npm lists the MCP version) makes those reusable workflows available earlier; no behavior depends on the old delay.
- `config/poshqc-shard-weights.json` lists per-file weights for `Invoke-ReleaseTagPush.Tests.ps1`, `Invoke-ReleaseTagPushCallSiteBudgets.Tests.ps1`, `Invoke-ReleaseVerification.Tests.ps1`, `Invoke-ReleaseVerificationHelpers.Tests.ps1`. `Get-PoshQCShardTestFileWeight` (`scripts/powershell/PoshQC/PoshQC.Shard.psm1`) uses listed values as a lookup and the median for unlisted files; a stale key for a deleted test file is not consumed by the shard-completeness check (that check compares the enumerated test files with the shard selections). Removing the keys of deleted test files is hygiene, not a correctness requirement.

## 2. Existing Tests That Assert This Behavior

| Test file | What it asserts | Impact of the change |
|---|---|---|
| `tests/scripts/workflows/PublishExtensionWorkflow.Tests.ps1` | Partitions `jobs:` into job blocks and the `publish` job into step blocks by name (`'^\s{6}-\s+name:'`). Asserts `contents: read`, `id-token: write`, no top-level `permissions`, `Publish to Marketplace` runs `npx --yes @vscode/vsce@<spec> publish --oidc`, `Set up Node.js` Node >= 22, vsce caret pin >= 4.1.1, package and publish pins equal, no `--pat`/`VSCE_PAT`, publish step tag guard `if: startsWith(github.ref, 'refs/tags/v')` (exact line regex), no job `environment:`. | Unchanged if the publish step and the `Set up Node.js` step stay. New Its added for AC1-AC4 (file at 149 lines). The job partition reads only `publish`; a new step named differently is ignored by existing Its. |
| `tests/scripts/workflows/PublishMcpNpmWorkflow.Tests.ps1` | Trigger block; no `github.event_name` guards; ref guard present; equality step before publish, one `exit 1` in its brace block with `::error::`; poll step = FIRST step whose text matches `npm view`; poll after publish, exact operand, `maxAttempts`, exactly one `exit 1` inside `if (-not $resolved) {` with `::error::`; poll ref-guarded; every `shell: pwsh` step resets `$LASTEXITCODE` or has both `exit 0` and `exit 1`; backoff constants 14/10/60 and cumulative sleep >= 600; exactly one sleep statement behind `$attempt -lt $maxAttempts`; exactly one `::error::` line with the four phrases; poll has one inline `if:` without `always()`/`failure()`/`cancelled()`; publish step has no `continue-on-error`. | Breaks in three ways: (a) a new pre-publish `npm view` step becomes `$script:pollStep` (selector must change to select by step name); (b) "fails the job on budget expiry" and the `::error::` timeout-message It contradict AC6 and must be rewritten (warning plus `exit 0` on timeout; `::error::` plus `exit 1` on mismatch); (c) the rationale comment of "runs the registry poll step only after a successful publish step" no longer holds when the publish step can be skipped; the assertions themselves still hold. File at 270 lines. |
| `tests/scripts/dev_tools/test_workflow_npm_token_guard.py` with `npm_token_guard_test_support.py` | Every `*.yml`/`*.yaml` under `.github/` contains no `secrets.NPM_TOKEN`/`vars.NPM_TOKEN`, no `NODE_AUTH_TOKEN` (any case, any position including comments), no `_authToken`, and no `NPM_TOKEN` assignment; `publish-mcp-npm.yml` is enumerated. | New YAML text and comments must not contain those tokens. No edit needed. |
| `tests/scripts/dev-tools/Invoke-ReleaseTagPush.Tests.ps1` (497 lines) | Dot-sources the script. `BeforeEach` mocks `Test-NpmVersionResolved`, `Invoke-TagPublishVerification`, `Get-CodexPinnedMcpVersion`, and `Get-Content`. Contexts: confirmation guard (2 Its: exit 2, no git); confirmed run (push lines exactly `push origin mcp-server-v0.0.2` then `push origin v0.0.3`; verification calls with workflow names and skip flags); tag push ordering; inter-push verification gate (3 Its: no extension tag when mcp verification fails, non-zero when extension verification fails, Codex pin must resolve); pre-push `VERSION_CONSUMED_ELSEWHERE` (no tag, no push, zero `Invoke-TagPublishVerification` calls); missing manifests; tag-name derivation; git seam failures (pull, tag, push); `Get-NpmVersion`; `Write-StderrLine`; entry point exit 2. | `Mock -CommandName` on a removed function fails the whole file, so `BeforeEach` must drop the `Invoke-TagPublishVerification`, `Get-CodexPinnedMcpVersion`, and `Get-Content` mocks and mock `Wait-ForWorkflowRun` instead. Delete the "inter-push verification gate" context and the second "confirmed run" It; replace with run-existence assertions. Keep the guard, ordering, pre-check (replace its last assertion), manifest, derivation, git-seam, reader, writer, and entry-point Its. Git mocks returning empty output with exit 0 make `ls-remote` report no remote tags, which keeps them on the fresh path. Resume-path Its go in a new file because this one is at the 500-line guidance tier. |
| `tests/scripts/dev-tools/Invoke-ReleaseTagPushCallSiteBudgets.Tests.ps1` (79 lines) | Three Its asserting the check (a)/(b)/(c) budgets reach `Wait-ForWorkflowRun` (10 x 18), `Test-PublishStepConclusion` (20 x 60), and the npm poll (41 npm calls, 39 sleeps of 15 s) through `Invoke-ReleaseTagPushGuarded`. | Checks (b) and (c) disappear. Rewrite to assert that each pushed tag reaches `Wait-ForWorkflowRun` with the run-existence budget, that `Invoke-NpmExe` runs exactly once (the pre-check), and that no npm poll or publish-step poll runs after the pushes. |
| `tests/scripts/dev-tools/Invoke-ReleaseVerification.Tests.ps1` (364 lines) | Contexts: module surface and seams; registry resolution check (exact operand, bare-package trap); verification state machine (RESOLVED, NO_RUN, RUN_FAILED, STEP_SKIPPED, STEP_MISSING, UNRESOLVED, skip-registry, budget distinctions); publish-step classification; bounded polling budgets for checks (a), (b), (c); Codex pin registry guard; per-check polling budgets. | Keep: seams, registry resolution check, check (a) budget Its (update if `Wait-ForWorkflowRun` returns a URL). Delete: state machine, classification, check (b)/(c) budget Its, Codex pin guard, per-check budgets. |
| `tests/scripts/dev-tools/Invoke-ReleaseVerificationHelpers.Tests.ps1` | `ConvertFrom-JsonSafely` (2 Its), `Get-RecoveryInstruction` (3), `ConvertTo-VerificationResult` (2), `Get-CodexPinnedMcpVersion` (3). | Delete the file together with the helpers file; move the two `ConvertFrom-JsonSafely` Its into `Invoke-ReleaseVerification.Tests.ps1`. |
| `tests/scripts/dev-tools/Invoke-FullReleaseFlow.Tests.ps1`, `Invoke-FullReleaseFlow.AdditionalFailurePaths.Tests.ps1` | Child scripts are `Invoke-FullRelease.ps1` then `Invoke-ReleaseTagPush.ps1` (by leaf name); a tag-push exit of 9 maps to 1; no tag push after a failure. | Unaffected (name and exit contract preserved). |
| `tests/scripts/dev_tools/test_ci_gate_all_checks_contracts.py` | Text of `Invoke-FullReleaseFlow.ps1` (no `--required`). | Unaffected. |
| `tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1` | No two sibling `It` names under one `Describe`/`Context` differ only by case, across `tests/**/*.Tests.ps1`. | New Its must keep sibling names case-distinct. |

## 3. Harness Source, Generated, Bundle, and Parity Status

- `config/harness-parity-matrix.json` has no entry matching `.github/workflows`, `scripts/dev-tools`, or `.vscode`.
- No bundle copy exists under `extensions/drm-copilot/resources/` for `publish-extension.yml`, `publish-mcp-npm.yml`, or any `Invoke-Release*.ps1` (the only bundled YAML files are the `ci-workflows/caller` templates and docs templates). `extensions/drm-copilot/package.json` names neither workflow.
- `README.md`, `extensions/drm-copilot/PUBLISHING.md`, and `.vscode/tasks.json` are hand-authored. The bundled `config.toml` is read, not edited.
- `.claude/skills/execution-environment/SKILL.md` and its three copies state no fact about these workflows or scripts (they describe `ci.yml` and the release allowance legs only), so no brief-update task is required.
- Conclusion: the harness generator does not need to run, and no mirror or pack-manifest contract test is affected.

## 4. Test Patterns, Temp-File Avoidance, and actionlint

- Workflow tests live under `tests/scripts/workflows/` (the PoshQC scan folders are `scripts`, `tests/powershell`, `tests/scripts` per `config/poshqc-scan.json`). They read the workflow file with `Get-Content -LiteralPath` relative to `$PSScriptRoot`, partition lines with regular expressions (jobs at two spaces, steps at six spaces plus `- name:`), and assert with `Should -Match`. No YAML module, process, network call, or temporary file is used. `Get-BraceBlockText` in `PublishMcpNpmWorkflow.Tests.ps1` isolates an `if (...) {` block for exit-code assertions.
- Extracted workflow scripts live under `scripts/ci/` with tests under `tests/scripts/ci/` (for example `Invoke-NpmAuditGate.ps1` with `Invoke-NpmAuditGate.Tests.ps1` and a structural test `tests/scripts/workflows/NpmAuditGateWorkflow.Tests.ps1` that pins the `run:` line). The pattern: small seam functions for every boundary (process, file read, environment, output writer), a pure decision function, injectable scriptblock parameters, an entry block guarded by `$MyInvocation.InvocationName -ne '.'` that ends with explicit `exit 0` or `exit 1`. Workflows call them with `shell: pwsh` and `run: ${{ github.workspace }}/scripts/ci/<file>.ps1 ...` or `./scripts/ci/<file>.ps1`.
- Release scripts follow the same seam pattern (`Invoke-GitExe`, `Invoke-GhExe`, `Invoke-NpmExe`, `Invoke-Sleep`), and tests dot-source the script and `Mock` the seams. File content is supplied in memory (a `Get-Content` mock or a content parameter such as `-ConfigContent`).
- The test-purity hook (`.claude/hooks/check-powershell-test-purity.ps1`, Codex twin) rejects in a Pester file: `Mock git`/`Mock gh`/`Mock actionlint`, `New-TemporaryFile`, `GetTempFileName`, `GetTempPath`, `$env:TEMP`, `$env:TMP`, `Invoke-WebRequest`, `Invoke-RestMethod`, `System.Net.*`, `Start-Process`, and the literal `Start-Sleep`. `PublishMcpNpmWorkflow.Tests.ps1` assembles the sleep token as `'Start' + '-Sleep'` for text searches; new workflow tests that search for the sleep cmdlet must do the same.
- actionlint: not run in any workflow (no `actionlint` text under `.github/workflows/`). It is pinned at 1.7.12 in both devcontainer images (`scripts/host-tools.manifest.json`, `scripts/bash/container_versions.sh`) and wrapped by `scripts/dev-tools/run-actionlint.ps1` (finds it on PATH or downloads 1.7.7 for Windows into `tools/actionlint/bin`; passes all arguments through; exits with the actionlint code). AC10 actionlint evidence is therefore a local run, for example `pwsh -NoProfile -File scripts/dev-tools/run-actionlint.ps1 .github/workflows/publish-extension.yml .github/workflows/publish-mcp-npm.yml` launched through a `sh` file under `SCRATCH`, recorded under `evidence/qa-gates/`. actionlint runs shellcheck on `bash` `run:` blocks and does not lint `pwsh` blocks.

## 5. Candidate Approaches

### 5.1 Gate implementation in `publish-extension.yml`

- A. Inline `pwsh` step (same style as the npm verify poll). Advantages: one file, matches `publish-mcp-npm.yml`. Limitations: the pin-missing, pin-malformed, timeout, and match paths can be checked only by text; AC3 behavior cannot be executed in a test; the step becomes long.
- B. Extracted script `scripts/ci/Wait-PinnedMcpServerVersion.ps1` (name proposed) called from a tag-guarded `pwsh` step, with Pester unit tests for every path and a structural workflow test. Advantages: every AC3 path is executable under Pester with mocked seams and an injected clock-free sleep seam; matches the `scripts/ci/` convention; `scripts/` is in the PoshQC coverage roots, so coverage is measured. Limitations: one more production PowerShell file (batch budget, coverage floor); Pester runs on Windows shards while the step runs on `ubuntu-latest`.
- Recommendation: B. Rejected alternative: A, because AC3 and AC10 favor behavior that can be executed in tests, and the existing inline poll is the pattern that produced the untestable timeout defect this issue fixes.

### 5.2 Gate placement

- A separate job (`needs` before `publish`) was considered and rejected: it adds a job to partition in tests and gains nothing, because "Re-run failed jobs" of a single `publish` job re-runs checkout, build, package, gate, and publish at the same commit, which is safe (nothing was published).
- Recommended: one new step in the `publish` job immediately before `Publish to Marketplace`, so the publish runs as the next step after the gate succeeds. The pin is read from the checked-out bundled file at the tag commit, which is the file `vsce package` packed.

### 5.3 Idempotent publish in `publish-mcp-npm.yml`

- A. Put the `npm view` check inside the `Publish to npm` step. Rejected: the publish step would then also match the test's `npm view` selector, its `run:` would change (AC5 says "otherwise publishes exactly as before"), and it would need `shell: pwsh` plus exit-code handling.
- B. New tag-guarded `pwsh` step `Check whether the version is already published` (id `check-published`) between `Verify tag version matches the mcp-server manifest` and `Publish to npm`. It runs `npm view "@danmoisan/drm-copilot-mcp@$version" version 2>$null | Select-Object -First 1`, sets `$LASTEXITCODE = 0`, writes `alreadyPublished=true|false` to `GITHUB_OUTPUT`, emits `::notice::` naming the version when true, and ends with `exit 0`. `Publish to npm` gets `if: startsWith(github.ref, 'refs/tags/mcp-server-v') && steps.check-published.outputs.alreadyPublished != 'true'` and keeps its `run:` line unchanged. Recommended.

## 6. Recommended Design

### 6.1 `scripts/ci/Wait-PinnedMcpServerVersion.ps1` (new)

- Parameters: `-ConfigPath` (default `extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/config.toml`, relative to the working directory, which is the checkout root on the runner), `-PackageName` (default `@danmoisan/drm-copilot-mcp`), `-IntervalSeconds`, `-MaxAttempts`.
- Seams: `Get-PinnedMcpConfigText` (file read; returns `$null` when absent), `Invoke-PinnedMcpNpmView` (runs `npm view <pkg>@<ver> version` with stderr discarded, captures output, resets `$LASTEXITCODE`), `Invoke-PinnedMcpSleep` (wraps the sleep cmdlet), `Write-PinnedMcpLine` (output writer). Distinct names avoid collision with the release-script seams when both files are loaded in one Pester session.
- Pure functions: `Get-PinnedMcpServerVersion -ConfigText` returns an object `{ Version; Error }` with `Error` one of `PIN_CONFIG_MISSING`, `PIN_MISSING` (no `args` entry naming the package, or an unpinned entry), `PIN_AMBIGUOUS` (more than one entry), `PIN_MALFORMED` (value fails `^\d+\.\d+\.\d+(?:-[0-9A-Za-z.-]+)?(?:\+[0-9A-Za-z.-]+)?$`, for example `latest`). Use the `Set-CodexMcpVersionPin` line shape so the writer and the reader agree.
- Loop `Wait-PinnedMcpServerVersion`: attempt 1..MaxAttempts; output equal to the version -> print the attempt number and return success; non-empty output different from the version -> `::error::` (unexpected version) and fail without further polls; otherwise sleep IntervalSeconds only when `attempt -lt MaxAttempts`. Exhaustion -> one `::error::` line that names `@danmoisan/drm-copilot-mcp@<ver>`, the elapsed schedule, and the recovery: "The Marketplace publish did not run. When `npm view @danmoisan/drm-copilot-mcp@<ver> version` prints <ver>, re-run the failed job of this workflow run; the re-run is safe because nothing was published."
- Pin errors -> one `::error::` line naming the bundled path (repository-relative), the problem, and the recovery: "Nothing was published. Restore an exact pin with the release bump (`Set-CodexMcpVersionPin` in `scripts/dev-tools/Invoke-FullRelease.ps1`), merge it, and push a new release tag." This satisfies AC3 for missing and malformed pins.
- Entry block: guarded by `$MyInvocation.InvocationName -ne '.'`, ends with explicit `exit 0` or `exit 1` (`.claude/rules/ci-workflows.md`).
- Rejected addition: cross-checking the pin against `packages/mcp-server/package.json`. Not required by any AC; the bump script keeps them aligned.

### 6.2 `publish-extension.yml` edits

- Job `publish`: add `timeout-minutes: 330`.
- New step before `Publish to Marketplace`, named for example `Wait for the pinned MCP server version on npm`:
  - `if: startsWith(github.ref, 'refs/tags/v')` (same exact form as the publish step; AC4).
  - `shell: pwsh`, `timeout-minutes: 300`.
  - `run: pwsh -NoProfile -File ./scripts/ci/Wait-PinnedMcpServerVersion.ps1 -IntervalSeconds 60 -MaxAttempts 245`. Passing the schedule explicitly in the workflow lets the structural test compute it from the workflow text alone. Running the script in a child `pwsh -File` process isolates it from the `$ErrorActionPreference = 'stop'` prefix that GitHub adds to `pwsh` steps, and the wrapper's trailing `exit $LASTEXITCODE` then propagates the child's explicit exit code. The interaction of that prefix with native stderr redirection inside the script was not verified on the runner; the child-process form avoids depending on it.
- Schedule arithmetic: 245 attempts with 244 waits of 60 seconds = 244 minutes of waiting (>= 240, AC2), plus one `npm view` per attempt. Step timeout 300 > 244 plus call time; job timeout 330 > step timeout plus checkout, install, compile, package, and publish; both <= 360.
- Unchanged: `Publish to Marketplace` step text, permissions, triggers.

### 6.3 `publish-mcp-npm.yml` edits

- New step `Check whether the version is already published` (section 5.3 B) and the extended `if:` on `Publish to npm`.
- `Verify the published version resolves on the registry`: keep the 14/10/60 schedule, the exact operand, `$LASTEXITCODE = 0` after every `npm view`, the single sleep behind the final-attempt guard, and the inline `if:`. Change the outcome handling:
  - Output non-empty and not equal to the version -> one `::error::` line naming both values, `exit 1` (stop polling).
  - Exhaustion -> one `::warning::` line: the version is not yet listed after about 10 minutes, the publish step ran (or was skipped because the version already resolved), `publish-extension.yml` waits for this version before it publishes the extension, and a re-run is safe because the publish step now skips an existing version; then `exit 0`.
  - Ends with `exit 0`.
- The `::error::`/`::warning::` text must not contain `NPM_TOKEN`, `NODE_AUTH_TOKEN`, or `_authToken`.

### 6.4 `Invoke-ReleaseTagPush.ps1` flow

1. Token check (exit 2), manifest checks (exit 1), `git pull origin main` (exit 1), read versions, derive `mcpTag` and `extTag` (unchanged).
2. Read the remote state: `git ls-remote --tags origin refs/tags/<mcpTag> refs/tags/<extTag>` through `Invoke-GitExe`; parse `<sha>\trefs/tags/<name>` lines and prefer the peeled `<name>^{}` line (the script creates annotated tags, whose direct line is the tag object). Read `git rev-parse HEAD`.
3. Decide:
   - `extTag` on origin -> stderr `RELEASE_ALREADY_TAGGED: ...`, return 1 (nothing to do; fail closed).
   - `mcpTag` on origin at a commit other than HEAD -> stderr naming both commits and the manual recovery, return 1.
   - `mcpTag` on origin at HEAD, `extTag` absent -> resume path: skip the `VERSION_CONSUMED_ELSEWHERE` pre-check, create `extTag` (skip creation when a local `extTag` already points at HEAD, read through `git rev-parse -q --verify refs/tags/<extTag>^{commit}`), push it, confirm its run, return 0.
   - Neither on origin -> fresh path: `VERSION_CONSUMED_ELSEWHERE` pre-check (unchanged text), create and push `mcpTag`, then create and push `extTag` with no wait in between, then confirm both runs.
4. Run confirmation: `Wait-ForWorkflowRun -TagName <tag> -WorkflowFileName <file>` with its 10 s x 18 default; print each run URL; return 1 with a message naming the tag and workflow when `NO_RUN`. To print URLs, add `url` to the `--json` field list of `Wait-ForWorkflowRun` and return the run `url` (with `databaseId` as fallback when `url` is empty); its tests update the fixture accordingly.
- `ls-remote` without `--exit-code` exits 0 with empty output when no ref matches, so existing git mocks (empty output, exit 0) follow the fresh path.
- Expected size: about 278 lines today, plus about 60-90 lines for the remote-state parse and resume branch, minus the verification loop and Codex-pin block; stays under 500.

### 6.5 Verification library trim

- `Invoke-ReleaseVerification.ps1`: remove the script `param` block, the entry point, `Resolve-PublishStepConclusion`, `Test-PublishStepConclusion`, `Invoke-TagPublishVerification`, and the helpers dot-source; move `ConvertFrom-JsonSafely` into it; keep `Invoke-GhExe`, `Invoke-NpmExe`, `Invoke-Sleep`, `Test-NpmVersionResolved`, `Wait-ForWorkflowRun`. Update the `.SYNOPSIS`/`.DESCRIPTION` to a library description.
- Delete `Invoke-ReleaseVerificationHelpers.ps1` and its test file (with `git rm`, which the batch-budget hooks do not see).
- Remove the keys of deleted test files from `config/poshqc-shard-weights.json` (hygiene).

### 6.6 Documentation

- `README.md` `### npm publish release procedure` and `### VS Code extension release procedure`: tag push order without waiting, idempotent npm publish, warning-only npm propagation, the extension gate (reads the bundled Codex pin, waits up to about four hours), and the gate-timeout recovery (wait until `npm view @danmoisan/drm-copilot-mcp@<ver> version` prints the version, then re-run the failed job; the Marketplace publish never ran). Add the tag-push resume behavior.
- `extensions/drm-copilot/PUBLISHING.md` `## CI/CD`: the gate step, its timeouts, and the same recovery.
- `.vscode/tasks.json`: optional `detail` wording for `Release: Push Release Tags (post-merge)`.

### 6.7 Production file inventory (for topology and batch budget)

- Edited: `.github/workflows/publish-extension.yml`, `.github/workflows/publish-mcp-npm.yml`, `scripts/dev-tools/Invoke-ReleaseTagPush.ps1`, `scripts/dev-tools/Invoke-ReleaseVerification.ps1`, `README.md`, `extensions/drm-copilot/PUBLISHING.md`, `config/poshqc-shard-weights.json`; optional `.vscode/tasks.json`.
- Created: `scripts/ci/Wait-PinnedMcpServerVersion.ps1`.
- Deleted: `scripts/dev-tools/Invoke-ReleaseVerificationHelpers.ps1`.
- Distinct non-test PowerShell files written through Write/Edit: three (`Invoke-ReleaseTagPush.ps1`, `Invoke-ReleaseVerification.ps1`, `Wait-PinnedMcpServerVersion.ps1`), which is exactly the direct-mode cap. A fourth PowerShell production write (for example a split helper) is denied with `POWERSHELL_LARGE_PATH_REQUIRED` unless the item checkpoint selects the `large` route.

## 7. Behavior Semantics and Edge Cases

- Gate success: output equals the pinned version on any attempt; the publish step then runs.
- Gate failure modes, each `::error::` with recovery and exit 1: config file absent; no pinned entry; more than one entry; malformed value; unexpected non-empty version; schedule exhausted. A step or job timeout (backstop) fails without the script's message; the schedule is sized so the script ends first.
- PR runs: gate and publish skipped by the tag guard; build and package still run (unchanged).
- npm workflow: version already listed at tag time -> `::notice::`, publish skipped, poll resolves on attempt 1, job green. Listing slower than the 630-second schedule -> `::warning::`, job green. Unequal resolved value -> `::error::`, red.
- Tag push: fresh path pushes `mcp-server-v<ver>` then `v<ver>`; a failed second push leaves the resume path for the re-run; a re-run after npm published no longer hits `VERSION_CONSUMED_ELSEWHERE` because the resume branch is decided before the pre-check; a fresh release whose version already resolves still aborts (AC9).
- Both workflows now run concurrently on a release; the extension gate holds a runner until npm lists the version (accepted in the issue).

## 8. Testing Implications

- New `tests/scripts/ci/Wait-PinnedMcpServerVersion.Tests.ps1`: pin parsing (valid, prerelease, unpinned, absent entry, two entries, `latest`, empty or null text, missing file via the read seam returning `$null`); loop (match on attempt 1 with zero sleeps, match on attempt N with N-1 sleeps, exhaustion with MaxAttempts-1 sleeps and one `::error::` naming the version and "re-run", unexpected version stops early); operand is the exact-version form; entry exit codes through the guarded entry function. All seams mocked; config text in memory.
- `PublishExtensionWorkflow.Tests.ps1`: gate step exists and precedes `Publish to Marketplace`; same tag guard line; calls the script with the bundled path default or argument; computed `(MaxAttempts - 1) * IntervalSeconds >= 14400`; step `timeout-minutes` > schedule minutes and <= 360; job `timeout-minutes` >= step value and <= 360; publish step unchanged.
- `PublishMcpNpmWorkflow.Tests.ps1`: select steps by name; pre-check step ref-guarded, before publish, resets `$LASTEXITCODE`, emits `::notice::`, writes `alreadyPublished`; publish `if:` contains the ref guard and the output test; poll has exactly one `::warning::` line and its block ends in `exit 0`; mismatch block has `::error::` and `exit 1`; existing schedule, sleep, operand, and pwsh exit-code Its retained.
- Release script tests as listed in section 2, plus a new `tests/scripts/dev-tools/Invoke-ReleaseTagPush.Resume.Tests.ps1` (resume pushes only `v<ver>`, mismatched commit aborts, `v<ver>` already on origin aborts, peeled-line parsing, local tag reuse, run URL printed, `NO_RUN` returns 1).
- Runs: task checks through `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <selected files>`; Python token-guard test in the pytest selection. Full suites only at the Phase 0 baseline and final QA, in parallel through the launcher. The cadence tier file `evidence/baseline/test-cadence-tier.2026-12-04T12-05.md` records `pester` at effective cadence CURRENT.

## 9. Risks

- File size: `Invoke-ReleaseTagPush.Tests.ps1` (497 lines) is at the 500 guidance tier, so new resume Its belong in a new file. `Invoke-ReleaseVerification.ps1` shrinks from 421. `Invoke-ReleaseTagPush.ps1` (278) stays under 500 after the edit. No file in scope approaches 700 or 800, and none is in `config/file-size-baseline.json`.
- Batch budget: exactly three PowerShell production writes in direct mode (section 6.7); any split or extra helper requires the `large` route.
- CI-only behavior: the gate script runs on `ubuntu-latest` while its Pester tests run in the Windows shards. Use forward-slash repository-relative paths, `Join-Path`, exact file-name case, and no drive letters. Tag-only steps are proven by text and unit tests only; the first live execution is the next release (issue risk). PR runs of both workflows must be green (`modified-workflow-needs-green-run`); `publish-mcp-npm.yml` and `publish-extension.yml` both have `pull_request` triggers that include their own file. A PR that later changes only `scripts/ci/Wait-PinnedMcpServerVersion.ps1` does not trigger `publish-extension.yml`; that is acceptable because the step does not run on PRs.
- Unverified: npm 11 exit code for an absent version of an existing package; handled by comparing output only.
- `test-name-uniqueness` collisions for new Its; the npm token guard for new YAML text.

## Numeric Derivation Evidence

No numeric count, enumeration, or population is proposed for an approved `spec.md` acceptance criterion. The numeric values in this document (245 attempts, 60-second interval, 300 and 330 minutes) are proposed design parameters that satisfy the thresholds already stated in AC2; they are not counts of a family of repository members.

## Pre-Mortem

- **Review checklists**: a reviewer can flag the `pwsh` steps against `.claude/rules/ci-workflows.md` and the workflow changes against `modified-workflow-needs-green-run`. Mitigation: every new or changed `pwsh` step resets `$LASTEXITCODE` after `npm view` and ends with explicit `exit 0`/`exit 1`; the gate script's entry block exits explicitly; green PR runs of both workflows are recorded at the branch head.
- **Coverage**: `scripts/ci/Wait-PinnedMcpServerVersion.ps1` and the two edited `scripts/dev-tools` files are in the PoshQC coverage roots and need >= 85% line coverage. Mitigation: unit tests drive every branch through seams, and deleted functions take their uncovered lines with them; a test of the guarded entry function covers the exit mapping.
- **Mirror parity**: not applicable, because no touched file has a bundle copy, a pack-manifest entry, or a `config/harness-parity-matrix.json` entry, and the execution-environment brief states no fact about these workflows or scripts, so the generator does not run and no brief-update task is needed.
- **File size**: `Invoke-ReleaseTagPush.Tests.ps1` is at 497 lines. Mitigation: resume-path tests go in `Invoke-ReleaseTagPush.Resume.Tests.ps1`; no production file nears 500 after the trim.
- **Test isolation**: tests must not read the real `config.toml`, call npm, git, or gh, or sleep. Mitigation: config text in memory or through a mocked read seam; all executables behind mocked wrappers; the sleep cmdlet appears only in production seams, and test text searches assemble the token; no temporary files; parallel launcher runs only.
- **CI-only behavior**: the gate runs only on `ubuntu-latest` tag runs and is never exercised on a PR run. Mitigation: Linux-safe paths, child `pwsh -NoProfile -File` invocation with explicit exits, output comparison that ignores npm's exit code, and structural tests that pin the tag guard, the timeouts, and the schedule.
- **Evidence**: actionlint does not run in CI, so AC10 needs a local run. Mitigation: record the actionlint run on both workflows (through `scripts/dev-tools/run-actionlint.ps1` in a `sh` launcher under `SCRATCH`) under `evidence/qa-gates/` with clock-read timestamps, append-only; record the green PR runs of both publish workflows and `CI` as AC12 evidence.

## Automation Feasibility

The task has no human-interaction requirements; every step, including tests, actionlint, and the PR run, runs without operator input, and no release tag is pushed and nothing is published.
