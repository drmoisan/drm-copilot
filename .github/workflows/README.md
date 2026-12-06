# GitHub Actions Workflows

This directory contains the repository's GitHub Actions workflows. `ci.yml` is a thin
orchestrator that composes ten reusable per-stage workflows (the `_<name>.yml` files
below) via `workflow_call`. Each reusable workflow can also be dispatched independently
via `workflow_dispatch` for targeted re-runs without triggering the full `ci.yml` suite.

## Triggers

`ci.yml` runs on four triggers:

- `push` to `main` and `development`.
- `pull_request` into `main`, `development`, and `epic/**`.
- `workflow_dispatch`.
- `merge_group` (`types: [checks_requested]`, no branch or path filter), which serves a merge queue on `main`: when a queue is enabled, every required check is produced by a `merge_group` run of `ci.yml` (issue #952).

The `epic/**` pattern is included so that epic child PRs targeting `epic/<slug>-integration` run the full CI gate, because every epic child PR targets its epic's integration branch rather than `main` (issue #658).

`_harness-self-test.yml` (issue #1247) has two triggers of its own besides `workflow_call` from `ci.yml`: `workflow_dispatch`, and a weekly `schedule` (`cron: "17 5 * * 1"`, Monday 05:17 UTC). A `schedule` or standalone `workflow_dispatch` run selects every harness stem; neither is a required check. GitHub dispatches a `workflow_dispatch` workflow only when the file exists on the default branch.

## Per-Stage Dispatch

| Reusable workflow file | Declared triggers | Standalone dispatch command |
|---|---|---|
| `_quality-checks.yml` | `workflow_call`, `workflow_dispatch` | `gh workflow run _quality-checks.yml` |
| `_security-scan.yml` | `workflow_call`, `workflow_dispatch` | `gh workflow run _security-scan.yml` |
| `_docs-validation.yml` | `workflow_call`, `workflow_dispatch` | `gh workflow run _docs-validation.yml` |
| `_build-check.yml` | `workflow_call`, `workflow_dispatch` | `gh workflow run _build-check.yml` |
| `_poshqc.yml` | `workflow_call`, `workflow_dispatch` | `gh workflow run _poshqc.yml` |
| `_shell-coverage.yml` | `workflow_call`, `workflow_dispatch` | `gh workflow run _shell-coverage.yml` |
| `_drm-harness-extension-tests.yml` | `workflow_call`, `workflow_dispatch` | `gh workflow run _drm-harness-extension-tests.yml` |
| `_root-typescript-tests.yml` | `workflow_call`, `workflow_dispatch` | `gh workflow run _root-typescript-tests.yml` |
| `_npm-audit-gate.yml` | `workflow_call`, `workflow_dispatch` | `gh workflow run _npm-audit-gate.yml` |
| `_harness-self-test.yml` | `workflow_call`, `workflow_dispatch`, `schedule` | `gh workflow run _harness-self-test.yml` |
| `_product-rename-guard.yml` | `workflow_call`, `workflow_dispatch` | `gh workflow run _product-rename-guard.yml` |

Add `--ref <branch>` to any of the above commands to dispatch against a branch other
than the repository's default branch.

## Required-Status-Check Rename Procedure

Extracting each job into its own reusable workflow file can change the composed
check-run name GitHub reports for that job (the name GitHub Actions uses to compose a
check-run name is derived from the calling job and, for reusable workflows invoked via
`uses:`, the reusable workflow's own job name). Because the `required_status_checks`
rule of ruleset 15241672 (`protect-main`) matches on the literal check-run `context` string, any
naming drift introduced by this kind of refactor must be reconciled explicitly rather
than assumed. Follow this 4-step procedure whenever a job is extracted into (or
renamed within) a reusable workflow:

1. **Land the extraction and produce a green run against the branch head.**
   Merge (or push to) the branch head so that `ci.yml`'s `push`/`pull_request` trigger
   (or a `workflow_dispatch` run of `ci.yml` itself) produces a real workflow run
   against that head SHA. Confirm all jobs conclude `success` before proceeding.

2. **Read the actual composed check-run names.**
   Query the check-runs recorded against that head SHA and record the exact `name`
   string GitHub produced for each job:

   ```bash
   gh api repos/{owner}/{repo}/commits/{head_sha}/check-runs
   ```

3. **Update the ruleset with the confirmed new context strings.**
   This repository enforces required checks through a repository ruleset, not through
   classic branch protection. Read the ruleset and save the response as the rollback
   source, then send a `PUT` whose body carries the six writable fields (`name`,
   `target`, `enforcement`, `bypass_actors`, `conditions`, `rules`) with only the
   `required_status_checks` parameters changed to the confirmed context strings:

   ```bash
   gh api repos/{owner}/{repo}/rulesets/{ruleset_id} > ruleset.backup.json
   gh api --method PUT repos/{owner}/{repo}/rulesets/{ruleset_id} --input ruleset.updated.json
   ```

   The endpoints are `GET /repos/{owner}/{repo}/rulesets/{ruleset_id}` and
   `PUT /repos/{owner}/{repo}/rulesets/{ruleset_id}`. The `GET` response omits
   `bypass_actors` when the token lacks write access to the ruleset; do not send a
   `PUT` built from such a response. The issue #1074 runbook
   (`runbook/ruleset-single-required-gate.md` in the issue #1074 feature folder) gives a
   complete body builder and the rollback command.

4. **Document both old and new context strings plus the exact commands used.**
   Record the pre-extraction context strings, the confirmed post-extraction context
   strings, and the exact `gh api` GET/PUT commands executed, so the change is
   auditable and reversible.

## Scope of This Refactor

This extraction does not, by itself, change job-DAG concurrency. The seven jobs it extracted from
`ci.yml` (`quality-checks7`, `security-scan`, `docs-validation`, `build-check`,
`poshqc`, `shell-coverage`, `drm-harness-extension-tests`) already lacked `needs:`
edges between them before this change, and remain independent of one another
afterward — the refactor only changes where each job's steps live, not the DAG shape
or scheduling behavior of `ci.yml`.

The purpose of this refactor is threefold:

1. **Architecture-conformance** with the reusable-workflow pattern already established
   by `_npm-audit-gate.yml` / `npm-audit-gate.yml` in this same directory.
2. **Independent per-gate `workflow_dispatch` re-run capability**, so a single gate
   (for example `_poshqc.yml`) can be re-run in isolation without re-running the full
   `ci.yml` suite.
3. **Reduced single-file blast radius**, so a change to one gate's steps no longer
   requires editing a single monolithic `ci.yml` file that also defines the other six
   gates.

## Change-Scope Decision (Issue #962)

`ci.yml` starts every run with the `changes` job (check name `Change scope`). The job decides whether the heavy CI steps run for the commit under test and publishes the decision as the job output `code` (`true` or `false`).

### Decision

On a `pull_request` event from this repository, `scripts/ci/Invoke-CiChangeScope.ps1` reads the newest 50 successful `ci.yml` runs on the pull request branch, selects the newest one whose `CI full run` job concluded `success`, checks that its head commit is present and is an ancestor of the current head, and lists the files changed between the two commits with `git diff --name-only -z --no-renames`. When every changed file is on the allowlist, the decision is `code=false`; otherwise it is `code=true`. The step logs `code=<true|false> reason=<REASON>` and writes the reason and the base commit to the job summary.

Merge-base fallback (issue #973): when the green-run step ends with `NO_FULL_GREEN_RUN`, `BASE_NOT_PRESENT`, or `BASE_NOT_ANCESTOR`, and the pull request's base ref (`BASE_REF`, from `github.base_ref`) is exactly `main`, the script falls back to the pull request's merge base with `main`. It takes the payload base SHA (`BASE_SHA`, from `github.event.pull_request.base.sha`), checks that the commit is present with `git cat-file -e`, runs `git merge-base <base sha> <head sha>`, and accepts the output only when it is exactly one full SHA. It then runs a two-dot diff from that merge base to the head with the same arguments as the green-run diff. Rename detection is off in both diffs, so both the old and the new path of a rename are listed and classified. An all-allowlisted diff gives `code=false` with the reason `DOCS_ONLY_SINCE_MERGE_BASE_<merge base sha>`, and the job summary records the merge base. The base ref is only compared with `main` and is never passed to git. Pull requests into `development` or `epic/**` keep the green-run decision only. `RUN_LIST_FAILED`, `JOB_LIST_FAILED`, `ANCESTRY_CHECK_FAILED`, and every green-run diff outcome end the decision without a fallback.

Reason codes: `EVENT_NOT_PULL_REQUEST`, `FORK_PULL_REQUEST`, `RUN_LIST_FAILED`, `JOB_LIST_FAILED`, `NO_FULL_GREEN_RUN`, `BASE_NOT_PRESENT`, `BASE_NOT_ANCESTOR`, `ANCESTRY_CHECK_FAILED`, `MERGE_BASE_UNRESOLVED`, `DIFF_FAILED`, `EMPTY_DIFF`, `NON_ALLOWLISTED_PATH: <first path>`, `DOCS_ONLY_SINCE_<base sha>`, `DOCS_ONLY_SINCE_MERGE_BASE_<merge base sha>`, and `UNEXPECTED_ERROR`. `DIFF_FAILED`, `EMPTY_DIFF`, and `NON_ALLOWLISTED_PATH: <first path>` can come from either diff; on the merge-base path the summary records the merge base as the base commit.

### Allowlist

`config/ci-docs-only-paths.json` holds the allowlist. A path is allowlisted only when it starts with an include prefix (`docs/features/active/`, `docs/features/archive/`, `docs/features/completed/`, `docs/features/epics/`, `docs/features/parallel/`, `docs/features/potential/`, `docs/research/`, or one of their `.dev` forms `.dev/active/`, `.dev/archive/`, `.dev/completed/`, `.dev/epics/`, `.dev/parallel/`, `.dev/potential/`, or `.dev/research/`, issue #1035), does not start with an exclude prefix (`docs/features/templates/`, `docs/features/potential/template.md`, or `.dev/potential/template.md`), ends in one of the extensions `.md`, `.txt`, `.log`, `.json`, or `.xml` (compared case-insensitively), and contains no `..` segment, no backslash, and no leading `/`. Prefixes are compared case-sensitively. A change to the allowlist file itself is not allowlisted.

### Fail-closed rules

The decision is `code=true` (a full run) for every event other than `pull_request` (`merge_group`, `push`, and `workflow_dispatch`), for a pull request from a fork, when the run list or a job list cannot be read or parsed, when the pull request's base ref is not `main` and either no successful run with a successful `CI full run` job is found or that run's head commit is missing or is not an ancestor of the head, when the merge-base fallback applies but the merge base cannot be resolved (`MERGE_BASE_UNRESOLVED`: a blank base SHA, a base commit missing from the checkout, a failed `git merge-base`, or output that is not exactly one full SHA), when the ancestry check or the diff fails, when the diff is empty, when any changed path is outside the allowlist, and on any unexpected error. The decision step uses `continue-on-error: true`, and the callers compare the output with `!= 'false'`, so a failed or missing decision also gives a full run.

### The `run-heavy` input

`_quality-checks.yml`, `_security-scan.yml`, `_build-check.yml`, `_poshqc.yml`, `_shell-coverage.yml`, and `_drm-harness-extension-tests.yml` declare a boolean input `run-heavy` (default `true`) under both `workflow_call` and `workflow_dispatch`. `ci.yml` passes `run-heavy: ${{ needs.changes.outputs.code != 'false' }}`. When the input is `false`, each required job still starts under its full-run name and every step is skipped, so the job reports `success`. In `_poshqc.yml`, the `poshqc` job, which reports `poshqc / PowerShell QC`, runs with every step gated, and every other job is skipped at job level; when the file has the sharded shape of #953, `poshqc` is the aggregator and keeps `if: always()`. A job skipped at job level keeps its step conditions unchanged. A standalone dispatch, or a caller that omits the input, runs in full. `root-typescript-tests`, `npm-audit-gate`, and `harness-self-test` (issue #1247) are skipped at job level when `code` is `false`, and `docs-validation` and `product-rename-guard` (issue #1250, no `needs:` and no `if:`) always run. The `CI full run` job runs only when `code` is not `false`; it marks a run as a valid base for later decisions and is not a required check. The `ci-required-gate` job (check name `CI Required Gate`, issue #1074) takes no `run-heavy` input: it needs every other `ci.yml` job, runs under `if: always()`, and accepts `skipped` only for `full-run-marker`, `root-typescript-tests`, `npm-audit-gate`, and `harness-self-test`, and only when `code` is exactly `false` (see `## CI Required Gate (Issue #1074)`).

### Required contexts under a docs-only run

The 20 contexts below are the `required_status_checks` of ruleset 15241672 read on 2026-11-04. Rows 11 to 18 never report on a docs-only run, so a docs-only head stays blocked until the ruleset requires `CI Required Gate` instead (row 21).

| # | Required context (ruleset 15241672) | Behaviour when `code=false` | Reported conclusion |
|---|---|---|---|
| 1 | `drm-harness-extension-tests / drm-harness Extension Tests (ubuntu-latest)` | job and matrix start; every step skipped by `inputs.run-heavy` | `success` |
| 2 | `drm-harness-extension-tests / drm-harness Extension Tests (windows-latest)` | same as row 1 | `success` |
| 3 | `docs-validation / Documentation Validation` | unchanged; runs in full | `success` on a passing docs check |
| 4 | `poshqc / PowerShell QC` | the `poshqc` job runs with every step gated (as the aggregator with `if: always()` in the sharded shape); every other `_poshqc.yml` job skipped at job level | `success` |
| 5 | `shell-coverage / Shell Coverage (Bats + kcov)` | job runs; every step skipped, including the upload step | `success` |
| 6 | `security-scan / Security Scanning` | job runs; every step skipped | `success` |
| 7 | `quality-checks7 / Code Quality & Tests (3.11)` | matrix expands; every step skipped | `success` |
| 8 | `quality-checks7 / Code Quality & Tests (3.12)` | same as row 7 | `success` |
| 9 | `quality-checks7 / Code Quality & Tests (3.13)` | the `python-coverage-combine` job (issue #1190) runs under `if: always()` with every step gated by `inputs.run-heavy`; the jobs it needs are skipped at job level (rows 25 to 27) | `success` |
| 10 | `build-check / Build Package` | job runs; every step skipped | `success` |
| 11 | `poshqc / PowerShell QC shard 1` | the `poshqc-shard` matrix job is skipped at job level, so its matrix name is never expanded | never reports |
| 12 | `poshqc / PowerShell QC shard 2` | same as row 11 | never reports |
| 13 | `poshqc / PowerShell QC shard 3` | same as row 11 | never reports |
| 14 | `root-typescript-tests / Root TypeScript Tests (ubuntu-latest)` | the `root-typescript-tests` caller is skipped in `ci.yml`, so the called workflow never starts | never reports |
| 15 | `root-typescript-tests / Root TypeScript Tests (windows-latest)` | same as row 14 | never reports |
| 16 | `NPM Audit Gate / npm audit (extensions/drm-harness)` | the `npm-audit-gate` caller is skipped in `ci.yml` | never reports |
| 17 | `NPM Audit Gate / npm audit (.)` | same as row 16 | never reports |
| 18 | `NPM Audit Gate / npm audit (packages/mcp-server)` | same as row 16 | never reports |
| 19 | `poshqc / PowerShell QC static` | skipped at job level (not a matrix job) | `skipped`, which counts as passing |
| 20 | `poshqc / PowerShell hook suites (Linux)` | skipped at job level (not a matrix job) | `skipped`, which counts as passing |
| 21 | `CI Required Gate` (not yet required; the single required context after the post-merge ruleset edit) | runs under `if: always()`; accepts `skipped` for the four skipped callers | `success` |
| 22 | `poshqc / PowerShell QC shard 4` (issue #1190; not in the ruleset, not required) | same as row 11 | never reports |
| 23 | `poshqc / PowerShell QC shard 5` (issue #1190; not in the ruleset, not required) | same as row 11 | never reports |
| 24 | `poshqc / PowerShell QC shard 6` (issue #1190; not in the ruleset, not required) | same as row 11 | never reports |
| 25 | `quality-checks7 / Python 3.13 static` (issue #1190; not in the ruleset, not required) | skipped at job level (not a matrix job) | `skipped`, which counts as passing |
| 26 | `quality-checks7 / Python 3.13 coverage shard 1` (issue #1190; not in the ruleset, not required) | the `python-coverage-shard` matrix job is skipped at job level, so its matrix name is never expanded | never reports |
| 27 | `quality-checks7 / Python 3.13 coverage shard 2` (issue #1190; not in the ruleset, not required) | same as row 26 | never reports |
| 28 | `harness-self-test / <job> / <harness job name>` (issue #1247; not in the ruleset, not required) | the `harness-self-test` caller is skipped in `ci.yml`, so the called workflow never starts | never reports |

Issue #1190 restructure of `_quality-checks.yml` and `_poshqc.yml`: `_poshqc.yml` runs the `poshqc-shard` matrix as six shards. In `_quality-checks.yml`, `quality-checks7` keeps Python 3.11 and 3.12 as the compatibility matrix (static checks and tests without coverage). The Python 3.13 leg is three jobs: `python-static-313` (check name `Python 3.13 static`), the `python-coverage-shard` matrix of two shards (check names `Python 3.13 coverage shard <n>`; `scripts/ci/Select-PythonTestShard.ps1` assigns the pytest files by LF-normalized size, and each shard uploads `python-coverage-shard-<n>` with its coverage data, JUnit report, and manifest), and `python-coverage-combine` (check name `Code Quality & Tests (3.13)`, which keeps the former required context). The combine job needs the static and shard jobs, runs under `if: always()`, fails in its first step unless both succeeded, verifies shard completeness and the JUnit test count, combines the shard coverage, enforces the unchanged 85 line and 75 branch thresholds on the JSON report, and uploads to Codecov. A failure in any shard fails the combine context and therefore `CI Required Gate`.

Non-required jobs under `code=false`: `Change scope` reports `success`, `CI full run` is `skipped`, and the `root-typescript-tests`, `npm-audit-gate`, and `harness-self-test` callers are `skipped`.

### Security scan

On a full run, `security-scan / Security Scanning` installs the Poetry export plugin, exports the locked dependencies, and runs `safety check` under `bash` with `pipefail`, so the scan reads every locked package. The scan step carries `continue-on-error: true` and does not fail the required check: the first full run of issue #962 reported 101 pre-existing findings in 14 packages of `poetry.lock` (listed in the issue #962 feature folder, `evidence/other/security-scan-findings.2026-10-17T01-18.md`), and the step stays non-blocking until those dependencies are upgraded. Findings and export errors remain visible in the step log.

## CI Required Gate (Issue #1074)

The last job of `ci.yml`, `ci-required-gate`, reports the check context `CI Required Gate` (a top-level job, so the context carries no caller prefix; it is reported by the GitHub Actions app, `app.id` 15368). It needs every other `ci.yml` job (`changes`, `full-run-marker`, `quality-checks7`, `security-scan`, `docs-validation`, `build-check`, `poshqc`, `shell-coverage`, `drm-harness-extension-tests`, `root-typescript-tests`, `npm-audit-gate`, `harness-self-test`, `product-rename-guard`), runs under `if: always()` on `ubuntu-latest` with `contents: read`, and passes `${{ toJSON(needs) }}` in the `NEEDS_JSON` environment variable to `scripts/ci/Invoke-CiRequiredGate.ps1`. The decision is made by `Get-CiRequiredGateDecision` in `scripts/ci/CiRequiredGate.psm1`. The script writes a per-job table (`Job`, `Result`, `Accepted`, `Verdict`) to the job summary and the log and ends with `exit 0` (green) or `exit 1` (red). The gate reads only `needs`; it reads no pull-request event field.

The scope is docs-only only when `needs.changes.outputs.code` is exactly the string `false`; any other value, including an empty or missing value, is full scope. The decision rules, evaluated over every key of `NEEDS_JSON`:

| Condition | Gate |
|---|---|
| `NEEDS_JSON` blank, not parseable as an object, or missing `changes`, `docs-validation`, or any member of the skippable set (`full-run-marker`, `harness-self-test`, `root-typescript-tests`, `npm-audit-gate`) | red (configuration error) |
| any job result is `failure` or `cancelled` | red |
| any job result outside {`success`, `skipped`} | red (unknown value, fail closed) |
| `changes` result is not `success` | red (scope cannot be trusted) |
| scope full (`code` is not exactly `false`) | green only if every needed job is `success` |
| scope docs-only (`code` is exactly `false`) | green only if `changes`, `quality-checks7`, `security-scan`, `docs-validation`, `build-check`, `poshqc`, `shell-coverage`, `drm-harness-extension-tests`, and `product-rename-guard` are `success`, and `full-run-marker`, `harness-self-test`, `root-typescript-tests`, and `npm-audit-gate` are each `skipped` or `success` |

Until the owner applies the post-merge ruleset edit described in the issue #1074 runbook, `CI Required Gate` is an additional check that is not required. After the edit it is the single required context of ruleset 15241672, and the individual job contexts remain visible. A new `ci.yml` job must be added to the gate's `needs:` list; `tests/scripts/workflows/CiRequiredGateWorkflow.Tests.ps1` derives the expected list from the file and fails until it is.

## Destination Harness Workflows (Issue #1050)

These reusable workflows are triggered only by `workflow_call`. Destinations call them from the caller the push-down renders (`ci_workflows`), at the release tag `v<payload_version>`, or run byte-identical local copies in copy mode. This repository's `ci.yml` calls them through the `harness-self-test` job, which runs `_harness-self-test.yml` against the fixtures under `tests/fixtures/harness-ci/` (issue #1247). Each runs only destination-generic steps. The inputs `working_directory` (all four, default `.`) and `artifact_name` (`harness-dotnet.yml` default `dotnet-coverage`, `harness-powershell.yml` default `powershell-coverage`, `harness-python.yml` default `python-coverage`) exist for the self-test; a destination caller passes neither, so destination behavior is unchanged.

| Workflow | Runs | Writes |
| --- | --- | --- |
| `harness-python.yml` | Black, Ruff, Pyright, pytest with coverage, inline threshold check (inputs `line_threshold` 85, `branch_threshold` 75) | `artifacts/python/lcov.info`, `artifacts/python/coverage.json` |
| `harness-powershell.yml` | With `poshqc` true, PoshQC from a side checkout of `harness_repository` at `harness_ref` into `.drm-harness-harness`; with `poshqc` false, Pester 6 directly | `artifacts/pester/powershell-coverage.xml`, `artifacts/pester/pester-junit.xml` |
| `harness-typescript.yml` | npm scripts `format` (with a drift check), `lint`, `typecheck`, `test:unit:coverage` on Node 26.13.0 | `coverage/lcov.info` |
| `harness-dotnet.yml` | Input `variant`: `modern` (.NET SDK on `ubuntu-latest`) or `legacy` (msbuild and vstest on `windows-latest`); Cobertura totals converted to JaCoCo | `artifacts/csharp/coverage.xml` |

The bundle copies under `extensions/drm-harness/resources/ci-workflows/workflows/` are not committed: they are derived from these files at build time by the extension script `sync:ci-workflows` (run by `compile`, `build`, and `vscode:prepublish`) and by `packages/mcp-server/prepack.cjs`, and the folder is gitignored, so a Dependabot bump of a harness workflow needs no bundle change. The Jest case "derived bundle files present on disk equal their sources and no other file is present" in `push-down-ci-bundle-sync.test.ts` checks a derived folder that is present, and the step "Verify packaged harness workflows" of `_drm-harness-extension-tests.yml` compares the packaged VSIX entries with these files on every full run.

Self-test cadence (issue #1247): the self-test selects each stem on a pull request whose merge-base diff touches that stem's harness workflow or fixture folder, or the self-test files; every non-pull-request `CI` run (`push`, `merge_group`, `workflow_dispatch`) selects every stem. The legacy .NET variant (`harness-self-test / dotnet-legacy`, `windows-latest`) follows the same path-selected pull-request cadence as the modern variant, runs on every non-pull-request `CI` run, and runs weekly through the `schedule` trigger of `.github/workflows/_harness-self-test.yml`.
