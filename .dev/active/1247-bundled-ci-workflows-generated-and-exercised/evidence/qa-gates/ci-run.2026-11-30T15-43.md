# PR-Head CI Run Record (S9, PR #1264)

Timestamp: 2026-11-30T15-43
Command: gh run view 46448671168 --json status,conclusion,jobs ; gh run view 46448671168 --job <id> --log ; gh api repos/drmoisan/drm-copilot/actions/runs/46448671168/artifacts ; gh api repos/drmoisan/drm-copilot/actions/jobs/<id> (steps)
EXIT_CODE: 0
Output Summary: The `CI` run on the PR #1264 head completed with conclusion `success`. Every check on the head passed, except two matrix legs that each harness .NET call skips by design (each call runs only its own mode). This record supersedes `pending-ci.2026-11-30T12-46.md`, which is not edited.

## Run

- Pull request: https://github.com/drmoisan/drm-copilot/pull/1264
- Head: a4b4cf8cb32cd87a9021cccef812e91498e181ca (branch feature/runtime-tiered-test-cadence-1244, base main)
- Run: https://github.com/drmoisan/drm-copilot/actions/runs/46448671168 (workflow `CI`, event `pull_request`, status `completed`, conclusion `success`)
- Check summary at the end of the run: 44 passing checks, 2 skipped checks, 0 failing, 0 pending.

## Job Conclusions for the Pending Criteria

| Pending criterion | Job or check | Conclusion |
|---|---|---|
| Packaged VSIX check | `drm-copilot-extension-tests / drm-copilot Extension Tests (ubuntu-latest)` (job 141953179709), step `Verify packaged harness workflows` | success |
| Source-only harness edit passes with no bundle change | `CI Required Gate`; the PR diff from the merge base modifies the four `.github/workflows/harness-*.yml` sources and adds no file under `extensions/drm-copilot/resources/ci-workflows/workflows/` (the four former copies there are deleted, status `D`) | success |
| Harness self-test variants | `harness-self-test / dotnet-modern / .NET QC (modern)` (141953467614), `dotnet-legacy / .NET QC (legacy)` (141953467518), `python / Python QC` (141953467923), `typescript / TypeScript QC` (141953467647), `powershell-reference / PowerShell QC` (141953467621), `powershell-copy / PowerShell QC` (141953467659), `verify` (141955545784) | success, each |
| `dotnet-coverage` counters | `harness-self-test / verify` ran `./scripts/ci/Invoke-HarnessSelfTest.ps1 -Mode VerifyArtifacts` after downloading artifact `dotnet-coverage`; the variant table in `scripts/ci/HarnessSelfTest.psm1` sets `RequiresCounters` for `dotnet-modern` (entry `coverage.xml`), and the verify loop checks the `LINE` and `BRANCH` counters; the step exited 0 | success |
| D8: every stem selected | `harness-self-test / select` (141953179768) ran `Invoke-HarnessSelfTest.ps1 -Mode Select`; all six variant jobs ran (none was skipped at job level), and `verify` and `CI Required Gate` succeeded | success |
| setup-dotnet v6 (#1226 bump) | `harness-self-test / dotnet-modern / .NET QC (modern)`: the job log shows `actions/setup-dotnet@v6`, step `Set up .NET SDK` succeeded | success |
| setup-msbuild v3 (#1226 bump) | `harness-self-test / dotnet-legacy / .NET QC (legacy)`: the job log shows `microsoft/setup-msbuild@v3`, step `Set up msbuild` succeeded | success |
| `modified-workflow-needs-green-run` | the same green `CI` run on the head, which changes workflow files | success |
| #1244 AC-14 (BL-6) | `quality-checks7 / Code Quality & Tests (3.13)` (combine job); the run's artifact list includes `python-coverage` | success |

Skipped by design: `harness-self-test / dotnet-modern / .NET QC (legacy)` and `harness-self-test / dotnet-legacy / .NET QC (modern)`; each harness .NET call runs only the leg of its own mode.

## Artifacts of the Run

dotnet-coverage, dotnet-coverage-legacy, poshqc-linux-hook-test-results, poshqc-test-results, poshqc-test-results-shard-1 to shard-6, powershell-coverage, powershell-coverage-copy, python-coverage, python-coverage-self-test, python-coverage-shard-1, python-coverage-shard-2, shell-coverage, typescript-coverage.

## Other Criteria Checked From This Run

- #1244 AC-1: the PR #1264 body carries `- Closes #1244` and `- Closes #1095` (and `- Closes #1246`, `- Closes #1247`); `gh pr view 1264 --json closingIssuesReferences` lists all four.
- Definition of Done "Behavior matches acceptance criteria in all documented environments" (#1244, #1246): the jobs run on both documented runner environments (`ubuntu-latest` and `windows-latest`) and all succeeded.
- Definition of Done "Telemetry/logging added or updated (if applicable)" (#1244, #1246): not applicable. Neither member adds or changes a telemetry or logging surface; the condition of the item is therefore met.
