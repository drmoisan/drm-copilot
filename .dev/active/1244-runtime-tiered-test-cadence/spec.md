# 2026-11-28-runtime-tiered-test-cadence — Spec

- **Issue:** #1244
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2026-11-28
- **Status:** Draft
- **Version:** 0.3 (preparation re-plan: exhaustive normative tables, decisions DEC-38 to DEC-58)
- **Closes:** #1244 and #1095. The pull request that delivers this spec closes both issues; #1095 (qa-loop-scoped-restart-with-confirmation-pass) is absorbed by owner decision D3.
- **Research:** `.dev/active/1244-runtime-tiered-test-cadence/research/2026-11-28T23-01-runtime-tiered-test-cadence-research.md`

## Overview

Owner instruction, 2026-11-28: "when a test suite reaches a point where it requires more than 3-4 minutes to run, check for the following: ensure that it is being run in parallel. ensure that integration tests are not being run. ensure that there is not a problem with any outlying tests. If all of these checks prove that the tests are properly designed, running in parallel, and are truly unit tests, begin to relax the orchestration requirements. First, turn off the requirements to run the full suite at the end of each phase once the tests run longer than 2 minutes end-to-end. At four minutes, drop the baseline run. At six minutes, drop the local run entirely and rely on the CI. At this point, local tests are only run if they cover code that was changed."

The cadence of #1228 (reduction 0014) is fixed: the full suite always runs locally at the Phase 0 baseline and in the final QA loop, whatever the suite costs. #1095 records that a restart of the final QA loop after a one-file fix pays for the full suite again (#1034 needed five full passes).

This item delivers a per-suite runtime tier mechanism (resolver, diagnostic, CI merge-base baseline, PR-head coverage comparison, scoped-restart decision), the contract wording that states the tiers on every surface, and process-reduction ledger entry 0016. On the data available at research time the diagnostic is expected to fail for the two slow suites, so no tier relaxes a requirement in this repository until the causes recorded in the potential entry of `## Diagnostic` are fixed.

## Combined Scope

The issue-combination step (#1013) combined this item with two sibling items into one plan and one pull request. Each member keeps its own spec, and each spec stays normative for its own rules:

- #1244 (primary, absorbs #1095): this spec.
- #1246: `.dev/active/1246-epic-fast-mode-direct-child-merge/spec.md`.
- #1247: `.dev/active/1247-bundled-ci-workflows-generated-and-exercised/spec.md`.

Files written by more than one member: the execution-environment brief source `.agents/skills/execution-environment/SKILL.md` and its three copies (#1244, #1246, #1247); `.claude/skills/orchestrate/SKILL.md` and its `claude-customizations` bundle copy (#1244, #1246); `.dev/engineering/process-reductions/README.md` (#1244, #1246); and the two pack manifests `extensions/drm-copilot/resources/claude-customizations/pack-manifests/core.json` and `extensions/drm-copilot/resources/codex-and-agents-customizations/pack-manifests/core.json` (#1244, #1246). Ledger entries 0016 (#1244) and 0017 (#1246) both land in the combined pull request. The combined plan is `.dev/active/1244-runtime-tiered-test-cadence/plan.2026-11-28T20-37.md`.

Combined-scope decisions (2026-11-29, autonomous mode, recommended option; recorded in the planner revision after the combined-plan preflight). They change no criterion text. The #1244 change set is the set of changed paths of rows LK-01 to LK-53 of `### Ledger Chain Keys and Ordering (rule LG-8)` other than LK-10, which equals the `## Files Changed` list of entry 0016 (decision DEC-61) with the entry itself, plus this feature folder. A criterion of this spec that refers to the branch diff or to this item is evaluated over the #1244 change set; a path outside that set which the combined branch changes belongs to #1246 or #1247 and is judged by that member's spec.

- CS-1 (AC-25, SF-6, WP-07): AC-25 and rule SF-6 are evaluated over the #1244 change set, which contains no epic-orchestrate or epic-orchestrator file, and whose orchestrate edits are `.claude/skills/orchestrate/SKILL.md` and `extensions/drm-copilot/resources/claude-customizations/.claude/skills/orchestrate/SKILL.md` only. For #1246 the combined branch also changes `.claude/skills/epic-orchestrate/SKILL.md`, `.agents/skills/epic-orchestrate/SKILL.md`, `extensions/drm-copilot/resources/claude-customizations/.claude/skills/epic-orchestrate/SKILL.md`, `extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/epic-orchestrate/SKILL.md`, `.agents/skills/orchestrate/SKILL.md`, and `extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/orchestrate/SKILL.md`; these six paths are outside the #1244 change set. No member changes `.claude/agents/epic-orchestrator.md` or any other epic-orchestrator agent file. Row WP-07 is unchanged and still applies to the combined tree.
- CS-2 (AC-26, SF-7): in the combined branch the shared files of rule SF-7 carry the #1244 and #1246 edits in one diff, and the execution-environment brief also carries the #1247 edits. AC-26 is evaluated in this form: the diff of `.claude/skills/orchestrate/SKILL.md`, `extensions/drm-copilot/resources/claude-customizations/.claude/skills/orchestrate/SKILL.md`, `.dev/engineering/process-reductions/README.md`, `extensions/drm-copilot/resources/claude-customizations/pack-manifests/core.json`, and `extensions/drm-copilot/resources/codex-and-agents-customizations/pack-manifests/core.json` shows added lines only; in `.agents/skills/execution-environment/SKILL.md`, `.claude/skills/execution-environment/SKILL.md`, `extensions/drm-copilot/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md`, and `extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md` the only removed lines are the two bullets of `## CI Shape and Required Checks` that #1247 rewrites (#1247 decisions D3 and D7), the bullet that opens with `- Jobs in` and the bullet that opens with `- Docs-only behavior`, and every #1244 and #1246 unit in those files is added lines only.
- CS-3 (AC-28, CN-1): the clause that no Python file is added is evaluated over the #1244 change set, which adds no Python file. The combined branch adds one `.py` file, `tests/fixtures/harness-ci/python/tests/check_greeting.py`, a #1247 fixture data file consumed by `.github/workflows/harness-python.yml` (#1247 decision D5); it is outside the #1244 change set and is not a script, hook, or library.
- CS-4 (DG-7, AC-11): the AC-11 clause that no CI lane or slow test is changed by this item, and the matching sentence of rule DG-7, are evaluated over the #1244 change set, which changes no existing test file and whose one workflow edit is the upload step of rule BL-6 in `.github/workflows/_quality-checks.yml`. For #1246 the combined branch changes the existing test files `tests/scripts/dev_tools/test_validate_orchestrator_state_completion.py`, `tests/scripts/claude-hooks/enforce-completion-consistency.Tests.ps1`, `tests/scripts/codex-hooks/codex-completion-consistency-hook.Tests.ps1`, `tests/scripts/codex-hooks/enforce-completion-helpers.Tests.ps1`, `tests/scripts/claude-hooks/hook-epic-fan-in.Tests.ps1`, `tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py`, and `tests/scripts/dev_tools/test_parallel_orchestrator_surface_contracts.py`; for #1247 it changes `extensions/drm-copilot/test/packaging/mcp-server-prepack.test.ts`, `extensions/drm-copilot/test/lib/push-down/push-down-ci-contract.test.ts`, `extensions/drm-copilot/test/lib/push-down/push-down-ci-contract.test-helpers.ts`, `extensions/drm-copilot/test/lib/push-down/push-down-harness.ci-workflows.test.ts`, `extensions/drm-copilot/test/lib/push-down/push-down-integration-needed.test.ts`, `extensions/drm-copilot/test/lib/push-down-integration/integration-test-helpers.ts`, `extensions/drm-copilot/test/lib/push-down-integration/integration-end-to-end.test.ts`, `extensions/drm-copilot/test/lib/push-down-integration/workflow-yaml-reader-templates.test.ts`, `tests/scripts/workflows/CiRequiredGateWorkflow.Tests.ps1`, `tests/scripts/ci/CiRequiredGate.Tests.ps1`, `tests/scripts/ci/Invoke-CiRequiredGate.Tests.ps1`, and `tests/scripts/workflows/CiChangeScopeWorkflow.Tests.ps1`, and the workflows `.github/workflows/ci.yml`, `.github/workflows/_drm-copilot-extension-tests.yml`, `.github/workflows/harness-dotnet.yml`, `.github/workflows/harness-powershell.yml`, `.github/workflows/harness-python.yml`, and `.github/workflows/harness-typescript.yml`, and creates `.github/workflows/_harness-self-test.yml`. These paths are outside the #1244 change set. No member changes `.github/workflows/_poshqc.yml`.
- CS-5 (user story): the `user-story.md` criterion that the frozen epic surfaces are unchanged, and its Non-Goal on the epic-orchestrate skill and the epic-orchestrator agent, are read with CS-1; the same criterion's clause on insertions in files shared with sibling item 3 is read with CS-2.

The pull request description carries these closing lines:

- `Closes #1244`
- `Closes #1095`
- `Closes #1246`
- `Closes #1247`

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
  - `jest` (the root TypeScript suite, called jest-root in the delegation brief): jobs whose name starts with `root-typescript-tests / Root TypeScript Tests (`, maximum over the operating-system legs (`ubuntu-latest`, `windows-latest`).
  - `jest-extension`: jobs whose name starts with `drm-copilot-extension-tests / drm-copilot Extension Tests (`, maximum over the operating-system legs (`ubuntu-latest`, `windows-latest`).
  - Each mapped suite declares exactly one `jobNamePrefixes` value, the prefix named above. Matching is an ordinal, case-sensitive starts-with comparison (decision DEC-46). `### Normative Refresh Job-Mapping Table` is the exhaustive case set.
  - Every other launcher suite (for example `bats`) is unmapped and keeps the current cadence with reason `SUITE_NOT_MAPPED`.
- RT-3: Values from CI run 46196706404, recorded for calibration only: `pester` 867 s, `pytest` 484 s, `jest` 66 s, `jest-extension` 77 s. CI shards are slower than the local parallel runs measured in entry 0006; D1 sets CI as the source, so the gap is recorded and not acted on.

### Timing Record (rule TR)

- TR-1: The record is a cache at `artifacts/test-cadence/ci-timings.json` in the item worktree. `artifacts/` is not committed. The committed record of a decision is the tier evidence file (rule FR-2).
- TR-2: Schema version 1 fields: `schema_version` (integer `1`), `workflow` (string `CI`), `run_id` (positive integer), `event` (string `push`), `branch` (string `main`), `head_sha` (40 or 64 lowercase hexadecimal characters), `run_created_at` and `recorded_at` (ISO 8601 UTC, ending in `Z`), `suites` (object keyed by mapped suite name; each value holds `seconds` (integer), `per_file_coverage` (boolean), and `jobs` (non-empty array of `{ "name": string, "seconds": integer }`)). No path, host, user, or session value is stored.
- TR-3: `refresh` lists recent successful `push` runs of workflow `CI` on `main`, selects the newest run whose `CI full run` job concluded `success`, reads its jobs and artifact list, and writes the record. `per_file_coverage` is `true` when the suite's configured per-file coverage artifact is present and unexpired on that run. `gh` and `git` run only through the wrapper seams `Invoke-TestCadenceGhExe -GhArgs` and `Invoke-TestCadenceGitExe -GitArgs`; the clock is a `-NowProvider` script block.
- TR-4: `refresh` never deletes or partially writes the record. When no qualifying run exists or `gh` fails, it leaves any existing record unchanged and exits with the fallback code.
- TR-5: Validity is evaluated in this order, and the first failing state decides: `missing` (file absent), `unparseable` (rule TR-6), `stale` (rule TR-7), `not-on-main` (rule TR-8). A valid record is `present-fresh`.
- TR-6: The record is `unparseable` when any of these hold: the text is not JSON; `schema_version` is not `1`; a required field is absent or null; a key occurs twice in one object, including keys that differ only in letter case; `suites` holds a key that is not a mapped suite of `config/test-cadence.json`; `seconds` or a job `seconds` is not a JSON integer (a decimal, string, boolean, or null fails), is negative, or is greater than 86400; a suite's `seconds` differs from the maximum of its `jobs[].seconds`; `jobs` is empty; `run_id` is not a positive integer; `head_sha` is not 40 or 64 lowercase hexadecimal characters; a timestamp lacks the `Z` designator; `recorded_at` or `run_created_at` is later than the clock reading; `recorded_at` is earlier than `run_created_at`. Validation is whole-record: one invalid suite entry makes the record unparseable for every suite. `### Normative Timing-Record Field Table` is the exhaustive statement of this rule and adds three conditions decided at re-plan: a key that the schema does not name, at any level, makes the record unparseable (decision DEC-39); a mapped suite of `config/test-cadence.json` absent from `suites` makes the record unparseable (decision DEC-40); a timestamp is valid only in the exact form `yyyy-MM-ddTHH:mm:ssZ` (decision DEC-41).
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
- TB-3: Precedence of a suite's reason: configuration absent, then record state (rule TR-5), then suite mapping, then diagnostic (`fail` before `not-run`), then caps, then measured tier. `### Tier Resolution Order` states the order as numbered steps, and `### Normative Tier-Resolution Table` is the exhaustive case set.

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

### Normative Table Conventions

The normative tables below replace the `### Normative Tier Table` of spec version 0.2 (decision DEC-38). Each table is mirrored as one committed data file under `tests/` (rule ND-1 of `## Implementation Strategy`), and its data-driven test asserts every row.

- Suite sets: `M4` is the four mapped suites `pester`, `pytest`, `jest`, `jest-extension`. `U2` is the two unmapped launcher suites `mstest`, `bats`. `L6` is all six launcher suites `pester`, `pytest`, `jest`, `jest-extension`, `mstest`, `bats`. No other set name is used.
- Case IDs: a row whose Suites cell names one suite is one case with the row ID. A row whose Suites cell names a set expands into one case per member, with case ID `<row ID>@<suite>` (for example `TRS-12@jest-extension`). The expanded case-ID set of each table is fixed by its rows and stated with the table; the test pins that set.
- Clock and seams: the clock seam reads `2026-11-28T12:00:00Z`. The ancestry seam (`git merge-base --is-ancestor`) exits 0 unless a row states otherwise. `Diag seam` is the value the injected diagnostic seam returns; `not invoked` means the test asserts zero seam calls.
- Base record (`BASE`): the schema-version-1 record below. A row describes its record as `BASE` with one stated change; every other byte equals `BASE`. Where a row sets a suite's `seconds` to `s`, the suite's first job `seconds` is also `s` and its second job `seconds` is `min(s, 60)`, so rule TR-6 holds.

```json
{
  "schema_version": 1,
  "workflow": "CI",
  "run_id": 46196706404,
  "event": "push",
  "branch": "main",
  "head_sha": "0123456789abcdef0123456789abcdef01234567",
  "run_created_at": "2026-11-28T11:00:00Z",
  "recorded_at": "2026-11-28T11:30:00Z",
  "suites": {
    "pester": { "seconds": 360, "per_file_coverage": true, "jobs": [ { "name": "poshqc / PowerShell QC shard 1", "seconds": 360 }, { "name": "poshqc / PowerShell QC shard 2", "seconds": 60 } ] },
    "pytest": { "seconds": 360, "per_file_coverage": true, "jobs": [ { "name": "quality-checks7 / Python 3.13 coverage shard 1", "seconds": 360 }, { "name": "quality-checks7 / Python 3.13 coverage shard 2", "seconds": 60 } ] },
    "jest": { "seconds": 360, "per_file_coverage": true, "jobs": [ { "name": "root-typescript-tests / Root TypeScript Tests (ubuntu-latest)", "seconds": 360 }, { "name": "root-typescript-tests / Root TypeScript Tests (windows-latest)", "seconds": 60 } ] },
    "jest-extension": { "seconds": 360, "per_file_coverage": true, "jobs": [ { "name": "drm-copilot-extension-tests / drm-copilot Extension Tests (ubuntu-latest)", "seconds": 360 }, { "name": "drm-copilot-extension-tests / drm-copilot Extension Tests (windows-latest)", "seconds": 60 } ] }
  }
}
```

### Tier Resolution Order

`resolve` decides each suite result in these steps. The first step that yields a reason decides that suite's reason; steps 1 and 2 decide the whole call.

1. Parameters: `-Suite` (present, each value a launcher suite name compared ordinally and case-sensitively, no duplicate), `-Runtime` (`claude` or `codex`), `-ChildCi` (`full` or `integration_only`), `-RecordPath` and `-ConfigPath` (repository-relative, no `..` segment). A failure gives exit 2, `suites` empty, and a non-empty `errors`; no file is read.
2. Configuration: `config/test-cadence.json` (or `-ConfigPath`) absent gives every suite `TIER_CONFIG_MISSING`, `config_state` `missing`, and `record_state` `not-read`; the record is not read. Present but invalid against its schema gives exit 2 as in step 1.
3. Record state (rules TR-5 to TR-8, `### Normative Timing-Record Field Table`): a state other than `present-fresh` gives every requested suite, mapped or not, the matching reason (`TIMING_RECORD_MISSING`, `TIMING_RECORD_UNPARSEABLE`, `TIMING_RECORD_STALE`, `TIMING_RECORD_NOT_ON_MAIN`). The ancestry seam is invoked only when the record is parseable and fresh.
4. Suite mapping: a suite without an entry in the configuration `suites` object (`mstest`, `bats`) gives `SUITE_NOT_MAPPED`. A mapped suite takes `seconds` from the record; a mapped suite cannot be absent from a `present-fresh` record (decision DEC-40).
5. Diagnostic: the seam is invoked only when `seconds >= 180`. `fail` gives `DIAGNOSTIC_FAILED` (exit contribution 0); `not-run` gives `DIAGNOSTIC_NOT_RUN` (exit contribution 3).
6. Caps (rule CP): only at measured `T6` with diagnostic `pass`; any applying cap gives `TIER_T6_CAPPED` and effective cadence `T4`.
7. Measured tier (rule TB): `TIER_T0`, `TIER_T2`, `TIER_T4`, or `TIER_T6`.

Result fields fixed by the order: `seconds` is the record value when step 4 is reached for a mapped suite, and null otherwise. `measured_tier` is computed from `seconds` and is `none` when `seconds` is null. `diagnostic_required` is `true` exactly when `seconds` is an integer at or above 180, and `false` otherwise, including null. `diagnostic` is `not-run` whenever the seam is not invoked. `caps_applied` is empty unless step 6 applies. The call's exit code follows rule EX over the suite reasons.

### Normative Timing-Record Field Table

Schema version 1. "Integer literal" means a JSON number token matching `-?(0|[1-9][0-9]*)`: no fraction, no exponent. Keys are compared ordinally. Two keys of one object that are equal ordinally, or equal under an ordinal ignore-case comparison, are a duplicate key. No key other than those listed is allowed at any level (decision DEC-39).

| Field | JSON type | Required | Allowed values |
|---|---|---|---|
| `schema_version` | integer literal | yes | exactly `1` |
| `workflow` | string | yes | non-empty; `CI` for `present-fresh`, any other non-empty string is `not-on-main` |
| `run_id` | integer literal | yes | 1 to 9007199254740991 |
| `event` | string | yes | non-empty; `push` for `present-fresh`, any other non-empty string is `not-on-main` |
| `branch` | string | yes | non-empty; `main` for `present-fresh`, any other non-empty string is `not-on-main` |
| `head_sha` | string | yes | 40 or 64 characters, each in `0123456789abcdef` |
| `run_created_at` | string | yes | exact form `yyyy-MM-ddTHH:mm:ssZ` (20 characters), a valid calendar date-time, not later than the clock (decision DEC-41) |
| `recorded_at` | string | yes | same form; not later than the clock; not earlier than `run_created_at` |
| `suites` | object | yes | exactly one key per mapped suite of the configuration, and no other key (decision DEC-40) |
| `suites.<suite>` | object | yes, per mapped suite | keys exactly `seconds`, `per_file_coverage`, `jobs` |
| `suites.<suite>.seconds` | integer literal | yes | 0 to 86400 inclusive; equal to the maximum of `jobs[].seconds` |
| `suites.<suite>.per_file_coverage` | boolean | yes | `true` or `false` |
| `suites.<suite>.jobs` | array | yes | at least one element |
| `jobs[]` | object | yes, per element | keys exactly `name`, `seconds` |
| `jobs[].name` | string | yes | non-empty; starts (ordinal, case-sensitive) with a `jobNamePrefixes` value of the same suite; unique within the array (decision DEC-42) |
| `jobs[].seconds` | integer literal | yes | 0 to 86400 inclusive |

Check order for `record_detail` (the first failing check gives the code): parse (`RECORD_NOT_JSON`, `RECORD_NOT_OBJECT`); duplicate keys at any level (`RECORD_DUPLICATE_KEY`); keys not in the schema (`RECORD_UNKNOWN_KEY`, `RECORD_UNKNOWN_SUITE`); `schema_version` (`RECORD_FIELD_ABSENT`, `RECORD_FIELD_NULL`, `RECORD_FIELD_TYPE`, `RECORD_SCHEMA_VERSION`); each field in table order (`RECORD_FIELD_ABSENT`, `RECORD_FIELD_NULL`, `RECORD_FIELD_TYPE`, `RECORD_FIELD_RANGE`, `RECORD_FIELD_FORMAT`, `RECORD_JOBS_EMPTY`, `RECORD_JOB_NAME`); cross-field checks (`RECORD_SUITE_MISSING`, `RECORD_SECONDS_NOT_MAX`, `RECORD_TIME_FUTURE`, `RECORD_TIME_ORDER`); staleness (`RECORD_STALE`); main membership (`RECORD_NOT_ON_MAIN_WORKFLOW`, `RECORD_NOT_ON_MAIN_EVENT`, `RECORD_NOT_ON_MAIN_BRANCH`, `RECORD_NOT_ON_MAIN_ANCESTRY`). A missing file and a `present-fresh` record give `record_detail` null.

Cases. Each case calls `resolve -Suite pester -Runtime claude` with the diagnostic seam returning `pass`, unless the row states another suite list. The data file holds the full record text of each case; `absent` means the key is removed, and `file absent` means the reader seam reports no file.

| ID | Field | Variant | Verdict | `record_detail` | Resolve reason |
|---|---|---|---|---|---|
| TRF-01 | whole text | text `{` (not JSON) | unparseable | `RECORD_NOT_JSON` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-02 | whole text | text `[]` (JSON array) | unparseable | `RECORD_NOT_OBJECT` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-03 | whole text | empty text (0 bytes) | unparseable | `RECORD_NOT_JSON` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-04 | whole text | file absent | missing | null | `TIMING_RECORD_MISSING` |
| TRF-05 | top level | unknown key `notes` with a string value | unparseable | `RECORD_UNKNOWN_KEY` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-06 | top level | key `run_id` twice (exact duplicate) | unparseable | `RECORD_DUPLICATE_KEY` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-07 | top level | keys `branch` and `Branch` both present (case variant) | unparseable | `RECORD_DUPLICATE_KEY` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-08 | top level | key `Branch` in place of `branch` | unparseable | `RECORD_UNKNOWN_KEY` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-09 | whole record | `BASE` unchanged | present-fresh | null | `TIER_T6` |
| TRF-10 | `schema_version` | absent | unparseable | `RECORD_FIELD_ABSENT` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-11 | `schema_version` | null | unparseable | `RECORD_FIELD_NULL` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-12 | `schema_version` | `2` | unparseable | `RECORD_SCHEMA_VERSION` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-13 | `schema_version` | `0` | unparseable | `RECORD_SCHEMA_VERSION` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-14 | `schema_version` | string `"1"` | unparseable | `RECORD_FIELD_TYPE` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-15 | `schema_version` | decimal `1.0` | unparseable | `RECORD_FIELD_TYPE` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-16 | `schema_version` | boolean `true` | unparseable | `RECORD_FIELD_TYPE` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-17 | `workflow` | absent | unparseable | `RECORD_FIELD_ABSENT` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-18 | `workflow` | null | unparseable | `RECORD_FIELD_NULL` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-19 | `workflow` | integer `1` | unparseable | `RECORD_FIELD_TYPE` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-20 | `workflow` | empty string | unparseable | `RECORD_FIELD_FORMAT` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-21 | `workflow` | `Nightly` | not-on-main | `RECORD_NOT_ON_MAIN_WORKFLOW` | `TIMING_RECORD_NOT_ON_MAIN` |
| TRF-22 | `workflow` | `ci` (letter case differs) | not-on-main | `RECORD_NOT_ON_MAIN_WORKFLOW` | `TIMING_RECORD_NOT_ON_MAIN` |
| TRF-23 | `event` | absent | unparseable | `RECORD_FIELD_ABSENT` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-24 | `event` | null | unparseable | `RECORD_FIELD_NULL` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-25 | `event` | array `["push"]` | unparseable | `RECORD_FIELD_TYPE` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-26 | `event` | `pull_request` | not-on-main | `RECORD_NOT_ON_MAIN_EVENT` | `TIMING_RECORD_NOT_ON_MAIN` |
| TRF-27 | `event` | `Push` (letter case differs) | not-on-main | `RECORD_NOT_ON_MAIN_EVENT` | `TIMING_RECORD_NOT_ON_MAIN` |
| TRF-28 | `branch` | absent | unparseable | `RECORD_FIELD_ABSENT` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-29 | `branch` | null | unparseable | `RECORD_FIELD_NULL` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-30 | `branch` | object `{}` | unparseable | `RECORD_FIELD_TYPE` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-31 | `branch` | `release` | not-on-main | `RECORD_NOT_ON_MAIN_BRANCH` | `TIMING_RECORD_NOT_ON_MAIN` |
| TRF-32 | `branch` | `refs/heads/main` | not-on-main | `RECORD_NOT_ON_MAIN_BRANCH` | `TIMING_RECORD_NOT_ON_MAIN` |
| TRF-33 | `run_id` | absent | unparseable | `RECORD_FIELD_ABSENT` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-34 | `run_id` | null | unparseable | `RECORD_FIELD_NULL` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-35 | `run_id` | `0` | unparseable | `RECORD_FIELD_RANGE` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-36 | `run_id` | `-1` | unparseable | `RECORD_FIELD_RANGE` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-37 | `run_id` | decimal `46196706404.5` | unparseable | `RECORD_FIELD_TYPE` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-38 | `run_id` | string `"46196706404"` | unparseable | `RECORD_FIELD_TYPE` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-39 | `run_id` | `1` | present-fresh | null | `TIER_T6` |
| TRF-40 | `run_id` | boolean `true` | unparseable | `RECORD_FIELD_TYPE` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-41 | `head_sha` | 40 lowercase hexadecimal characters (`BASE`) | present-fresh | null | `TIER_T6` |
| TRF-42 | `head_sha` | 64 lowercase hexadecimal characters (`0123456789abcdef` four times) | present-fresh | null | `TIER_T6` |
| TRF-43 | `head_sha` | 39 lowercase hexadecimal characters | unparseable | `RECORD_FIELD_FORMAT` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-44 | `head_sha` | 41 lowercase hexadecimal characters | unparseable | `RECORD_FIELD_FORMAT` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-45 | `head_sha` | 63 lowercase hexadecimal characters | unparseable | `RECORD_FIELD_FORMAT` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-46 | `head_sha` | 65 lowercase hexadecimal characters | unparseable | `RECORD_FIELD_FORMAT` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-47 | `head_sha` | 40 characters with uppercase `A` to `F` | unparseable | `RECORD_FIELD_FORMAT` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-48 | `head_sha` | 40 characters containing `g` (non-hexadecimal) | unparseable | `RECORD_FIELD_FORMAT` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-49 | `head_sha` | empty string | unparseable | `RECORD_FIELD_FORMAT` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-50 | `head_sha` | null | unparseable | `RECORD_FIELD_NULL` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-51 | `head_sha` | absent | unparseable | `RECORD_FIELD_ABSENT` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-52 | `head_sha` | integer `123` | unparseable | `RECORD_FIELD_TYPE` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-53 | `run_created_at` | `2026-11-28T11:00:00Z` with `Z` (`BASE`) | present-fresh | null | `TIER_T6` |
| TRF-54 | `run_created_at` | `2026-11-28T11:00:00` (no `Z`) | unparseable | `RECORD_FIELD_FORMAT` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-55 | `run_created_at` | `2026-11-28T11:00:00+00:00` (offset) | unparseable | `RECORD_FIELD_FORMAT` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-56 | `run_created_at` | `2026-11-28T11:00:00z` (lowercase designator) | unparseable | `RECORD_FIELD_FORMAT` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-57 | `run_created_at` | `2026-11-28T11:00:00.000Z` (fractional seconds) | unparseable | `RECORD_FIELD_FORMAT` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-58 | `run_created_at` | `2026-02-30T11:00:00Z` (no such date) | unparseable | `RECORD_FIELD_FORMAT` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-59 | `run_created_at` | `2026-11-28` (date only) | unparseable | `RECORD_FIELD_FORMAT` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-60 | `run_created_at` | null | unparseable | `RECORD_FIELD_NULL` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-61 | `run_created_at` | absent | unparseable | `RECORD_FIELD_ABSENT` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-62 | `run_created_at` | integer `1764327600` | unparseable | `RECORD_FIELD_TYPE` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-63 | `run_created_at` | `2026-11-28T12:00:01Z` (one second after the clock), `recorded_at` `2026-11-28T12:00:01Z` | unparseable | `RECORD_TIME_FUTURE` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-64 | `run_created_at` | `2026-11-21T12:00:00Z` (exactly 604800 s before the clock) | present-fresh | null | `TIER_T6` |
| TRF-65 | `run_created_at` | `2026-11-21T11:59:59Z` (604801 s before the clock) | stale | `RECORD_STALE` | `TIMING_RECORD_STALE` |
| TRF-66 | `run_created_at` | `2026-11-28T12:00:00Z` (equal to the clock), `recorded_at` `2026-11-28T12:00:00Z` | present-fresh | null | `TIER_T6` |
| TRF-67 | `recorded_at` | `2026-11-28T11:30:00` (no `Z`) | unparseable | `RECORD_FIELD_FORMAT` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-68 | `recorded_at` | `2026-11-28T11:30:00.5Z` (fractional seconds) | unparseable | `RECORD_FIELD_FORMAT` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-69 | `recorded_at` | null | unparseable | `RECORD_FIELD_NULL` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-70 | `recorded_at` | absent | unparseable | `RECORD_FIELD_ABSENT` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-71 | `recorded_at` | `2026-11-28T12:00:01Z` (one second after the clock) | unparseable | `RECORD_TIME_FUTURE` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-72 | `recorded_at` | `2026-11-28T10:59:59Z` (one second before `run_created_at`) | unparseable | `RECORD_TIME_ORDER` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-73 | `recorded_at` | `2026-11-28T11:00:00Z` (equal to `run_created_at`) | present-fresh | null | `TIER_T6` |
| TRF-74 | `suites` | absent | unparseable | `RECORD_FIELD_ABSENT` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-75 | `suites` | null | unparseable | `RECORD_FIELD_NULL` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-76 | `suites` | array `[]` | unparseable | `RECORD_FIELD_TYPE` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-77 | `suites` | empty object `{}` | unparseable | `RECORD_SUITE_MISSING` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-78 | `suites` | mapped suite `pytest` removed | unparseable | `RECORD_SUITE_MISSING` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-79 | `suites` | unknown suite key `mocha` added | unparseable | `RECORD_UNKNOWN_SUITE` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-80 | `suites` | unmapped launcher suite key `bats` added | unparseable | `RECORD_UNKNOWN_SUITE` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-81 | `suites` | key `pester` twice (exact duplicate) | unparseable | `RECORD_DUPLICATE_KEY` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-82 | `suites` | keys `pester` and `Pester` both present (case variant) | unparseable | `RECORD_DUPLICATE_KEY` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-83 | `suites.<suite>` | `suites.pester` null | unparseable | `RECORD_FIELD_NULL` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-84 | `suites.<suite>` | `suites.pester` integer `360` | unparseable | `RECORD_FIELD_TYPE` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-85 | `suites.<suite>` | unknown key `median` added to `suites.pester` | unparseable | `RECORD_UNKNOWN_KEY` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-86 | `suites.<suite>.seconds` | absent | unparseable | `RECORD_FIELD_ABSENT` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-87 | `suites.<suite>.seconds` | null | unparseable | `RECORD_FIELD_NULL` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-88 | `suites.<suite>.seconds` | decimal `240.5` | unparseable | `RECORD_FIELD_TYPE` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-89 | `suites.<suite>.seconds` | decimal `240.0` | unparseable | `RECORD_FIELD_TYPE` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-90 | `suites.<suite>.seconds` | string `"240"` | unparseable | `RECORD_FIELD_TYPE` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-91 | `suites.<suite>.seconds` | boolean `true` | unparseable | `RECORD_FIELD_TYPE` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-92 | `suites.<suite>.seconds` | array `[240]` | unparseable | `RECORD_FIELD_TYPE` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-93 | `suites.<suite>.seconds` | object `{}` | unparseable | `RECORD_FIELD_TYPE` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-94 | `suites.<suite>.seconds` | `-1` (first job `seconds` `-1`) | unparseable | `RECORD_FIELD_RANGE` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-95 | `suites.<suite>.seconds` | `0` (both job `seconds` `0`) | present-fresh | null | `TIER_T0` |
| TRF-96 | `suites.<suite>.seconds` | `86400` (first job `seconds` `86400`) | present-fresh | null | `TIER_T6` |
| TRF-97 | `suites.<suite>.seconds` | `86401` (first job `seconds` `86401`) | unparseable | `RECORD_FIELD_RANGE` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-98 | `suites.<suite>.seconds` | exponent form `2.4e2` | unparseable | `RECORD_FIELD_TYPE` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-99 | `suites.<suite>.seconds` | `300` with job `seconds` `299` and `60` | unparseable | `RECORD_SECONDS_NOT_MAX` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-100 | `suites.<suite>.seconds` | `299` with job `seconds` `300` and `60` | unparseable | `RECORD_SECONDS_NOT_MAX` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-101 | `suites.<suite>.per_file_coverage` | absent | unparseable | `RECORD_FIELD_ABSENT` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-102 | `suites.<suite>.per_file_coverage` | null | unparseable | `RECORD_FIELD_NULL` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-103 | `suites.<suite>.per_file_coverage` | string `"true"` | unparseable | `RECORD_FIELD_TYPE` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-104 | `suites.<suite>.per_file_coverage` | integer `1` | unparseable | `RECORD_FIELD_TYPE` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-105 | `suites.<suite>.per_file_coverage` | `false` | present-fresh | null | `TIER_T6_CAPPED` |
| TRF-106 | `suites.<suite>.jobs` | absent | unparseable | `RECORD_FIELD_ABSENT` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-107 | `suites.<suite>.jobs` | null | unparseable | `RECORD_FIELD_NULL` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-108 | `suites.<suite>.jobs` | empty array `[]` | unparseable | `RECORD_JOBS_EMPTY` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-109 | `suites.<suite>.jobs` | object `{}` | unparseable | `RECORD_FIELD_TYPE` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-110 | `jobs[]` | first element is the string `"shard 1"` | unparseable | `RECORD_FIELD_TYPE` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-111 | `jobs[].name` | absent | unparseable | `RECORD_FIELD_ABSENT` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-112 | `jobs[].name` | null | unparseable | `RECORD_FIELD_NULL` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-113 | `jobs[].name` | integer `1` | unparseable | `RECORD_FIELD_TYPE` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-114 | `jobs[].name` | empty string | unparseable | `RECORD_FIELD_FORMAT` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-115 | `jobs[].name` | `poshqc / PowerShell QC static` (matches no `pester` prefix) | unparseable | `RECORD_JOB_NAME` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-116 | `jobs[].name` | both `pester` jobs named `poshqc / PowerShell QC shard 1` | unparseable | `RECORD_JOB_NAME` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-117 | `jobs[].name` | a `pester` job named `quality-checks7 / Python 3.13 coverage shard 1` (prefix of another suite) | unparseable | `RECORD_JOB_NAME` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-118 | `jobs[].seconds` | absent | unparseable | `RECORD_FIELD_ABSENT` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-119 | `jobs[].seconds` | null | unparseable | `RECORD_FIELD_NULL` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-120 | `jobs[].seconds` | decimal `60.5` on the second job | unparseable | `RECORD_FIELD_TYPE` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-121 | `jobs[].seconds` | string `"60"` on the second job | unparseable | `RECORD_FIELD_TYPE` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-122 | `jobs[].seconds` | `-1` on the second job | unparseable | `RECORD_FIELD_RANGE` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-123 | `jobs[].seconds` | `86401` on the second job, suite `seconds` `86401` | unparseable | `RECORD_FIELD_RANGE` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-124 | `jobs[].seconds` | `0` on the second job | present-fresh | null | `TIER_T6` |
| TRF-125 | `jobs[]` | unknown key `conclusion` added to the first job | unparseable | `RECORD_UNKNOWN_KEY` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-126 | `jobs[]` | key `seconds` twice in the first job | unparseable | `RECORD_DUPLICATE_KEY` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-127 | whole record | `suites.pytest.seconds` `-1`; the requested suite `pester` is valid | unparseable | `RECORD_FIELD_RANGE` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-128 | whole record | `suites.pytest.seconds` `-1`; `-Suite pester,pytest,jest,jest-extension` | unparseable | `RECORD_FIELD_RANGE` | `TIMING_RECORD_UNPARSEABLE` for each of the four |
| TRF-129 | whole record | `suites.jest-extension.jobs` empty; `-Suite bats` | unparseable | `RECORD_JOBS_EMPTY` | `TIMING_RECORD_UNPARSEABLE` (record state before suite mapping) |
| TRF-130 | state order | `run_created_at` 604801 s before the clock and `branch` `release`; the ancestry seam is not invoked | stale | `RECORD_STALE` | `TIMING_RECORD_STALE` |
| TRF-131 | state order | `run_id` `0` and `run_created_at` 604801 s before the clock | unparseable | `RECORD_FIELD_RANGE` | `TIMING_RECORD_UNPARSEABLE` |
| TRF-132 | ancestry | ancestry seam exits 1 | not-on-main | `RECORD_NOT_ON_MAIN_ANCESTRY` | `TIMING_RECORD_NOT_ON_MAIN` |
| TRF-133 | ancestry | ancestry seam exits 128 | not-on-main | `RECORD_NOT_ON_MAIN_ANCESTRY` | `TIMING_RECORD_NOT_ON_MAIN` |
| TRF-134 | ancestry | ancestry seam exits 0 for a `head_sha` older than the branch merge base (decision DEC-7) | present-fresh | null | `TIER_T6` |

Case-ID set: `TRF-01` to `TRF-134`, 134 cases. Every case also asserts `record_state` and `record_detail` of the top-level result and, for a `present-fresh` case, `seconds` of the suite result.

### Normative Tier-Resolution Table

Unless a row states otherwise: record `BASE` with the requested suite's `seconds` set to the Seconds cell, `-Runtime claude`, `-ChildCi full`, no `-FastMode`, one suite per call. The `cadence` object of each case equals the row of `### Cadence Definitions` for its effective cadence. Columns `seconds` and `diag req` are the `seconds` and `diagnostic_required` fields of the suite result; `Exit` is the exit code of the call.

Record-state and mapping rows:

| ID | Suites | Record | Seconds | Diag seam | Caps input | `seconds` | `diag req` | Measured | Diagnostic | Caps applied | Effective | Reason | Exit |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| TRS-01 | L6 | not read: configuration file absent | 360 | not invoked | none | null | false | none | not-run | none | CURRENT | `TIER_CONFIG_MISSING` | 3 |
| TRS-02 | L6 | missing (TRF-04) | n/a | not invoked | none | null | false | none | not-run | none | CURRENT | `TIMING_RECORD_MISSING` | 3 |
| TRS-03 | L6 | stale (TRF-65) | 360 | not invoked | none | null | false | none | not-run | none | CURRENT | `TIMING_RECORD_STALE` | 3 |
| TRS-04 | L6 | unparseable: not JSON (TRF-01) | n/a | not invoked | none | null | false | none | not-run | none | CURRENT | `TIMING_RECORD_UNPARSEABLE` | 3 |
| TRS-05 | L6 | unparseable: `suites.pester.seconds` `-1` (TRF-94) | n/a | not invoked | none | null | false | none | not-run | none | CURRENT | `TIMING_RECORD_UNPARSEABLE` | 3 |
| TRS-06 | L6 | unparseable: `suites.jest-extension.jobs` empty (TRF-129) | n/a | not invoked | none | null | false | none | not-run | none | CURRENT | `TIMING_RECORD_UNPARSEABLE` | 3 |
| TRS-07 | L6 | not-on-main: ancestry seam exits 1 (TRF-132) | 360 | not invoked | none | null | false | none | not-run | none | CURRENT | `TIMING_RECORD_NOT_ON_MAIN` | 3 |
| TRS-08 | L6 | not-on-main: ancestry seam exits 128 (TRF-133) | 360 | not invoked | none | null | false | none | not-run | none | CURRENT | `TIMING_RECORD_NOT_ON_MAIN` | 3 |
| TRS-09 | L6 | not-on-main: `branch` `release` (TRF-31) | 360 | not invoked | none | null | false | none | not-run | none | CURRENT | `TIMING_RECORD_NOT_ON_MAIN` | 3 |
| TRS-10 | U2 | present-fresh (`BASE`) | not in record | not invoked | none | null | false | none | not-run | none | CURRENT | `SUITE_NOT_MAPPED` | 3 |
| TRS-11 | M4 | present-fresh (`BASE`) | 360 | pass | none | 360 | true | T6 | pass | none | T6 | `TIER_T6` | 0 |

Boundary rows (record present-fresh):

| ID | Suites | Seconds | Diag seam | `seconds` | `diag req` | Measured | Diagnostic | Effective | Reason | Exit |
|---|---|---|---|---|---|---|---|---|---|---|
| TRS-12 | M4 | 0 | not invoked | 0 | false | T0 | not-run | CURRENT | `TIER_T0` | 0 |
| TRS-13 | M4 | 119 | not invoked | 119 | false | T0 | not-run | CURRENT | `TIER_T0` | 0 |
| TRS-14 | M4 | 120 | not invoked | 120 | false | T0 | not-run | CURRENT | `TIER_T0` | 0 |
| TRS-15 | M4 | 121 | not invoked | 121 | false | T2 | not-run | CURRENT | `TIER_T2` | 0 |
| TRS-16 | M4 | 179 | not invoked | 179 | false | T2 | not-run | CURRENT | `TIER_T2` | 0 |
| TRS-17 | M4 | 179 | not invoked (seam configured to return `fail`) | 179 | false | T2 | not-run | CURRENT | `TIER_T2` | 0 |
| TRS-18 | M4 | 180 | pass | 180 | true | T2 | pass | CURRENT | `TIER_T2` | 0 |
| TRS-19 | M4 | 180 | fail | 180 | true | T2 | fail | CURRENT | `DIAGNOSTIC_FAILED` | 0 |
| TRS-20 | M4 | 180 | not-run | 180 | true | T2 | not-run | CURRENT | `DIAGNOSTIC_NOT_RUN` | 3 |
| TRS-21 | M4 | 181 | pass | 181 | true | T2 | pass | CURRENT | `TIER_T2` | 0 |
| TRS-22 | M4 | 181 | fail | 181 | true | T2 | fail | CURRENT | `DIAGNOSTIC_FAILED` | 0 |
| TRS-23 | M4 | 181 | not-run | 181 | true | T2 | not-run | CURRENT | `DIAGNOSTIC_NOT_RUN` | 3 |
| TRS-24 | M4 | 239 | pass | 239 | true | T2 | pass | CURRENT | `TIER_T2` | 0 |
| TRS-25 | M4 | 239 | fail | 239 | true | T2 | fail | CURRENT | `DIAGNOSTIC_FAILED` | 0 |
| TRS-26 | M4 | 239 | not-run | 239 | true | T2 | not-run | CURRENT | `DIAGNOSTIC_NOT_RUN` | 3 |
| TRS-27 | M4 | 240 | pass | 240 | true | T4 | pass | T4 | `TIER_T4` | 0 |
| TRS-28 | M4 | 240 | fail | 240 | true | T4 | fail | CURRENT | `DIAGNOSTIC_FAILED` | 0 |
| TRS-29 | M4 | 240 | not-run | 240 | true | T4 | not-run | CURRENT | `DIAGNOSTIC_NOT_RUN` | 3 |
| TRS-30 | M4 | 241 | pass | 241 | true | T4 | pass | T4 | `TIER_T4` | 0 |
| TRS-31 | M4 | 241 | fail | 241 | true | T4 | fail | CURRENT | `DIAGNOSTIC_FAILED` | 0 |
| TRS-32 | M4 | 241 | not-run | 241 | true | T4 | not-run | CURRENT | `DIAGNOSTIC_NOT_RUN` | 3 |
| TRS-33 | M4 | 359 | pass | 359 | true | T4 | pass | T4 | `TIER_T4` | 0 |
| TRS-34 | M4 | 359 | fail | 359 | true | T4 | fail | CURRENT | `DIAGNOSTIC_FAILED` | 0 |
| TRS-35 | M4 | 359 | not-run | 359 | true | T4 | not-run | CURRENT | `DIAGNOSTIC_NOT_RUN` | 3 |
| TRS-36 | M4 | 360 | pass | 360 | true | T6 | pass | T6 | `TIER_T6` | 0 |
| TRS-37 | M4 | 360 | fail | 360 | true | T6 | fail | CURRENT | `DIAGNOSTIC_FAILED` | 0 |
| TRS-38 | M4 | 360 | not-run | 360 | true | T6 | not-run | CURRENT | `DIAGNOSTIC_NOT_RUN` | 3 |
| TRS-39 | M4 | 361 | pass | 361 | true | T6 | pass | T6 | `TIER_T6` | 0 |
| TRS-40 | M4 | 361 | fail | 361 | true | T6 | fail | CURRENT | `DIAGNOSTIC_FAILED` | 0 |
| TRS-41 | M4 | 361 | not-run | 361 | true | T6 | not-run | CURRENT | `DIAGNOSTIC_NOT_RUN` | 3 |
| TRS-42 | M4 | 86400 | pass | 86400 | true | T6 | pass | T6 | `TIER_T6` | 0 |
| TRS-43 | M4 | 86400 | fail | 86400 | true | T6 | fail | CURRENT | `DIAGNOSTIC_FAILED` | 0 |
| TRS-44 | `pester` | 867 (rule RT-3 calibration value) | fail | 867 | true | T6 | fail | CURRENT | `DIAGNOSTIC_FAILED` | 0 |
| TRS-45 | `jest`, `jest-extension` | 250 (the record written by TRJ-07 and TRJ-09) | pass | 250 | true | T4 | pass | T4 | `TIER_T4` | 0 |

Cap rows (record present-fresh):

| ID | Suites | Seconds | Diag seam | Caps input | `seconds` | `diag req` | Measured | Caps applied | Effective | Reason | Exit |
|---|---|---|---|---|---|---|---|---|---|---|---|
| TRS-46 | M4 | 360 | pass | `-Runtime codex` | 360 | true | T6 | `CAP_CODEX_RUNTIME` | T4 | `TIER_T6_CAPPED` | 0 |
| TRS-47 | M4 | 360 | pass | `-ChildCi integration_only` | 360 | true | T6 | `CAP_CHILD_CI_INTEGRATION_ONLY` | T4 | `TIER_T6_CAPPED` | 0 |
| TRS-48 | M4 | 360 | pass | `-FastMode` | 360 | true | T6 | `CAP_FAST_MODE` | T4 | `TIER_T6_CAPPED` | 0 |
| TRS-49 | M4 | 360 | pass | the suite's `per_file_coverage` `false` | 360 | true | T6 | `CAP_NO_CI_PER_FILE_COVERAGE` | T4 | `TIER_T6_CAPPED` | 0 |
| TRS-50 | M4 | 360 | pass | all four inputs of TRS-46 to TRS-49 | 360 | true | T6 | `CAP_CODEX_RUNTIME`, `CAP_CHILD_CI_INTEGRATION_ONLY`, `CAP_FAST_MODE`, `CAP_NO_CI_PER_FILE_COVERAGE` in that order | T4 | `TIER_T6_CAPPED` | 0 |
| TRS-51 | M4 | 360 | pass | `-Runtime codex` and `-FastMode` | 360 | true | T6 | `CAP_CODEX_RUNTIME`, `CAP_FAST_MODE` in that order | T4 | `TIER_T6_CAPPED` | 0 |
| TRS-52 | M4 | 359 | pass | all four inputs of TRS-46 to TRS-49 | 359 | true | T4 | none | T4 | `TIER_T4` | 0 |
| TRS-53 | M4 | 360 | fail | `-Runtime codex` | 360 | true | T6 | none | CURRENT | `DIAGNOSTIC_FAILED` | 0 |
| TRS-54 | M4 | 360 | not-run | `-Runtime codex` | 360 | true | T6 | none | CURRENT | `DIAGNOSTIC_NOT_RUN` | 3 |
| TRS-55 | M4 | 120 | not invoked | `-Runtime codex` | 120 | false | T0 | none | CURRENT | `TIER_T0` | 0 |
| TRS-56 | M4 | 240 | pass | the suite's `per_file_coverage` `false` | 240 | true | T4 | none | T4 | `TIER_T4` | 0 |

Multi-suite rows (one call each; suite results in `-Suite` order):

| ID | Call | Record | Suite results (suite: `seconds`, `diag req`, effective, reason) | Exit |
|---|---|---|---|---|
| TRS-57 | `-Suite pester,bats`, seam `pass` | present-fresh, `pester` 360 | `pester`: 360, true, T6, `TIER_T6`; `bats`: null, false, CURRENT, `SUITE_NOT_MAPPED` | 3 |
| TRS-58 | `-Suite pytest,pester`, seam `pass` | present-fresh, `pytest` 100, `pester` 240 | `pytest`: 100, false, CURRENT, `TIER_T0`; `pester`: 240, true, T4, `TIER_T4` | 0 |
| TRS-59 | `-Suite pester,pytest`, seam `fail` for `pester` and `not-run` for `pytest` | present-fresh, both 360 | `pester`: 360, true, CURRENT, `DIAGNOSTIC_FAILED`; `pytest`: 360, true, CURRENT, `DIAGNOSTIC_NOT_RUN` | 3 |
| TRS-60 | `-Suite bats,pester` | missing | `bats`: null, false, CURRENT, `TIMING_RECORD_MISSING`; `pester`: null, false, CURRENT, `TIMING_RECORD_MISSING` | 3 |

Input rows (exit 2; `suites` empty; `errors` non-empty and free of absolute paths; neither file is read):

| ID | Input |
|---|---|
| TRS-61 | `-Suite mocha` (not a launcher suite) |
| TRS-62 | `-Suite pester,pester` (duplicated value) |
| TRS-63 | `-Suite Pester` (letter case differs; names are compared ordinally) |
| TRS-64 | `-Suite` absent |
| TRS-65 | `-Runtime` absent |
| TRS-66 | `-Runtime copilot` |
| TRS-67 | `-ChildCi per_child` |
| TRS-68 | `-RecordPath C:/work/ci-timings.json` (absolute, drive form) |
| TRS-69 | `-ConfigPath /etc/test-cadence.json` (absolute, rooted form) |
| TRS-70 | `-RecordPath artifacts/../ci-timings.json` (`..` segment) |
| TRS-71 | `-ConfigPath config/../test-cadence.json` (`..` segment) |
| TRS-72 | configuration file present but invalid against its schema (`boundaries.t4MinSeconds` is a string) |

Case-ID set: 251 cases. TRS-01 to TRS-09 expand over L6 (54); TRS-10 over U2 (2); TRS-11 over M4 (4); TRS-12 to TRS-43 over M4 (128); TRS-44 is one case; TRS-45 expands over `jest` and `jest-extension` (2); TRS-46 to TRS-56 over M4 (44); TRS-57 to TRS-72 are one case each (16). Every case asserts the zero-call count of the diagnostic seam where the Diag seam cell is `not invoked`, and every case with `seconds` null or below 180 is such a case.

### Normative Refresh Job-Mapping Table

Each case feeds `refresh` one qualifying run (rule TR-3) whose job list is `JOBS` with the stated change, and asserts the written record's `suites.<suite>.seconds` and `jobs[].name` set. A job's seconds is `completedAt` minus `startedAt` in whole seconds. `JOBS` holds these names with these seconds: `poshqc / PowerShell QC shard 1` to `poshqc / PowerShell QC shard 6` (300, 310, 320, 330, 340, 350); `poshqc / PowerShell QC static` (900); `poshqc / PowerShell QC` (950); `poshqc / PowerShell hook suites (Linux)` (999); `quality-checks7 / Python 3.13 coverage shard 1` (200), `quality-checks7 / Python 3.13 coverage shard 2` (210); `quality-checks7 / Python 3.13 static` (900); `quality-checks7 / Code Quality & Tests (3.13)` (950); `quality-checks7 / Code Quality & Tests (3.11)` (960); `quality-checks7 / Code Quality & Tests (3.12)` (970); `root-typescript-tests / Root TypeScript Tests (ubuntu-latest)` (66), `root-typescript-tests / Root TypeScript Tests (windows-latest)` (60); `drm-copilot-extension-tests / drm-copilot Extension Tests (ubuntu-latest)` (77), `drm-copilot-extension-tests / drm-copilot Extension Tests (windows-latest)` (70); `Change scope` (999); `CI full run` (999); `CI Required Gate` (999); `NPM Audit Gate` (999). Every job concluded `success`.

The `jobNamePrefixes` values of `config/test-cadence.json`, one per mapped suite: `pester`: `poshqc / PowerShell QC shard ` (trailing space); `pytest`: `quality-checks7 / Python 3.13 coverage shard ` (trailing space); `jest`: `root-typescript-tests / Root TypeScript Tests (`; `jest-extension`: `drm-copilot-extension-tests / drm-copilot Extension Tests (`.

| ID | Suite | Change to `JOBS` | Expected `seconds` | Expected `jobs[].name` set |
|---|---|---|---|---|
| TRJ-01 | `pester` | none (prefix `poshqc / PowerShell QC shard `) | 350 | the six `poshqc / PowerShell QC shard 1` to `poshqc / PowerShell QC shard 6` names |
| TRJ-02 | `pester` | none; asserts `poshqc / PowerShell QC static`, `poshqc / PowerShell QC`, and `poshqc / PowerShell hook suites (Linux)` are excluded although each is longer | 350 | as TRJ-01 |
| TRJ-03 | `pester` | add `poshqc / powershell qc shard 7` (960) | 350 | as TRJ-01 (ordinal case-sensitive match) |
| TRJ-04 | `pester` | add `poshqc / PowerShell QC shard` (960, no trailing space) | 350 | as TRJ-01 |
| TRJ-05 | `pytest` | none (prefix `quality-checks7 / Python 3.13 coverage shard `) | 210 | `quality-checks7 / Python 3.13 coverage shard 1`, `quality-checks7 / Python 3.13 coverage shard 2` |
| TRJ-06 | `pytest` | none; asserts `quality-checks7 / Python 3.13 static`, `quality-checks7 / Code Quality & Tests (3.13)`, `quality-checks7 / Code Quality & Tests (3.11)`, and `quality-checks7 / Code Quality & Tests (3.12)` are excluded | 210 | as TRJ-05 |
| TRJ-07 | `jest` | `root-typescript-tests / Root TypeScript Tests (ubuntu-latest)` 200, `root-typescript-tests / Root TypeScript Tests (windows-latest)` 250 | 250 | both `root-typescript-tests / Root TypeScript Tests (` names |
| TRJ-08 | `jest` | `root-typescript-tests / Root TypeScript Tests (ubuntu-latest)` 250, `root-typescript-tests / Root TypeScript Tests (windows-latest)` 200 | 250 | as TRJ-07 |
| TRJ-09 | `jest-extension` | `drm-copilot-extension-tests / drm-copilot Extension Tests (ubuntu-latest)` 200, `drm-copilot-extension-tests / drm-copilot Extension Tests (windows-latest)` 250 | 250 | both `drm-copilot-extension-tests / drm-copilot Extension Tests (` names |
| TRJ-10 | `jest` | none; asserts no `drm-copilot-extension-tests / ` job is counted for `jest` | 66 | as TRJ-07 |
| TRJ-11 | `jest-extension` | none; asserts no `root-typescript-tests / ` job is counted for `jest-extension` | 77 | as TRJ-09 |
| TRJ-12 | each of M4 | none; asserts `Change scope`, `CI full run`, `CI Required Gate`, and `NPM Audit Gate` are counted for no suite | 350, 210, 66, 77 | as TRJ-01, TRJ-05, TRJ-07, TRJ-09 |
| TRJ-13 | `pester` | only shards 1 and 2, at 300 and 500 | 500 (maximum, not the sum 800) | `poshqc / PowerShell QC shard 1`, `poshqc / PowerShell QC shard 2` |
| TRJ-14 | `pester` | shard 1 `startedAt` `2026-11-28T10:00:00Z`, `completedAt` `2026-11-28T10:04:10Z`, the other shards 0 | 250 | as TRJ-01 |

Case-ID set: `TRJ-01` to `TRJ-14`, 14 cases. `TCT-CONFIG-COMMITTED` asserts that `config/test-cadence.json` declares exactly the four `jobNamePrefixes` values above, one per mapped suite.

### Normative Refresh Run-Selection Table

A run qualifies when all of these hold: `event` `push`, `headBranch` `main`, `status` `completed`, `conclusion` `success`, a job named `CI full run` with conclusion `success`, at least one job matching each mapped suite's prefix, every matching job concluded `success`, and every matching job has `startedAt` and `completedAt` with a non-negative difference (decision DEC-43). Among qualifying runs, the newest by `createdAt` is chosen; equal `createdAt` values are ordered by the larger `databaseId` (decision DEC-44). `refresh` reads at most the 20 most recent runs that `gh run list` returns.

| ID | Runs returned (newest `createdAt` first unless stated) | Expected selection | Reason | Exit | Record write |
|---|---|---|---|---|---|
| TRN-01 | run A (`2026-11-28T10:00:00Z`), run B (`2026-11-27T10:00:00Z`), both qualifying | A | `REFRESH_OK` | 0 | written once, `run_id` of A |
| TRN-02 | the runs of TRN-01 listed with B first | A | `REFRESH_OK` | 0 | written once, `run_id` of A |
| TRN-03 | A with `CI full run` concluded `skipped`, B qualifying | B | `REFRESH_OK` | 0 | written once, `run_id` of B |
| TRN-04 | A without a `CI full run` job, B qualifying | B | `REFRESH_OK` | 0 | written once, `run_id` of B |
| TRN-05 | A with `event` `pull_request`, B qualifying | B | `REFRESH_OK` | 0 | written once, `run_id` of B |
| TRN-06 | A with `headBranch` `release`, B qualifying | B | `REFRESH_OK` | 0 | written once, `run_id` of B |
| TRN-07 | A with `conclusion` `failure`, B qualifying | B | `REFRESH_OK` | 0 | written once, `run_id` of B |
| TRN-08 | A with `status` `in_progress`, B qualifying | B | `REFRESH_OK` | 0 | written once, `run_id` of B |
| TRN-09 | A with no `poshqc / PowerShell QC shard ` job, B qualifying | B | `REFRESH_OK` | 0 | written once, `run_id` of B |
| TRN-10 | A with `poshqc / PowerShell QC shard 3` concluded `cancelled`, B qualifying | B | `REFRESH_OK` | 0 | written once, `run_id` of B |
| TRN-11 | A and B qualifying with equal `createdAt`; B has the larger `databaseId` | B | `REFRESH_OK` | 0 | written once, `run_id` of B |
| TRN-12 | no qualifying run; an existing record is present | none | `REFRESH_NO_QUALIFYING_RUN` | 3 | writer seam called zero times; existing record unchanged |
| TRN-13 | no qualifying run; no existing record | none | `REFRESH_NO_QUALIFYING_RUN` | 3 | writer seam called zero times |
| TRN-14 | `gh run list` exits non-zero | none | `REFRESH_GH_FAILED` | 3 | writer seam called zero times; existing record unchanged |
| TRN-15 | `gh run view` of the selected run's jobs exits non-zero | none | `REFRESH_GH_FAILED` | 3 | writer seam called zero times; existing record unchanged |
| TRN-16 | TRN-01; artifact `poshqc-test-results` present and unexpired on A | A | `REFRESH_OK` | 0 | `suites.pester.per_file_coverage` `true` |
| TRN-17 | TRN-01; artifact `poshqc-test-results` expired on A | A | `REFRESH_OK` | 0 | `suites.pester.per_file_coverage` `false` |
| TRN-18 | TRN-01; artifact `python-coverage` absent on A | A | `REFRESH_OK` | 0 | `suites.pytest.per_file_coverage` `false` |
| TRN-19 | TRN-01; `perFileCoverageArtifact` null for `jest` and `jest-extension` | A | `REFRESH_OK` | 0 | `per_file_coverage` `false` for both Jest suites |
| TRN-20 | TRN-01; the written text is read back through the record-state function of `TestCadenceTier.psm1` at the same clock | A | `REFRESH_OK` | 0 | record state `present-fresh`; no path, host, user, or session value in the text |

Case-ID set: `TRN-01` to `TRN-20`, 20 cases.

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
| `record_detail` | string or null | one code of the check order of `### Normative Timing-Record Field Table` (`RECORD_NOT_JSON`, `RECORD_NOT_OBJECT`, `RECORD_DUPLICATE_KEY`, `RECORD_UNKNOWN_KEY`, `RECORD_UNKNOWN_SUITE`, `RECORD_FIELD_ABSENT`, `RECORD_FIELD_NULL`, `RECORD_FIELD_TYPE`, `RECORD_FIELD_RANGE`, `RECORD_FIELD_FORMAT`, `RECORD_SCHEMA_VERSION`, `RECORD_JOBS_EMPTY`, `RECORD_JOB_NAME`, `RECORD_SUITE_MISSING`, `RECORD_SECONDS_NOT_MAX`, `RECORD_TIME_FUTURE`, `RECORD_TIME_ORDER`, `RECORD_STALE`, `RECORD_NOT_ON_MAIN_WORKFLOW`, `RECORD_NOT_ON_MAIN_EVENT`, `RECORD_NOT_ON_MAIN_BRANCH`, `RECORD_NOT_ON_MAIN_ANCESTRY`); null when `record_state` is `present-fresh`, `missing`, or `not-read` (decision DEC-45) |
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
| `resolve` | every suite reason is `TIER_T0`, `TIER_T2`, `TIER_T4`, `TIER_T6`, `TIER_T6_CAPPED`, or `DIAGNOSTIC_FAILED` | not used | rows TRS-61 to TRS-72 | any suite reason is `TIMING_RECORD_MISSING`, `TIMING_RECORD_UNPARSEABLE`, `TIMING_RECORD_STALE`, `TIMING_RECORD_NOT_ON_MAIN`, `SUITE_NOT_MAPPED`, `DIAGNOSTIC_NOT_RUN`, or `TIER_CONFIG_MISSING` |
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

### Normative Restart Path-Normalization Table

Rule SR-5 in full (decision DEC-47): each `-ChangedPath` value and the `-FeatureFolder` value are normalized by replacing every backslash with a forward slash, collapsing repeated slashes, removing `.` segments, and removing a trailing slash. A value that is empty, rooted (a leading slash, a drive letter followed by a colon, or a leading double separator), or contains a `..` segment after separator replacement is invalid input (exit 2). Normalized paths are compared with an ordinal ignore-case comparison for the feature-folder exclusion, for the trigger patterns of rule SR-4, and for de-duplication; two values that normalize to the same path under that comparison count once. Reported `files` use the normalized form with the letter case of the first occurrence. Unless stated, `-FeatureFolder` is `.dev/active/1244-runtime-tiered-test-cadence`, `-MergeOccurred` and `-Doubt` are absent, and `scopedRestart.maxChangedFiles` is 10.

| ID | `-ChangedPath` values | Other input | `decision` | `triggers` (trigger: files) | `changed_file_count` | Exit |
|---|---|---|---|---|---|---|
| SRN-01 | `scripts/powershell/Foo.ps1` | none | `scoped` | none | 1 | 0 |
| SRN-02 | `scripts\powershell\Foo.ps1` | none | `scoped` | none | 1 | 0 |
| SRN-03 | `Scripts/PowerShell/FOO.ps1` | none | `scoped` | none | 1 | 0 |
| SRN-04 | `scripts/powershell/Foo.ps1`, `scripts\powershell\Foo.ps1` | none | `scoped` | none | 1 | 0 |
| SRN-05 | `scripts/powershell/Foo.ps1`, `SCRIPTS/powershell/foo.PS1` | none | `scoped` | none | 1 | 0 |
| SRN-06 | `./scripts/powershell/Foo.ps1` | none | `scoped` | none | 1 | 0 |
| SRN-07 | `scripts//powershell/Foo.ps1` | none | `scoped` | none | 1 | 0 |
| SRN-08 | `.dev\active\1244-runtime-tiered-test-cadence\spec.md` | none | `scoped` | none | 0 | 0 |
| SRN-09 | `.DEV/Active/1244-Runtime-Tiered-Test-Cadence/spec.md` | none | `scoped` | none | 0 | 0 |
| SRN-10 | `.dev/active/1244-runtime-tiered-test-cadence/spec.md` | `-FeatureFolder .dev\active\1244-runtime-tiered-test-cadence` | `scoped` | none | 0 | 0 |
| SRN-11 | `Config\Test-Cadence.json` | none | `full` | `TOOL_CONFIG`: `Config/Test-Cadence.json` | 1 | 0 |
| SRN-12 | `config/sub/x.json` | none | `scoped` | none (not directly under `config/`) | 1 | 0 |
| SRN-13 | `.GitHub\Workflows\ci.yml` | none | `full` | `WORKFLOW`: `.GitHub/Workflows/ci.yml` | 1 | 0 |
| SRN-14 | `tests\Fixtures\a.json` | none | `full` | `SHARED_TEST_SUPPORT`: `tests/Fixtures/a.json` | 1 | 0 |
| SRN-15 | `tests/x/CONFTEST.PY` | none | `full` | `SHARED_TEST_SUPPORT`: `tests/x/CONFTEST.PY` | 1 | 0 |
| SRN-16 | `Package.JSON` | none | `full` | `MANIFEST`: `Package.JSON` | 1 | 0 |
| SRN-17 | `Poetry.Lock` | none | `full` | `LOCKFILE`: `Poetry.Lock` | 1 | 0 |
| SRN-18 | `a\B.PS1`, `c\D.PY` | none | `full` | `MULTI_LANGUAGE`: `a/B.PS1`, `c/D.PY` | 2 | 0 |
| SRN-19 | eleven distinct paths `src/f01.ts` to `src/f11.ts`, each given twice, once with backslashes | none | `full` | `FILE_COUNT`: the eleven forward-slash paths | 11 | 0 |
| SRN-20 | ten distinct paths `src/f01.ts` to `src/f10.ts`, each given twice, once with backslashes | none | `scoped` | none | 10 | 0 |
| SRN-21 | none (empty list) | none | `scoped` | none | 0 | 0 |
| SRN-22 | `C:/repo/x.ps1` | none | invalid input | none | n/a | 2 |
| SRN-23 | `C:\repo\x.ps1` | none | invalid input | none | n/a | 2 |
| SRN-24 | `/repo/x.ps1` | none | invalid input | none | n/a | 2 |
| SRN-25 | `\\server\share\x.ps1` | none | invalid input | none | n/a | 2 |
| SRN-26 | `..\x.ps1` | none | invalid input | none | n/a | 2 |
| SRN-27 | `a/../b.ps1` | none | invalid input | none | n/a | 2 |
| SRN-28 | `a\..\b.ps1` | none | invalid input | none | n/a | 2 |
| SRN-29 | an empty string | none | invalid input | none | n/a | 2 |
| SRN-30 | `scripts/powershell/Foo.ps1` | `-FeatureFolder C:/repo/.dev/active/x` | invalid input | none | n/a | 2 |

Case-ID set: `SRN-01` to `SRN-30`, 30 cases. Every exit-2 case asserts that `errors` is non-empty and holds no absolute path.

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
  - `tests/scripts/claude-runtime/runtime-tier-ledger.Tests.ps1` (data-driven test over `### Ledger Chain Keys and Ordering (rule LG-8)`)
  - The normative-table data files of rule ND-1: `tests/scripts/claude-skills/test-execution-policy/data/timing-record-fields.json`, `tests/scripts/claude-skills/test-execution-policy/data/tier-resolution.json`, `tests/scripts/claude-skills/test-execution-policy/data/refresh-job-mapping.json`, `tests/scripts/claude-skills/test-execution-policy/data/refresh-run-selection.json`, `tests/scripts/claude-skills/test-execution-policy/data/restart-path-normalization.json`, `tests/scripts/claude-runtime/data/runtime-tier-wording.json`, `tests/scripts/claude-runtime/data/runtime-tier-ledger.json`
  - `.dev/engineering/process-reductions/0016-runtime-tiered-test-cadence.md`
  - `.dev/potential/2026-11-28-ci-lane-separation-and-outlier-tests.md`
- SF-4 Generated outputs (written by the generator runs of SF-1):
  - `.claude/skills/execution-environment/SKILL.md`, `extensions/drm-copilot/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md`
  - `.claude/skills/test-execution-policy/SKILL.md`, `extensions/drm-copilot/resources/claude-customizations/.claude/skills/test-execution-policy/SKILL.md`
  - `.claude/skills/test-execution-policy/scripts/TestCadenceTier.psm1`, `.claude/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1`, `.claude/skills/test-execution-policy/scripts/TestCadenceCoverage.psm1`, `.claude/skills/test-execution-policy/scripts/Invoke-TestCadence.ps1`
  - `extensions/drm-copilot/resources/claude-customizations/.claude/skills/test-execution-policy/scripts/TestCadenceTier.psm1`, `extensions/drm-copilot/resources/claude-customizations/.claude/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1`, `extensions/drm-copilot/resources/claude-customizations/.claude/skills/test-execution-policy/scripts/TestCadenceCoverage.psm1`, `extensions/drm-copilot/resources/claude-customizations/.claude/skills/test-execution-policy/scripts/Invoke-TestCadence.ps1`
  - `.claude/skills/evidence-and-timestamp-conventions/SKILL.md`, `extensions/drm-copilot/resources/claude-customizations/.claude/skills/evidence-and-timestamp-conventions/SKILL.md`
  - `.claude/rules/general-code-change.md`, `.agents/skills/general-code-change/SKILL.md`, `extensions/drm-copilot/resources/claude-customizations/.claude/rules/general-code-change.md`, `extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/general-code-change/SKILL.md`. The copilot target `.github/instructions/general-code-change.instructions.md` and its bundle copy `extensions/drm-copilot/resources/customizations/.github/instructions/general-code-change.instructions.md` do not change: `scripts/harness-generation/sources/rules/general-code-change.json` gives the copilot target its own sections, none of them `mandatory-toolchain-loop` (decision DEC-48).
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
- SF-7 Mergeability with sibling item 3: every edit to a file shared with sibling item 3 (`.claude/skills/orchestrate/SKILL.md` and its bundle copy, `.agents/skills/execution-environment/SKILL.md` and its copies, `.dev/engineering/process-reductions/README.md`, and, by decision DEC-62, `extensions/drm-copilot/resources/claude-customizations/pack-manifests/core.json` and `extensions/drm-copilot/resources/codex-and-agents-customizations/pack-manifests/core.json`) is a new paragraph, bullet, clause, or section, with no reordering, rewording, or deletion of existing text, so the change merges in either order. The S9 paragraph does not edit S9 steps 1 to 7 or the `Child CI opt-out (issue #1233):` paragraph. The README index row conflict with entry 0017 resolves by keeping both rows in number order. If entry 0017 lands first, the executor re-checks before merging that no 0016 block lies inside a 0017 region.
- SF-8 Wording to avoid in new text (forbidden by existing contract tests): `the full unit suite`, `a phase gate or the final QA loop`, `targeted tests`, `Targeted runs are allowed`, `no test suite runs`, `no earlier figure`, `repeat until clean`, `single-process`, `seeded`, `shuffled`. Existing tokens pinned by `tests/scripts/claude-runtime/test-cadence-wording.Tests.ps1` (`restart from step 1`, `one clean pass`, `runs only at the `Phase 0 baseline` and in the final QA loop`) stay true.

### Normative Per-Surface Wording Table

This table replaces the plan's `## Asserted Wording Tokens` rows W-A1 to W-J as the source of every asserted wording token (decision DEC-49). It is mirrored in `tests/scripts/claude-runtime/data/runtime-tier-wording.json` and asserted by `tests/scripts/claude-runtime/runtime-tier-wording.Tests.ps1`.

Token rules (decision DEC-50): each token is one line of literal text; it contains no backslash, backtick, `<`, `>`, `${`, `$(`, or `%`; the authored text carries the token as plain text, with no code span or emphasis inside the token span; a token is found when it occurs in the scope after the scope's text and the token are both whitespace-normalized (each run of whitespace becomes one space), with an ordinal comparison. Scope rules: a heading scope runs from the heading line to the next heading of the same or a higher level, or to the end of the file; when the heading occurs more than once in the file, the token must occur in every occurrence; a `.toml` surface uses whole-file scope for every row; a paragraph scope runs from the line that begins with the label to the next blank line; a workflow-step scope runs from the step's `- name:` line to the next `- name:` line of the same job.

Surfaces. The surface set was derived from `scripts/harness-generation/sources/rules/general-code-change.json`, `scripts/harness-generation/sources/agents/atomic-executor.json`, `scripts/harness-generation/sources/agents/atomic-planner.json`, the skill entries of `config/harness-parity-matrix.json` (generator `harness-generation/skills` for the `.claude` copies of execution-environment, test-execution-policy, and evidence-and-timestamp-conventions), the Codex variant names of rule SF-4, and the bundle copies under `extensions/drm-copilot/resources/`. Kind is `source` (edited by hand), `generated` (written by a generator run of rule SF-1), or `copy` (re-copied byte-identical, rule SF-5, or a generated bundle copy).

| Surface | Path | Kind |
|---|---|---|
| SA1 | `.claude/skills/atomic-plan-contract/SKILL.md` | source |
| SA2 | `.agents/skills/atomic-plan-contract/SKILL.md` | source |
| SA3 | `extensions/drm-copilot/resources/claude-customizations/.claude/skills/atomic-plan-contract/SKILL.md` | copy |
| SA4 | `extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/atomic-plan-contract/SKILL.md` | copy |
| SB1 | `.agents/skills/execution-environment/SKILL.md` | source |
| SB2 | `.claude/skills/execution-environment/SKILL.md` | generated |
| SB3 | `extensions/drm-copilot/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md` | generated |
| SB4 | `extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md` | copy |
| SC1 | `.agents/skills/test-execution-policy/SKILL.md` | source |
| SC2 | `.claude/skills/test-execution-policy/SKILL.md` | generated |
| SC3 | `extensions/drm-copilot/resources/claude-customizations/.claude/skills/test-execution-policy/SKILL.md` | generated |
| SC4 | `extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/test-execution-policy/SKILL.md` | copy |
| SD1 | `.agents/skills/evidence-and-timestamp-conventions/SKILL.md` | source |
| SD2 | `.claude/skills/evidence-and-timestamp-conventions/SKILL.md` | generated |
| SD3 | `extensions/drm-copilot/resources/claude-customizations/.claude/skills/evidence-and-timestamp-conventions/SKILL.md` | generated |
| SD4 | `extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/evidence-and-timestamp-conventions/SKILL.md` | copy |
| SE1 | `scripts/harness-generation/sources/rules/general-code-change.md` | source |
| SE2 | `.claude/rules/general-code-change.md` | generated |
| SE3 | `.agents/skills/general-code-change/SKILL.md` | generated |
| SE4 | `extensions/drm-copilot/resources/claude-customizations/.claude/rules/general-code-change.md` | generated |
| SE5 | `extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/general-code-change/SKILL.md` | generated |
| SF1 | `AGENTS.md` | source |
| SF2 | `extensions/drm-copilot/resources/codex-and-agents-customizations/AGENTS.md` | copy |
| SG01 | `scripts/harness-generation/sources/agents/atomic-executor.md` | source |
| SG02 | `.claude/agents/atomic-executor.md` | generated |
| SG03 | `extensions/drm-copilot/resources/claude-customizations/.claude/agents/atomic-executor.md` | generated |
| SG04 | `.codex/agents/atomic-executor.toml` | generated |
| SG05 | `extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/agents/atomic-executor.toml` | generated |
| SG06 | `.codex/agents/atomic-executor-c1.toml` | generated |
| SG07 | `.codex/agents/atomic-executor-c2.toml` | generated |
| SG08 | `.codex/agents/atomic-executor-c3.toml` | generated |
| SG09 | `.codex/agents/atomic-executor-c3-elevated.toml` | generated |
| SG10 | `.codex/agents/atomic-executor-c4.toml` | generated |
| SG11 | `extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c1.toml` | generated |
| SG12 | `extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c2.toml` | generated |
| SG13 | `extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c3.toml` | generated |
| SG14 | `extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c3-elevated.toml` | generated |
| SG15 | `extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c4.toml` | generated |
| SH01 | `scripts/harness-generation/sources/agents/atomic-planner.md` | source |
| SH02 | `.claude/agents/atomic-planner.md` | generated |
| SH03 | `extensions/drm-copilot/resources/claude-customizations/.claude/agents/atomic-planner.md` | generated |
| SH04 | `.codex/agents/atomic-planner.toml` | generated |
| SH05 | `extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/agents/atomic-planner.toml` | generated |
| SH06 | `.codex/agents/atomic-planner-c1.toml` | generated |
| SH07 | `.codex/agents/atomic-planner-c2.toml` | generated |
| SH08 | `.codex/agents/atomic-planner-c3.toml` | generated |
| SH09 | `.codex/agents/atomic-planner-c3-elevated.toml` | generated |
| SH10 | `.codex/agents/atomic-planner-c4.toml` | generated |
| SH11 | `extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/agents/atomic-planner-c1.toml` | generated |
| SH12 | `extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/agents/atomic-planner-c2.toml` | generated |
| SH13 | `extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/agents/atomic-planner-c3.toml` | generated |
| SH14 | `extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/agents/atomic-planner-c3-elevated.toml` | generated |
| SH15 | `extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/agents/atomic-planner-c4.toml` | generated |
| SI1 | `.claude/skills/orchestrate/SKILL.md` | source |
| SI2 | `extensions/drm-copilot/resources/claude-customizations/.claude/skills/orchestrate/SKILL.md` | copy |
| SJ1 | `.claude/skills/feature-review-workflow/SKILL.md` | source |
| SJ2 | `.agents/skills/feature-review-workflow/SKILL.md` | source |
| SJ3 | `extensions/drm-copilot/resources/claude-customizations/.claude/skills/feature-review-workflow/SKILL.md` | copy |
| SJ4 | `extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/feature-review-workflow/SKILL.md` | copy |
| SK1 | `.dev/templates/bug/plan.yyyy-MM-ddTHH-mm.md` | source |
| SK2 | `.dev/templates/feature/plan.yyyy-MM-ddTHH-mm.md` | source |
| SK3 | `.dev/templates/refactor/plan.yyyy-MM-ddTHH-mm.md` | source |
| SK4 | `extensions/drm-copilot/resources/feature-templates/bug/plan.yyyy-MM-ddTHH-mm.md` | copy |
| SK5 | `extensions/drm-copilot/resources/feature-templates/feature/plan.yyyy-MM-ddTHH-mm.md` | copy |
| SK6 | `extensions/drm-copilot/resources/feature-templates/refactor/plan.yyyy-MM-ddTHH-mm.md` | copy |
| SL1 | `.github/workflows/_quality-checks.yml` | source |
| SM1 | `.dev/engineering/process-reductions/0016-runtime-tiered-test-cadence.md` | source |
| SM2 | `.dev/engineering/process-reductions/README.md` | source |

68 surfaces. Excluded, because no rule of this item reaches them: `.github/instructions/general-code-change.instructions.md` and `extensions/drm-copilot/resources/customizations/.github/instructions/general-code-change.instructions.md` (decision DEC-48), `.agents/skills/orchestrate/SKILL.md` and `extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/orchestrate/SKILL.md` (Codex runs cap at `T4`, rule SF-6), and `extensions/drm-copilot/resources/templates/policy_audit/AGENTS.md` (a different file from `AGENTS.md`).

Surface groups used in the Surfaces column: `GA` = SA1 to SA4; `GB` = SB1 to SB4; `GC` = SC1 to SC4; `GD` = SD1 to SD4; `GEF` = SE1 to SE5, SF1, SF2; `GG` = SG01 to SG15; `GH` = SH01 to SH15; `GI` = SI1, SI2; `GJ` = SJ1 to SJ4; `GK` = SK1 to SK6. A row expands into one case per surface of its group, with case ID `<row ID>@<surface ID>` (for example `WT-09@SA3`).

| ID | Rule | Surfaces | Scope | Token |
|---|---|---|---|---|
| WT-01 | T6-1, SF-2 | GA | `## Test Cadence (Mandatory)` | `Final QA loop (by runtime tier).` |
| WT-02 | T6-2, SF-2 | GA | `## Test Cadence (Mandatory)` | `the full run of the final QA loop is the CI run on the PR head` |
| WT-03 | SF-2 | GA | `## Test Cadence (Mandatory)` | `### Runtime Tiers` |
| WT-04 | T6-1 | GA | `### Runtime Tiers` | `there is no local full run in the final QA loop` |
| WT-05 | T6-1 | GA | `### Runtime Tiers` | `the local test step runs the selection of changed code in coverage mode` |
| WT-06 | T6-2 | GA | `### Runtime Tiers` | `the CI run on the PR head is the full run and the coverage gate` |
| WT-07 | SR-2 | GA | `### Runtime Tiers` | `a scoped pass, which measures no coverage` |
| WT-08 | SR-6 | GA | `### Runtime Tiers` | `one full confirmation pass runs on the tree that goes to review` |
| WT-09 | SR-6, AC-20 | GA | `### Runtime Tiers` | `coverage thresholds and the baseline comparison are evaluated only in the confirmation pass` |
| WT-10 | SR-6 | GA | `### Runtime Tiers` | `a failure in the confirmation pass restarts the cycle` |
| WT-11 | SR-6 | GA | `### Runtime Tiers` | `requires a new confirmation pass` |
| WT-12 | SR-7 | GA | `### Runtime Tiers` | `Pass type:` |
| WT-13 | SR-7 | GA | `### Runtime Tiers` | `Tier:` |
| WT-14 | SR-7 | GA | `### Runtime Tiers` | `Restart reason:` |
| WT-15 | SR-7 | GA | `### Runtime Tiers` | `Trigger files:` |
| WT-16 | SR-7 | GA | `### Runtime Tiers` | `Duration seconds:` |
| WT-17 | TB-2 | GA | `### Runtime Tiers` | `at or above 180 seconds` |
| WT-18 | CP | GA | `### Runtime Tiers` | `CAP_CODEX_RUNTIME` |
| WT-19 | CP | GA | `### Runtime Tiers` | `CAP_CHILD_CI_INTEGRATION_ONLY` |
| WT-20 | CP | GA | `### Runtime Tiers` | `CAP_FAST_MODE` |
| WT-21 | CP | GA | `### Runtime Tiers` | `CAP_NO_CI_PER_FILE_COVERAGE` |
| WT-22 | FR-1 | GA | `### Runtime Tiers` | `Runtime tiers:` |
| WT-23 | FR-2 | GA | `### Runtime Tiers` | `test-cadence-tier.` |
| WT-24 | BL-4 | GA | `### Runtime Tiers` | `ci-baseline.` |
| WT-25 | T6-3 | GA | `### Runtime Tiers` | `ci-coverage-gate.` |
| WT-26 | SF-2 precedence | GA | `### Runtime Tiers` | `## Phase 0 Requirements` |
| WT-27 | SF-2 precedence | GA | `### Runtime Tiers` | `## Short-Path Minimal Plan Contract` |
| WT-28 | SF-2 precedence | GA | `### Runtime Tiers` | `## Coverage Evidence Contract (Mandatory when policy requires coverage)` |
| WT-29 | SF-2 precedence | GA | `### Runtime Tiers` | `## Final QA Loop (Required for Code/Test Changes)` |
| WT-30 | SR-1, SF-2 | GA | `## Final QA Loop (Required for Code/Test Changes)` | `4-minute tier` |
| WT-31 | SR-2, SR-6 | GA | `## Final QA Loop (Required for Code/Test Changes)` | `a restart is a scoped pass followed by one full confirmation pass` |
| WT-32 | SR-6, AC-20 | GA | `## Final QA Loop (Required for Code/Test Changes)` | `coverage thresholds and the baseline comparison are evaluated only in the confirmation pass` |
| WT-33 | SF-2 | GB | whole file | `## Runtime-Tiered Test Cadence` |
| WT-34 | SF-2 | GB | `## Runtime-Tiered Test Cadence` | `Invoke-TestCadence.ps1` |
| WT-35 | FR-2 | GB | `## Runtime-Tiered Test Cadence` | `test-cadence-tier.` |
| WT-36 | BL-6, DEC-33 | GB | `## CI Shape and Required Checks` | `Upload combined Python coverage` |
| WT-37 | BL-6, DEC-33 | GB | `## CI Shape and Required Checks` | `artifacts/python/coverage.json` |
| WT-38 | SF-2 | GB | `## Contract Tests That Pin Mirrored Files` | `runtime-tier-wording.Tests.ps1` |
| WT-39 | SF-2 | GC | whole file | `## Runtime Tier Commands` |
| WT-40 | API | GC | `## Runtime Tier Commands` | `Invoke-TestCadence.ps1` |
| WT-41 | API | GC | `## Runtime Tier Commands` | `refresh` |
| WT-42 | API | GC | `## Runtime Tier Commands` | `resolve` |
| WT-43 | API | GC | `## Runtime Tier Commands` | `diagnose` |
| WT-44 | API | GC | `## Runtime Tier Commands` | `baseline` |
| WT-45 | API | GC | `## Runtime Tier Commands` | `compare` |
| WT-46 | API | GC | `## Runtime Tier Commands` | `restart-decision` |
| WT-47 | BL-4 | GD | `### Baseline Evidence Output Summary (Required)` | `ci-baseline.` |
| WT-48 | BL-4 | GD | `### Baseline Evidence Output Summary (Required)` | `the baseline artifact is the CI baseline evidence` |
| WT-49 | SR-1, SF-2 | GEF | `## Mandatory Toolchain Loop` | `4-minute runtime tier` |
| WT-50 | SR-6, SF-2 | GEF | `## Mandatory Toolchain Loop` | `one full confirmation pass` |
| WT-51 | BL, SF-2 | GG | `## Toolchain Commands` | `CI merge-base baseline evidence` |
| WT-52 | SR-6, SF-2 | GG | `## Toolchain Commands` | `one full confirmation pass` |
| WT-53 | T6-1, SF-2 | GG | `## Toolchain Commands` | `the selection of changed code in coverage mode` |
| WT-54 | FR-1 | GH | `## Plan Structure` | `Runtime tiers:` |
| WT-55 | FR-1, AC-17 | GH | `## Requirements` | `a planner prompt without that line means CURRENT for every suite` |
| WT-56 | SR-8 | GH | `## Requirements` | `carries a final-QA task for one full confirmation pass` |
| WT-57 | T6-3 | GI | whole file | `Runtime-tier coverage gate (issue #1244):` |
| WT-58 | T6-3 | GI | paragraph `Runtime-tier coverage gate (issue #1244):` | `compare -HeadRunId` |
| WT-59 | T6-3 | GI | paragraph `Runtime-tier coverage gate (issue #1244):` | `ci-coverage-gate.` |
| WT-60 | T6-3, AC-16 | GI | paragraph `Runtime-tier coverage gate (issue #1244):` | `records step9_status as passed only when the compare command exits 0` |
| WT-61 | T6-3, DEC-21 | GI | paragraph `Runtime-tier coverage gate (issue #1244):` | `COMPARE_ARTIFACT_MISSING` |
| WT-62 | T6-3 | GI | paragraph `Runtime-tier coverage gate (issue #1244):` | `## Remediation Loop — CI-Failure Handling` |
| WT-63 | T6-4 | GI | whole file | `### Runtime Tier Before Planning (issue #1244)` |
| WT-64 | T6-4 | GI | `### Runtime Tier Before Planning (issue #1244)` | `Invoke-TestCadence.ps1 refresh` |
| WT-65 | T6-4 | GI | `### Runtime Tier Before Planning (issue #1244)` | `Invoke-TestCadence.ps1 resolve` |
| WT-66 | T6-4, FR-2 | GI | `### Runtime Tier Before Planning (issue #1244)` | `test-cadence-tier.` |
| WT-67 | T6-4, FR-1 | GI | `### Runtime Tier Before Planning (issue #1244)` | `Runtime tiers:` |
| WT-68 | T6-5 | GJ | `## Ordered Procedure` | `repository-wide coverage totals come from the ci-coverage-gate evidence` |
| WT-69 | SR-8 | GK | whole file | `**Runtime tier rule:**` |
| WT-70 | SR-8 | GK | paragraph `**Runtime tier rule:**` | `Runtime tiers:` |
| WT-71 | SR-8 | GK | paragraph `**Runtime tier rule:**` | `one full confirmation pass` |
| WT-72 | BL-6 | SL1 | step `Upload combined Python coverage` of job `python-coverage-combine` | `name: Upload combined Python coverage` |
| WT-73 | BL-6 | SL1 | step `Upload combined Python coverage` of job `python-coverage-combine` | `name: python-coverage` |
| WT-74 | BL-6 | SL1 | step `Upload combined Python coverage` of job `python-coverage-combine` | `coverage.xml` |
| WT-75 | BL-6 | SL1 | step `Upload combined Python coverage` of job `python-coverage-combine` | `artifacts/python/coverage.json` |
| WT-76 | BL-6 | SL1 | step `Upload combined Python coverage` of job `python-coverage-combine` | `inputs.run-heavy` |
| WT-77 | LG-1 | SM1 | `## Summary` | `reduction: 0016` |
| WT-78 | LG-1 | SM1 | `## Summary` | `Issue: #1244` |
| WT-79 | LG-1 | SM1 | `## Summary` | `#1095` |
| WT-80 | LG-2 | SM1 | `## Reason and Evidence` | `867` |
| WT-81 | LG-6, SR-9 | SM1 | `## Revert Signals` | `stage_timing` |
| WT-82 | LG-6, SR-9 | SM1 | `## Revert Signals` | `Pass type` |
| WT-83 | LG-5 | SM1 | `## Revert Steps` | `Apply the blocks` |
| WT-84 | LG-5 | SM1 | `## Revert Steps` | `Re-copy mirrors and bundles` |
| WT-85 | LG-5 | SM1 | `## Revert Steps` | `Regenerate Codex variants` |
| WT-86 | LG-5 | SM1 | `## Revert Steps` | `Restore pinned hashes` |
| WT-87 | LG-5 | SM1 | `## Revert Steps` | `Restore contract-test literals` |
| WT-88 | LG-5 | SM1 | `## Revert Steps` | `Run the contract tests` |
| WT-89 | LG-7 | SM2 | `## Index` | `[0016](0016-runtime-tiered-test-cadence.md)` (the full row is asserted by LI-01 to LI-03 of rule LG-8) |
| WT-90 | SR-3, DEC-60 | GA | `### Runtime Tiers` | `before each scoped pass the executor calls restart-decision and a full decision replaces the scoped pass with a full pass` |

Case-ID set: 362 cases. WT-01 to WT-32 over GA (128); WT-90 over GA (4); WT-33 to WT-38 over GB (24); WT-39 to WT-46 over GC (32); WT-47 and WT-48 over GD (8); WT-49 and WT-50 over GEF (14); WT-51 to WT-53 over GG (45); WT-54 to WT-56 over GH (45); WT-57 to WT-67 over GI (22); WT-68 over GJ (4); WT-69 to WT-71 over GK (18); WT-72 to WT-89 are one case each (18).

Positional and negative cases of the same test, unchanged in meaning from plan rows RTW-F-POSITION, RTW-I-ORDER, RTW-K-FORBIDDEN, and RTW-K-FROZEN, with fixed IDs:

| ID | Surfaces | Assertion |
|---|---|---|
| WP-01 | GI | the paragraph `Runtime-tier coverage gate (issue #1244):` starts after the paragraph that begins `CI-dependent acceptance criteria:` and before the paragraph that begins `DONE is not written while` within `## Step S9 — CI Green Gate` |
| WP-02 | GI | `### Runtime Tier Before Planning (issue #1244)` lies inside `## Delegation Model` and before `## Preparation Mode` |
| WP-03 | SL1 | step `Upload combined Python coverage` is the step directly after step `Combine Python shard coverage` in job `python-coverage-combine` |
| WP-04 | GA | `### Runtime Tiers` is the last level-three heading inside `## Test Cadence (Mandatory)` |
| WP-05 | GK | the paragraph `**Runtime tier rule:**` is the last paragraph before the `## Pre-Mortem` heading |
| WP-06 | every surface of the table except SM1 and SM2 | no token of rule SF-8 occurs in the text this item adds (the scopes of rows WT-01 to WT-76 on that surface) |
| WP-07 | `.claude/skills/epic-orchestrate/SKILL.md`, `.claude/agents/epic-orchestrator.md` | none of the tokens of rows WT-57 to WT-67 occurs (rule SF-6) |

Case-ID set: WP-01 to WP-07 expand over their surfaces with the same `<row ID>@<surface ID>` form; WP-06 uses the 66 surface IDs SA1 to SL1, and WP-07 uses the two literal paths as one case each (`WP-07@epic-orchestrate-skill`, `WP-07@epic-orchestrator-agent`). Case count: WP-01 2, WP-02 2, WP-03 1, WP-04 4, WP-05 6, WP-06 66, WP-07 2, total 83.

## Ledger Entry 0016 (rule LG)

`.dev/engineering/process-reductions/0016-runtime-tiered-test-cadence.md`, in the format of `.dev/engineering/process-reductions/README.md`:

- LG-1 `## Summary`: `reduction: 0016`, `Date: 2026-11-28` (or the UTC landing date), `Issue: #1244`, `Merge commit: pending (PR #N)` with the pull request number, or issue number 1244 as the stand-in that entries 0005, 0011, and 0014 used until back-fill. The summary names the three reductions: R1, the local Phase 0 test-suite run is replaced at `T4` and `T6` by the CI merge-base results (amends the 2026-11-07 ruling recorded in entry 0006: the baseline stays, its producer moves to CI); R2, the final-QA full restart is replaced at `T4` by scoped restarts and one full confirmation pass; R3, the local full final run is removed at `T6`, and the coverage gate moves to the PR-head CI run read by S9. It states that the item closes #1095.
- LG-2 `## Reason and Evidence`: the owner instruction verbatim, decisions D1 to D3, the runtime values of rule RT-3, and the expected diagnostic result of rule DG-6.
- LG-3 `## Files Changed`: every path the item changed, derived as entry 0014 did (item diff against the merge base plus untracked paths, excluding the ledger folder, the feature folder, and the promotion record), each marked source, generated, or byte-identical copy.
- LG-4 `## Prior Text`: one `### Revert Block:` per canonical file and per non-identical copy, with `Current` and `Prior` fences; no stored patch, so that recorded regions stay narrow and disjoint from entry 0017. An additive passage takes a block whose `Prior` is the surrounding text without the insertion. Each `Current` occurs exactly once in its file; where an anchor line occurs twice (the planner source's Claude and Codex sections), the block includes unique surrounding text. Blocks are keyed by the paths the ledger chain reads (`Get-ProcessReductionMappedSource` and `Get-ProcessReductionDerivedSource` in `scripts/dev-tools/ProcessReductionChain.psm1`), as entries 0011 and 0014 key them: every changed path that the chain treats as non-derived gets a block under its own path, and a derived path (a bundle copy, an `.agents` skill equal to its `.claude` twin, a Codex `-c1` to `-c4` or `-c3-elevated` variant) gets none. Hand-edited paths, recorded before generation: `.claude/skills/atomic-plan-contract/SKILL.md`, `scripts/harness-generation/sources/rules/general-code-change.md`, `AGENTS.md`, `scripts/harness-generation/sources/agents/atomic-executor.md`, `scripts/harness-generation/sources/agents/atomic-planner.md`, `.claude/skills/orchestrate/SKILL.md`, `.claude/skills/feature-review-workflow/SKILL.md`, `.github/workflows/_quality-checks.yml`, `extensions/drm-copilot/resources/claude-customizations/pack-manifests/core.json` and `extensions/drm-copilot/resources/codex-and-agents-customizations/pack-manifests/core.json` (both named by `patches/0010-early-dependent-starts.patch`), the plan templates under the keys `docs/features/templates/bug/plan.yyyy-MM-ddTHH-mm.md`, `docs/features/templates/feature/plan.yyyy-MM-ddTHH-mm.md`, and `docs/features/templates/refactor/plan.yyyy-MM-ddTHH-mm.md`, and `.agents/skills/atomic-plan-contract/SKILL.md` and `.agents/skills/feature-review-workflow/SKILL.md` each when the chain treats it as non-derived. Generated outputs, recorded after generation and after the SF-5 copies are re-copied: `.claude/rules/general-code-change.md`, `.agents/skills/general-code-change/SKILL.md`, `.claude/agents/atomic-executor.md`, `.claude/agents/atomic-planner.md`, `.codex/agents/atomic-executor.toml`, `.codex/agents/atomic-planner.toml`, `.claude/skills/execution-environment/SKILL.md`, `.claude/skills/test-execution-policy/SKILL.md`, and `.claude/skills/evidence-and-timestamp-conventions/SKILL.md`; stored patch 0014 has hunks on the first six of these, and the chain keys the three skills on their `.claude` paths. `.github/instructions/general-code-change.instructions.md` does not change and takes no block (decision DEC-48). `### Ledger Chain Keys and Ordering (rule LG-8)` is the exhaustive key table and supersedes the path lists of this rule where they differ. No block's `Current` contains a line that the sibling item 3 diff adds or removes, and no 0016 insertion lies inside a sibling hunk, so the entry holds in either merge order with entry 0017 (decision DEC-36).
- LG-5 `## Revert Steps`, the labels of the README, in order: `Apply the blocks`; `Re-copy mirrors and bundles`; `Regenerate Codex variants` (including the generator `--check`); `Restore pinned hashes` (not applicable: no pinned surface is edited); `Restore contract-test literals` (remove `tests/scripts/claude-runtime/runtime-tier-wording.Tests.ps1`); `Run the contract tests`. The revert also deletes the created scripts, their tests, their pack-manifest entries, and `config/test-cadence.json`.
- LG-6 `## Revert Signals`: a regression that a local full final run would have caught reaches CI at `T6`; `T4` confirmation passes fail after clean scoped passes; a CI merge-base baseline differs from a local baseline on the same tree; the diagnostic passes a suite that later shows an outlier; the #1095 pilot measurement (rule SR-9) shows no reduction in full passes.
- LG-7 Index row in `.dev/engineering/process-reductions/README.md`: `| [0016](0016-runtime-tiered-test-cadence.md) | Runtime-tiered test cadence | 2026-11-28 | #1244 | Active |`, placed by the insertion rule LI of rule LG-8. Entry number 0017 is not used.

### Ledger Chain Keys and Ordering (rule LG-8)

Read against `.dev/engineering/process-reductions/README.md` and `.dev/engineering/process-reductions/0015-epic-child-ci-opt-out.md` at the merge base (commit `839a6b206`, the `main` merge commit directly below this branch's first commit in the branch history) and against `scripts/dev-tools/ProcessReductionChain.psm1`:

- The chain keys each `### Revert Block:` by its recorded path and keeps one in-memory state per key. `Get-ProcessReductionMappedSource` maps a bundle path under `claude-customizations/`, `codex-and-agents-customizations/`, or `customizations/` to the path below that folder; a bundle path under `feature-templates/` or `templates/` to the same path under `docs/features/templates/`; and an `.agents` or `.github` skill path to the `.claude` skill of the same name. `Get-ProcessReductionDerivedSource` treats a mapped path as derived only when its live text equals its source's after line-ending normalization, and treats a Codex `-c1` to `-c4` or `-c3-elevated` variant as `generated`. A derived or generated path takes no block.
- `Resolve-ProcessReductionLivePath` reads an absent `docs/features/templates/` key from `.dev/templates/`; the key stays the recorded path. Entry 0011 keys the three plan templates as `docs/features/templates/<kind>/plan.yyyy-MM-ddTHH-mm.md`, so entry 0016 uses the same three keys and the chain keeps one state per template file (decision DEC-51). Entry 0015 keys `.dev/templates/epic/epic.md`, a file this item does not touch.
- Entry 0015 records the orchestrate change under `.claude/skills/orchestrate/SKILL.md` and the execution-environment brief under `.claude/skills/execution-environment/SKILL.md` only (its `.agents` source is derived), adds no block for `.dev/engineering/process-reductions/README.md`, and lists its index row under `## Files Changed`. Entry 0016 follows the same pattern.

Key table (`LK`). "Block" means one or more `### Revert Block:` subsections under the key; "none" means no block. Derivation results marked "measured at merge base" were read from the tree at the merge base; the executor confirms each through `Get-ProcessReductionDerivedSource` on the tree after the SF-5 copies, and a different result is recorded as a decision line and followed (decision DEC-52).

| ID | Changed path | Kind | Block key | Blocks | Recorded |
|---|---|---|---|---|---|
| LK-01 | `.claude/skills/atomic-plan-contract/SKILL.md` | source | same path | one per edit region (Test Cadence bullet, `### Runtime Tiers`, Final QA Loop paragraph) | before generation |
| LK-02 | `.agents/skills/atomic-plan-contract/SKILL.md` | source; differs from LK-01 (274 and 316 lines, measured at merge base) | same path | one per edit region, as LK-01 | before generation |
| LK-03 | `extensions/drm-copilot/resources/claude-customizations/.claude/skills/atomic-plan-contract/SKILL.md` | copy of LK-01 | none (derived) | none | n/a |
| LK-04 | `extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/atomic-plan-contract/SKILL.md` | copy of LK-02 | none (derived) | none | n/a |
| LK-05 | `scripts/harness-generation/sources/rules/general-code-change.md` | source | same path | one (`mandatory-toolchain-loop` section) | before generation |
| LK-06 | `.claude/rules/general-code-change.md` | generated | same path | one | after generation |
| LK-07 | `.agents/skills/general-code-change/SKILL.md` | generated; maps to `.claude/skills/general-code-change/SKILL.md`, which does not exist, so it is non-derived | same path | one | after generation |
| LK-08 | `extensions/drm-copilot/resources/claude-customizations/.claude/rules/general-code-change.md` | generated copy of LK-06 | none (derived) | none | n/a |
| LK-09 | `extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/general-code-change/SKILL.md` | generated copy of LK-07 | none (derived) | none | n/a |
| LK-10 | `.github/instructions/general-code-change.instructions.md` and `extensions/drm-copilot/resources/customizations/.github/instructions/general-code-change.instructions.md` | unchanged (decision DEC-48) | none | none | n/a |
| LK-11 | `AGENTS.md` | source | same path | one | before generation |
| LK-12 | `extensions/drm-copilot/resources/codex-and-agents-customizations/AGENTS.md` | copy of LK-11 | none (derived) | none | n/a |
| LK-13 | `scripts/harness-generation/sources/agents/atomic-executor.md` | source | same path | one (`toolchain-commands` section) | before generation |
| LK-14 | `.claude/agents/atomic-executor.md` | generated | same path | one | after generation |
| LK-15 | `extensions/drm-copilot/resources/claude-customizations/.claude/agents/atomic-executor.md` | generated copy of LK-14 | none (derived) | none | n/a |
| LK-16 | `.codex/agents/atomic-executor.toml` | generated | same path | one | after generation |
| LK-17 | `extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/agents/atomic-executor.toml` | generated copy of LK-16 | none (derived) | none | n/a |
| LK-18 | the ten executor variants of surfaces SG06 to SG15 | generated variants | none (`generated`) | none | n/a |
| LK-19 | `scripts/harness-generation/sources/agents/atomic-planner.md` | source | same path | four: `plan-structure`, `requirements`, `plan-structure-2`, `requirements-2`, each `Current` ending at the next `harness-section` marker line so that it is unique | before generation |
| LK-20 | `.claude/agents/atomic-planner.md` | generated | same path | two (`## Plan Structure`, `## Requirements`) | after generation |
| LK-21 | `extensions/drm-copilot/resources/claude-customizations/.claude/agents/atomic-planner.md` | generated copy of LK-20 | none (derived) | none | n/a |
| LK-22 | `.codex/agents/atomic-planner.toml` | generated | same path | two | after generation |
| LK-23 | `extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/agents/atomic-planner.toml` | generated copy of LK-22 | none (derived) | none | n/a |
| LK-24 | the ten planner variants of surfaces SH06 to SH15 | generated variants | none (`generated`) | none | n/a |
| LK-25 | `.agents/skills/execution-environment/SKILL.md` | generator source; equal to LK-26 (257 lines each, measured at merge base) | none (derived, maps to LK-26) | none | n/a |
| LK-26 | `.claude/skills/execution-environment/SKILL.md` | generated | same path | one per edit region (new final section, CI bullet, contract-test bullet) | after generation |
| LK-27 | `extensions/drm-copilot/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md` | generated copy of LK-26 | none (derived) | none | n/a |
| LK-28 | `extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md` | copy of LK-25 | none (derived) | none | n/a |
| LK-29 | `.agents/skills/test-execution-policy/SKILL.md` | generator source; equal to LK-30 (115 lines each, measured at merge base) | none (derived, maps to LK-30) | none | n/a |
| LK-30 | `.claude/skills/test-execution-policy/SKILL.md` | generated | same path | one (`## Runtime Tier Commands`) | after generation |
| LK-31 | `extensions/drm-copilot/resources/claude-customizations/.claude/skills/test-execution-policy/SKILL.md` | generated copy of LK-30 | none (derived) | none | n/a |
| LK-32 | `extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/test-execution-policy/SKILL.md` | copy of LK-29 | none (derived) | none | n/a |
| LK-33 | `.agents/skills/evidence-and-timestamp-conventions/SKILL.md` | generator source; differs from LK-34 (192 and 191 lines, measured at merge base) | same path | one | before generation |
| LK-34 | `.claude/skills/evidence-and-timestamp-conventions/SKILL.md` | generated | same path | one | after generation |
| LK-35 | `extensions/drm-copilot/resources/claude-customizations/.claude/skills/evidence-and-timestamp-conventions/SKILL.md` | generated copy of LK-34 | none (derived) | none | n/a |
| LK-36 | `extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/evidence-and-timestamp-conventions/SKILL.md` | copy of LK-33 | none (derived) | none | n/a |
| LK-37 | `.claude/skills/orchestrate/SKILL.md` | source | same path | two (S9 paragraph, Delegation Model subsection) | before generation |
| LK-38 | `extensions/drm-copilot/resources/claude-customizations/.claude/skills/orchestrate/SKILL.md` | copy of LK-37 | none (derived) | none | n/a |
| LK-39 | `.claude/skills/feature-review-workflow/SKILL.md` | source | same path | one | before generation |
| LK-40 | `.agents/skills/feature-review-workflow/SKILL.md` | source; differs from LK-39 (206 and 200 lines, measured at merge base) | same path | one | before generation |
| LK-41 | `extensions/drm-copilot/resources/claude-customizations/.claude/skills/feature-review-workflow/SKILL.md` | copy of LK-39 | none (derived) | none | n/a |
| LK-42 | `extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/feature-review-workflow/SKILL.md` | copy of LK-40 | none (derived) | none | n/a |
| LK-43 | `.dev/templates/bug/plan.yyyy-MM-ddTHH-mm.md` | source | `docs/features/templates/bug/plan.yyyy-MM-ddTHH-mm.md` | one | before generation |
| LK-44 | `.dev/templates/feature/plan.yyyy-MM-ddTHH-mm.md` | source | `docs/features/templates/feature/plan.yyyy-MM-ddTHH-mm.md` | one | before generation |
| LK-45 | `.dev/templates/refactor/plan.yyyy-MM-ddTHH-mm.md` | source | `docs/features/templates/refactor/plan.yyyy-MM-ddTHH-mm.md` | one | before generation |
| LK-46 | `extensions/drm-copilot/resources/feature-templates/bug/plan.yyyy-MM-ddTHH-mm.md` | copy of LK-43 | none (derived through the LK-43 key) | none | n/a |
| LK-47 | `extensions/drm-copilot/resources/feature-templates/feature/plan.yyyy-MM-ddTHH-mm.md` | copy of LK-44 | none (derived through the LK-44 key) | none | n/a |
| LK-48 | `extensions/drm-copilot/resources/feature-templates/refactor/plan.yyyy-MM-ddTHH-mm.md` | copy of LK-45 | none (derived through the LK-45 key) | none | n/a |
| LK-49 | `.github/workflows/_quality-checks.yml` | source | same path | one | before generation |
| LK-50 | `extensions/drm-copilot/resources/claude-customizations/pack-manifests/core.json` | source; maps to `pack-manifests/core.json`, which does not exist, so it is non-derived | same path | one | before generation |
| LK-51 | `extensions/drm-copilot/resources/codex-and-agents-customizations/pack-manifests/core.json` | source; non-derived for the same reason | same path | one | before generation |
| LK-52 | `.dev/engineering/process-reductions/README.md` | source (index row) | none, as entry 0015 | none | n/a |
| LK-53 | every file the item creates: `config/test-cadence.json`, the four `.agents/skills/test-execution-policy/scripts/` files of rule SF-3, their four `.claude/skills/test-execution-policy/scripts/` outputs and eight bundle copies, the test files and data files of rule SF-3, `.dev/potential/2026-11-28-ci-lane-separation-and-outlier-tests.md`, and the entry itself | created | none; revert step 1 deletes each, as entry 0015 lists its created files | none | n/a |
| LK-54 | `extensions/drm-copilot/src/lib/push-down/push-down-shared-layer.ts` | source; non-derived (no `.agents` or `.claude` source) | same path | one (the four `SHARED_LAYER_ECOSYSTEM_EXCEPTIONS` entries, DEC-66) | after generation |
| LK-55 | `extensions/drm-copilot/test/lib/push-down/push-down-shared-layer.test.ts` | source; non-derived | same path | one (the exception-count pin, DEC-66) | after generation |

Case-ID set: `LK-01` to `LK-55`, 55 cases. Each case asserts, over the committed entry text, that the `### Revert Block:` headings under the key equal the Blocks cell in count, and that a "none" row has no heading under its changed path or block key.

Block order and commits:

- `## Prior Text` holds the blocks recorded before generation first, in LK order, then the blocks recorded after generation, in LK order. Several blocks of one key appear in top-to-bottom file order, and no two `Current` fences of one key overlap.
- `## Files Changed` lists every changed path in LK order, each marked source, generated, or byte-identical copy (rule LG-3).
- Every commit that creates or edits the entry carries `reduction: 0016` in its subject, including the later commits of tasks that record generated-output blocks or update `## Files Changed`.
- The entry has no `### Later Landing:` heading: all of its wording lands in this item's pull request.

Index-row insertion (`LI`):

| ID | README state when the 0016 row is written or merged | Required result |
|---|---|---|
| LI-01 | the last data row is the 0015 row | the 0016 row is inserted directly after the 0015 row and is the last data row |
| LI-02 | a 0017 row directly follows the 0015 row (sibling item 3 merged first) | the 0016 row is inserted after the 0015 row and before the 0017 row |
| LI-03 | a merge of `main` conflicts on the index rows | the resolution keeps both the 0016 and the 0017 row, in number order, with no other index row changed |

Case-ID set: `LI-01` to `LI-03`, 3 cases, each asserted over in-memory README text by `tests/scripts/claude-runtime/runtime-tier-ledger.Tests.ps1`; the committed README is asserted by `ProcessReductionLedger.Index.Tests.ps1`, unchanged.

Revert Order consequences (the README `## Revert Order` reverts newest-first by number, so 0017 is always reverted before 0016):

- 0017 lands first, 0016 second: 0016 lands after a higher-numbered entry. The README rule "number order is therefore landing order wherever regions overlap" then requires that no 0016 insertion lie inside a region that entry 0017 records and that no 0016 `Current` contain a line that 0017 adds or removes; otherwise reverting 0017 first fails to find its `Current`. The executor re-runs the sibling check of rule SF-7 and the chain tests after merging `main`, and a violation is fixed by moving the 0016 insertion outside the 0017 region, not by editing entry 0017.
- 0016 lands first, 0017 second: entry 0016 is unchanged. Keeping 0017's regions free of 0016 text, or recording that text in both fences, is the sibling's obligation under the same README rule.
- In both orders entry 0016 names no other entry in `## Revert Steps`, because the README derives later dependents at revert time.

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

Normative-table data (rule ND, design note for the planner, decision DEC-53):

- ND-1: Tests never read this spec at run time, because the feature folder moves when the item completes. Each normative table is mirrored as one committed JSON data file, and one data-driven test (`It -ForEach` over the data rows, expanded per suite or surface as the table states) asserts every case:

| Table | Data file | Test file |
|---|---|---|
| `### Normative Timing-Record Field Table` | `tests/scripts/claude-skills/test-execution-policy/data/timing-record-fields.json` | `tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1` |
| `### Normative Tier-Resolution Table` | `tests/scripts/claude-skills/test-execution-policy/data/tier-resolution.json` | `tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1` |
| `### Normative Refresh Job-Mapping Table` | `tests/scripts/claude-skills/test-execution-policy/data/refresh-job-mapping.json` | `tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1` |
| `### Normative Refresh Run-Selection Table` | `tests/scripts/claude-skills/test-execution-policy/data/refresh-run-selection.json` | `tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1` |
| `### Normative Restart Path-Normalization Table` | `tests/scripts/claude-skills/test-execution-policy/data/restart-path-normalization.json` | `tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1` |
| `### Normative Per-Surface Wording Table` (WT and WP rows, and the surface table) | `tests/scripts/claude-runtime/data/runtime-tier-wording.json` | `tests/scripts/claude-runtime/runtime-tier-wording.Tests.ps1` |
| `### Ledger Chain Keys and Ordering (rule LG-8)` (LK and LI rows) | `tests/scripts/claude-runtime/data/runtime-tier-ledger.json` | `tests/scripts/claude-runtime/runtime-tier-ledger.Tests.ps1` |

- ND-2: Each test file pins, as a literal array, the expanded case-ID list of each table it asserts (for example `TRF-01` to `TRF-134`, the 251 TRS case IDs, the 362 WT case IDs). A separate `It` per table asserts that the set of case IDs produced by expanding the data file equals the pinned list, so a missing, extra, or renamed data row fails a test. The pinned lists are generated once from the tables of this spec when the data files are written, and are not computed from the data file.
- ND-3: A data row holds every input the case needs (full record text, clock reading, seam return values, parameters) and every expected field; the test computes nothing from the spec's prose. Record text in the data file is held as one JSON string per case, so duplicate-key and malformed cases are representable.
- ND-4: The data files are JSON, not `.psd1`, because rule SR-4 treats a changed `.psd1` as a module manifest (`MANIFEST`). They live under `tests/`, outside `tests/fixtures/`, so rule SR-4 `SHARED_TEST_SUPPORT` is not triggered by an edit to them; they are read through the test file's own path (`$PSScriptRoot`), and no test writes them.
- ND-5: A change to a normative table after this spec is approved is a spec decision line plus the same change to its data file and pinned list in one task.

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

Decisions of the preparation re-plan (2026-11-28, autonomous mode; each takes the recommended option). Both atomic-executor preflight rounds of `plan.2026-11-28T17-43.md` (`evidence/other/preflight-fixes.2026-11-28T23-33.md`, `evidence/other/preflight-fixes.2026-11-29T00-00.md`) found further unasserted cases of the same rule families; these decisions replace case lists written in prose with exhaustive normative tables.

- DEC-38: `### Normative Tier Table` of version 0.2 is replaced by `### Tier Resolution Order`, `### Normative Timing-Record Field Table`, `### Normative Tier-Resolution Table`, `### Normative Refresh Job-Mapping Table`, and `### Normative Refresh Run-Selection Table`. Rule IDs are unchanged. Former row IDs map as follows: TT-01 to TT-22 to TRS-12 to TRS-44; TC-01 to TC-08 to TRS-46 to TRS-56; TR-01 to TR-15 to TRS-01 to TRS-10 and to TRF-04 (TR-01), TRF-01 (TR-02), TRF-12 (TR-03), TRF-17, TRF-23, TRF-28, TRF-33, TRF-51, TRF-61, TRF-70, and TRF-74 (TR-04), TRF-65 (TR-05), TRF-64 (TR-06), TRF-132 (TR-07), TRF-133 (TR-08), TRF-31 (TR-09), TRF-26 (TR-10), TRF-21 (TR-11), TRF-130 (TR-12), TRF-78 (TR-13, verdict changed by DEC-40), TRS-10 (TR-14), and TRS-01 (TR-15); TA-01 to TA-09 and TA-13 to TA-22 to the matching TRF rows; TA-10 to TA-12 and TA-23 to TA-27 to TRS-61 to TRS-72. The new IDs avoid the former `TR-NN` form, which read as rule TR.
- DEC-39: an unknown key at any level of the record makes it unparseable, rather than being tolerated, because `refresh` is the only writer and validation is fail-closed (DEC-19).
- DEC-40: a mapped suite absent from `suites` makes the record unparseable (`RECORD_SUITE_MISSING`), replacing the former row TR-13 result `SUITE_NOT_MAPPED`. `refresh` writes a record only from a run that has jobs for every mapped suite (DEC-43), so a record without one is malformed. `SUITE_NOT_MAPPED` now arises only for a suite without a configuration entry (`mstest`, `bats`).
- DEC-41: a timestamp is valid only in the exact form `yyyy-MM-ddTHH:mm:ssZ`; a fractional-seconds `Z` timestamp is unparseable. `gh` reports whole-second `Z` timestamps and the clock seam writes the same form, so a single form keeps the parser and the staleness arithmetic exact.
- DEC-42: each `jobs[].name` must start with a `jobNamePrefixes` value of its own suite and be unique within its array, so a record cannot carry a job that `refresh` would have excluded.
- DEC-43: a qualifying run also requires at least one matching job per mapped suite, every matching job concluded `success`, and a non-negative job duration; a run that fails any of these is skipped, not partially recorded.
- DEC-44: equal `createdAt` values are ordered by the larger `databaseId`; `refresh` reads at most the 20 most recent runs.
- DEC-45: `record_detail` takes one code from a closed set, assigned by a fixed check order, instead of free text, so that each TRF case asserts one exact value.
- DEC-46: `jobNamePrefixes` holds one value per mapped suite, matched with an ordinal case-sensitive starts-with; the Jest prefixes end with ` (` so that both operating-system legs match and no other job does. If the P0-T4 layout confirmation of DEC-31 shows that `gh` job names lack the caller prefix, the prefix values, the job names in `BASE` and `JOBS`, and the data files change together in one task with a decision line; row IDs and verdicts do not change.
- DEC-47: rule SR-5 normalization also collapses repeated slashes, removes `.` segments and a trailing slash, de-duplicates with an ordinal ignore-case comparison, and reports the first-occurrence spelling; a rooted or empty value is invalid input.
- DEC-48: `.github/instructions/general-code-change.instructions.md` and its bundle copy are removed from rules SF-4 and LG-4, because the copilot target of `scripts/harness-generation/sources/rules/general-code-change.json` renders no `mandatory-toolchain-loop` section (preflight round 2, fix 2).
- DEC-49: `### Normative Per-Surface Wording Table` supersedes the plan's `## Asserted Wording Tokens` rows W-A1 to W-J; a re-plan copies its rows, not the former rows.
- DEC-50: wording tokens contain no backtick, backslash, `<`, `>`, `${`, `$(`, or `%`, and authored text carries each token as plain text. Former tokens that held backticks are restated without them (for example WT-04, WT-55, WT-68), and the authored sentence is written to match.
- DEC-51: the plan-template blocks are keyed `docs/features/templates/<kind>/plan.yyyy-MM-ddTHH-mm.md`, as entry 0011 keys the same files, so the chain keeps one state per template file; `.dev/templates/` keys are not used for these files.
- DEC-52: the derivation results in the LK table were measured at the merge base by line count; the executor confirms each through `Get-ProcessReductionDerivedSource` after the SF-5 copies, and a different result is recorded as a decision line and followed.
- DEC-53: tests do not read this spec at run time; each normative table is mirrored as a committed JSON data file under `tests/`, and each test pins its expanded case-ID list (rule ND). Decision DEC-29 still holds: the case counts stated with the tables are counts of rows this spec authors, the acceptance criteria state no count, and the surface and LK lists are deliverable write lists read from the generator configuration, not populations asserted by an acceptance criterion.
- DEC-54: the AC-16 rule (`step9_status` recorded `passed` only when `compare` exits 0) is stated on the orchestrate surfaces SI1 and SI2 only, because S9 exists only there; the AC-20 and SR-6 rule (thresholds and the baseline comparison evaluated only in the confirmation pass) is stated on SA1 to SA4 in both `### Runtime Tiers` and `## Final QA Loop (Required for Code/Test Changes)`. The general-code-change, `AGENTS.md`, executor, planner, and template surfaces state only `one full confirmation pass` and defer to the atomic-plan-contract skill.
- DEC-55: the Codex `-c1` to `-c4` and `-c3-elevated` variants and their bundle copies are wording surfaces (SG06 to SG15, SH06 to SH15), in addition to the Codex generator `--check`, because each variant carries the agent body text.
- DEC-56: `diagnostic_required` is `false` whenever `seconds` is null.
- DEC-57: TRS-45 asserts the resolver at 250 seconds for the Jest suites with the diagnostic seam returning `pass`; with live artifacts the Jest diagnostic fails with `DIAGNOSTIC_NO_JUNIT` (rule DG-2), so neither Jest suite relaxes in this repository today.
- DEC-58: the ledger index-row rule (LI-01 to LI-03) and the Revert Order consequences of rule LG-8 hold in either merge order with sibling item 3; entry 0016 has no `### Later Landing:` heading, and a conflict with entry 0017 is resolved by moving the 0016 insertion, never by editing entry 0017.

Decisions of the plan revision after preflight (2026-11-28, autonomous mode; each takes the recommended option). DEC-59 is reserved for the coverage-fallback rule that plan task P1-T4 appends; later decision lines take the next free number above DEC-62.

- DEC-59 (autonomous mode, execution P1-T4): `compare` reports a suite whose baseline `source` is `local-fallback` as `not-run` with `COMPARE_ARTIFACT_MISSING`, the same result as a missing head artifact, because a local-fallback baseline carries no CI figures to compare against; under rule T6-3 that result is a synthetic Blocking finding whose remediation runs the local full run with coverage for the suite as the coverage gate.
- DEC-60: rule SR-3 is stated in `### Runtime Tiers` of the four atomic-plan-contract copies (surfaces SA1 to SA4) and pinned by row WT-90, so that removing the rule fails a wording case; the WT case-ID set grows from 358 to 362, and the data file and the pinned list are written with row WT-90 in the task that creates them.
- DEC-61: rule LG-3 is asserted against the LK table: `## Files Changed` lists, in LK order, every changed path of the LK rows other than LK-10 (unchanged), with LK-18, LK-24, and LK-53 expanded in the order their cells name the paths (LK-18 and LK-24 in surface order SG06 to SG15 and SH06 to SH15). Each path carries one kind marker: `source` for a hand-edited or hand-created file (including the files of rule SF-3 and the generator sources LK-25 and LK-29), `generated` for a file of rule SF-4 (including the four `.claude/skills/test-execution-policy/scripts/` outputs and their `claude-customizations` bundle copies), and `byte-identical copy` for a file of rule SF-5 (including the four `codex-and-agents-customizations` script copies). The list is written complete when the entry is created; the later diff-derived derivation of rule LG-3 confirms it, and a difference is a decision line plus the same change to the LK data file and the list in one task (rule ND-5).
- DEC-62: sibling item 1246 (`feature/epic-fast-mode-direct-child-merge-1246-r1`) also inserts entries into `extensions/drm-copilot/resources/claude-customizations/pack-manifests/core.json` and `extensions/drm-copilot/resources/codex-and-agents-customizations/pack-manifests/core.json`, so both files are shared files of rule SF-7, and AC-26 applies to them: each new manifest entry is an inserted line between existing entries, and no existing line changes.
- DEC-63 (autonomous mode, execution P0-T8): DEC-32 is resolved by the combination of #1244, #1246, and #1247 into one branch (combined plan decision CD-3): the sibling file list is the 0017 `## Files Changed` list on the same branch, and rule SF-7 is re-checked by the P6-T1 disjointness check over the keys that both entries record.
- DEC-64 (autonomous mode, execution P0-T8): DEC-30 and DEC-31 are confirmed against CI run 46196706404 and the newest green `push` run on `main` (46196733975). `gh run view --json jobs` reports `name`, `startedAt`, `completedAt`, and `conclusion`; job names carry the caller prefix and start with the four `jobNamePrefixes` values of `### Normative Refresh Job-Mapping Table`, so no prefix, `BASE` job name, or `JOBS` name is restated. The Codex generator re-renders `extensions/drm-copilot/resources/codex-and-agents-customizations/pack-manifests/core.json` (`render_manifest` keeps every existing entry, appends missing agent entries, and writes JSON with two-space indentation), so a hand-added entry in that form persists and the plan's hand edit stands. Layout details are recorded in `evidence/other/ci-artifact-layout.<timestamp>.md` of this feature folder.
- DEC-65 (autonomous mode, recommended option, execution P11-T9): the CS-4 list of existing test files that the combined branch changes for #1246 omits `tests/scripts/claude-lib/orchestrator-state/OrchestratorState.Manifest.Tests.ps1`, whose pinned module list gained the new `.claude/lib/orchestrator-state/OrchestratorStateFastMode.psm1` entry in the #1246 module task (combined P4-T3) and must change whenever a module is added to that folder; `tests/scripts/dev_tools/test_parallel_orchestrator_surface_contracts.py`, which CS-4 lists, did not change because the re-baselined digest is read from `parallel_orchestrator_surface_expectations.py`. CS-4 is read with the manifest test added to the #1246 files, so the #1246 and #1247 existing-test set is 19 listed files plus that one, of which 19 change; the #1244 change set is unaffected, and no criterion text changes.
- DEC-66 (autonomous mode, recommended option, execution P11-T7): the final Jest gate showed that the four new `.agents/skills/test-execution-policy/scripts/` files (rule SF-3) are expected in the shared push-down layer, because `push-down-shared-layer.test.ts` derives that set from the shared skill folders, while P1-T11 lists them in the Codex `core.json` only. They are ecosystem-layer files like their siblings `Invoke-PesterSuite.ps1`, `Invoke-TestSuite.ps1`, and `run-test-suite.sh`, so they join `SHARED_LAYER_ECOSYSTEM_EXCEPTIONS` in `extensions/drm-copilot/src/lib/push-down/push-down-shared-layer.ts` with a reason each, and the existing-test pin of that list in `extensions/drm-copilot/test/lib/push-down/push-down-shared-layer.test.ts` moves from 3 to 7. The two paths join the #1244 change set as LK-54 and LK-55 (one after-generation 0016 block each, `## Files Changed` entries after the LK-53 expansion), with the same change in `tests/scripts/claude-runtime/data/runtime-tier-ledger.json` and the `RTL-LK-IDS-PINNED` list and the `RTL-FILES-CHANGED` path count (101 to 103) (rule ND).
- DEC-67 (autonomous mode, recommended option, execution P11-T9): check (g) reads "drive-letter or home-directory path" as a path of a development or agent host. The GitHub runner workspace forms `D:\a\<repo>\<repo>\`, `D:/a/<repo>/<repo>/`, and `/home/runner/work/<repo>/<repo>/` are CI constants that rule DG-3 strips from JUnit names, so they appear by design in `TestCadenceDiagnostic.psm1` (four copies), its tests, `Invoke-TestCadence.Tests.ps1`, and the recorded CI layout evidence; `E:\elsewhere\x.Tests.ps1` is the unmappable-path input of `TCD-LANES-UNMAPPED`; `C:/x.json` and `C:/work/...` are path-rejection inputs of the TRS-68 and `ITC-PATH-PARAM-INVALID-*` class; and the #1246 research line names `C:/` roots as a prohibited form. None is a host path, so check (g) holds. No criterion text changes. Read with CD-5 and CS-4: the #1244 change set is the changed paths of rows LK-01 to LK-55 other than LK-10, and the #1244 existing-test changes are `push-down-shared-layer.test.ts` only. No criterion text changes.

## Acceptance Criteria

- [ ] AC-1 (Closes): The pull request description states that it closes #1244 and #1095. (Overview)
- [x] AC-2 (RT, TR-2, TR-3): `refresh` writes `artifacts/test-cadence/ci-timings.json` with the schema of rule TR-2 from the newest qualifying green `main` run, through the `gh` seam; a Pester test with a mocked seam verifies the record content and that no path or host value is stored.
- [x] AC-3 (TR-4): `refresh` with no qualifying run or a failing `gh` seam exits 3, writes nothing, and leaves an existing record unchanged; verified by a Pester test.
- [x] AC-4 (Tier table): `tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1` holds one data-driven `It -ForEach` test over every expanded case of `### Normative Tier-Resolution Table` and one over every case of `### Normative Timing-Record Field Table`, read from their data files (rule ND-1); every TRS case asserts `seconds`, `diagnostic_required`, measured tier, diagnostic, caps applied, effective cadence, cadence object, reason, and exit code, and every TRF case asserts `record_state`, `record_detail`, and the resolve reason, as the row states.
- [x] AC-5 (TB-2, TB-3): the tier test asserts that the diagnostic seam is not invoked for every TRS case whose `seconds` is null or 179 or less, including TRS-17, whose seam is configured to fail, and that `bats` and `mstest` take the record-state reason, not `SUITE_NOT_MAPPED`, whenever the record is not `present-fresh` (TRS-02 to TRS-09).
- [x] AC-6 (RO, EX): Pester tests assert, for each command, the field names, types, and allowed values of `### Result Objects` and the exit code of each form in `### Exit Codes` (success, check failed where used, invalid input, fallback), including the precedence 2, then 1, then 3, then 0.
- [x] AC-7 (DG-2): `diagnose` passes the parallel check when more than one shard JUnit file has tests, and fails with `DIAGNOSTIC_SINGLE_WORKER` or `DIAGNOSTIC_NO_JUNIT` otherwise; verified by Pester cases with in-memory JUnit text.
- [x] AC-8 (DG-3): `diagnose` fails the lanes check with `DIAGNOSTIC_LANE_IN_UNIT_RUN` for a JUnit file whose name ends with a configured suffix in a different letter case, for a tagged or marked file, and with `DIAGNOSTIC_UNMAPPED_FILE` for an unmappable entry; it passes for a set with no lane file; it obtains the suffixes through the launcher's classifier.
- [x] AC-9 (DG-4): `diagnose` reports a file strictly above `max(10 x median, 60)` as an outlier, does not report a file exactly at the threshold, and uses the multiplier when the median is above 6 seconds; verified by Pester cases.
- [x] AC-10 (DG-5): artifact download failure gives suite status `not-run`, `diagnose` exit 3, and `resolve` reason `DIAGNOSTIC_NOT_RUN` with effective cadence `CURRENT`.
- [x] AC-11 (DG-6, DG-7): the tier evidence of this item's orchestration records the diagnostic result for the suites at or above 180 seconds, and `.dev/potential/2026-11-28-ci-lane-separation-and-outlier-tests.md` exists, describes both causes, and names the files the diagnostic reported; no CI lane or slow test is changed by this item.
- [x] AC-12 (BL-1 to BL-4): `baseline` selects the green full `push` run on the exact merge-base commit and reports per-file and repository-wide coverage with repository-relative paths; each fallback of rule BL-3 gives `local-fallback`, `CI_BASELINE_UNAVAILABLE`, its `detail` code, and exit 3; verified by Pester cases through the seams.
- [x] AC-13 (BL-5): `compare` fails with the matching reason for a new failing test, a per-file coverage drop, a repository-wide drop, and a value below the policy threshold, and passes when none occurs; verified by Pester cases.
- [ ] AC-14 (BL-6): `.github/workflows/_quality-checks.yml` uploads artifact `python-coverage` with `coverage.xml` and `artifacts/python/coverage.json` from the combine job, gated on `inputs.run-heavy`; the contract test pins the step, and the branch-head CI run is green.
- [x] AC-15 (T6-1, T6-2, Cadence Definitions): `### Runtime Tiers` in both atomic-plan-contract sources states that at `T6` there is no local full run, the local test step runs the selection of changed code in coverage mode, and the PR-head CI run is the full run and the coverage gate; the contract test pins this wording.
- [ ] AC-16 (T6-3): `.claude/skills/orchestrate/SKILL.md` carries the `Runtime-tier coverage gate (issue #1244):` paragraph after the `CI-dependent acceptance criteria:` paragraph and before the `DONE is not written while` paragraph, stating the compare call, the evidence location, the `step9_status` rule, and the Blocking-finding route into `## Remediation Loop — CI-Failure Handling`; the contract test pins it, and the existing orchestrate contract tests pass unchanged.
- [ ] AC-17 (T6-4, FR): `.claude/skills/orchestrate/SKILL.md` carries `### Runtime Tier Before Planning (issue #1244)` stating `refresh`, `resolve`, the tier evidence, and the `Runtime tiers:` planner-prompt line; the atomic-planner source states that a prompt without that line means `CURRENT`.
- [ ] AC-18 (T6-5): both feature-review-workflow sources carry the sentence of rule T6-5.
- [x] AC-19 (SR-1 to SR-5): `restart-decision` returns `full` with the matching trigger and files for each trigger of rule SR-4, returns `scoped` for 10 changed files and `full` for 11, excludes feature-folder files from the count, and rejects an absolute path or `..` segment with exit 2; verified by one Pester case per trigger and per boundary.
- [x] AC-20 (SR-6, SR-7): `### Runtime Tiers` and `## Final QA Loop (Required for Code/Test Changes)` state the scoped pass without coverage, the single full confirmation pass on the review tree where thresholds and the baseline comparison are evaluated, the cycle restart on its failure, and the evidence fields `Pass type:`, `Tier:`, `Restart reason:`, `Trigger files:`, `Duration seconds:`; the contract test pins them.
- [x] AC-21 (SR-8): each plan template under `.dev/templates/` and its bundle copy carries the runtime-tier and confirmation-pass instruction, and the contract test has one row per template copy.
- [x] AC-22 (SR-9): ledger entry 0016 names the #1095 pilot measurement as a revert signal, and the spec and ledger state that the pilot is recorded later from `stage_timing` and evidence.
- [x] AC-23 (SF-1, SF-4, SF-5): after the source edits, `scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check` and the Codex generator `--check` report no drift, and the bundle-parity, push-down resource, pack-manifest completeness, and pack-manifest dependency-closure contract tests pass.
- [ ] AC-24 (SF-2, SF-8): the new wording appears on the surfaces of rule SF-2 and avoids every token of rule SF-8; `tests/scripts/claude-runtime/test-cadence-wording.Tests.ps1`, `parallel-gate-wording.Tests.ps1`, `planning-contract-wording.Tests.ps1`, and the execution-environment brief contract tests pass without edits.
- [x] AC-25 (SF-6): the branch diff contains no change to `.claude/skills/epic-orchestrate/SKILL.md`, `.claude/agents/epic-orchestrator.md`, or any other epic-orchestrate or epic-orchestrator file, and the orchestrate edits are confined to the files listed in rules SF-2 and SF-5.
- [x] AC-26 (SF-7): every change to a file shared with sibling item 3 is an insertion that removes, rewords, and reorders no existing line, verified by a diff of those files that shows added lines only.
- [x] AC-27 (LG-1 to LG-7): `.dev/engineering/process-reductions/0016-runtime-tiered-test-cadence.md` exists with the sections of the README format, `## Prior Text` blocks (no stored patch), the README revert-step labels in order, and the revert signals of rule LG-6; the README index carries the 0016 row; `tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1` and `ProcessReductionLedger.Index.Tests.ps1` pass.
- [x] AC-28 (CN-1, CN-5): the new modules and entry script are PowerShell, no Python file is added, the Pester tests live under `tests/scripts/claude-skills/test-execution-policy/`, use injected seams, and create no temporary file; no result object, record, or evidence file of the item contains an absolute host path.
- [x] AC-29 (CN-2, CN-3, CN-4): the item's test runs go through the parallel launcher, the full suite runs only at its `Phase 0 baseline` and final QA loop, and its evidence directory shows no edited or deleted evidence file.
- [x] AC-30 (CN-7, CN-8): each new module and test file is below 500 logical lines, and the new modules meet the PowerShell line-coverage threshold in the final QA loop.
- [x] AC-31 (ND-1 to ND-5): each data file named in the rule ND-1 table exists, no test reads this spec, and each test file pins the expanded case-ID list of each table it asserts and fails when the data file's expanded case-ID set differs from it.
- [x] AC-32 (RT-1, RT-2, TR-3, TR-4): `tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1` asserts every case of `### Normative Refresh Job-Mapping Table` and of `### Normative Refresh Run-Selection Table` through the mocked `gh` seam and writer seam, and `TCT-CONFIG-COMMITTED` asserts the `jobNamePrefixes` values that table names.
- [x] AC-33 (SR-5): `TestCadenceTier.Tests.ps1` asserts every case of `### Normative Restart Path-Normalization Table`.
- [x] AC-34 (SF-2, T6-3, SR-6, SF-6, SF-8): `tests/scripts/claude-runtime/runtime-tier-wording.Tests.ps1` asserts every expanded WT and WP case of `### Normative Per-Surface Wording Table`, including WT-60 (AC-16 `step9_status` rule) on SI1 and SI2 and WT-09 and WT-32 (AC-20 thresholds only in the confirmation pass) on SA1 to SA4.
- [x] AC-35 (LG-4, LG-7, LG-8): `tests/scripts/claude-runtime/runtime-tier-ledger.Tests.ps1` asserts every LK case over the committed entry 0016 and every LI case over in-memory README text, and `ProcessReductionChain.Ledger.Tests.ps1`, `ProcessReductionChain.Tests.ps1`, `ProcessReductionLedger.Tests.ps1`, `ProcessReductionLedger.Index.Tests.ps1`, and `ProcessReductionLedger.Replay.Tests.ps1` under `tests/scripts/dev-tools/` pass unchanged.

## Definition of Done

- [ ] Acceptance criteria documented and mapped to tests or demos
- [ ] Behavior matches acceptance criteria in all documented environments
- [ ] Tests updated/added (unit/integration as applicable)
- [ ] Edge cases and error handling covered by tests
- [ ] Docs updated (README, .dev/active/... links)
- [ ] Telemetry/logging added or updated (if applicable)
- [ ] Toolchain pass completed (format → lint → type-check → test)

## Seeded Test Conditions (from potential)

- [ ] Tier boundaries at exactly 2, 4, and 6 minutes. (rows TRS-14, TRS-15, TRS-27, TRS-36)
- [ ] Missing or stale CI timing record falls back to the current cadence. (rows TRS-02, TRS-03)
- [ ] Diagnostic failure on each of the three checks. (AC-7, AC-8, AC-9)
- [ ] Contract tests over the regenerated wording on every surface. (AC-24)
