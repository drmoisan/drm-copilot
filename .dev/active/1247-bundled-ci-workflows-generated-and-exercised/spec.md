# bundled-ci-workflows-generated-and-exercised — Spec

- **Issue:** #1247
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2026-11-28
- **Status:** Approved for planning (revision 1.2: PowerShell fixture test location (D14), explicit exits in the changed harness PowerShell test steps (D15), and the harness contract criterion test reference corrected)
- **Version:** 1.2
- **Research:** `.dev/active/1247-bundled-ci-workflows-generated-and-exercised/research/research.2026-11-28T23-02.md`

## Overview

The four destination harness workflows of #1050 exist twice: as sources `.github/workflows/harness-dotnet.yml`, `.github/workflows/harness-powershell.yml`, `.github/workflows/harness-python.yml`, `.github/workflows/harness-typescript.yml`, and as committed bundle copies `extensions/drm-copilot/resources/ci-workflows/workflows/harness-dotnet.yml`, `extensions/drm-copilot/resources/ci-workflows/workflows/harness-powershell.yml`, `extensions/drm-copilot/resources/ci-workflows/workflows/harness-python.yml`, `extensions/drm-copilot/resources/ci-workflows/workflows/harness-typescript.yml`. `extensions/drm-copilot/test/lib/push-down/push-down-ci-contract.test.ts` requires byte identity. Dependabot edits only `.github/workflows/`, so every action bump in these files fails CI until the bundle copy is synced by hand (#1226 needed a manual sync commit).

Separately, each of the four harness workflows is `on: workflow_call` only, and no workflow in this repository calls any of them (research, `## Numeric Derivation Evidence`, N2). Action bumps such as `actions/setup-dotnet` v4 to v6 and `microsoft/setup-msbuild` v2 to v3 (#1226) are first executed in a destination repository after a release and push-down.

This feature removes the committed bundle copies and derives them at build and packaging time, and adds a gated self-test that calls every harness workflow against a minimal fixture in this repository's CI.

## Decisions

- **D1 — Single source by build-time derivation (research candidate (a)).** The four bundle copies `extensions/drm-copilot/resources/ci-workflows/workflows/harness-dotnet.yml`, `extensions/drm-copilot/resources/ci-workflows/workflows/harness-powershell.yml`, `extensions/drm-copilot/resources/ci-workflows/workflows/harness-python.yml`, `extensions/drm-copilot/resources/ci-workflows/workflows/harness-typescript.yml` are deleted from git, the folder `extensions/drm-copilot/resources/ci-workflows/workflows/` is gitignored, and the copies are derived from `.github/workflows/harness-dotnet.yml`, `.github/workflows/harness-powershell.yml`, `.github/workflows/harness-python.yml`, `.github/workflows/harness-typescript.yml` by the extension scripts `compile`, `build`, and a new `vscode:prepublish`, and by `packages/mcp-server/prepack.cjs` for the npm MCP package.
  - Rationale: it is the only candidate that leaves a Dependabot action bump green with no commit and no write token, because the source under `.github/workflows/` becomes the only committed copy and is the only place Dependabot edits.
  - Candidate (b) rejected (generator plus regenerate-and-commit job on Dependabot pull requests). Workflows triggered by Dependabot receive a read-only `GITHUB_TOKEN` and no Actions secrets (verified: GitHub Docs, Troubleshooting Dependabot on GitHub Actions), so committing requires `pull_request_target`. That trigger runs with a write-capable token and repository secrets in scope, and the regenerate job would have to check out the untrusted pull request head and execute repository code from it (`scripts/harness-generation/Invoke-HarnessGeneration.ps1`) while holding that token, which exposes the write token and every in-scope secret to head-branch code. In addition, a push made with `GITHUB_TOKEN` does not start a new workflow run (UNVERIFIED in a fetched page), so a stored personal access token or GitHub App credential would be needed to produce a CI run on the regenerated head, widening scope further; and Dependabot stops rebasing a pull request after a foreign commit (UNVERIFIED in a fetched page). The issue asks to avoid a write token on Dependabot branches.
  - Candidate (c) rejected (Dependabot on the bundle directory). The Dependabot options reference documents only `/.github/workflows` and the root `action.yml`/`action.yaml` as `github-actions` scan locations; the bundle path is neither. Two independently scanned manifests could also be bumped differently.
- **D2 — `Set-CiRequiredChecks.ps1` stays committed.** `extensions/drm-copilot/resources/ci-workflows/Set-CiRequiredChecks.ps1` remains a committed byte copy of `scripts/ci/Set-CiRequiredChecks.ps1` checked by the existing contract case. Rationale: it is not a workflow and Dependabot never edits it, so it does not cause the failure this item fixes; deriving it would change bundle-mirror conventions pinned by other contract suites. This is a scope decision, not a follow-up issue.
- **D3 — Fixture callers for every harness workflow.** A new reusable workflow `.github/workflows/_harness-self-test.yml` calls each of `.github/workflows/harness-dotnet.yml`, `.github/workflows/harness-powershell.yml`, `.github/workflows/harness-python.yml`, `.github/workflows/harness-typescript.yml` against a fixture. A new gated `ci.yml` job `harness-self-test` calls it, is listed in `ci-required-gate.needs`, and is added to the docs-only skippable set. Selection is diff-based per stem; a non-`pull_request` event, `select-all: true`, or a diff that cannot be computed selects all stems. The legacy .NET variant uses the same path-selected pull request trigger as the modern variant, plus a weekly scheduled run through the `schedule` trigger of `.github/workflows/_harness-self-test.yml` (D9).
  - Rationale: a caller inside `CI` gates merges through `CI Required Gate`; a separate path-filtered workflow cannot. Schedule-only legacy cadence would let an autonomously merged, broken `microsoft/setup-msbuild` bump reach a release before the weekly run; every-pull-request legacy runs add Windows jobs to every full run. Path selection runs the legacy job on pull requests that change `harness-dotnet.yml`, its fixture, or the self-test files (which grouped Dependabot `github-actions` pull requests usually do). The weekly run surfaces runner-image changes without a pull request.
- **D4 — Harness contract additions with destination-preserving defaults.** Add input `working_directory` (string, default `.`) to all four harness workflows; add input `artifact_name` to `.github/workflows/harness-dotnet.yml` (default `dotnet-coverage`) and `.github/workflows/harness-powershell.yml` (default `powershell-coverage`); fix the copy-mode coverage-source exclusion in `.github/workflows/harness-powershell.yml` to match against the path relative to the working directory instead of `FullName`.
  - Rationale: a caller cannot set `defaults.run.working-directory` for a reusable workflow, so a fixture in a subfolder requires the input. Artifact names must be unique per workflow run (verified: `actions/upload-artifact` README), and a reusable workflow shares its caller's run, so two calls of the same harness would collide. The `FullName` regex excludes every source under any `tests/` ancestor, which silently disables coverage for a fixture under `tests/fixtures/`. With the defaults, destination behavior is unchanged.
- **D5 — Fixtures are test infrastructure.** Fixtures live under `tests/fixtures/harness-ci/`. No coverage `exclude`, `omit`, or `coveragePathIgnorePatterns` entry is added anywhere, because none of the repository coverage roots (Jest `src/**`, pytest sources, PoshQC roots in its coverage configuration) includes `tests/`. The C# fixtures use MSTest (owner ruling 2026-11-07). The Python fixture holds one minimal `.py` test-data file, `tests/fixtures/harness-ci/python/tests/check_greeting.py`, because `.github/workflows/harness-python.yml` cannot run Black, Ruff, Pyright, and pytest without one. It is fixture data consumed by the harness under test, not a script, hook, or library, so the no-new-Python constraint is not breached.
- **D6 — VSIX contents verified in CI.** The `ubuntu-latest` leg of `.github/workflows/_drm-copilot-extension-tests.yml` packages the extension and compares each packaged harness workflow's bytes with its source through a function of the PowerShell module `scripts/ci/HarnessSelfTest.psm1` that takes a zip-entry reader seam. Rationale: whether `vsce` runs `vscode:prepublish` and how it treats gitignored files is UNVERIFIED from documentation; the CI check proves the packaged outcome directly on every full run, including every Dependabot pull request.
- **D7 — Execution-environment brief refreshed through its source.** Adding the `ci.yml` job changes facts in the execution-environment brief. The change is made in `.agents/skills/execution-environment/SKILL.md` and propagated by one run of `scripts/harness-generation/Invoke-HarnessGeneration.ps1`; the generated copies are never edited by hand.
- **D8 — Pre-merge legacy evidence is the PR-head `CI` run, not a schedule dispatch.** The pre-merge CI-observed condition for the self-test, including the legacy .NET variant, is the PR-head `CI` run, in which `harness-self-test` selects every stem because the self-test files change in this item. The `schedule` and `workflow_dispatch` triggers of `.github/workflows/_harness-self-test.yml` (rows W03 and W04 of `### Normative workflow contract tables`) are asserted by `tests/scripts/workflows/HarnessSelfTestWorkflow.Tests.ps1`.
  - Rationale: GitHub dispatches a `workflow_dispatch` workflow only when the workflow file exists on the default branch (GitHub Docs, Events that trigger workflows, `workflow_dispatch`). `_harness-self-test.yml` is new in this item, so it cannot be dispatched standalone before merge; a criterion requiring that dispatch on the branch head is unsatisfiable. The PR-head run executes the same `_harness-self-test.yml` jobs through `workflow_call` with every stem selected, and the first weekly scheduled run after merge exercises the schedule entry itself.
- **D9 — The weekly schedule and the standalone dispatch live on `_harness-self-test.yml`; no separate schedule workflow.** A non-`pull_request` event already selects every stem (`### Self-test` item 2), so a `schedule` or `workflow_dispatch` run of `_harness-self-test.yml` selects every stem without a wrapper passing `select-all: true`. The separate schedule workflow of the research recommendation (`### 4.3 Caller design`) is not created; this decision supersedes that item.
  - Rationale: one file fewer and one call level fewer; the selection rule is unchanged. `tests/scripts/workflows/CiWorkflow.Tests.ps1` case `reads no pull-request event field and declares no path filter anywhere in the ci.yml call graph` checks only event-field expressions and path filters in the files `ci.yml` calls, so added `schedule` and `workflow_dispatch` keys do not affect it. `.claude/rules/ci-workflows.md` is met by the explicit `exit` that ends every new or changed `pwsh` `run:` block (rows W08, W23, W26 to W28, and the two changed test steps of `harness-powershell.yml`, D15); its epic-trigger section applies only to the workflow named `CI`.
- **D10 — `select-all` is kept as a caller override; `ci.yml` passes none.** `_harness-self-test.yml` keeps the boolean `workflow_call` input `select-all` (default `false`). The `select` step reads it as `SELECT_ALL: ${{ inputs.select-all == true }}`, which evaluates to `false` on a `schedule` or `workflow_dispatch` run, where the `inputs` context holds no `select-all`. `ci.yml` job `harness-self-test` passes no `with:` value.
  - Rationale: the comparison form yields the literal `true` or `false` in every trigger, so the script never parses an empty value; the override remains available to a caller that needs every stem on a pull request.
- **D11 — `verify` reads job results from `toJSON(needs)` and downloads each artifact in its own step.** Each download step runs only when its job's result is `success` and carries `continue-on-error: true`, so a missing artifact is reported by the verifier (row O10) rather than by a failed download step. An unselected job whose result is not `skipped` is reported as a wiring defect (rows O06 to O08), although the job `if:` conditions make it unreachable.
  - Rationale: the verifier then decides every outcome from one input, and every outcome class in `### Normative workflow contract tables` has one expected result.
- **D12 — The VSIX is packaged with `npx --yes @vscode/vsce package`.** The extension has no `vsce` dependency; the packaging step runs `vsce` through `npx` in `extensions/drm-copilot`, writing `artifacts/vsix/ci-check.vsix` at the repository root (row W27).
- **D13 — The contract tables are normative and complete.** Each table in `### Normative workflow contract tables` drives one data-driven test whose rows are written literally in the test, and each test carries a completeness check in both directions over the scope the table states, with an in-memory negative case that proves the check can fail.
- **D14 — The PowerShell fixture test is `tests/fixtures/harness-ci/powershell/tests/scripts/HarnessFixture.Tests.ps1`.** The fixture is a destination-shaped repository root, and the test-file location rule of `.claude/rules/general-unit-test.md` (`## Test File Location`) is applied inside it: the test of `scripts/HarnessFixture.psm1` lives at `tests/scripts/HarnessFixture.Tests.ps1` under the fixture root, with the `*.Tests.ps1` name of `.claude/rules/powershell.md`.
  - Rationale: both modes of `.github/workflows/harness-powershell.yml` need that shape. Copy mode requires a top-level `tests` folder of the working directory and runs Pester over it; reference mode runs `Invoke-PoshQCTest`, which for a root without `config/poshqc-scan.json` uses the `Run.Path` defaults `scripts`, `tests/powershell`, and `tests/scripts` of `scripts/powershell/PoshQC/settings/pester.runsettings.psd1` and collects only `*.Tests.ps1`, so a test directly under `tests/` is not found and no report is written. A non-`*.Tests.ps1` name would hide the test from both modes.
  - Repository gates: the repository Pester gate and its shards collect only the scan folders `scripts`, `tests/powershell`, and `tests/scripts` of `config/poshqc-scan.json`, relative to the repository root, so the fixture test under `tests/fixtures/` is not collected; `Invoke-PoshQCLeakScan` scans the same `tests/` scan folders and does not read it; and the coverage roots of `config/poshqc-coverage.json` do not include `tests/`, so `scripts/HarnessFixture.psm1` of the fixture is not in the coverage population. No exclusion entry is added: the fixture module is test data consumed by the harness under test, not production code, so the rule that no production file is excluded from coverage is not engaged (D5). The fixture test runs locally through the launcher `pester` suite with `-TestPath`, and in CI through `harness-self-test / powershell-reference` and `harness-self-test / powershell-copy`.
- **D15 — The changed test steps of `harness-powershell.yml` end with `exit 0`.** The steps "Run PoshQC tests with coverage" and "Run Pester tests with coverage" change in this item, so each ends with the last run line `exit 0` (`.claude/rules/ci-workflows.md`, option 2). A failing run terminates the step earlier with a non-zero code: both runs use Pester `Run.Exit` (copy mode sets `$configuration.Run.Exit = $true`; reference mode loads the PoshQC default settings, which set `Run.Exit = $true`), so Pester exits with its failure count before the last line, and a throw stops the step under the `$ErrorActionPreference = 'stop'` that the runner's `pwsh` wrapper sets. The last line is therefore reached only on the success path and also clears any residual `$LASTEXITCODE` before the wrapper's `exit $LASTEXITCODE` check. Destination behavior is unchanged with the defaults.

- **D16 — Unique Python artifact name in the `CI` run (2026-11-29, autonomous mode, recommended option; record `.dev/active/1244-runtime-tiered-test-cadence/evidence/other/decisions.2026-11-29T17-25.md`, 1247-AD-1).** The combined item #1244 uploads an artifact named `python-coverage` from job `python-coverage-combine` in every full `CI` run, so the self-test's call of `harness-python.yml` in the same run cannot also upload `python-coverage`. `harness-python.yml` gains the input `artifact_name` (string, default `python-coverage`, row I14), used as its upload `name:`, as D4 does for the .NET and PowerShell harnesses; the self-test passes `artifact_name: python-coverage-self-test` (row W11), and `verify` downloads that artifact (row W19). Destination behavior is unchanged with the default.

## Behavior

### Derived bundle copies

1. `extensions/drm-copilot/src/lib/push-down/push-down-ci-workflows.ts` exports `ciWorkflowRepositorySource(stem)` (returns `.github/workflows/harness-<stem>.yml`) and `CI_DERIVED_BUNDLE_FILES` (one `{ bundlePath, sourcePath }` pair per entry of `CI_STEMS`). The module performs no I/O.
2. `extensions/drm-copilot/src/lib/push-down/push-down-ci-bundle-sync.ts` exports `syncCiDerivedBundleFiles` over injected byte-read, byte-write, and directory-ensure seams. It copies bytes, not text, so line endings and encoding are preserved. A missing source raises an error naming the missing source path.
3. `extensions/drm-copilot/src/tools/sync-ci-workflow-bundle.ts` binds the seams to `node:fs`. The `extensions/drm-copilot/package.json` script `sync:ci-workflows` bundles it with the existing `esbuild` dev dependency to `out/tools/sync-ci-workflow-bundle.js` and runs it with `node`. `compile` and `build` run `sync:ci-workflows` first; a new `vscode:prepublish` script runs it. `out/tools/**` is added to `extensions/drm-copilot/.vscodeignore`.
4. `packages/mcp-server/prepack.cjs` copies the four sources into `packages/mcp-server/resources/ci-workflows/workflows/` after its existing tree copy, exports the list it uses as `DERIVED_FILES`, and fails with an error naming a missing source. Its package script stays `node prepack.cjs`.
5. Extension tests read harness text through a new helper `extensions/drm-copilot/test/lib/push-down/ci-bundle-resource.test-helpers.ts` (`readCiBundleResource(resourcesRelativePath)`), which resolves a `CI_DERIVED_BUNDLE_FILES` bundle path to its source and every other path to `resources/`. No test copies or writes a file.

### Self-test

1. `.github/workflows/_harness-self-test.yml` has triggers `workflow_call` (input `select-all`, boolean, default `false`), `workflow_dispatch`, and a weekly `schedule` (rows W01 to W04).
2. Job `select` (`ubuntu-latest`, checkout with `fetch-depth: 0` and `persist-credentials: false`) runs `scripts/ci/Invoke-HarnessSelfTest.ps1 -Mode Select`, which writes one output per stem (`dotnet`, `powershell`, `python`, `typescript`), each exactly `true` or `false`. A stem is selected when any of the following holds: the event is not `pull_request`; `select-all` is true; the merge-base diff cannot be computed; the merge-base diff touches the stem's harness workflow, the stem's fixture folder(s), `.github/workflows/_harness-self-test.yml`, `scripts/ci/HarnessSelfTest.psm1`, or `scripts/ci/Invoke-HarnessSelfTest.ps1` (table S). The event name and the base SHA come from `GITHUB_EVENT_NAME` and the payload file named by `GITHUB_EVENT_PATH` (table C); in a run called through `workflow_call` they describe the caller's event.
3. One job per row of the normative self-test table calls the harness workflow with `uses: ./.github/workflows/<file>`, with `needs: select` and an `if:` on its stem output (rows W09 to W14).
4. Job `verify` (`if: ${{ always() }}`, `needs` `select` and the six table jobs) downloads each artifact whose job succeeded and runs `scripts/ci/Invoke-HarnessSelfTest.ps1 -Mode VerifyArtifacts` over `toJSON(needs)` (rows W15 to W23). Its result for each outcome class is table O.
5. `ci.yml` job `harness-self-test` (row W24) is added to `ci-required-gate.needs` (row W25) and to `$script:CiRequiredGateSkippableJobs` in `scripts/ci/CiRequiredGate.psm1`. The single required context `CI Required Gate` is unchanged.
6. A `schedule` or standalone `workflow_dispatch` run of `_harness-self-test.yml` selects every stem (D9). It is not a required check.
7. Every `pwsh` `run:` block of the new and changed workflow steps ends with an explicit `exit` (`.claude/rules/ci-workflows.md`): rows W08, W23, and W26 to W28, and the two changed test steps of `harness-powershell.yml` (D15). The harness workflows change no other `run:` block.

### Normative self-test table

Check-run names on GitHub begin with the `ci.yml` job id followed by the self-test job id (for example `harness-self-test / dotnet-modern`), followed by ` / ` and the harness job `name:`. "Selected cadence" means: on `pull_request` when the stem is selected by the diff; on every `push`, `merge_group`, and `workflow_dispatch` run of `CI` (all stems selected); and weekly through the `schedule` trigger of `.github/workflows/_harness-self-test.yml` (all stems selected). The contract output file path is relative to `working_directory`; the artifact entry is the file name inside the downloaded artifact that `verify` checks.

| Workflow file | Called by CI (job name) | Fixture folder | Variant / mode (inputs) | Cadence | Artifact name | Contract output file | Artifact entry checked by `verify` |
|---|---|---|---|---|---|---|---|
| `.github/workflows/harness-dotnet.yml` | `harness-self-test / dotnet-modern` | `tests/fixtures/harness-ci/dotnet-modern` | `variant: modern`, `working_directory: tests/fixtures/harness-ci/dotnet-modern`, `artifact_name: dotnet-coverage` | Selected cadence (stem `dotnet`) | `dotnet-coverage` | `artifacts/csharp/coverage.xml` | `coverage.xml` with `LINE` and `BRANCH` counters |
| `.github/workflows/harness-dotnet.yml` | `harness-self-test / dotnet-legacy` | `tests/fixtures/harness-ci/dotnet-legacy` | `variant: legacy`, `working_directory: tests/fixtures/harness-ci/dotnet-legacy`, `artifact_name: dotnet-coverage-legacy` | Selected cadence (stem `dotnet`), identical to modern, plus the weekly schedule | `dotnet-coverage-legacy` | `artifacts/csharp/coverage.xml` | `coverage.xml` with `LINE` and `BRANCH` counters |
| `.github/workflows/harness-python.yml` | `harness-self-test / python` | `tests/fixtures/harness-ci/python` | input defaults for `python_version`, `line_threshold`, `branch_threshold`; `working_directory: tests/fixtures/harness-ci/python`, `artifact_name: python-coverage-self-test` (D16) | Selected cadence (stem `python`) | `python-coverage-self-test` | `artifacts/python/coverage.json` | `coverage.json` |
| `.github/workflows/harness-typescript.yml` | `harness-self-test / typescript` | `tests/fixtures/harness-ci/typescript` | `working_directory: tests/fixtures/harness-ci/typescript` | Selected cadence (stem `typescript`) | `typescript-coverage` | `coverage/lcov.info` | `lcov.info` |
| `.github/workflows/harness-powershell.yml` | `harness-self-test / powershell-reference` | `tests/fixtures/harness-ci/powershell` | `poshqc: true`, `harness_repository: ${{ github.repository }}`, `harness_ref: ${{ github.sha }}`, `working_directory: tests/fixtures/harness-ci/powershell`, `artifact_name: powershell-coverage` | Selected cadence (stem `powershell`) | `powershell-coverage` | `artifacts/pester/powershell-coverage.xml` | `powershell-coverage.xml` |
| `.github/workflows/harness-powershell.yml` | `harness-self-test / powershell-copy` | `tests/fixtures/harness-ci/powershell` | `poshqc: false`, `working_directory: tests/fixtures/harness-ci/powershell`, `artifact_name: powershell-coverage-copy` | Selected cadence (stem `powershell`) | `powershell-coverage-copy` | `artifacts/pester/powershell-coverage.xml` | `powershell-coverage.xml` |

The table is the single data source for `Get-HarnessSelfTestMatrix` and the expected-artifact list of `-Mode VerifyArtifacts`; rows W09 to W14 and W17 to W22 below restate its values per workflow field.

### Normative workflow contract tables

These tables are normative (D13). Each table drives one data-driven test whose rows are written literally in the test; each test asserts every row and carries a completeness check in both directions over the stated scope: an item in scope that is present in the file but absent from the table fails the test, and a row absent from the file fails it. Each test also runs its completeness check over an in-memory variant (one extra in-scope item, one row removed) and asserts that the check reports both. "None" in a cell means the key is absent.

**Table W — workflow fields.** Scope of completeness: in `.github/workflows/_harness-self-test.yml`, every trigger, `workflow_call` input, top-level `permissions` entry, job id, and each job's `needs`, `if`, `outputs`, `uses`, `with`, `permissions`, and `name` keys, and every step name of jobs `select` and `verify`; in `.github/workflows/ci.yml`, the keys of job `harness-self-test` and the `harness-self-test` entry of `ci-required-gate.needs`; in `.github/workflows/_drm-copilot-extension-tests.yml`, the steps after step "Run extension unit/integration tests". Test: `tests/scripts/workflows/HarnessSelfTestWorkflow.Tests.ps1`.

| ID | File / element | Required content |
|---|---|---|
| W01 | `_harness-self-test.yml` trigger `workflow_call` | inputs: `select-all` only |
| W02 | input `select-all` | `type: boolean`, `default: false`, `required: false` |
| W03 | trigger `workflow_dispatch` | no inputs |
| W04 | trigger `schedule` | exactly one entry, `cron: "17 5 * * 1"` (weekly, Monday 05:17 UTC) |
| W05 | top-level `permissions` | `contents: read` only; no other trigger than W01, W03, W04 |
| W06 | job `select` | needs none; if none; `runs-on: ubuntu-latest`; outputs `dotnet`, `powershell`, `python`, `typescript`, each `${{ steps.select.outputs.<stem> }}`; name, uses, with, permissions none |
| W07 | `select` step "Check out repository" | `uses: actions/checkout@v7`; with `fetch-depth: 0`, `persist-credentials: false` |
| W08 | `select` step "Select stems" | `id: select`; `shell: pwsh`; env `SELECT_ALL: ${{ inputs.select-all == true }}`; run calls `./scripts/ci/Invoke-HarnessSelfTest.ps1 -Mode Select -SelectAll:($env:SELECT_ALL -eq 'true')`; last run line `exit $LASTEXITCODE` |
| W09 | job `dotnet-modern` | `needs: select`; `if: ${{ needs.select.outputs.dotnet == 'true' }}`; `uses: ./.github/workflows/harness-dotnet.yml`; with `variant: modern`, `working_directory: tests/fixtures/harness-ci/dotnet-modern`, `artifact_name: dotnet-coverage`; name, outputs, permissions, secrets none |
| W10 | job `dotnet-legacy` | `needs: select`; `if: ${{ needs.select.outputs.dotnet == 'true' }}`; `uses: ./.github/workflows/harness-dotnet.yml`; with `variant: legacy`, `working_directory: tests/fixtures/harness-ci/dotnet-legacy`, `artifact_name: dotnet-coverage-legacy`; name, outputs, permissions, secrets none |
| W11 | job `python` | `needs: select`; `if: ${{ needs.select.outputs.python == 'true' }}`; `uses: ./.github/workflows/harness-python.yml`; with `working_directory: tests/fixtures/harness-ci/python`, `artifact_name: python-coverage-self-test` (D16); name, outputs, permissions, secrets none |
| W12 | job `typescript` | `needs: select`; `if: ${{ needs.select.outputs.typescript == 'true' }}`; `uses: ./.github/workflows/harness-typescript.yml`; with `working_directory: tests/fixtures/harness-ci/typescript` only; name, outputs, permissions, secrets none |
| W13 | job `powershell-reference` | `needs: select`; `if: ${{ needs.select.outputs.powershell == 'true' }}`; `uses: ./.github/workflows/harness-powershell.yml`; with `poshqc: true`, `harness_repository: ${{ github.repository }}`, `harness_ref: ${{ github.sha }}`, `working_directory: tests/fixtures/harness-ci/powershell`, `artifact_name: powershell-coverage`; name, outputs, permissions, secrets none |
| W14 | job `powershell-copy` | `needs: select`; `if: ${{ needs.select.outputs.powershell == 'true' }}`; `uses: ./.github/workflows/harness-powershell.yml`; with `poshqc: false`, `working_directory: tests/fixtures/harness-ci/powershell`, `artifact_name: powershell-coverage-copy`; name, outputs, permissions, secrets none |
| W15 | job `verify` | `needs: [select, dotnet-modern, dotnet-legacy, python, typescript, powershell-reference, powershell-copy]`; `if: ${{ always() }}`; `runs-on: ubuntu-latest`; name, outputs, uses, with, permissions none |
| W16 | `verify` step "Check out repository" | `uses: actions/checkout@v7`; with `persist-credentials: false` |
| W17 | `verify` step "Download dotnet-coverage" | `uses: actions/download-artifact@v8`; `if: ${{ needs.dotnet-modern.result == 'success' }}`; `continue-on-error: true`; with `name: dotnet-coverage`, `path: artifacts/harness-self-test/dotnet-coverage` |
| W18 | `verify` step "Download dotnet-coverage-legacy" | as W17 with job `dotnet-legacy` and artifact `dotnet-coverage-legacy` |
| W19 | `verify` step "Download python-coverage-self-test" | as W17 with job `python` and artifact `python-coverage-self-test` (D16) |
| W20 | `verify` step "Download typescript-coverage" | as W17 with job `typescript` and artifact `typescript-coverage` |
| W21 | `verify` step "Download powershell-coverage" | as W17 with job `powershell-reference` and artifact `powershell-coverage` |
| W22 | `verify` step "Download powershell-coverage-copy" | as W17 with job `powershell-copy` and artifact `powershell-coverage-copy` |
| W23 | `verify` step "Verify self-test artifacts" | `shell: pwsh`; env `NEEDS_JSON: ${{ toJSON(needs) }}`; run calls `./scripts/ci/Invoke-HarnessSelfTest.ps1 -Mode VerifyArtifacts -NeedsJson $env:NEEDS_JSON -ArtifactRoot artifacts/harness-self-test`; last run line `exit $LASTEXITCODE` |
| W24 | `ci.yml` job `harness-self-test` | name none; `needs: changes`; `if: ${{ !cancelled() && needs.changes.outputs.code != 'false' }}`; `uses: ./.github/workflows/_harness-self-test.yml`; with none (D10); `permissions` exactly `contents: read`; outputs, secrets none |
| W25 | `ci.yml` job `ci-required-gate` | `needs` contains `harness-self-test` (the full set is pinned by `WG02-GATE-NEEDS-EVERY-OTHER-JOB`) |
| W26 | `_drm-copilot-extension-tests.yml` step "Compile extension for packaging" | `if: ${{ inputs.run-heavy && matrix.os == 'ubuntu-latest' }}`; `shell: pwsh`; run `npm --prefix extensions/drm-copilot run compile`; last run line `exit $LASTEXITCODE` |
| W27 | step "Package extension VSIX" | same `if:`; `shell: pwsh`; `working-directory: extensions/drm-copilot`; run creates `../../artifacts/vsix` and runs `npx --yes @vscode/vsce package --out ../../artifacts/vsix/ci-check.vsix`; last run line `exit $LASTEXITCODE` |
| W28 | step "Verify packaged harness workflows" | same `if:`; `shell: pwsh`; run calls `./scripts/ci/Invoke-HarnessSelfTest.ps1 -Mode VerifyPackage -VsixPath artifacts/vsix/ci-check.vsix`; last run line `exit $LASTEXITCODE` |
| W29 | `_drm-copilot-extension-tests.yml` step order | the steps after "Run extension unit/integration tests" are exactly W26, W27, W28, in that order |

No file in table W carries a `github.event`, `github.base_ref`, or `github.head_ref` expression or a `paths:` or `paths-ignore:` key in the rows above.

**Table I — harness workflow inputs.** Scope of completeness: every `workflow_call` input of the four harness workflows. Test: `extensions/drm-copilot/test/lib/push-down/push-down-ci-harness-inputs.test.ts`. A `working_directory` row also requires `defaults.run.working-directory: ${{ inputs.working_directory }}` on every job of the file and every upload `path:` value of the file to start with `${{ inputs.working_directory }}/`, and in `harness-typescript.yml` `cache-dependency-path: ${{ inputs.working_directory }}/package-lock.json`; an `artifact_name` row requires every upload step of the file to carry `name: ${{ inputs.artifact_name }}`.

| ID | File | Input | Type | Default |
|---|---|---|---|---|
| I01 | `harness-dotnet.yml` | `variant` | `string` | `modern` |
| I02 | `harness-dotnet.yml` | `working_directory` | `string` | `.` |
| I03 | `harness-dotnet.yml` | `artifact_name` | `string` | `dotnet-coverage` |
| I04 | `harness-powershell.yml` | `poshqc` | `boolean` | `true` |
| I05 | `harness-powershell.yml` | `harness_repository` | `string` | `""` |
| I06 | `harness-powershell.yml` | `harness_ref` | `string` | `""` |
| I07 | `harness-powershell.yml` | `working_directory` | `string` | `.` |
| I08 | `harness-powershell.yml` | `artifact_name` | `string` | `powershell-coverage` |
| I09 | `harness-python.yml` | `python_version` | `string` | `"3.13"` |
| I10 | `harness-python.yml` | `line_threshold` | `number` | `85` |
| I11 | `harness-python.yml` | `branch_threshold` | `number` | `75` |
| I12 | `harness-python.yml` | `working_directory` | `string` | `.` |
| I13 | `harness-typescript.yml` | `working_directory` | `string` | `.` |
| I14 | `harness-python.yml` | `artifact_name` | `string` | `python-coverage` (D16) |

**Table S — stem selection (`Get-HarnessSelfTestSelection`).** Scope of completeness: every event of `pull_request`, `push`, `merge_group`, `workflow_dispatch`, `schedule` with `select-all` false and true, and every path class. Test: `tests/scripts/ci/HarnessSelfTest.Tests.ps1`. "All" means all four stems; "none" means no stem.

| ID | Event | `select-all` | Changed paths | Selected stems |
|---|---|---|---|---|
| S01 | `pull_request` | false | `.github/workflows/harness-dotnet.yml` | `dotnet` |
| S02 | `pull_request` | false | a file under `tests/fixtures/harness-ci/dotnet-modern/` | `dotnet` |
| S03 | `pull_request` | false | a file under `tests/fixtures/harness-ci/dotnet-legacy/` | `dotnet` |
| S04 | `pull_request` | false | `.github/workflows/harness-powershell.yml` | `powershell` |
| S05 | `pull_request` | false | a file under `tests/fixtures/harness-ci/powershell/` | `powershell` |
| S06 | `pull_request` | false | `.github/workflows/harness-python.yml` | `python` |
| S07 | `pull_request` | false | a file under `tests/fixtures/harness-ci/python/` | `python` |
| S08 | `pull_request` | false | `.github/workflows/harness-typescript.yml` | `typescript` |
| S09 | `pull_request` | false | a file under `tests/fixtures/harness-ci/typescript/` | `typescript` |
| S10 | `pull_request` | false | `.github/workflows/_harness-self-test.yml` | all |
| S11 | `pull_request` | false | `scripts/ci/HarnessSelfTest.psm1` | all |
| S12 | `pull_request` | false | `scripts/ci/Invoke-HarnessSelfTest.ps1` | all |
| S13 | `pull_request` | false | `README.md` only (unrelated path) | none |
| S14 | `pull_request` | false | empty list | none |
| S15 | `pull_request` | true | `README.md` only | all |
| S16 | `pull_request` | false | `$null` (diff not computable) | all |
| S17 | `push` | false | `$null` | all |
| S18 | `push` | true | `$null` | all |
| S19 | `merge_group` | false | `$null` | all |
| S20 | `merge_group` | true | `$null` | all |
| S21 | `workflow_dispatch` | false | `$null` | all |
| S22 | `workflow_dispatch` | true | `$null` | all |
| S23 | `schedule` | false | `$null` | all |
| S24 | `schedule` | true | `$null` | all |

**Table C — event context (`Get-HarnessSelfTestEventContext`).** Scope of completeness: the five events of table S and every payload state. Test: `tests/scripts/ci/HarnessSelfTest.Tests.ps1`, with `Read-HarnessSelfTestEventPayload` mocked.

| ID | Event | Payload path and reader | Base SHA returned | Reader called |
|---|---|---|---|---|
| C01 | `pull_request` | payload holds `pull_request.base.sha` | that SHA | yes |
| C02 | `pull_request` | payload without `pull_request.base.sha` | `$null` | yes |
| C03 | `pull_request` | blank path | `$null` | no |
| C04 | `pull_request` | reader throws | `$null` | yes |
| C05 | `pull_request` | invalid JSON | `$null` | yes |
| C06 | `push`, `merge_group`, `workflow_dispatch`, `schedule` (one case each) | any | `$null` | no |

**Table O — verifier outcomes (`Test-HarnessSelfTestArtifact`, `-Mode VerifyArtifacts`).** Scope of completeness: every pair of stem state (selected, unselected) and job result (`success`, `failure`, `cancelled`, `skipped`) appears in O01 to O08. Test: `tests/scripts/ci/HarnessSelfTest.Tests.ps1`. A finding names the job id or artifact name; the mode exits 1 when any finding exists and 0 otherwise.

| ID | `select` result | Stem state | Job result | Artifact state | Verifier result |
|---|---|---|---|---|---|
| O01 | `success` | selected | `success` | entry present (for `dotnet-coverage` and `dotnet-coverage-legacy`, `coverage.xml` with `LINE` and `BRANCH` counters) | no finding |
| O02 | `success` | selected | `failure` | not read | finding |
| O03 | `success` | selected | `cancelled` | not read | finding |
| O04 | `success` | selected | `skipped` | not read | finding |
| O05 | `success` | unselected | `skipped` | not read | no finding |
| O06 | `success` | unselected | `success` | not read | finding (wiring defect) |
| O07 | `success` | unselected | `failure` | not read | finding (wiring defect) |
| O08 | `success` | unselected | `cancelled` | not read | finding (wiring defect) |
| O09 | `success` | selected | `success` | artifact folder absent | finding |
| O10 | `success` | selected | `success` | folder present, entry missing | finding |
| O11 | `success` | selected (`dotnet`) | `success` | `coverage.xml` without a `LINE` counter | finding |
| O12 | `success` | selected (`dotnet`) | `success` | `coverage.xml` without a `BRANCH` counter | finding |
| O13 | `failure`, `cancelled`, or `skipped` (one case each) | any | any | not read | one finding naming `select`; no per-job evaluation |
| O14 | `success` | stem output neither `true` nor `false` | any | not read | finding |
| O15 | `success` | selected | table job absent from the needs JSON | not read | finding |

**Table P — packaged workflow comparison (`Compare-HarnessPackagedWorkflow`, `-Mode VerifyPackage`).** Scope of completeness: each outcome class below. Test: `tests/scripts/ci/HarnessSelfTest.Tests.ps1`. Entries are under `extension/resources/ci-workflows/workflows/`.

| ID | VSIX state | Verifier result |
|---|---|---|
| P01 | the four entries equal their sources byte for byte | no finding |
| P02 | one entry differs | finding naming the entry |
| P03 | one entry missing | finding naming the entry |
| P04 | an extra entry under the folder | finding naming the entry |
| P05 | the zip-entry reader throws | finding naming the VSIX path |

**Table G — packaging-exclusion lines.** Scope of completeness: in `extensions/drm-copilot/.vscodeignore`, every line whose first path segment is `out`; in `.gitignore`, every line containing `resources/ci-workflows` or `harness-ci`. Each row's line appears exactly once. Test: `extensions/drm-copilot/test/package-sync-ci-workflows-script.test.ts`.

| ID | File | Added line |
|---|---|---|
| G01 | `extensions/drm-copilot/.vscodeignore` | `out/tools/**` |
| G02 | `.gitignore` | `/extensions/drm-copilot/resources/ci-workflows/workflows/` |
| G03 | `.gitignore` | `/tests/fixtures/harness-ci/**/bin/` |
| G04 | `.gitignore` | `/tests/fixtures/harness-ci/**/obj/` |
| G05 | `.gitignore` | `/tests/fixtures/harness-ci/**/artifacts/` |

**Table K — extension package scripts.** Scope of completeness: every script of `extensions/drm-copilot/package.json` whose value contains `sync:ci-workflows` or `sync-ci-workflow-bundle`. Test: `extensions/drm-copilot/test/package-sync-ci-workflows-script.test.ts`.

| ID | Script | Required value |
|---|---|---|
| K01 | `compile` | starts with `npm run sync:ci-workflows && ` |
| K02 | `build` | starts with `npm run sync:ci-workflows && ` |
| K03 | `vscode:prepublish` | equals `npm run sync:ci-workflows` |
| K04 | `sync:ci-workflows` | names `src/tools/sync-ci-workflow-bundle.ts`, `esbuild`, and `--outfile=out/tools/sync-ci-workflow-bundle.js`, and ends with `node out/tools/sync-ci-workflow-bundle.js` |

### Combination coverage

Each trigger, input, job-condition, and outcome combination maps to a row or is not applicable:

- `pull_request`, `push`, `merge_group`, and `workflow_dispatch` of `CI` reach `_harness-self-test.yml` through `workflow_call` with `select-all` false (W24, D10): selection S01 to S17, S19, S21; event context C01 to C06.
- A docs-only `pull_request` of `CI`: `harness-self-test` is skipped at job level (W24 `if:`) and accepted as skipped by `CI Required Gate` (`$script:CiRequiredGateSkippableJobs`); the verifier does not run, so no O row applies.
- Standalone `schedule` and `workflow_dispatch` of `_harness-self-test.yml` (W03, W04): `SELECT_ALL` evaluates to `false` (W08, D10), selection S21 and S23.
- `workflow_call` with `select-all` true: no caller in this repository passes it; S15, S18, S20, S22, S24.
- Stem selected or unselected, job `success`, `failure`, `skipped`, `cancelled`: O01 to O08; artifact states O09 to O12; `select` not successful O13; malformed output O14; absent job O15.
- A cancelled `CI` run: `harness-self-test` is not started after cancellation (W24 `!cancelled()`); a run cancelled while the self-test runs reaches `verify` under `always()` (W15) and is O03.
- `verify` itself failing or cancelled: not applicable to the verifier; the called workflow result is then not `success`, and `CI Required Gate` reports it red on a full run.
- Unselected job with a result other than `skipped`: unreachable under the W09 to W14 `if:` conditions, reported as a wiring defect (O06 to O08, D11).

### Fixtures

- `tests/fixtures/harness-ci/dotnet-modern/`: `HarnessFixture.sln`, `Directory.Build.props` (`Nullable` enable, `TreatWarningsAsErrors` true), `src/HarnessFixture/HarnessFixture.csproj` (`net10.0`), `src/HarnessFixture/Greeting.cs`, `tests/HarnessFixture.Tests/HarnessFixture.Tests.csproj` (MSTest and `coverlet.collector`, pinned), `tests/HarnessFixture.Tests/GreetingTests.cs` (`[TestClass]`, `[TestMethod]`, Arrange-Act-Assert).
- `tests/fixtures/harness-ci/dotnet-legacy/`: the same shape targeting `net48` with `Microsoft.NETFramework.ReferenceAssemblies`; the test assembly name ends in `Tests.dll`.
- `tests/fixtures/harness-ci/python/`: `pyproject.toml` (`package-mode = false`; pinned dev group of `black`, `ruff`, `pyright`, `pytest`, `pytest-cov`; `python_files = ["check_*.py"]`, `python_functions = ["check_*"]`), `poetry.lock`, and `tests/check_greeting.py` (standard library only; clean under the fixture and the root Black, Ruff, and strict Pyright configurations; meets the harness default coverage thresholds).
- `tests/fixtures/harness-ci/typescript/`: `package.json` (`private: true`, no dependencies, inline `node -e` scripts for `format`, `lint`, `typecheck`, and `test:unit:coverage`, the last writing `coverage/lcov.info`) and a dependency-free `package-lock.json`. The fixture holds no `.js`, `.cjs`, `.mjs`, or `.ts` file.
- `tests/fixtures/harness-ci/powershell/`: `scripts/HarnessFixture.psm1` and `tests/scripts/HarnessFixture.Tests.ps1` (imports in `BeforeAll`, removes the module in `AfterAll`; location per D14).
- `.gitignore` adds `/tests/fixtures/harness-ci/**/bin/`, `/tests/fixtures/harness-ci/**/obj/`, `/tests/fixtures/harness-ci/**/artifacts/`, and `/extensions/drm-copilot/resources/ci-workflows/workflows/`.

## Drift Cases (Adversarial)

| Case | Expected outcome | Test or CI job that fails on a defect |
|---|---|---|
| Source-only edit (Dependabot bump of `.github/workflows/harness-dotnet.yml`, `.github/workflows/harness-powershell.yml`, `.github/workflows/harness-python.yml`, or `.github/workflows/harness-typescript.yml`) | `CI` is green with no bundle change: Jest reads the source through `readCiBundleResource`; the VSIX check packages the derived copy and matches the new source; the affected stem is selected and its self-test jobs run the bumped action. | A failure of the bumped action fails `harness-self-test / <job>` per the table and therefore `CI Required Gate`. A test still reading a committed copy fails `drm-copilot-extension-tests` because the copy is absent. |
| Bundle-only edit (a file under `extensions/drm-copilot/resources/ci-workflows/workflows/` force-added with content differing from its source) | Detected on a fresh CI checkout. | Case "derived bundle files present on disk equal their sources and no other file is present" in `extensions/drm-copilot/test/lib/push-down/push-down-ci-bundle-sync.test.ts`, run by `drm-copilot-extension-tests`. |
| Both edited differently | Detected as for the bundle-only edit; the build overwrites the local copy, so the packaged VSIX still carries source bytes. | Same contract case in `push-down-ci-bundle-sync.test.ts`; the VSIX check step in `drm-copilot-extension-tests` confirms the packaged bytes. |
| Packaged VSIX contents | Each `extension/resources/ci-workflows/workflows/<file>` entry is byte-identical to the corresponding source. | Step "Verify packaged harness workflows" on the `ubuntu-latest` leg of `.github/workflows/_drm-copilot-extension-tests.yml` (job `drm-copilot-extension-tests`); comparison logic covered by `tests/scripts/ci/HarnessSelfTest.Tests.ps1` (equal, different, missing entry). |
| npm MCP package contents | `prepack.cjs` copies the four sources byte-for-byte; its list equals the TypeScript list. | List-parity case (`DERIVED_FILES` equals `CI_DERIVED_BUNDLE_FILES`) in `extensions/drm-copilot/test/packaging/mcp-server-prepack.test.ts`, run by `drm-copilot-extension-tests`. |
| Source deleted or renamed | Fail fast with an error naming the missing source: `sync:ci-workflows` (and therefore `compile`, `build`, `vscode:prepublish`) and `prepack` fail; `CI` cannot resolve `uses: ./.github/workflows/<file>`. | Missing-source case in `push-down-ci-bundle-sync.test.ts`; case "`CI_DERIVED_BUNDLE_FILES` maps exactly the harness stems to existing sources" in the same file; `drm-copilot-extension-tests` (compile step); `harness-self-test` (workflow resolution). |

## Inputs / Outputs

- New workflow inputs: `working_directory` (all four harness workflows, default `.`); `artifact_name` (`harness-dotnet.yml` default `dotnet-coverage`; `harness-powershell.yml` default `powershell-coverage`); `select-all` (`_harness-self-test.yml`, default `false`).
- New package scripts: `sync:ci-workflows`, `vscode:prepublish` in `extensions/drm-copilot/package.json`.
- Outputs: derived files under `extensions/drm-copilot/resources/ci-workflows/workflows/` (untracked) and `packages/mcp-server/resources/ci-workflows/workflows/` (untracked); self-test artifacts per the normative table; `artifacts/vsix/ci-check.vsix` on the CI runner.
- Backward compatibility: rendered destination callers pass none of the new inputs; defaults keep destination behavior unchanged. Reference-mode callers keep `uses: drmoisan/drm-copilot/.github/workflows/harness-<stem>.yml@v<version>`.

## Constraints & Risks

- No new Python scripts, hooks, or libraries. Scripts are PowerShell or bash; extension build code is TypeScript. The one Python fixture data file is covered by D5.
- Test runs are parallel only; no serial, single-process, shuffled, or reversed runs.
- The full test suite runs only at the Phase 0 baseline and in the final QA loop; task checks and phase gates run targeted selections.
- Evidence is append-only and written under `.dev/active/1247-bundled-ci-workflows-generated-and-exercised/evidence/<kind>/`; existing evidence is never edited, back-dated, or deleted.
- No absolute host paths in any committed file, evidence artifact, or test.
- Generated files change only through their sources and `scripts/harness-generation/Invoke-HarnessGeneration.ps1`.
- No production coverage exclusion is added; new TypeScript production files get entries in `extensions/drm-copilot/jest.push-down-coverage.json`; new PowerShell production files live under `scripts/ci/` and are measured by PoshQC.
- No test creates a temporary file; sync and comparison logic are tested through in-memory seams.
- Modified workflows require a green run on the branch head (`modified-workflow-needs-green-run`).
- Risks (CI-only, UNVERIFIED locally): `net48` build and vstest Cobertura output on `windows-latest`; `setup-node` `cache: npm` with a dependency-free lockfile; Poetry 2.5.1 with a `package-mode = false` fixture; `vsce` behavior with gitignored files. Each is exercised by the PR-head `CI` run, which selects every stem because the self-test files change in this item.

## Implementation Strategy

- Delete: the four committed bundle copies named in D1.
- Create: `extensions/drm-copilot/src/lib/push-down/push-down-ci-bundle-sync.ts`, `extensions/drm-copilot/src/tools/sync-ci-workflow-bundle.ts`, `extensions/drm-copilot/test/lib/push-down/ci-bundle-resource.test-helpers.ts`, `extensions/drm-copilot/test/lib/push-down/push-down-ci-bundle-sync.test.ts`, `extensions/drm-copilot/test/tools/sync-ci-workflow-bundle.test.ts`, `extensions/drm-copilot/test/package-sync-ci-workflows-script.test.ts`, `extensions/drm-copilot/test/lib/push-down/push-down-ci-harness-inputs.test.ts`, `.github/workflows/_harness-self-test.yml`, `scripts/ci/HarnessSelfTest.psm1`, `scripts/ci/Invoke-HarnessSelfTest.ps1`, `tests/scripts/ci/HarnessSelfTest.Tests.ps1`, `tests/scripts/ci/Invoke-HarnessSelfTest.Tests.ps1`, `tests/scripts/workflows/HarnessSelfTestWorkflow.Tests.ps1`, `tests/scripts/workflows/HarnessSelfTestWorkflow.Helpers.ps1`, and the fixture files listed under `### Fixtures`.
- Edit: the four harness workflows; `.github/workflows/ci.yml`; `.github/workflows/_drm-copilot-extension-tests.yml`; `.github/workflows/README.md`; `.gitignore`; `extensions/drm-copilot/package.json`; `extensions/drm-copilot/.vscodeignore`; `extensions/drm-copilot/jest.push-down-coverage.json`; `extensions/drm-copilot/src/lib/push-down/push-down-ci-workflows.ts`; `extensions/drm-copilot/test/lib/push-down/push-down-ci-contract.test.ts`; `extensions/drm-copilot/test/lib/push-down/push-down-harness.ci-workflows.test.ts`; `extensions/drm-copilot/test/lib/push-down/push-down-integration-needed.test.ts`; `extensions/drm-copilot/test/lib/push-down-integration/integration-test-helpers.ts`; `extensions/drm-copilot/test/lib/push-down-integration/integration-end-to-end.test.ts`; `extensions/drm-copilot/test/lib/push-down-integration/workflow-yaml-reader-templates.test.ts`; `extensions/drm-copilot/test/packaging/mcp-server-prepack.test.ts`; `extensions/drm-copilot/CHANGELOG.md`; `packages/mcp-server/prepack.cjs`; `scripts/ci/CiRequiredGate.psm1`; `tests/scripts/workflows/CiRequiredGateWorkflow.Tests.ps1`; `tests/scripts/ci/CiRequiredGate.Tests.ps1`; `tests/scripts/ci/Invoke-CiRequiredGate.Tests.ps1`; `tests/scripts/workflows/CiChangeScopeWorkflow.Tests.ps1`; `extensions/drm-copilot/test/lib/push-down/push-down-ci-contract.test-helpers.ts`; `.agents/skills/execution-environment/SKILL.md` (source), then the generator regenerates its copies; `tests/scripts/dev_tools/test_execution_environment_brief_contracts.py` and `tests/scripts/dev_tools/test_host_environment_contracts.py` only if pinned brief text changes.
- Dependency changes: none in the repository toolchains. Fixture-local pins (MSTest, `coverlet.collector`, `Microsoft.NETFramework.ReferenceAssemblies`, Poetry dev group) are fixture data.
- Rollout: lands in the next extension release; destinations receive the unchanged-by-default harness workflows on their next push-down.

## Acceptance Criteria

Criteria marked **(pending-CI)** are verified from the `CI` run on the PR head and are checked off at S9 by the item's orchestrator run.

### Single source

- [x] `git ls-files extensions/drm-copilot/resources/ci-workflows/workflows/` returns no path on the PR head, and `.gitignore` ignores `/extensions/drm-copilot/resources/ci-workflows/workflows/`.
- [x] `extensions/drm-copilot/package.json` scripts `compile`, `build`, and `vscode:prepublish` each run `sync:ci-workflows` before packaging-relevant output, and `sync:ci-workflows` writes byte copies of `.github/workflows/harness-dotnet.yml`, `.github/workflows/harness-powershell.yml`, `.github/workflows/harness-python.yml`, `.github/workflows/harness-typescript.yml` into `extensions/drm-copilot/resources/ci-workflows/workflows/`, verified by unit tests in `extensions/drm-copilot/test/lib/push-down/push-down-ci-bundle-sync.test.ts` and `extensions/drm-copilot/test/tools/sync-ci-workflow-bundle.test.ts` through in-memory seams (byte equality including CRLF and non-ASCII bytes, directory creation).
- [x] A missing or renamed source makes `syncCiDerivedBundleFiles` and `packages/mcp-server/prepack.cjs` fail with an error naming the missing source path, verified by unit tests.
- [x] The contract case "derived bundle files present on disk equal their sources and no other file is present" exists in `push-down-ci-bundle-sync.test.ts`, and its unit test fails for an in-memory listing that holds a differing or an extra file.
- [x] A case asserts that `CI_DERIVED_BUNDLE_FILES` maps exactly the stems of `CI_STEMS` to `.github/workflows/harness-dotnet.yml`, `.github/workflows/harness-powershell.yml`, `.github/workflows/harness-python.yml`, `.github/workflows/harness-typescript.yml`, and `extensions/drm-copilot/test/packaging/mcp-server-prepack.test.ts` asserts that `DERIVED_FILES` in `packages/mcp-server/prepack.cjs` equals `CI_DERIVED_BUNDLE_FILES`.
- [x] Every extension test that previously read a committed bundle workflow copy reads it through `readCiBundleResource`, and no extension test writes or copies a file.
- [ ] **(pending-CI)** In a green `CI` run on the PR head, the step "Verify packaged harness workflows" on the `ubuntu-latest` leg of job `drm-copilot-extension-tests` succeeds, comparing each packaged `extension/resources/ci-workflows/workflows/` harness entry with its source; `tests/scripts/ci/HarnessSelfTest.Tests.ps1` covers the comparison function for equal, different, and missing entries through a zip-reader seam.
- [ ] **(pending-CI)** A Dependabot-style change that edits only `.github/workflows/harness-dotnet.yml`, `.github/workflows/harness-powershell.yml`, `.github/workflows/harness-python.yml`, or `.github/workflows/harness-typescript.yml` passes CI with no bundle change: the green `CI` run on the PR head, whose diff edits those sources and adds no file under `extensions/drm-copilot/resources/ci-workflows/workflows/`, has `CI Required Gate` successful.
- [ ] No committed bundle workflow copy can drift from its source undetected: each drift case in `## Drift Cases (Adversarial)` has its named test or CI job present on the PR head.

### Harness contract

- [x] `.github/workflows/harness-dotnet.yml`, `.github/workflows/harness-powershell.yml`, `.github/workflows/harness-python.yml`, and `.github/workflows/harness-typescript.yml` declare `working_directory` (default `.`), applied through job-level `defaults.run.working-directory` and prefixed upload paths (and `cache-dependency-path` in `harness-typescript.yml`); `harness-dotnet.yml` declares `artifact_name` (default `dotnet-coverage`) and `harness-powershell.yml` declares `artifact_name` (default `powershell-coverage`); `extensions/drm-copilot/test/lib/push-down/push-down-ci-harness-inputs.test.ts` case `harness input <id> matches table I` asserts these inputs and defaults over rows I01 to I13 of table I, with the table's completeness check.
- [x] `harness-powershell.yml` copy mode matches its exclusion regex against the path relative to the working directory, and reference mode imports PoshQC from `$env:GITHUB_WORKSPACE/.drm-copilot-harness/scripts/powershell/PoshQC/PoshQC.psd1`; `findPowerShellHarnessViolations` stays satisfied, asserted by `extensions/drm-copilot/test/lib/push-down/push-down-ci-contract.test.ts` cases `harness workflows are destination-generic` and `reports an unanchored copy-mode exclusion regex`.
- [ ] Push-down still writes byte-identical workflow files to destinations: the existing push-down suites under `extensions/drm-copilot/test/lib/push-down/` and `extensions/drm-copilot/test/lib/push-down-integration/` pass, and the rendered destination callers pass none of the new inputs, asserted by `extensions/drm-copilot/test/lib/push-down/push-down-ci-contract.test.ts` case `rendered callers pass none of the destination-preserving inputs`.

### Self-test

- [x] Fixtures exist under `tests/fixtures/harness-ci/` as listed in `### Fixtures`; the C# fixture tests use MSTest; no coverage `exclude`, `omit`, or `coveragePathIgnorePatterns` entry is added in any configuration file.
- [x] `.github/workflows/_harness-self-test.yml` has jobs `select`, `dotnet-modern`, `dotnet-legacy`, `python`, `typescript`, `powershell-reference`, `powershell-copy`, and `verify` matching every row of `### Normative self-test table`, asserted by one data-driven contract test driven from that table.
- [x] Every row of tables W, I, S, C, O, P, G, and K in `### Normative workflow contract tables` is asserted by the data-driven test the table names, each test's completeness check passes on the committed files, and its in-memory negative case shows the check reports an extra in-scope item and a removed row.
- [x] `tests/scripts/ci/HarnessSelfTest.Tests.ps1` covers stem selection for each event type (`pull_request`, `push`, `merge_group`, `workflow_dispatch`, `schedule`), each path class (harness workflow, fixture folder, self-test files, unrelated path), `select-all`, and an uncomputable diff (all stems selected); and covers artifact verification for present, absent, and counter-less coverage files, and for selected failed, cancelled, and skipped jobs (reported) and unselected skipped jobs (not reported).
- [x] `ci.yml` job `harness-self-test` exists with `needs: changes` and the docs-only gating condition, is listed in `ci-required-gate.needs`, and is in `$script:CiRequiredGateSkippableJobs` in `scripts/ci/CiRequiredGate.psm1`; `tests/scripts/workflows/CiRequiredGateWorkflow.Tests.ps1`, `tests/scripts/ci/CiRequiredGate.Tests.ps1`, and `tests/scripts/ci/Invoke-CiRequiredGate.Tests.ps1` pin the new job and skippable set and pass.
- [ ] **(pending-CI)** In a green `CI` run on the PR head, `harness-self-test / dotnet-modern`, `harness-self-test / dotnet-legacy`, `harness-self-test / python`, `harness-self-test / typescript`, `harness-self-test / powershell-reference`, `harness-self-test / powershell-copy`, and `harness-self-test / verify` succeed.
- [ ] **(pending-CI)** In that run, `harness-self-test / verify` confirms that artifact `dotnet-coverage` from the modern variant contains `coverage.xml` (written as `artifacts/csharp/coverage.xml` in the fixture) with `LINE` and `BRANCH` counters.
- [ ] The legacy variant cadence (path-selected pull requests identical to modern, every non-pull-request `CI` run, and weekly through the `schedule` trigger of `.github/workflows/_harness-self-test.yml`) is stated in `.github/workflows/README.md`, and `_harness-self-test.yml` has the weekly `schedule` trigger and `workflow_dispatch` of rows W03 and W04.
- [ ] **(pending-CI)** In the green `CI` run on the PR head, `harness-self-test` selects every stem because the self-test files change, and `harness-self-test / dotnet-modern`, `harness-self-test / dotnet-legacy`, `harness-self-test / python`, `harness-self-test / typescript`, `harness-self-test / powershell-reference`, `harness-self-test / powershell-copy`, `harness-self-test / verify`, and `CI Required Gate` succeed; the `schedule` and `workflow_dispatch` triggers of `_harness-self-test.yml` (rows W03 and W04) are asserted by `tests/scripts/workflows/HarnessSelfTestWorkflow.Tests.ps1` (decisions D8 and D9).
- [ ] **(pending-CI)** The `setup-dotnet` v6 run (`harness-self-test / dotnet-modern`) and the `setup-msbuild` v3 run (`harness-self-test / dotnet-legacy`) are recorded as evidence of the #1226 bump under `.dev/active/1247-bundled-ci-workflows-generated-and-exercised/evidence/qa-gates/`, with the run URL, job conclusions, `Timestamp:`, `Command:`, `EXIT_CODE:`, and `Output Summary:`.
- [ ] **(pending-CI)** The `modified-workflow-needs-green-run` rule is satisfied by the green `CI` run on the PR head, recorded in the remediation inputs or QA-gate evidence.

### Documentation and harness surfaces

- [x] `.agents/skills/execution-environment/SKILL.md` lists the `harness-self-test` job and the updated `CI Required Gate` docs-only skippable set; its generated copies are produced by `scripts/harness-generation/Invoke-HarnessGeneration.ps1`, and `Invoke-HarnessGeneration.ps1 -Check` reports no drift.
- [ ] `.github/workflows/README.md` updates `## Triggers`, the docs-only and `## CI Required Gate (Issue #1074)` skippable sets, and the byte-identity sentence of `## Destination Harness Workflows (Issue #1050)` to describe build-time derivation; `extensions/drm-copilot/CHANGELOG.md` records the new harness inputs and the derived bundle.
- [ ] The toolchain loop is clean for every language in scope, no new Python script, hook, or library is added, and no committed file or evidence artifact contains an absolute host path.

## Out of Scope

- Deriving or relocating `extensions/drm-copilot/resources/ci-workflows/Set-CiRequiredChecks.ps1` (D2).
- Changes to the caller template, caller job fragments, or required-checks data in `extensions/drm-copilot/resources/ci-workflows/`, and passing the new inputs from rendered destination callers.
- Dependabot entries for fixture dependencies (NuGet, pip, fixture npm directory).
- Any ruleset or required-check change; `CI Required Gate` remains the single required context.
- Regenerate-and-commit jobs, `pull_request_target` workflows, and write tokens on Dependabot branches (D1).
- Publishing an extension release or npm package, and push-down runs into destination repositories.
- Running the harness workflows against this repository's root.

## Definition of Done

- [ ] Acceptance criteria documented and mapped to tests or CI jobs
- [ ] Tests updated/added (unit and contract as applicable)
- [ ] Edge cases and error handling covered by tests
- [ ] Docs updated (README, CHANGELOG, execution-environment brief through its source)
- [ ] Toolchain pass completed (format, lint, type-check, architecture, test)
