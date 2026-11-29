# 2026-11-28-runtime-tiered-test-cadence — Spec

- **Issue:** #1244
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2026-11-28
- **Status:** Draft
- **Version:** 0.2
- **Closes:** #1244 and #1095. The pull request that delivers this spec closes both issues; #1095 (qa-loop-scoped-restart-with-confirmation-pass) is absorbed by owner decision D3.
- **Research:** `.dev/active/1244-runtime-tiered-test-cadence/research/2026-11-28T23-01-runtime-tiered-test-cadence-research.md`

## Overview

Owner instruction, 2026-11-28: "when a test suite reaches a point where it requires more than 3-4 minutes to run, check for the following: ensure that it is being run in parallel. ensure that integration tests are not being run. ensure that there is not a problem with any outlying tests. If all of these checks prove that the tests are properly designed, running in parallel, and are truly unit tests, begin to relax the orchestration requirements. First, turn off the requirements to run the full suite at the end of each phase once the tests run longer than 2 minutes end-to-end. At four minutes, drop the baseline run. At six minutes, drop the local run entirely and rely on the CI. At this point, local tests are only run if they cover code that was changed."

The cadence of #1228 (reduction 0014) is fixed: the full suite always runs locally at the Phase 0 baseline and in the final QA loop, whatever the suite costs. #1095 records that a restart of the final QA loop after a one-file fix pays for the full suite again (#1034 needed five full passes).

This item delivers a per-suite runtime tier mechanism (resolver, diagnostic, CI merge-base baseline, PR-head coverage comparison, scoped-restart decision), the contract wording that states the tiers on every surface, and process-reduction ledger entry 0016. On the data available at research time the diagnostic is expected to fail for the two slow suites, so no tier relaxes a requirement in this repository until the causes recorded in the potential entry of `## Diagnostic` are fixed.

## Behavior

Owner decisions taken 2026-11-28 (requirements):

- D1, runtime source: the wall-clock time of each language's parallel unit-test job on the latest green `CI` run on `main`, recorded per language. Local runs do not set the tier.
- D2, the 4-minute tier keeps a baseline: the local Phase 0 test run is skipped, and the baseline becomes the test results and per-file coverage of the green `CI` run on the merge-base commit of `main`. The no-regression comparison stays. This amends the 2026-11-07 ruling "baseline capture stays" (reduction 0006): the baseline is kept, only the local run moves to CI.
- D3, #1095 is folded in: the scoped restart with one full confirmation pass is designed together with the tiers. D3 satisfies the #1095 owner-approval acceptance criterion.
- Ledger numbering: this item uses entry 0016. Entry 0017 belongs to sibling item 3 (epic fast mode) in a concurrent branch and is not used here.

### Runtime Definition (rule RT)

- RT-1: Each suite's runtime is the maximum, over the suite's mapped CI unit-test shard jobs on the selected run, of the job wall-clock `completedAt - startedAt` in integer seconds. A sum over shards is not used.
- RT-2: Suite keys equal the launcher suite names. The mapped suites and their CI jobs, declared as data in `config/test-cadence.json`:
  - `pester`: jobs whose name starts with `poshqc / PowerShell QC shard `. The static, merge, and Linux hook-suite jobs are excluded.
  - `pytest`: jobs whose name starts with `quality-checks7 / Python 3.13 coverage shard `. The compatibility legs, the static job, and the combine job are excluded.
  - `jest` (the root TypeScript suite, called jest-root in the delegation brief): jobs `root-typescript-tests / Root TypeScript Tests`, maximum over the operating-system legs.
  - `jest-extension`: jobs `drm-copilot-extension-tests / drm-copilot Extension Tests`, maximum over the operating-system legs.
  - Every other launcher suite (for example `bats`) is unmapped and keeps the current cadence with reason `SUITE_NOT_MAPPED`.
- RT-3: Values from CI run 46196706404, recorded for calibration only: `pester` 867 s, `pytest` 484 s, `jest` 66 s, `jest-extension` 77 s. CI shards are slower than the local parallel runs measured in entry 0006; D1 sets CI as the source, so the gap is recorded and not acted on.

### Timing Record (rule TR)

- TR-1: The record is a cache at `artifacts/test-cadence/ci-timings.json` in the item worktree. `artifacts/` is not committed. The committed record of a decision is the tier evidence file (rule FR-2).
- TR-2: Schema version 1 fields: `schema_version` (integer `1`), `workflow` (string `CI`), `run_id` (positive integer), `event` (string `push`), `branch` (string `main`), `head_sha` (40 or 64 lowercase hexadecimal characters), `run_created_at` and `recorded_at` (ISO 8601 UTC, ending in `Z`), `suites` (object keyed by mapped suite name; each value holds `seconds` (integer), `per_file_coverage` (boolean), and `jobs` (non-empty array of `{ "name": string, "seconds": integer }`)). No path, host, user, or session value is stored.
- TR-3: `refresh` lists recent successful `push` runs of workflow `CI` on `main`, selects the newest run whose `CI full run` job concluded `success`, reads its jobs and artifact list, and writes the record. `per_file_coverage` is `true` when the suite's configured per-file coverage artifact is present and unexpired on that run. `gh` and `git` run only through the wrapper seams `Invoke-TestCadenceGhExe -GhArgs` and `Invoke-TestCadenceGitExe -GitArgs`; the clock is a `-NowProvider` script block.
- TR-4: `refresh` never deletes or partially writes the record. When no qualifying run exists or `gh` fails, it leaves any existing record unchanged and exits with the fallback code.
- TR-5: Validity is evaluated in this order, and the first failing state decides: `missing` (file absent), `unparseable` (rule TR-6), `stale` (rule TR-7), `not-on-main` (rule TR-8). A valid record is `present-fresh`.
- TR-6: The record is `unparseable` when any of these hold: the text is not JSON; `schema_version` is not `1`; a required field is absent or null; a key occurs twice in one object, including keys that differ only in letter case; `suites` holds a key that is not a mapped suite of `config/test-cadence.json`; `seconds` or a job `seconds` is not a JSON integer (a decimal, string, boolean, or null fails), is negative, or is greater than 86400; a suite's `seconds` differs from the maximum of its `jobs[].seconds`; `jobs` is empty; `run_id` is not a positive integer; `head_sha` is not 40 or 64 lowercase hexadecimal characters; a timestamp lacks the `Z` designator; `recorded_at` or `run_created_at` is later than the clock reading; `recorded_at` is earlier than `run_created_at`. Validation is whole-record: one invalid suite entry makes the record unparseable for every suite.
- TR-7: The record is `stale` when the clock reading minus `run_created_at` is greater than 604800 seconds (7 days). Exactly 604800 seconds is fresh (the boundary is inclusive on the fresh side).
- TR-8: The record is `not-on-main` when `workflow` is not `CI`, `event` is not `push`, `branch` is not `main`, or `git merge-base --is-ancestor <head_sha> origin/main` exits with any non-zero code (exit 1, or a failure such as exit 128). Ancestry is checked against `origin/main`, not against the branch merge base: a record whose run is older than the branch merge base is accepted when it is fresh and on `main`.

### Tier Boundaries (rule TB)

Runtime `s` is an integer number of seconds.

| Measured tier | Condition | Lower bound | Upper bound |
|---|---|---|---|
| `T0` | `s <= 120` | 0 inclusive | 120 inclusive |
| `T2` | `121 <= s <= 239` | 121 inclusive (120 exclusive) | 239 inclusive (240 exclusive) |
| `T4` | `240 <= s <= 359` | 240 inclusive | 359 inclusive (360 exclusive) |
| `T6` | `s >= 360` | 360 inclusive | 86400 inclusive (rule TR-6) |
| diagnostic required | `s >= 180` | 180 inclusive (179 exclusive) | none |

- TB-1: `T0` and `T2` both resolve to effective cadence `CURRENT`. The owner's 2-minute step (no full suite at the end of each phase) was delivered by #1228 for every suite.
- TB-2: The resolver invokes the diagnostic only when `s >= 180`. For `s <= 179` the diagnostic seam is not invoked and `diagnostic` is `not-run` with `diagnostic_required` `false`.
- TB-3: Precedence of a suite's reason: configuration absent, then record state (rule TR-5), then suite mapping, then diagnostic (`fail` before `not-run`), then caps, then measured tier.

### Caps (rule CP)

A suite whose measured tier is `T6` and whose diagnostic passes is capped at effective cadence `T4`, with reason `TIER_T6_CAPPED`, when any cap applies. Caps never apply below `T6`. `caps_applied` lists every applying cap in this fixed order:

1. `CAP_CODEX_RUNTIME`: `-Runtime codex`. This item adds the CI coverage gate to the S9 step of the Claude orchestrate skill only, so a Codex run has no S9 coverage gate.
2. `CAP_CHILD_CI_INTEGRATION_ONLY`: `-ChildCi integration_only`. An epic child with `child_ci: integration_only` has no PR-head CI run that is a merge condition.
3. `CAP_FAST_MODE`: `-FastMode`. A fast-mode child (sibling item 3) has no child pull request.
4. `CAP_NO_CI_PER_FILE_COVERAGE`: the record's `per_file_coverage` for the suite is `false`.

### Cadence Definitions (normative)

The `cadence` object of a suite result takes its three fields from this table.

| Effective cadence | `phase_gates` | `phase0_baseline` | `final_qa` | Meaning |
|---|---|---|---|---|
| `CURRENT` | `selection` | `local-full` | `local-full` | #1228 cadence: phase gates run the union of the task selections; the `Phase 0 baseline` is one local parallel full run with coverage; the final QA loop is a local full run with coverage, and a failure or rewrite restarts from step 1 with a full run. |
| `T4` | `selection` | `ci-merge-base` | `local-full-scoped-restart` | Phase 0 baseline from the green CI run on the merge base (rule BL), local full run on fallback; the first final-QA pass is a local full run; restarts are scoped passes (rule SR); one full confirmation pass evaluates coverage and the baseline comparison. |
| `T6` | `selection` | `ci-merge-base` | `local-selection-ci-gate` | Phase 0 baseline as `T4`; no local full run; the local final-QA test step runs the selection of changed code in coverage mode, and a restart re-runs that selection; the CI run on the PR head is the full run and the coverage gate, read at S9 (rule T6). |

### Normative Tier Table

This table is the single source of truth for one data-driven Pester test, `It -ForEach` over its rows, in `tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1`. A row whose Suite cell is `each` expands into one case per mapped suite (`pester`, `pytest`, `jest`, `jest-extension`). Unless a row states otherwise, the inputs are: record `present-fresh` with `run_created_at` one hour before the clock reading, `per_file_coverage` `true`, `-Runtime claude`, `-ChildCi full`, no `-FastMode`, single `-Suite`. Column `Diag seam` is the value the injected diagnostic seam returns; `not invoked` means the test asserts the seam was called zero times. `Exit` is the exit code of a single-suite `resolve` call (rule EX). The `cadence` object of each case equals the row of `### Cadence Definitions` for its effective cadence.

Boundary rows:

| ID | Suite | Record | Seconds | Diag seam | Caps input | Measured | Diagnostic | Caps applied | Effective | Reason | Exit |
|---|---|---|---|---|---|---|---|---|---|---|---|
| TT-01 | each | present-fresh | 0 | not invoked | none | T0 | not-run | none | CURRENT | `TIER_T0` | 0 |
| TT-02 | each | present-fresh | 119 | not invoked | none | T0 | not-run | none | CURRENT | `TIER_T0` | 0 |
| TT-03 | each | present-fresh | 120 | not invoked | none | T0 | not-run | none | CURRENT | `TIER_T0` | 0 |
| TT-04 | each | present-fresh | 121 | not invoked | none | T2 | not-run | none | CURRENT | `TIER_T2` | 0 |
| TT-05 | each | present-fresh | 179 | not invoked | none | T2 | not-run | none | CURRENT | `TIER_T2` | 0 |
| TT-06 | each | present-fresh | 179 | not invoked (seam configured to return fail) | none | T2 | not-run | none | CURRENT | `TIER_T2` | 0 |
| TT-07 | each | present-fresh | 180 | pass | none | T2 | pass | none | CURRENT | `TIER_T2` | 0 |
| TT-08 | each | present-fresh | 180 | fail | none | T2 | fail | none | CURRENT | `DIAGNOSTIC_FAILED` | 0 |
| TT-09 | each | present-fresh | 180 | not-run | none | T2 | not-run | none | CURRENT | `DIAGNOSTIC_NOT_RUN` | 3 |
| TT-10 | each | present-fresh | 239 | pass | none | T2 | pass | none | CURRENT | `TIER_T2` | 0 |
| TT-11 | each | present-fresh | 239 | fail | none | T2 | fail | none | CURRENT | `DIAGNOSTIC_FAILED` | 0 |
| TT-12 | each | present-fresh | 240 | pass | none | T4 | pass | none | T4 | `TIER_T4` | 0 |
| TT-13 | each | present-fresh | 240 | fail | none | T4 | fail | none | CURRENT | `DIAGNOSTIC_FAILED` | 0 |
| TT-14 | each | present-fresh | 240 | not-run | none | T4 | not-run | none | CURRENT | `DIAGNOSTIC_NOT_RUN` | 3 |
| TT-15 | each | present-fresh | 359 | pass | none | T4 | pass | none | T4 | `TIER_T4` | 0 |
| TT-16 | each | present-fresh | 359 | fail | none | T4 | fail | none | CURRENT | `DIAGNOSTIC_FAILED` | 0 |
| TT-17 | each | present-fresh | 360 | pass | none | T6 | pass | none | T6 | `TIER_T6` | 0 |
| TT-18 | each | present-fresh | 360 | fail | none | T6 | fail | none | CURRENT | `DIAGNOSTIC_FAILED` | 0 |
| TT-19 | each | present-fresh | 360 | not-run | none | T6 | not-run | none | CURRENT | `DIAGNOSTIC_NOT_RUN` | 3 |
| TT-20 | each | present-fresh | 361 | pass | none | T6 | pass | none | T6 | `TIER_T6` | 0 |
| TT-21 | pester | present-fresh | 867 | fail | none | T6 | fail | none | CURRENT | `DIAGNOSTIC_FAILED` | 0 |
| TT-22 | each | present-fresh | 86400 | pass | none | T6 | pass | none | T6 | `TIER_T6` | 0 |

Cap rows:

| ID | Suite | Record | Seconds | Diag seam | Caps input | Measured | Diagnostic | Caps applied | Effective | Reason | Exit |
|---|---|---|---|---|---|---|---|---|---|---|---|
| TC-01 | each | present-fresh | 360 | pass | `-Runtime codex` | T6 | pass | `CAP_CODEX_RUNTIME` | T4 | `TIER_T6_CAPPED` | 0 |
| TC-02 | each | present-fresh | 360 | pass | `-ChildCi integration_only` | T6 | pass | `CAP_CHILD_CI_INTEGRATION_ONLY` | T4 | `TIER_T6_CAPPED` | 0 |
| TC-03 | each | present-fresh | 360 | pass | `-FastMode` | T6 | pass | `CAP_FAST_MODE` | T4 | `TIER_T6_CAPPED` | 0 |
| TC-04 | each | present-fresh | 360 | pass | `per_file_coverage` false | T6 | pass | `CAP_NO_CI_PER_FILE_COVERAGE` | T4 | `TIER_T6_CAPPED` | 0 |
| TC-05 | each | present-fresh | 360 | pass | all four inputs of TC-01 to TC-04 | T6 | pass | all four, in rule CP order | T4 | `TIER_T6_CAPPED` | 0 |
| TC-06 | each | present-fresh | 359 | pass | all four inputs of TC-01 to TC-04 | T4 | pass | none | T4 | `TIER_T4` | 0 |
| TC-07 | each | present-fresh | 360 | fail | `-Runtime codex` | T6 | fail | none | CURRENT | `DIAGNOSTIC_FAILED` | 0 |
| TC-08 | each | present-fresh | 120 | not invoked | `-Runtime codex` | T0 | not-run | none | CURRENT | `TIER_T0` | 0 |

Record-state rows (the record content is otherwise valid with `seconds` 360 and the diagnostic seam set to `pass`):

| ID | Suite | Record | Seconds | Diag seam | Caps input | Measured | Diagnostic | Caps applied | Effective | Reason | Exit |
|---|---|---|---|---|---|---|---|---|---|---|---|
| TR-01 | each | missing (file absent) | null | not invoked | none | none | not-run | none | CURRENT | `TIMING_RECORD_MISSING` | 3 |
| TR-02 | each | unparseable: text is not JSON | null | not invoked | none | none | not-run | none | CURRENT | `TIMING_RECORD_UNPARSEABLE` | 3 |
| TR-03 | each | unparseable: `schema_version` 2 | null | not invoked | none | none | not-run | none | CURRENT | `TIMING_RECORD_UNPARSEABLE` | 3 |
| TR-04 | pester | unparseable: one case per absent required field (`workflow`, `run_id`, `event`, `branch`, `head_sha`, `run_created_at`, `recorded_at`, `suites`) | null | not invoked | none | none | not-run | none | CURRENT | `TIMING_RECORD_UNPARSEABLE` | 3 |
| TR-05 | each | stale: `run_created_at` 604801 s before the clock | null | not invoked | none | none | not-run | none | CURRENT | `TIMING_RECORD_STALE` | 3 |
| TR-06 | each | present-fresh: `run_created_at` exactly 604800 s before the clock | 360 | pass | none | T6 | pass | none | T6 | `TIER_T6` | 0 |
| TR-07 | each | not-on-main: ancestry seam exits 1 | null | not invoked | none | none | not-run | none | CURRENT | `TIMING_RECORD_NOT_ON_MAIN` | 3 |
| TR-08 | pester | not-on-main: ancestry seam exits 128 | null | not invoked | none | none | not-run | none | CURRENT | `TIMING_RECORD_NOT_ON_MAIN` | 3 |
| TR-09 | pester | not-on-main: `branch` is `release` | null | not invoked | none | none | not-run | none | CURRENT | `TIMING_RECORD_NOT_ON_MAIN` | 3 |
| TR-10 | pester | not-on-main: `event` is `pull_request` | null | not invoked | none | none | not-run | none | CURRENT | `TIMING_RECORD_NOT_ON_MAIN` | 3 |
| TR-11 | pester | not-on-main: `workflow` is not `CI` | null | not invoked | none | none | not-run | none | CURRENT | `TIMING_RECORD_NOT_ON_MAIN` | 3 |
| TR-12 | pester | stale and not on main (both conditions) | null | not invoked; ancestry seam not invoked | none | none | not-run | none | CURRENT | `TIMING_RECORD_STALE` | 3 |
| TR-13 | pytest | present-fresh, mapped suite absent from `suites` | null | not invoked | none | none | not-run | none | CURRENT | `SUITE_NOT_MAPPED` | 3 |
| TR-14 | bats (`-Suite bats`) | present-fresh, suite has no mapping | null | not invoked | none | none | not-run | none | CURRENT | `SUITE_NOT_MAPPED` | 3 |
| TR-15 | each | not read: `config/test-cadence.json` absent | null | not invoked | none | none | not-run | none | CURRENT | `TIER_CONFIG_MISSING` | 3 |

Adversarial rows (`pester` unless stated; each yields the stated result for the whole call):

| ID | Input | Record state | Effective | Reason | Exit |
|---|---|---|---|---|---|
| TA-01 | `seconds` is `-1` | unparseable | CURRENT | `TIMING_RECORD_UNPARSEABLE` | 3 |
| TA-02 | `seconds` is `240.5` (non-integer) | unparseable | CURRENT | `TIMING_RECORD_UNPARSEABLE` | 3 |
| TA-03 | `seconds` is the string `"240"` | unparseable | CURRENT | `TIMING_RECORD_UNPARSEABLE` | 3 |
| TA-04 | `seconds` is `null` | unparseable | CURRENT | `TIMING_RECORD_UNPARSEABLE` | 3 |
| TA-05 | `seconds` is `true` | unparseable | CURRENT | `TIMING_RECORD_UNPARSEABLE` | 3 |
| TA-06 | `seconds` is `86401` | unparseable | CURRENT | `TIMING_RECORD_UNPARSEABLE` | 3 |
| TA-07 | suite key `pester` occurs twice in `suites` | unparseable | CURRENT | `TIMING_RECORD_UNPARSEABLE` | 3 |
| TA-08 | suite keys `pester` and `Pester` both present | unparseable | CURRENT | `TIMING_RECORD_UNPARSEABLE` | 3 |
| TA-09 | unknown suite key `mocha` in `suites` | unparseable | CURRENT | `TIMING_RECORD_UNPARSEABLE` | 3 |
| TA-10 | `-Suite mocha` (unknown to the launcher) | not evaluated | none | invalid input; `suites` empty, `errors` non-empty | 2 |
| TA-11 | `-Suite pester,pester` (duplicated argument) | not evaluated | none | invalid input | 2 |
| TA-12 | `-Suite Pester` (suite names are compared ordinally and case-sensitively) | not evaluated | none | invalid input | 2 |
| TA-13 | `recorded_at` one second after the clock reading (future) | unparseable | CURRENT | `TIMING_RECORD_UNPARSEABLE` | 3 |
| TA-14 | `run_created_at` one second after the clock reading (future) | unparseable | CURRENT | `TIMING_RECORD_UNPARSEABLE` | 3 |
| TA-15 | `recorded_at` earlier than `run_created_at` | unparseable | CURRENT | `TIMING_RECORD_UNPARSEABLE` | 3 |
| TA-16 | `run_created_at` without the `Z` designator | unparseable | CURRENT | `TIMING_RECORD_UNPARSEABLE` | 3 |
| TA-17 | `head_sha` of 39 characters, or containing a non-hexadecimal character | unparseable | CURRENT | `TIMING_RECORD_UNPARSEABLE` | 3 |
| TA-18 | suite `seconds` 300 with `jobs[].seconds` maximum 299 | unparseable | CURRENT | `TIMING_RECORD_UNPARSEABLE` | 3 |
| TA-19 | `jobs` is an empty array | unparseable | CURRENT | `TIMING_RECORD_UNPARSEABLE` | 3 |
| TA-20 | a job `seconds` is negative | unparseable | CURRENT | `TIMING_RECORD_UNPARSEABLE` | 3 |
| TA-21 | `run_id` is `0` | unparseable | CURRENT | `TIMING_RECORD_UNPARSEABLE` | 3 |
| TA-22 | record run older than the branch merge base (its `head_sha` is an ancestor of the merge base and of `origin/main`), fresh, `seconds` 360, diagnostic pass | present-fresh | T6 | `TIER_T6` | 0 |
| TA-23 | `-Runtime` absent, or `-Runtime copilot` | not evaluated | none | invalid input | 2 |
| TA-24 | `-ChildCi` value other than `full` or `integration_only` | not evaluated | none | invalid input | 2 |
| TA-25 | `-RecordPath` or `-ConfigPath` is an absolute path | not evaluated | none | invalid input | 2 |
| TA-26 | `-RecordPath` or `-ConfigPath` contains a `..` segment | not evaluated | none | invalid input | 2 |
| TA-27 | `config/test-cadence.json` present but not valid against its schema | not evaluated | none | invalid input; the caller applies `CURRENT` to every suite and records the error | 2 |

### Freeze Rule (rule FR)

- FR-1: The orchestrator resolves the tier once per orchestration, before delegating the planner, and passes one line `Runtime tiers: <suite>=<effective cadence>, ...` in the planner prompt. The tier is binding for that plan; the executor does not re-resolve. A planner prompt without that line means `CURRENT` for every suite.
- FR-2: The tier evidence file is written to the feature folder's `evidence/baseline/` directory, named with the prefix `test-cadence-tier.`, the clock-read timestamp of the `evidence-and-timestamp-conventions` skill, and the extension `.md`. It carries `Timestamp:`, `Command:`, `EXIT_CODE:`, and `Output Summary:` with the run id, per-suite seconds, diagnostic result and reasons, measured tier, caps applied, effective cadence, and reason code.
- FR-3: The cadence applies per suite. A suite at `CURRENT` keeps the #1228 cadence even when another suite in the same item is at `T4` or `T6`. Static stages (format, lint, type check, architecture, contract checks) are unchanged by every tier.

## Inputs / Outputs

- Inputs: `config/test-cadence.json`; the timing record `artifacts/test-cadence/ci-timings.json`; `gh` output for CI runs, jobs, and artifacts; `git merge-base` output; downloaded CI artifacts under `artifacts/test-cadence/` in subdirectories named for the run id and suite; the launcher's lane classifier over `config/test-execution-policy.json`; the launcher run-scope record of each suite under `artifacts/test-execution/`.
- Outputs: JSON result objects on standard output (rule RO); with `-Format evidence`, the evidence Markdown body instead; exit codes (rule EX). The caller writes evidence files; the commands write only the timing record (`refresh`) and downloads under `artifacts/test-cadence/`.
- Config keys and defaults (`config/test-cadence.json`, `schema_version` 1): `boundaries.t0MaxSeconds` 120, `boundaries.diagnosticMinSeconds` 180, `boundaries.t4MinSeconds` 240, `boundaries.t6MinSeconds` 360, `maxRuntimeSeconds` 86400, `staleAfterSeconds` 604800, `outlier.medianMultiplier` 10, `outlier.floorSeconds` 60, `scopedRestart.maxChangedFiles` 10, `scopedRestart.fullPassTriggers` (the pattern lists of rule SR-4), and, in each entry of the `suites` object (keyed by suite name), `jobNamePrefixes`, `junitArtifacts`, and `perFileCoverageArtifact` (string or null).
- Versioning: the config file is repository-local and not bundled. A destination repository without it resolves every suite to `CURRENT` with reason `TIER_CONFIG_MISSING`, so pushed-down behavior is unchanged until a destination opts in.

## API / CLI Surface

Entry script `Invoke-TestCadence.ps1` (sources in `.agents/skills/test-execution-policy/scripts/`), invoked by the orchestrator through Bash and by the executor through `sh` launching `pwsh -NoProfile -File .claude/skills/test-execution-policy/scripts/Invoke-TestCadence.ps1 <command>`.

| Command | Parameters | Purpose |
|---|---|---|
| `refresh` | `-RecordPath`, `-ConfigPath` | Write the timing record from the newest qualifying green `main` run (rule TR-3). |
| `resolve` | `-Suite` (one or more), `-Runtime claude\|codex` (required), `-ChildCi full\|integration_only` (default `full`), `-FastMode`, `-RecordPath`, `-ConfigPath`, `-Format json\|evidence` | Return the tier and cadence per suite (rules TB, CP, TR). |
| `diagnose` | `-Suite`, `-RunId`, `-ConfigPath`, `-Format` | Run the three diagnostic checks (rule DG). |
| `baseline` | `-Suite`, `-ConfigPath`, `-Format` | Locate and read the CI merge-base baseline (rule BL). |
| `compare` | `-Suite`, `-BaselineEvidence`, and either `-HeadRunId` (CI run) or `-HeadLocal` (local coverage outputs), `-Format` | Compare head results with the baseline (rules BL-5, T6-3). |
| `restart-decision` | `-ChangedPath` (zero or more repository-relative paths), `-MergeOccurred`, `-Doubt`, `-FeatureFolder`, `-ConfigPath` | Return `scoped` or `full` (rule SR). |

Every path parameter is repository-relative. An absolute path or a `..` segment is invalid input.

### Result Objects (rule RO, normative)

Every command prints exactly one JSON object. Common fields:

| Field | Type | Allowed values |
|---|---|---|
| `schema_version` | integer | `1` |
| `command` | string | `refresh`, `resolve`, `diagnose`, `baseline`, `compare`, `restart-decision` |
| `exit_code` | integer | the code the process exits with (rule EX) |
| `errors` | array of string | empty unless `exit_code` is 2; never contains an absolute path |

`refresh`:

| Field | Type | Allowed values |
|---|---|---|
| `run_id` | integer or null | positive integer; null when no record was written |
| `record_written` | boolean | `true` only on exit 0 |
| `reason` | string | `REFRESH_OK`, `REFRESH_NO_QUALIFYING_RUN`, `REFRESH_GH_FAILED` |

`resolve` (top level):

| Field | Type | Allowed values |
|---|---|---|
| `resolved_at` | string | ISO 8601 UTC from the clock seam |
| `config_state` | string | `present`, `missing` |
| `record_state` | string | `present-fresh`, `missing`, `stale`, `unparseable`, `not-on-main`, `not-read` |
| `record_detail` | string or null | the failing TR-6 condition, or null |
| `run_id` | integer or null | from the record when `present-fresh` |
| `inputs` | object | `runtime` (`claude`, `codex`), `child_ci` (`full`, `integration_only`), `fast_mode` (boolean) |
| `suites` | array of suite result | in `-Suite` order; empty on exit 2 |

`resolve` suite result:

| Field | Type | Allowed values |
|---|---|---|
| `suite` | string | a launcher suite name: `pester`, `pytest`, `jest`, `jest-extension`, `mstest`, `bats` |
| `seconds` | integer or null | 0 to 86400; null unless `record_state` is `present-fresh` and the suite is in the record |
| `measured_tier` | string | `T0`, `T2`, `T4`, `T6`, `none` |
| `diagnostic_required` | boolean | `true` when `seconds >= 180` |
| `diagnostic` | string | `pass`, `fail`, `not-run` |
| `diagnostic_reasons` | array of string | the failing or not-run check reasons of rule DG; empty otherwise |
| `caps_applied` | array of string | ordered subset of `CAP_CODEX_RUNTIME`, `CAP_CHILD_CI_INTEGRATION_ONLY`, `CAP_FAST_MODE`, `CAP_NO_CI_PER_FILE_COVERAGE` |
| `effective_cadence` | string | `CURRENT`, `T4`, `T6` |
| `cadence` | object | `phase_gates` (`selection`), `phase0_baseline` (`local-full`, `ci-merge-base`), `final_qa` (`local-full`, `local-full-scoped-restart`, `local-selection-ci-gate`) |
| `reason` | string | `TIER_T0`, `TIER_T2`, `TIER_T4`, `TIER_T6`, `TIER_T6_CAPPED`, `DIAGNOSTIC_FAILED`, `DIAGNOSTIC_NOT_RUN`, `TIMING_RECORD_MISSING`, `TIMING_RECORD_UNPARSEABLE`, `TIMING_RECORD_STALE`, `TIMING_RECORD_NOT_ON_MAIN`, `SUITE_NOT_MAPPED`, `TIER_CONFIG_MISSING` |

`diagnose`:

| Field | Type | Allowed values |
|---|---|---|
| `run_id` | integer | the run the artifacts come from |
| `suites` | array | one diagnostic suite result per `-Suite` |
| suite `.suite` | string | launcher suite name |
| suite `.status` | string | `pass` (all checks pass), `fail` (any check fails), `not-run` (artifacts unavailable) |
| suite `.reason` | string | `DIAGNOSTIC_PASSED`, `DIAGNOSTIC_FAILED`, `DIAGNOSTIC_ARTIFACTS_UNAVAILABLE` |
| suite `.local_run_scope` | object or null | `scope` (`full`, `selection`), `started_utc`, `completed_utc` from the launcher run-scope record; informational, never changes `status` |
| suite `.checks` | array of exactly the three checks, in order `parallel`, `lanes`, `outliers` | |
| check `.check` | string | `parallel`, `lanes`, `outliers` |
| check `.status` | string | `pass`, `fail`, `not-run` |
| check `.reason` | string | `parallel`: `PARALLEL_OK`, `DIAGNOSTIC_SINGLE_WORKER`, `DIAGNOSTIC_NO_JUNIT`; `lanes`: `LANES_OK`, `DIAGNOSTIC_LANE_IN_UNIT_RUN`, `DIAGNOSTIC_UNMAPPED_FILE`, `DIAGNOSTIC_NO_JUNIT`; `outliers`: `OUTLIERS_OK`, `DIAGNOSTIC_OUTLIER`, `DIAGNOSTIC_NO_JUNIT`; any check: `DIAGNOSTIC_ARTIFACTS_UNAVAILABLE` |
| check `.files` | array of object | `path` (repository-relative), plus `lane` (`integration`, `golden`) for `lanes` and `seconds` (number) for `outliers` |
| check `.worker_count` | integer or null | `parallel` only |
| check `.shard_count` | integer or null | `parallel` only; from `shard-files.json`, informational |
| check `.median_seconds` | number or null | `outliers` only |
| check `.threshold_seconds` | number or null | `outliers` only: `max(10 x median_seconds, 60)` |

`baseline`:

| Field | Type | Allowed values |
|---|---|---|
| `merge_base` | string | 40 or 64 lowercase hexadecimal characters |
| suite `.suite` | string | launcher suite name |
| suite `.source` | string | `ci-merge-base`, `local-fallback` |
| suite `.reason` | string | `CI_BASELINE_OK`, `CI_BASELINE_UNAVAILABLE` |
| suite `.detail` | string or null | `BASELINE_NO_GREEN_RUN`, `BASELINE_ARTIFACT_EXPIRED`, `BASELINE_ARTIFACT_MISSING`, `BASELINE_COVERAGE_ABSENT`, `BASELINE_UNPARSEABLE`, null |
| suite `.run_id` | integer or null | |
| suite `.tests_passed`, `.tests_failed` | integer or null | |
| suite `.repo_line_coverage` | number or null | percent, two decimals |
| suite `.repo_branch_coverage` | number or null | percent; null for `pester` (Pester measures no branch coverage) |
| suite `.files` | array of object | `path` (repository-relative), `line_coverage` (number), `branch_coverage` (number or null) |

`compare`:

| Field | Type | Allowed values |
|---|---|---|
| `head_source` | string | `ci-run`, `local` |
| `head_run_id` | integer or null | set when `head_source` is `ci-run` |
| suite `.status` | string | `pass`, `fail`, `not-run` |
| suite `.reasons` | array of string | `COMPARE_OK`, `COMPARE_NEW_FAILURE`, `COMPARE_FILE_COVERAGE_DROP`, `COMPARE_REPO_COVERAGE_DROP`, `COMPARE_BELOW_THRESHOLD`, `COMPARE_ARTIFACT_MISSING` |
| suite `.findings` | array of object | `path` (repository-relative or `repo-wide`), `rule`, `baseline` (number or null), `head` (number) |

`restart-decision`:

| Field | Type | Allowed values |
|---|---|---|
| `decision` | string | `scoped`, `full` |
| `changed_file_count` | integer | tracked changed files outside `-FeatureFolder` |
| `max_changed_files` | integer | from config, default 10 |
| `triggers` | array of object | `trigger` (`MERGE_OR_REBASE`, `SHARED_TEST_SUPPORT`, `MANIFEST`, `LOCKFILE`, `TOOL_CONFIG`, `WORKFLOW`, `MULTI_LANGUAGE`, `FILE_COUNT`, `EXECUTOR_DOUBT`), `files` (array of repository-relative paths) |

### Exit Codes (rule EX, normative)

| Command | 0 (success) | 1 (check failed) | 2 (invalid input) | 3 (fallback) |
|---|---|---|---|---|
| `refresh` | record written | not used | invalid parameter or config | no qualifying run, or `gh` failed; record unchanged |
| `resolve` | every suite reason is `TIER_T0`, `TIER_T2`, `TIER_T4`, `TIER_T6`, `TIER_T6_CAPPED`, or `DIAGNOSTIC_FAILED` | not used | rows TA-10, TA-11, TA-12, TA-23 to TA-27 | any suite reason is `TIMING_RECORD_MISSING`, `TIMING_RECORD_UNPARSEABLE`, `TIMING_RECORD_STALE`, `TIMING_RECORD_NOT_ON_MAIN`, `SUITE_NOT_MAPPED`, `DIAGNOSTIC_NOT_RUN`, or `TIER_CONFIG_MISSING` |
| `diagnose` | every suite `pass` | any suite `fail` | invalid parameter or config | any suite `not-run` and none `fail` |
| `baseline` | every suite `ci-merge-base` | not used | invalid parameter or config | any suite `local-fallback` |
| `compare` | every suite `pass` | any suite `fail` | invalid parameter, or baseline evidence unreadable | any suite `not-run` (`COMPARE_ARTIFACT_MISSING`) and none `fail` |
| `restart-decision` | decision returned | not used | absolute path, `..` segment, or invalid config | not used |

When several codes apply, the precedence is 2, then 1, then 3, then 0. A caller that receives exit 2 from `resolve` applies `CURRENT` to every suite and records the errors in the tier evidence.

## Diagnostic (rule DG)

- DG-1: `diagnose` runs for each suite whose `seconds >= 180`, against the artifacts of the same run as the timing record, downloaded with `gh run download` into `artifacts/test-cadence/`. It reads no clock for its checks and runs no test.
- DG-2 Parallel: `worker_count` is the number of shard JUnit files of the suite with `tests > 0` (`pester`: the `pester-junit.xml` file of each PoshQC shard test-results artifact; `pytest`: the shard JUnit file of each Python coverage shard artifact; artifact names are the `junitArtifacts` config value of the suite). The check passes when `worker_count > 1`; `worker_count` of 1 or 0 fails with `DIAGNOSTIC_SINGLE_WORKER`. A suite with no configured JUnit artifact, or whose downloaded artifacts hold no JUnit file, fails with `DIAGNOSTIC_NO_JUNIT` (both Jest suites today).
- DG-3 Lanes: the lane file set comes from the launcher's lane classifier (`Get-TestExecutionPolicy` and `Get-TestExecutionExcludedLane`) over the `lanes` of `config/test-execution-policy.json`. A file is in the integration lane when its file name ends with one of `fileNameSuffixes`, compared case-insensitively (the classifier uses an ordinal ignore-case comparison, verified at spec time). A static read through a reader seam adds files tagged `-Tag 'Integration'` or `-Tag 'Golden'` (Pester) or marked `pytest.mark.integration` or `pytest.mark.golden` (pytest). The check intersects the lane set with the files of the CI JUnit (Pester `testsuite` names; pytest `testcase` `classname` mapped to a module path). It passes when the intersection is empty and fails with `DIAGNOSTIC_LANE_IN_UNIT_RUN`, naming each file and its lane. A JUnit entry that cannot be mapped to a repository-relative path fails the check with `DIAGNOSTIC_UNMAPPED_FILE`.
- DG-4 Outliers: per-file time is the Pester `testsuite` `time`, or for pytest the sum of `testcase` `time` per module. `median_seconds` is the median of the per-file times (the mean of the two middle values for an even count). A file is an outlier when its time is strictly greater than `max(10 x median_seconds, 60)`; a file at exactly the threshold is not an outlier. The check fails with `DIAGNOSTIC_OUTLIER`, naming each outlier and its time.
- DG-5: a download failure, an expired artifact, or a `gh` failure gives suite status `not-run` with `DIAGNOSTIC_ARTIFACTS_UNAVAILABLE`; `resolve` then reports `DIAGNOSTIC_NOT_RUN` and `CURRENT`.
- DG-6 Expected result today: CI runs the unit shards without the local lane exclusion, and integration-suffix files exist under the CI scan roots, so the lanes check is expected to fail for `pester` and `pytest`; the recorded PoshQC shard weights show Pester files above 60 seconds, so the outliers check is expected to fail for `pester`. No tier relaxes a requirement in this repository until those causes are fixed.
- DG-7 Potential entry: the item creates `.dev/potential/2026-11-28-ci-lane-separation-and-outlier-tests.md`, which describes the two causes (integration-lane test files executed by the CI unit jobs, because the CI shard steps pass no lane exclusion; Pester test files whose CI time exceeds the outlier threshold), names the files the diagnostic reports at execution time, and proposes CI lane separation and fixes to the slow files. This item does not change CI lanes or slow tests (decision DEC-13).

## CI Merge-Base Baseline (rule BL)

- BL-1: Applies to a suite whose effective cadence is `T4` or `T6`. `baseline` computes `git merge-base origin/main HEAD`, lists `CI` runs for that commit, and selects the newest `push` run with `status` `completed`, `conclusion` `success`, `headSha` equal to the merge base, and a `CI full run` job that concluded `success`.
- BL-2: Artifacts per suite: `pester` reads `poshqc-test-results` (the per-shard Pester JUnit files it holds for pass and fail counts; `powershell-coverage.koverage.xml` for per-file line coverage with repository-relative paths). `pytest` reads the JUnit file of each Python coverage shard artifact for counts and the new `python-coverage` artifact (`coverage.json`) for per-file line and branch coverage. Jest suites have no CI artifact and always fall back.
- BL-3: Fallbacks, each giving `source` `local-fallback`, `reason` `CI_BASELINE_UNAVAILABLE`, and a local `Phase 0 baseline` run of that suite through the launcher: no green full run on the exact merge-base commit (`BASELINE_NO_GREEN_RUN`); an artifact past retention (`BASELINE_ARTIFACT_EXPIRED`); an artifact absent from the run (`BASELINE_ARTIFACT_MISSING`); the per-file coverage file absent (`BASELINE_COVERAGE_ABSENT`); a file that does not parse (`BASELINE_UNPARSEABLE`). `pytest` falls back until the first `main` run that carries the `python-coverage` artifact.
- BL-4: Evidence: one file per suite in the feature folder's `evidence/baseline/` directory, named with the prefix `ci-baseline.`, the suite name, a `.`, the clock-read timestamp, and `.md`, with `Command:` (the `Invoke-TestCadence.ps1 baseline` line), `EXIT_CODE:`, and `Output Summary:` holding run id, merge base, pass and fail counts, repository-wide coverage, and the coverage of each in-scope file. A fallback records the reason and then the local baseline run artifact as today. Raw downloads stay under `artifacts/test-cadence/`, which is not an evidence location.
- BL-5: The final-QA comparison against this baseline is unchanged in kind: no new failing test, no per-file or repository-wide coverage drop against the baseline, the policy coverage thresholds still apply, and new files are judged against the thresholds. At `T4` the comparison runs on the full confirmation pass (rule SR-6).
- BL-6: The `.github/workflows/_quality-checks.yml` combine job gains the step `Upload combined Python coverage`, which uploads artifact `python-coverage` with `coverage.xml` and `artifacts/python/coverage.json`, gated on `inputs.run-heavy`.

## 6-Minute Tier (rule T6)

- T6-1: No local full test run in the final QA loop. The local test step runs the selection of changed code (the union of the task-check selection rule of `## Test Cadence (Mandatory)` over the branch diff from the merge base) through the launcher in coverage mode, so the review coverage hook receives a `selection` run-scope record. Static steps run as today.
- T6-2: The CI run on the PR head is the full run and the coverage gate.
- T6-3: `.claude/skills/orchestrate/SKILL.md`, `## Step S9 — CI Green Gate`, gains one new paragraph labelled `Runtime-tier coverage gate (issue #1244):`, inserted after the `CI-dependent acceptance criteria:` paragraph and before the paragraph that begins `DONE is not written while`. It states: when the tier evidence records `T6` for a suite, after step 5 observes `ci_gate.conclusion == "success"`, S9 runs `Invoke-TestCadence.ps1 compare -HeadRunId` over the PR-head run's coverage artifacts and the baseline evidence (rule BL), writes the comparison evidence to the feature folder's `evidence/qa-gates/` directory, named with the prefix `ci-coverage-gate.`, the clock-read timestamp, and `.md`, and records `step9_status: "passed"` only when `compare` exits 0. A `compare` exit 1 is a synthetic Blocking finding handled by `## Remediation Loop — CI-Failure Handling`. A `compare` exit 3 on a completed run (`COMPARE_ARTIFACT_MISSING`) is also a synthetic Blocking finding, and its remediation runs the local full run with coverage for that suite as the coverage gate. No checkpoint key is added.
- T6-4: `.claude/skills/orchestrate/SKILL.md`, `## Delegation Model`, gains a new subsection `### Runtime Tier Before Planning (issue #1244)` before `## Preparation Mode`: the orchestrator runs `refresh` and `resolve`, writes and commits the tier evidence (rule FR-2), and passes the `Runtime tiers:` line (rule FR-1).
- T6-5: `.claude/skills/feature-review-workflow/SKILL.md` and `.agents/skills/feature-review-workflow/SKILL.md`, `## Ordered Procedure`, gain one sentence: for a suite at `T6`, repository-wide coverage totals come from the `ci-coverage-gate` evidence, and a local `selection` coverage file supplies per-file figures only.

## Scoped Restart and Confirmation Pass (rule SR, absorbs #1095)

- SR-1: Applies to a suite at effective cadence `T4` only. `CURRENT` keeps the full restart from step 1; `T6` has no local full run (rule T6-1).
- SR-2: The first final-QA pass is a full pass. After a failure or an auto-fix, the executor fixes the cause and runs a scoped pass: format and lint on the changed files, type check, then the failed tests plus the task-check selection of the files changed since the last full pass (mirrored tests; every test file that imports, dot-sources, or names a changed module or file; for a changed Markdown or configuration path, the contract tests that read it). A scoped pass measures no coverage.
- SR-3: Before each scoped pass the executor calls `restart-decision`; a `full` decision replaces the scoped pass with a full pass.
- SR-4 Full-pass triggers (any match gives `full`; `triggers` lists every match with its files):
  - `MERGE_OR_REBASE`: a merge or rebase since the last full pass brought changes from another branch (`-MergeOccurred`).
  - `SHARED_TEST_SUPPORT`: a changed path under `tests/fixtures/` or `src/test-support/`, a file named `conftest.py`, or a test helper module listed in config.
  - `MANIFEST`: `pyproject.toml`, `package.json`, or a PowerShell module manifest (`.psd1`).
  - `LOCKFILE`: `poetry.lock` or `package-lock.json`.
  - `TOOL_CONFIG`: a `.json` file directly under `config/`, `jest.config.cjs`, or a file under `scripts/powershell/PoshQC/settings/`.
  - `WORKFLOW`: a file under `.github/workflows/`.
  - `MULTI_LANGUAGE`: changed files in more than one of PowerShell (`.ps1`, `.psm1`, `.psd1`), Python (`.py`), and TypeScript (`.ts`, `.tsx`, `.mts`, `.cts`).
  - `FILE_COUNT`: more than N = 10 changed tracked files outside the feature folder. 10 files gives `scoped`; 11 gives `full`.
  - `EXECUTOR_DOUBT`: `-Doubt`, the executor's judgment that a scoped pass may miss an effect.
- SR-5: Paths are compared case-insensitively after normalization to forward slashes. An empty `-ChangedPath` list is valid and, with no other trigger, gives `scoped`.
- SR-6: After the scoped passes are clean, one full confirmation pass runs on the tree that goes to review. Coverage thresholds and the baseline comparison are evaluated only there. A failure in the confirmation pass restarts the cycle (fix, scoped passes, confirmation pass). A change to any file outside the feature folder's `evidence/` directory after the confirmation pass requires a new confirmation pass.
- SR-7 Evidence fields on each final-QA test artifact: `Pass type:` (`full`, `scoped`, `confirmation`, or `selection` for the `T6` local step), `Tier:` (effective cadence), `Restart reason:` (the failure or rewrite that caused the pass, or `none`), `Trigger files:` (the `restart-decision` trigger files, or `none`), `Duration seconds:` (integer, from the clock).
- SR-8: Plan templates carry the confirmation-pass instruction (rule SF-4), and the contract test pins it per template. No plan validator or hook rejects a plan mechanically (decision DEC-16).
- SR-9 Pilot: the #1095 pilot over later items is out of scope. It is recorded later as a non-blocking follow-up measurement read from `stage_timing` and the `Pass type` evidence of the first `T4` orchestrations, compared with the #1034 count of full passes, and is named as a revert signal of entry 0016.

## Surfaces (rule SF)

- SF-1 Generated outputs come from one run of `scripts/harness-generation/Invoke-HarnessGeneration.ps1` after the source edits, and one run of the existing Codex variant generator `scripts/dev_tools/generate_codex_agent_variants.py` (run, not edited), each followed by its `-Check` or `--check` mode reporting no drift.
- SF-2 Sources edited by hand:
  - `.claude/skills/atomic-plan-contract/SKILL.md` and `.agents/skills/atomic-plan-contract/SKILL.md`: replace the `**Final QA loop (unchanged).**` bullet of `## Test Cadence (Mandatory)` with a bullet that keeps the token `runs only at the `Phase 0 baseline` and in the final QA loop` true by stating that at `T6` the full run of the final QA loop is the CI run on the PR head; append `### Runtime Tiers` at level three inside that section (tier table, diagnostic, caps, freeze rule, evidence names, and precedence over `## Phase 0 Requirements`, `## Short-Path Minimal Plan Contract`, `## Coverage Evidence Contract`, and `## Final QA Loop` for a suite at `T4` or `T6`); in `## Final QA Loop (Required for Code/Test Changes)` keep the restart sentence and add a sentence that for a suite at the 4-minute tier the restart is a scoped pass followed by one full confirmation pass, as `### Runtime Tiers` states.
  - `.agents/skills/execution-environment/SKILL.md`: a new final section `## Runtime-Tiered Test Cadence` after `## Test Execution Policy`; one appended clause in the `quality-checks7` bullet of `## CI Shape and Required Checks` naming the `python-coverage` artifact; one bullet in `## Contract Tests That Pin Mirrored Files` naming the new contract test.
  - `.agents/skills/test-execution-policy/SKILL.md`: a new section describing `Invoke-TestCadence.ps1` and its commands.
  - `.agents/skills/evidence-and-timestamp-conventions/SKILL.md`, `### Baseline Evidence Output Summary (Required)`: one added sentence that at `T4` and `T6` the baseline artifact is the CI baseline evidence of rule BL-4, or the local run on fallback.
  - `scripts/harness-generation/sources/rules/general-code-change.md`, `## Mandatory Toolchain Loop`: one added sentence after the restart sentence referencing the 4-minute-tier scoped restart.
  - `AGENTS.md`, `## Mandatory Toolchain Loop`: one added sentence after the restart sentence, with the same meaning.
  - `scripts/harness-generation/sources/agents/atomic-executor.md`, `## Toolchain Commands`: one added sentence on the CI baseline, scoped restart, and `T6` selection run. `scripts/harness-generation/sources/agents/atomic-planner.md`, `## Plan Structure` and `## Requirements`: plan tasks follow the `Runtime tiers:` line, and a `T4` plan carries a confirmation-pass task. Each insertion is anchored by text unique in the file.
  - `.claude/skills/orchestrate/SKILL.md`: the paragraph of rule T6-3 and the subsection of rule T6-4.
  - `.claude/skills/feature-review-workflow/SKILL.md` and `.agents/skills/feature-review-workflow/SKILL.md`: the sentence of rule T6-5.
  - `.dev/templates/bug/plan.yyyy-MM-ddTHH-mm.md`, `.dev/templates/feature/plan.yyyy-MM-ddTHH-mm.md`, `.dev/templates/refactor/plan.yyyy-MM-ddTHH-mm.md`: one paragraph beginning `**Runtime tier rule:**` on the runtime tier and the `T4` confirmation pass, placed directly before the `## Pre-Mortem` heading (decision DEC-35).
  - `.github/workflows/_quality-checks.yml`: the upload step of rule BL-6.
  - `extensions/drm-copilot/resources/claude-customizations/pack-manifests/core.json` and `extensions/drm-copilot/resources/codex-and-agents-customizations/pack-manifests/core.json`: an entry for each new script (decision DEC-30).
  - `.dev/engineering/process-reductions/README.md`: the 0016 index row.
- SF-3 Files created by hand:
  - `config/test-cadence.json`
  - `.agents/skills/test-execution-policy/scripts/TestCadenceTier.psm1` (record parse and validity, boundary table, caps, restart decision; pure functions)
  - `.agents/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1` (JUnit parse, parallel, lanes, and outliers checks)
  - `.agents/skills/test-execution-policy/scripts/TestCadenceCoverage.psm1` (coverage parse, baseline and head comparison)
  - `.agents/skills/test-execution-policy/scripts/Invoke-TestCadence.ps1` (entry and `gh`/`git` wrapper seams; thin wiring)
  - `tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1`
  - `tests/scripts/claude-skills/test-execution-policy/TestCadenceDiagnostic.Tests.ps1`
  - `tests/scripts/claude-skills/test-execution-policy/TestCadenceCoverage.Tests.ps1`
  - `tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1`
  - `tests/scripts/claude-runtime/runtime-tier-wording.Tests.ps1` (contract test over the regenerated wording on every surface of SF-2, SF-5, and SF-6, and over the workflow upload step text)
  - `.dev/engineering/process-reductions/0016-runtime-tiered-test-cadence.md`
  - `.dev/potential/2026-11-28-ci-lane-separation-and-outlier-tests.md`
- SF-4 Generated outputs (written by the generator runs of SF-1):
  - `.claude/skills/execution-environment/SKILL.md`, `extensions/drm-copilot/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md`
  - `.claude/skills/test-execution-policy/SKILL.md`, `extensions/drm-copilot/resources/claude-customizations/.claude/skills/test-execution-policy/SKILL.md`
  - `.claude/skills/test-execution-policy/scripts/TestCadenceTier.psm1`, `.claude/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1`, `.claude/skills/test-execution-policy/scripts/TestCadenceCoverage.psm1`, `.claude/skills/test-execution-policy/scripts/Invoke-TestCadence.ps1`
  - `extensions/drm-copilot/resources/claude-customizations/.claude/skills/test-execution-policy/scripts/TestCadenceTier.psm1`, `extensions/drm-copilot/resources/claude-customizations/.claude/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1`, `extensions/drm-copilot/resources/claude-customizations/.claude/skills/test-execution-policy/scripts/TestCadenceCoverage.psm1`, `extensions/drm-copilot/resources/claude-customizations/.claude/skills/test-execution-policy/scripts/Invoke-TestCadence.ps1`
  - `.claude/skills/evidence-and-timestamp-conventions/SKILL.md`, `extensions/drm-copilot/resources/claude-customizations/.claude/skills/evidence-and-timestamp-conventions/SKILL.md`
  - `.claude/rules/general-code-change.md`, `.agents/skills/general-code-change/SKILL.md`, `.github/instructions/general-code-change.instructions.md`, `extensions/drm-copilot/resources/claude-customizations/.claude/rules/general-code-change.md`, `extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/general-code-change/SKILL.md`, `extensions/drm-copilot/resources/customizations/.github/instructions/general-code-change.instructions.md`
  - `.claude/agents/atomic-executor.md`, `.claude/agents/atomic-planner.md`, `extensions/drm-copilot/resources/claude-customizations/.claude/agents/atomic-executor.md`, `extensions/drm-copilot/resources/claude-customizations/.claude/agents/atomic-planner.md`
  - `.codex/agents/atomic-executor.toml`, `.codex/agents/atomic-planner.toml`, and their bundle copies `extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/agents/atomic-executor.toml`, `extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/agents/atomic-planner.toml`
  - Codex variants from the Codex generator: `.codex/agents/atomic-executor-c1.toml`, `.codex/agents/atomic-executor-c2.toml`, `.codex/agents/atomic-executor-c3.toml`, `.codex/agents/atomic-executor-c3-elevated.toml`, `.codex/agents/atomic-executor-c4.toml`, `.codex/agents/atomic-planner-c1.toml`, `.codex/agents/atomic-planner-c2.toml`, `.codex/agents/atomic-planner-c3.toml`, `.codex/agents/atomic-planner-c3-elevated.toml`, `.codex/agents/atomic-planner-c4.toml`, and the same names under `extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/agents/`
- SF-5 Hand-maintained copies, exactly as the research lists (each re-copied byte-identical from its source):
  - `extensions/drm-copilot/resources/claude-customizations/.claude/skills/atomic-plan-contract/SKILL.md`
  - `extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/atomic-plan-contract/SKILL.md`
  - `extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md`
  - `extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/test-execution-policy/SKILL.md`
  - `extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/test-execution-policy/scripts/TestCadenceTier.psm1`, `extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1`, `extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/test-execution-policy/scripts/TestCadenceCoverage.psm1`, `extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/test-execution-policy/scripts/Invoke-TestCadence.ps1`
  - `extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/evidence-and-timestamp-conventions/SKILL.md`
  - `extensions/drm-copilot/resources/codex-and-agents-customizations/AGENTS.md`
  - `extensions/drm-copilot/resources/claude-customizations/.claude/skills/orchestrate/SKILL.md`
  - `extensions/drm-copilot/resources/claude-customizations/.claude/skills/feature-review-workflow/SKILL.md`, `extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/feature-review-workflow/SKILL.md`
  - `extensions/drm-copilot/resources/feature-templates/bug/plan.yyyy-MM-ddTHH-mm.md`, `extensions/drm-copilot/resources/feature-templates/feature/plan.yyyy-MM-ddTHH-mm.md`, `extensions/drm-copilot/resources/feature-templates/refactor/plan.yyyy-MM-ddTHH-mm.md`
- SF-6 Frozen surfaces: no edit to `.claude/skills/epic-orchestrate/SKILL.md`, `.claude/agents/epic-orchestrator.md`, or any other epic-orchestrate or epic-orchestrator file. The orchestrate edits of rules T6-3 and T6-4 are made to the Claude orchestrate skill and its bundle copy only; Codex runs cap at `T4` (rule CP).
- SF-7 Mergeability with sibling item 3: every edit to a file shared with sibling item 3 (`.claude/skills/orchestrate/SKILL.md` and its bundle copy, `.agents/skills/execution-environment/SKILL.md` and its copies, `.dev/engineering/process-reductions/README.md`) is a new paragraph, bullet, clause, or section, with no reordering, rewording, or deletion of existing text, so the change merges in either order. The S9 paragraph does not edit S9 steps 1 to 7 or the `Child CI opt-out (issue #1233):` paragraph. The README index row conflict with entry 0017 resolves by keeping both rows in number order. If entry 0017 lands first, the executor re-checks before merging that no 0016 block lies inside a 0017 region.
- SF-8 Wording to avoid in new text (forbidden by existing contract tests): `the full unit suite`, `a phase gate or the final QA loop`, `targeted tests`, `Targeted runs are allowed`, `no test suite runs`, `no earlier figure`, `repeat until clean`, `single-process`, `seeded`, `shuffled`. Existing tokens pinned by `tests/scripts/claude-runtime/test-cadence-wording.Tests.ps1` (`restart from step 1`, `one clean pass`, `runs only at the `Phase 0 baseline` and in the final QA loop`) stay true.

## Ledger Entry 0016 (rule LG)

`.dev/engineering/process-reductions/0016-runtime-tiered-test-cadence.md`, in the format of `.dev/engineering/process-reductions/README.md`:

- LG-1 `## Summary`: `reduction: 0016`, `Date: 2026-11-28` (or the UTC landing date), `Issue: #1244`, `Merge commit: pending (PR #N)` with the pull request number, or issue number 1244 as the stand-in that entries 0005, 0011, and 0014 used until back-fill. The summary names the three reductions: R1, the local Phase 0 test-suite run is replaced at `T4` and `T6` by the CI merge-base results (amends the 2026-11-07 ruling recorded in entry 0006: the baseline stays, its producer moves to CI); R2, the final-QA full restart is replaced at `T4` by scoped restarts and one full confirmation pass; R3, the local full final run is removed at `T6`, and the coverage gate moves to the PR-head CI run read by S9. It states that the item closes #1095.
- LG-2 `## Reason and Evidence`: the owner instruction verbatim, decisions D1 to D3, the runtime values of rule RT-3, and the expected diagnostic result of rule DG-6.
- LG-3 `## Files Changed`: every path the item changed, derived as entry 0014 did (item diff against the merge base plus untracked paths, excluding the ledger folder, the feature folder, and the promotion record), each marked source, generated, or byte-identical copy.
- LG-4 `## Prior Text`: one `### Revert Block:` per canonical file and per non-identical copy, with `Current` and `Prior` fences; no stored patch, so that recorded regions stay narrow and disjoint from entry 0017. An additive passage takes a block whose `Prior` is the surrounding text without the insertion. Each `Current` occurs exactly once in its file; where an anchor line occurs twice (the planner source's Claude and Codex sections), the block includes unique surrounding text. Blocks are keyed by the paths the ledger chain reads (`Get-ProcessReductionMappedSource` and `Get-ProcessReductionDerivedSource` in `scripts/dev-tools/ProcessReductionChain.psm1`), as entries 0011 and 0014 key them: every changed path that the chain treats as non-derived gets a block under its own path, and a derived path (a bundle copy, an `.agents` skill equal to its `.claude` twin, a Codex `-c1` to `-c4` or `-c3-elevated` variant) gets none. Hand-edited paths, recorded before generation: `.claude/skills/atomic-plan-contract/SKILL.md`, `scripts/harness-generation/sources/rules/general-code-change.md`, `AGENTS.md`, `scripts/harness-generation/sources/agents/atomic-executor.md`, `scripts/harness-generation/sources/agents/atomic-planner.md`, `.claude/skills/orchestrate/SKILL.md`, `.claude/skills/feature-review-workflow/SKILL.md`, `.github/workflows/_quality-checks.yml`, `extensions/drm-copilot/resources/claude-customizations/pack-manifests/core.json` and `extensions/drm-copilot/resources/codex-and-agents-customizations/pack-manifests/core.json` (both named by `patches/0010-early-dependent-starts.patch`), the plan templates under the keys `docs/features/templates/bug/plan.yyyy-MM-ddTHH-mm.md`, `docs/features/templates/feature/plan.yyyy-MM-ddTHH-mm.md`, and `docs/features/templates/refactor/plan.yyyy-MM-ddTHH-mm.md`, and `.agents/skills/atomic-plan-contract/SKILL.md` and `.agents/skills/feature-review-workflow/SKILL.md` each when the chain treats it as non-derived. Generated outputs, recorded after generation and after the SF-5 copies are re-copied: `.claude/rules/general-code-change.md`, `.agents/skills/general-code-change/SKILL.md`, `.github/instructions/general-code-change.instructions.md`, `.claude/agents/atomic-executor.md`, `.claude/agents/atomic-planner.md`, `.codex/agents/atomic-executor.toml`, `.codex/agents/atomic-planner.toml`, `.claude/skills/execution-environment/SKILL.md`, `.claude/skills/test-execution-policy/SKILL.md`, and `.claude/skills/evidence-and-timestamp-conventions/SKILL.md`; stored patch 0014 has hunks on the first seven, and the chain keys the three skills on their `.claude` paths. No block's `Current` contains a line that the sibling item 3 diff adds or removes, and no 0016 insertion lies inside a sibling hunk, so the entry holds in either merge order with entry 0017 (decision DEC-36).
- LG-5 `## Revert Steps`, the labels of the README, in order: `Apply the blocks`; `Re-copy mirrors and bundles`; `Regenerate Codex variants` (including the generator `--check`); `Restore pinned hashes` (not applicable: no pinned surface is edited); `Restore contract-test literals` (remove `tests/scripts/claude-runtime/runtime-tier-wording.Tests.ps1`); `Run the contract tests`. The revert also deletes the created scripts, their tests, their pack-manifest entries, and `config/test-cadence.json`.
- LG-6 `## Revert Signals`: a regression that a local full final run would have caught reaches CI at `T6`; `T4` confirmation passes fail after clean scoped passes; a CI merge-base baseline differs from a local baseline on the same tree; the diagnostic passes a suite that later shows an outlier; the #1095 pilot measurement (rule SR-9) shows no reduction in full passes.
- LG-7 Index row in `.dev/engineering/process-reductions/README.md`: `| [0016](0016-runtime-tiered-test-cadence.md) | Runtime-tiered test cadence | 2026-11-28 | #1244 | Active |`, after the 0015 row. Entry number 0017 is not used.

## Data & State

- Data transformations and invariants: the tier is a pure function of the validated record, the diagnostic result, and the cap inputs (rules TB, CP); the restart decision is a pure function of the changed paths and flags (rule SR); a suite's `seconds` equals the maximum of its job seconds (rule TR-6).
- Caching or persistence: the timing record and downloads are caches under `artifacts/test-cadence/`; the committed records are the tier, baseline, and coverage-gate evidence files and ledger entry 0016.
- Migration or backfill: none. Existing orchestrations without tier evidence run at `CURRENT`.

## Constraints & Risks (rule CN)

- CN-1 No new Python. The resolver, diagnostic, coverage comparison, and restart decision are PowerShell modules with Pester tests mirrored under `tests/scripts/claude-skills/test-execution-policy/`. External calls use injected seams (`Invoke-TestCadenceGhExe`, `Invoke-TestCadenceGitExe`, `-NowProvider`, a file-reader seam); tests use in-memory JSON and XML text and create no temporary files and no `$global:` state.
- CN-2 Parallel-only test runs. Task checks run selections through the launcher; this item's own `Phase 0 baseline` and final QA loop follow the `CURRENT` cadence, because the tier mechanism is not live until merge.
- CN-3 The full suite runs only at the `Phase 0 baseline` and in the final QA loop.
- CN-4 Evidence is append-only: no evidence file is edited, back-dated, or deleted; timestamps are clock-read.
- CN-5 No absolute host path in any artifact, result object, record, or evidence file; every path is repository-relative.
- CN-6 No hook is bypassed or weakened.
- CN-7 File size: each new module and test file stays below 500 logical lines; the contract test is a new file because `tests/scripts/claude-runtime/test-cadence-wording.Tests.ps1` is near the 700-line advisory tier.
- CN-8 Coverage: the new modules enter the PowerShell coverage population and must meet the line threshold; `Invoke-TestCadence.ps1` stays thin wiring tested through the seams.
- CN-9 The workflow upload step is verified only by a green CI run on the branch head.
- CN-10 Paths in the new modules use forward slashes and `Join-Path`, because the modules run in destination repositories on Linux.

## Implementation Strategy

- Scope: rules RT, TR, TB, CP, FR, DG, BL, T6, SR, SF, LG, CN.
- New functions (names fixed where other rules reference them): `Invoke-TestCadenceGhExe`, `Invoke-TestCadenceGitExe`; tier, diagnostic, coverage, and restart-decision functions exported from the three modules, with names chosen in the plan.
- Dependency changes: none.
- Logging: result objects and evidence files only.
- Rollout: inert in a repository without `config/test-cadence.json`; in this repository the expected diagnostic failure (rule DG-6) keeps every suite at `CURRENT` until the causes in the potential entry are fixed.

## Decisions

Every autonomous decision below takes the recommended option. Owner decisions are marked as such.

- DEC-1 (owner, 2026-11-28): D1 runtime source, D2 CI merge-base baseline at the 4-minute tier, D3 #1095 folded in and closed by this item.
- DEC-2 (owner, 2026-11-28): ledger entry 0016 for this item; 0017 reserved for sibling item 3.
- DEC-3: the #1095 owner-approval acceptance criterion is satisfied by D3.
- DEC-4: runtime is the maximum shard job wall-clock, not a sum and not step duration (research section 1).
- DEC-5: the timing record is an uncommitted cache rebuilt at resolution; a committed record was rejected (refresh churn, staleness, no destination producer).
- DEC-6: staleness is measured from `run_created_at`; more than 604800 seconds is stale, exactly 604800 is fresh.
- DEC-7: ancestry is checked against `origin/main`, not the branch merge base; a fresh record older than the merge base is accepted.
- DEC-8: boundaries `<= 120`, `121 to 239`, `240 to 359`, `>= 360`, diagnostic at `>= 180`, integer seconds.
- DEC-9: outlier threshold `max(10 x median, 60 s)`, strict greater-than; both values are config.
- DEC-10: integration detection uses the lane suffixes of `config/test-execution-policy.json` matched case-insensitively through the launcher's classifier. Verified at spec time that the classifier compares with an ordinal ignore-case `EndsWith`, which resolves research confirmation item 4.
- DEC-11: tags and markers (`Integration`, `Golden`, `pytest.mark.integration`, `pytest.mark.golden`) are added to the lane set by a static read.
- DEC-12: a JUnit entry that cannot be mapped to a repository-relative path fails the lanes check (fail closed).
- DEC-13 (autonomous mode): the diagnostic is expected to fail today; the item creates the potential entry of rule DG-7 instead of fixing CI lanes and slow tests inside this item.
- DEC-14: `per_file_coverage` is added to the timing record schema (a refinement of the research schema) so that the `CAP_NO_CI_PER_FILE_COVERAGE` cap is evaluated from the run itself.
- DEC-15: caps apply only at measured `T6` and cap to `T4`; caps are listed in a fixed order.
- DEC-16 (accepted deviation from the #1095 AC wording): no plan validator or hook rejects a plan that omits a confirmation pass; the plan templates, the planner source, and a contract-test row per template carry the requirement. A mechanical rejection needs the tier as input and would block docs-only and `T0` plans.
- DEC-17: the `python-coverage` artifact is added to the CI combine job, because the shard coverage data carries runner paths.
- DEC-18: suite keys equal the launcher suite names; the root TypeScript suite is `jest` (called jest-root in the delegation brief).
- DEC-19: record validation is whole-record and fail-closed (rule TR-6), including duplicate and case-variant keys and unknown suite keys.
- DEC-20: an upper bound of 86400 seconds per suite value; larger values are unparseable.
- DEC-21 (refinement of the research S9 text): a `compare` exit 3 after the PR-head run completed is a synthetic Blocking finding remediated by a local full run with coverage, rather than a wait, because a completed run publishes no further artifacts.
- DEC-22: `Pass type` gains the value `selection` for the `T6` local test step.
- DEC-23: the launcher run-scope record is read by the diagnostic as informational input only, because it records no worker count.
- DEC-24: `restart-decision` applies only at `T4`; `CURRENT` keeps the full restart.
- DEC-25: the #1095 pilot is out of scope and recorded later (rule SR-9).
- DEC-26: this item's own Phase 0 baseline and final QA loop run at `CURRENT`.
- DEC-27: `refresh` never deletes or partially writes the record.
- DEC-28: the composed research timestamp was replaced by a clock-read stamp; the research file is `2026-11-28T23-01-runtime-tiered-test-cadence-research.md`.
- DEC-29: no acceptance criterion asserts a numeric count, enumeration, or population derived from a repository search, so the research record's `## Numeric Derivation Evidence` (which states none) suffices. The path lists of rule SF are deliverable write lists, not derived counts.
- DEC-30 (open, confirm during execution): whether the Codex pack manifest `extensions/drm-copilot/resources/codex-and-agents-customizations/pack-manifests/core.json` is generated. The plan hand-edits it and runs the Codex generator `--check`; if the generator owns the file, the generator run replaces the hand edit.
- DEC-31 (open, confirm during execution against a downloaded artifact of a green `main` run): the `gh run view --json jobs` field names (`name`, `startedAt`, `completedAt`, `conclusion`) and whether job names carry the caller prefix; the Pester JUnit `testsuite` name format and the pytest `classname` mapping; the `powershell-coverage.koverage.xml` per-file element names; the `coverage.json` layout; pytest per-file times for the outlier calibration. A layout that differs from this spec is recorded as a decision update in the plan, and the parser follows the observed layout without changing any rule of this spec.
- DEC-32 (open, confirm during execution): the file list of sibling item 3, to re-check rule SF-7.
- DEC-33 (autonomous mode, planning): the `python-coverage` artifact is stated in a new bullet placed directly after the `ci.yml` jobs bullet of `## CI Shape and Required Checks` in the execution-environment brief, not as a clause appended to that bullet, because AC-26 requires the diff of a file shared with sibling item 3 to show added lines only. Rule SF-2 is read with this refinement.
- DEC-34 (autonomous mode, planning): every test file of this item dot-sources or imports the generated `.claude/skills/test-execution-policy/scripts/` copies, because `config/poshqc-coverage.json` measures `.claude/skills` and not `.agents/skills`. The plan therefore runs the one generator task after every source edit and before the new Pester tests; a later fix to a mirrored source re-runs that same generator command inside the fixing task, never a hand edit of a generated file.
- DEC-35 (autonomous mode, planning revision): the plan-template instruction of rule SF-2 is a paragraph placed directly before `## Pre-Mortem`, because only the feature template has a `## Implementation Plan (Atomic Tasks)` instruction block and `## Pre-Mortem` is the one heading all three templates share.
- DEC-36 (autonomous mode, planning revision): ledger 0016 revert blocks are keyed by the chain's recorded paths (rule LG-4), including the generated outputs that stored patch 0014 names and the two pack manifests that stored patch 0010 names, because a block keyed only on a harness source leaves the chain to apply the older hunks to text this item changed.
- DEC-37 (autonomous mode, planning revision): between the first hand edit and the task that records the generated-output blocks, the committed-ledger chain tests fail by design; task checks in that window list them as expected failures, and the Phase 1 gate requires them to pass.

## Acceptance Criteria

- [ ] AC-1 (Closes): The pull request description states that it closes #1244 and #1095. (Overview)
- [ ] AC-2 (RT, TR-2, TR-3): `refresh` writes `artifacts/test-cadence/ci-timings.json` with the schema of rule TR-2 from the newest qualifying green `main` run, through the `gh` seam; a Pester test with a mocked seam verifies the record content and that no path or host value is stored.
- [ ] AC-3 (TR-4): `refresh` with no qualifying run or a failing `gh` seam exits 3, writes nothing, and leaves an existing record unchanged; verified by a Pester test.
- [ ] AC-4 (Tier table): `tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1` holds one data-driven `It -ForEach` test whose cases are the rows of `### Normative Tier Table` (boundary, cap, record-state, and adversarial rows, with `each` rows expanded per mapped suite), and every case asserts measured tier, diagnostic, caps applied, effective cadence, cadence object, reason, and exit code as the row states.
- [ ] AC-5 (TB-2): the tier test asserts that the diagnostic seam is not invoked for every row with seconds of 179 or less, including the row whose seam is configured to fail.
- [ ] AC-6 (RO, EX): Pester tests assert, for each command, the field names, types, and allowed values of `### Result Objects` and the exit code of each form in `### Exit Codes` (success, check failed where used, invalid input, fallback), including the precedence 2, then 1, then 3, then 0.
- [ ] AC-7 (DG-2): `diagnose` passes the parallel check when more than one shard JUnit file has tests, and fails with `DIAGNOSTIC_SINGLE_WORKER` or `DIAGNOSTIC_NO_JUNIT` otherwise; verified by Pester cases with in-memory JUnit text.
- [ ] AC-8 (DG-3): `diagnose` fails the lanes check with `DIAGNOSTIC_LANE_IN_UNIT_RUN` for a JUnit file whose name ends with a configured suffix in a different letter case, for a tagged or marked file, and with `DIAGNOSTIC_UNMAPPED_FILE` for an unmappable entry; it passes for a set with no lane file; it obtains the suffixes through the launcher's classifier.
- [ ] AC-9 (DG-4): `diagnose` reports a file strictly above `max(10 x median, 60)` as an outlier, does not report a file exactly at the threshold, and uses the multiplier when the median is above 6 seconds; verified by Pester cases.
- [ ] AC-10 (DG-5): artifact download failure gives suite status `not-run`, `diagnose` exit 3, and `resolve` reason `DIAGNOSTIC_NOT_RUN` with effective cadence `CURRENT`.
- [ ] AC-11 (DG-6, DG-7): the tier evidence of this item's orchestration records the diagnostic result for the suites at or above 180 seconds, and `.dev/potential/2026-11-28-ci-lane-separation-and-outlier-tests.md` exists, describes both causes, and names the files the diagnostic reported; no CI lane or slow test is changed by this item.
- [ ] AC-12 (BL-1 to BL-4): `baseline` selects the green full `push` run on the exact merge-base commit and reports per-file and repository-wide coverage with repository-relative paths; each fallback of rule BL-3 gives `local-fallback`, `CI_BASELINE_UNAVAILABLE`, its `detail` code, and exit 3; verified by Pester cases through the seams.
- [ ] AC-13 (BL-5): `compare` fails with the matching reason for a new failing test, a per-file coverage drop, a repository-wide drop, and a value below the policy threshold, and passes when none occurs; verified by Pester cases.
- [ ] AC-14 (BL-6): `.github/workflows/_quality-checks.yml` uploads artifact `python-coverage` with `coverage.xml` and `artifacts/python/coverage.json` from the combine job, gated on `inputs.run-heavy`; the contract test pins the step, and the branch-head CI run is green.
- [ ] AC-15 (T6-1, T6-2, Cadence Definitions): `### Runtime Tiers` in both atomic-plan-contract sources states that at `T6` there is no local full run, the local test step runs the selection of changed code in coverage mode, and the PR-head CI run is the full run and the coverage gate; the contract test pins this wording.
- [ ] AC-16 (T6-3): `.claude/skills/orchestrate/SKILL.md` carries the `Runtime-tier coverage gate (issue #1244):` paragraph after the `CI-dependent acceptance criteria:` paragraph and before the `DONE is not written while` paragraph, stating the compare call, the evidence location, the `step9_status` rule, and the Blocking-finding route into `## Remediation Loop — CI-Failure Handling`; the contract test pins it, and the existing orchestrate contract tests pass unchanged.
- [ ] AC-17 (T6-4, FR): `.claude/skills/orchestrate/SKILL.md` carries `### Runtime Tier Before Planning (issue #1244)` stating `refresh`, `resolve`, the tier evidence, and the `Runtime tiers:` planner-prompt line; the atomic-planner source states that a prompt without that line means `CURRENT`.
- [ ] AC-18 (T6-5): both feature-review-workflow sources carry the sentence of rule T6-5.
- [ ] AC-19 (SR-1 to SR-5): `restart-decision` returns `full` with the matching trigger and files for each trigger of rule SR-4, returns `scoped` for 10 changed files and `full` for 11, excludes feature-folder files from the count, and rejects an absolute path or `..` segment with exit 2; verified by one Pester case per trigger and per boundary.
- [ ] AC-20 (SR-6, SR-7): `### Runtime Tiers` and `## Final QA Loop (Required for Code/Test Changes)` state the scoped pass without coverage, the single full confirmation pass on the review tree where thresholds and the baseline comparison are evaluated, the cycle restart on its failure, and the evidence fields `Pass type:`, `Tier:`, `Restart reason:`, `Trigger files:`, `Duration seconds:`; the contract test pins them.
- [ ] AC-21 (SR-8): each plan template under `.dev/templates/` and its bundle copy carries the runtime-tier and confirmation-pass instruction, and the contract test has one row per template copy.
- [ ] AC-22 (SR-9): ledger entry 0016 names the #1095 pilot measurement as a revert signal, and the spec and ledger state that the pilot is recorded later from `stage_timing` and evidence.
- [ ] AC-23 (SF-1, SF-4, SF-5): after the source edits, `scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check` and the Codex generator `--check` report no drift, and the bundle-parity, push-down resource, pack-manifest completeness, and pack-manifest dependency-closure contract tests pass.
- [ ] AC-24 (SF-2, SF-8): the new wording appears on the surfaces of rule SF-2 and avoids every token of rule SF-8; `tests/scripts/claude-runtime/test-cadence-wording.Tests.ps1`, `parallel-gate-wording.Tests.ps1`, `planning-contract-wording.Tests.ps1`, and the execution-environment brief contract tests pass without edits.
- [ ] AC-25 (SF-6): the branch diff contains no change to `.claude/skills/epic-orchestrate/SKILL.md`, `.claude/agents/epic-orchestrator.md`, or any other epic-orchestrate or epic-orchestrator file, and the orchestrate edits are confined to the files listed in rules SF-2 and SF-5.
- [ ] AC-26 (SF-7): every change to a file shared with sibling item 3 is an insertion that removes, rewords, and reorders no existing line, verified by a diff of those files that shows added lines only.
- [ ] AC-27 (LG-1 to LG-7): `.dev/engineering/process-reductions/0016-runtime-tiered-test-cadence.md` exists with the sections of the README format, `## Prior Text` blocks (no stored patch), the README revert-step labels in order, and the revert signals of rule LG-6; the README index carries the 0016 row; `tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1` and `ProcessReductionLedger.Index.Tests.ps1` pass.
- [ ] AC-28 (CN-1, CN-5): the new modules and entry script are PowerShell, no Python file is added, the Pester tests live under `tests/scripts/claude-skills/test-execution-policy/`, use injected seams, and create no temporary file; no result object, record, or evidence file of the item contains an absolute host path.
- [ ] AC-29 (CN-2, CN-3, CN-4): the item's test runs go through the parallel launcher, the full suite runs only at its `Phase 0 baseline` and final QA loop, and its evidence directory shows no edited or deleted evidence file.
- [ ] AC-30 (CN-7, CN-8): each new module and test file is below 500 logical lines, and the new modules meet the PowerShell line-coverage threshold in the final QA loop.

## Definition of Done

- [ ] Acceptance criteria documented and mapped to tests or demos
- [ ] Behavior matches acceptance criteria in all documented environments
- [ ] Tests updated/added (unit/integration as applicable)
- [ ] Edge cases and error handling covered by tests
- [ ] Docs updated (README, .dev/active/... links)
- [ ] Telemetry/logging added or updated (if applicable)
- [ ] Toolchain pass completed (format → lint → type-check → test)

## Seeded Test Conditions (from potential)

- [ ] Tier boundaries at exactly 2, 4, and 6 minutes. (rows TT-03, TT-04, TT-12, TT-17)
- [ ] Missing or stale CI timing record falls back to the current cadence. (rows TR-01, TR-05)
- [ ] Diagnostic failure on each of the three checks. (AC-7, AC-8, AC-9)
- [ ] Contract tests over the regenerated wording on every surface. (AC-24)
