# Runtime-Tiered Test Cadence (#1244, absorbs #1095) - Research

- Issue: #1244 (closes #1095)
- Branch: `feature/runtime-tiered-test-cadence-1244`
- Mode: preparation research; no implementation
- Timestamp note: the task-researcher has no clock-reading tool (Read, Grep, Glob, WebFetch, Write only). The filename stamp `2026-11-28T23-30` was composed, not read from the clock; it is later than the latest CI run the orchestrator reported (created 2026-11-28T22:27Z). ORCHESTRATOR-CONFIRM: rename the file to a clock-read stamp if the convention must hold strictly.

## Inputs Read

- `.dev/active/1244-runtime-tiered-test-cadence/issue.md` and `spec.md` (owner decisions D1-D3, tier table, diagnostic, early AC).
- #1095 summary from the delegation prompt (scoped restart, full-pass trigger list, mandatory final confirmation pass, evidence fields, validator/template AC, pilot).
- `.claude/skills/atomic-plan-contract/SKILL.md`: `## Phase 0 Requirements`, `## Coverage Evidence Contract (Mandatory when policy requires coverage)`, `## Test Cadence (Mandatory)`, `## Final QA Loop (Required for Code/Test Changes)`, `## Short-Path Minimal Plan Contract`.
- `.claude/skills/execution-environment/SKILL.md` (sections named in the task).
- `.agents/skills/test-execution-policy/scripts/Invoke-TestSuite.ps1` (`Get-TestSuiteRunScope`, `New-TestSuiteRunScopeRecord`, `Write-TestSuiteRunScopeRecord`, `Invoke-TestSuiteLauncher`), `.claude/hooks/test-execution-policy.ps1` (`Get-TestExecutionPolicy`, `Get-TestExecutionExcludedLane`), `config/test-execution-policy.json`.
- `.dev/engineering/process-reductions/README.md`, `0006-test-suite-baseline-restored.md`, `0014-targeted-test-cadence.md`.
- `scripts/harness-generation/HarnessSkillMirror.psm1` (`Get-HarnessSkillMirrorFileMap`), `HarnessGeneration.psm1` (`Get-HarnessBundlePath`), `config/harness-parity-matrix.json`, `scripts/harness-generation/sources/agents/atomic-executor.md`, `atomic-planner.md`, `sources/rules/general-code-change.md`.
- Contract tests: `tests/scripts/claude-runtime/test-cadence-wording.Tests.ps1`, `parallel-gate-wording.Tests.ps1`, `planning-contract-wording.Tests.ps1`, `tests/scripts/dev_tools/test_execution_environment_brief_contracts.py`, `tests/scripts/dev_tools/test_quality_checks_workflow_contracts.py`.
- CI: `.github/workflows/_poshqc.yml`, `_quality-checks.yml`, `_drm-copilot-extension-tests.yml`, `_root-typescript-tests.yml`, `ci.yml` (no `concurrency` key).
- CI-data helpers: `.claude/lib/ci-gate/Invoke-CiGateParser.ps1`, `scripts/ci/CiChangeScope.psm1` (`Select-CiGreenBaseCandidates`, `Test-CiFullRunMarker`), `scripts/powershell/PoshQC/PoshQC.Parallel.psm1` (`Invoke-PoshQCParallelTest`, `Get-PoshQCParallelWorkerCount`), `PoshQC.CoverageMerge.psm1` (`ConvertFrom-PoshQCCoverageXml`), `config/poshqc-shard-weights.json`, `config/poshqc-scan.json`, `config/poshqc-coverage.json`.
- `.claude/skills/orchestrate/SKILL.md` (`## Delegation Model`, `## Step S9 — CI Green Gate`, `## Remediation Loop — CI-Failure Handling`).
- Plan validator surfaces: `scripts/dev_tools/atomic_executor/plan_parser.py` (`QC_LOOP_PATTERN`, final-phase heuristic), `scripts/dev_tools/validate_orchestration_artifacts.py`, `.claude/hooks/validate-planner-output.ps1`, `.dev/templates/feature/plan.yyyy-MM-ddTHH-mm.md`.

## Current State

- `## Test Cadence (Mandatory)` (#1228, ledger 0014) runs the full suite of each gate only at the `Phase 0 baseline` and in the final QA loop; its bullet `**Final QA loop (unchanged).**` keeps a full run with coverage compared with the `Phase 0 baseline`. `## Final QA Loop` states "If any step fails or changes files, restart the loop from step 1 until a clean pass completes." Nothing in the contract depends on suite runtime.
- `## Phase 0 Requirements` and `## Coverage Evidence Contract` require one local run of each parallel gate as the `Phase 0 baseline`; `evidence-and-timestamp-conventions` (`### Baseline Evidence Output Summary (Required)`) states the baseline is "its one parallel gate run".
- The launcher writes `artifacts/test-execution/run-scope.<suite>.json` (`scope`, `started_utc`, `completed_utc`) but records no worker count. `Invoke-PoshQCParallelTest` returns `WorkerCount` and `WallClockSeconds` and logs them.
- CI runs the unit suites without the lane exclusion: the `poshqc-shard` step calls `Invoke-PoshQCTest -ShardIndex -ShardCount` with no `-ExcludeTag`/`-ExcludeTestFileSuffix`, and the Python shard step runs `pytest -n auto --cov --cov-branch --cov-report= --junitxml=...` with no `-m`. Lane exclusion exists only in the local launcher.
- Per-run CI artifacts (from `_poshqc.yml` and `_quality-checks.yml`): `poshqc-test-results-shard-<n>` (`pester-junit.xml`, `powershell-coverage.xml`, `shard-files.json` with `shardCount`), merged `poshqc-test-results` (`powershell-coverage.xml`, `powershell-coverage.koverage.xml` with repository-relative paths from `Convert-PoshQCCoverageToRelative`, `pester-junit-shard-*.xml`), `poshqc-linux-hook-test-results`, `python-coverage-shard-<n>` (`coverage-shard-<n>.dat`, `junit-shard-<n>.xml`, `shard-files.json`). The combine job writes `coverage.xml` and `artifacts/python/coverage.json` and uploads only to Codecov: no combined per-file Python coverage artifact exists. Neither Jest workflow uploads any artifact (`npm --prefix extensions/drm-copilot run test`, `npm test`), so Jest coverage never reaches CI artifacts.
- `ci.yml` has no `concurrency` group, so every push to `main` produces a run; a push event is always a full run (`Change scope` decides `code=true` for `push`).

## Harness Surfaces: Generated vs Hand-Maintained

Derived from `config/harness-parity-matrix.json` and `HarnessSkillMirror.psm1`. The skill mirror renders `.agents/skills/<name>/` to `.claude/skills/<name>/` and to the `.claude` bundle copy only (`$files["$targetFolder/$relative"]` and `$files["$bundleFolder/$relative"]`); it never writes the `.agents` bundle copy, which is hand-copied and pinned by `test_push_down_codex_and_agents_resource_contracts.py`.

| Surface | Source (edit) | Generated by `Invoke-HarnessGeneration.ps1` | Hand-copied |
|---|---|---|---|
| atomic-plan-contract | `.claude/skills/atomic-plan-contract/SKILL.md` (`native`) and `.agents/skills/atomic-plan-contract/SKILL.md` (`shared`), both hand sources | none | `extensions/drm-copilot/resources/claude-customizations/.claude/skills/atomic-plan-contract/SKILL.md`, `extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/atomic-plan-contract/SKILL.md` |
| execution-environment | `.agents/skills/execution-environment/SKILL.md` (no substitution file) | `.claude/skills/execution-environment/SKILL.md`, `extensions/drm-copilot/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md` | `extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md` |
| test-execution-policy (skill and scripts) | `.agents/skills/test-execution-policy/SKILL.md` and `scripts/*` | `.claude/skills/test-execution-policy/...` and its `.claude` bundle copy | `.agents` bundle copy of each file |
| evidence-and-timestamp-conventions | `.agents/skills/evidence-and-timestamp-conventions/SKILL.md` (with `sources/skills/evidence-and-timestamp-conventions.substitutions.json`) | `.claude` copy and `.claude` bundle | `.agents` bundle copy |
| general-code-change rule | `scripts/harness-generation/sources/rules/general-code-change.md` | `.claude/rules/general-code-change.md`, `.agents/skills/general-code-change/SKILL.md`, `.github/instructions/general-code-change.instructions.md`, and their three bundle copies | none |
| AGENTS.md | `AGENTS.md` (hand-authored, stated in the file) | none | `extensions/drm-copilot/resources/codex-and-agents-customizations/AGENTS.md` |
| atomic-executor agent | `scripts/harness-generation/sources/agents/atomic-executor.md` (+ `.json`) | `.claude/agents/atomic-executor.md`, `.codex/agents/atomic-executor.toml`, their bundles | Codex variants `-c1`, `-c2`, `-c3`, `-c3-elevated`, `-c4` and bundles come from `scripts/dev_tools/generate_codex_agent_variants.py` (existing generator, run, not edited) |
| atomic-planner agent | `scripts/harness-generation/sources/agents/atomic-planner.md` (+ `.json`) | `.claude/agents/atomic-planner.md`, `.codex/agents/atomic-planner.toml`, bundles | Codex variants via the same Python generator run |
| orchestrate skill | `.claude/skills/orchestrate/SKILL.md` (`native`); `.agents/skills/orchestrate/SKILL.md` is a separate hand source and is not byte-identical (it lacks the Claude-only regenerate path) | none | `extensions/drm-copilot/resources/claude-customizations/.claude/skills/orchestrate/SKILL.md` |
| feature-review-workflow | `.claude/skills/feature-review-workflow/SKILL.md` (`native`), `.agents/skills/feature-review-workflow/SKILL.md` (`shared`) | none | both bundle copies |
| plan templates | `.dev/templates/{bug,feature,refactor}/plan.yyyy-MM-ddTHH-mm.md` | none | `extensions/drm-copilot/resources/feature-templates/<name>/plan.yyyy-MM-ddTHH-mm.md` |

Pack manifests: `extensions/drm-copilot/resources/claude-customizations/pack-manifests/core.json` and `extensions/drm-copilot/resources/codex-and-agents-customizations/pack-manifests/core.json` list `test-execution-policy/scripts/Invoke-PesterSuite.ps1`; every new script needs an entry in both (`test_push_down_*_pack_manifest_completeness.py`). ORCHESTRATOR-CONFIRM: the brief says the Codex `core.json` is generated by the Codex generator; run `generate_codex_agent_variants.py --check` after adding the entries to learn whether the Codex manifest is hand-edited or generated.

## Candidate Approaches

1. **Recommended: repository-local tier config, per-orchestration resolution before planning, CI data read through `gh` seams, additive contract subsection.** A config file declares the suite-to-CI-job mapping and the thresholds; the orchestrator resolves the tier per suite before delegating the planner and records it as baseline evidence; the planner writes unconditional tasks for the recorded tier; the contract gains one `### Runtime Tiers` subsection that takes precedence over the full-suite statements for a suite at the 4- or 6-minute tier.
2. Committed timing record refreshed by a scheduled or manual commit (`config/test-cadence-timings.json`). Rejected: every refresh is a commit and a PR, the record goes stale between refreshes, and a destination repository has no refresh producer.
3. Tier resolved by the executor in Phase 0 with conditional plan tasks. Rejected: the planner cannot know the tier (no Bash, no `gh`), so every plan would carry tier branches, which the No-SKIPPED rule only tolerates when the task text authorizes the skip, and plans become harder to preflight.

## Recommended Design

### 1. Runtime definition per language (D1)

- Per suite, the runtime is the maximum over the suite's CI unit-test shard jobs of `completedAt - startedAt` (job wall-clock) on the selected run. Sharded jobs run in parallel, so the slowest shard is the time at which the suite's result is known; a sum would multiply per-job setup cost by the shard count and does not correspond to any end-to-end wait. Job (not step) duration follows D1's wording ("job time") and avoids depending on step names; setup time is included, which overstates the test time by a constant.
- Mapping (config data, not code):
  - `pester`: jobs `poshqc / PowerShell QC shard <n>`. Excluded: `poshqc / PowerShell QC static` (no tests), `poshqc / PowerShell QC` (merge only), `poshqc / PowerShell hook suites (Linux)` (a platform re-run of a subset already in the shards, coverage disabled).
  - `pytest`: jobs `quality-checks7 / Python 3.13 coverage shard <n>`. Excluded: `Code Quality & Tests (3.11)` and `(3.12)` (compatibility legs, static checks plus uncovered pytest), `Python 3.13 static`, `Code Quality & Tests (3.13)` (combine).
  - `jest`: `root-typescript-tests / Root TypeScript Tests (<os>)`; `jest-extension`: `drm-copilot-extension-tests / drm-copilot Extension Tests (<os>)`; maximum over the two OS legs.
  - `bats` and every unmapped suite: no tier; current cadence.
- Values from run 46196706404 (orchestrator-supplied): pester shards 867, 703, 618, 578, 533, 686 s, so 867 s; pytest shards 461 and 484 s, so 484 s; jest 66 s (windows) and 39 s; jest-extension 77 s and 38 s. Before the diagnostic, pester and pytest fall in the 6-minute tier and both Jest suites in the up-to-2-minutes tier.
- Observation recorded for the owner: CI shards are slower than local runs. Entry 0006 measured locally `Invoke-PoshQCParallelTest` 429.61 s on 8 workers and `pytest -n auto` 174.08 s, while CI gives 867 s and 484 s. D1 is explicit that CI sets the tier, so the design follows it; the gap is recorded, not acted on.
- ORCHESTRATOR-CONFIRM: the exact `name`, `startedAt`, and `completedAt` fields of `gh run view <id> --json jobs`, and whether job names carry the `poshqc / ` caller prefix in that output.

### 2. Timing record

- Location: `artifacts/test-cadence/ci-timings.json` in the item worktree (gitignored, non-evidence). It is a cache rebuilt by the refresh command at resolution time; the committed record of the decision is the tier evidence file (below). A committed record was rejected (approach 2).
- Schema (`schema_version` 1): `{ "schema_version": 1, "workflow": "CI", "run_id": <int>, "event": "push", "branch": "main", "head_sha": "<40 or 64 hex>", "run_created_at": "<ISO-8601 UTC>", "recorded_at": "<ISO-8601 UTC>", "suites": { "<suite>": { "seconds": <int>, "jobs": [ { "name": "<job name>", "seconds": <int> } ] } } }`. No path, host, or session value is stored.
- Refresh command: `Invoke-TestCadence.ps1 refresh` calls `gh run list --workflow CI --branch main --event push --status success --limit 20 --json databaseId,headSha,createdAt,conclusion,event,status`, keeps the newest run whose `gh run view <id> --json jobs,headSha,conclusion,event,createdAt` shows `CI full run` with conclusion `success` (the rule of `Test-CiFullRunMarker` in `scripts/ci/CiChangeScope.psm1`, re-expressed in the new module because `scripts/ci/` is not pushed down), and writes the record. `gh` and `git` run only through wrapper seams `Invoke-TestCadenceGhExe -GhArgs` and `Invoke-TestCadenceGitExe -GitArgs`; the clock is a `-NowProvider` script block, as in `Invoke-CiGateParser.ps1`.
- Staleness and validity (each yields the current cadence with a reason code): file absent `TIMING_RECORD_MISSING`; not JSON, wrong `schema_version`, or a missing field `TIMING_RECORD_UNPARSEABLE`; `run_created_at` older than 7 days at resolution `TIMING_RECORD_STALE`; `head_sha` not an ancestor of `origin/main` (`git merge-base --is-ancestor`) `TIMING_RECORD_NOT_ON_MAIN`; suite without a mapping or without a timing `SUITE_NOT_MAPPED`. Rationale for ancestry against `origin/main` rather than the merge base: the latest green run is normally newer than the branch's merge base, so a merge-base ancestry rule would reject almost every record; ancestry of `origin/main` proves the run measured `main` history. Seven days bounds the record to recent suite composition while covering an orchestration whose tier is frozen at planning.
- Freeze rule: the tier is resolved once, before planning, and is binding for that plan. It is written to `<FEATURE>/evidence/baseline/test-cadence-tier.<timestamp>.md` (`Timestamp:`, `Command:`, `EXIT_CODE:`, `Output Summary:` with run id, per-suite seconds, diagnostic result, tier, and reason code). The executor does not re-resolve.

### 3. Tier boundaries and normative table

Semantics, from the owner's wording ("longer than 2 minutes", "At four minutes", "At six minutes", "reaches 3 minutes"): T0 `s <= 120`; T2 `120 < s < 240`; T4 `240 <= s < 360`; T6 `s >= 360`; diagnostic required when `s >= 180`. T0 and T2 carry the same cadence (the 2-minute step was delivered by #1228). Seconds are integers (GitHub timestamps have second resolution), so the boundaries are exact.

Cadences: `CURRENT` = #1228 cadence (selection phase gates, local full `Phase 0 baseline`, local full final QA loop with full restart). `T4` = selection phase gates, CI merge-base baseline (local fallback), local full final QA run with scoped restarts and one full confirmation pass. `T6` = selection phase gates, CI merge-base baseline (local fallback), no local full run, local selection of changed code in coverage mode, PR-head CI run as the full run and coverage gate.

| Record state | Seconds | Diagnostic | Measured tier | Effective cadence | Reason |
|---|---|---|---|---|---|
| missing | any | not run | none | CURRENT | `TIMING_RECORD_MISSING` |
| unparseable | any | not run | none | CURRENT | `TIMING_RECORD_UNPARSEABLE` |
| stale (over 7 days) | any | not run | none | CURRENT | `TIMING_RECORD_STALE` |
| not on main | any | not run | none | CURRENT | `TIMING_RECORD_NOT_ON_MAIN` |
| present, suite unmapped | any | not run | none | CURRENT | `SUITE_NOT_MAPPED` |
| present-fresh | 119, 120 | not run | T0 | CURRENT | `TIER_T0` |
| present-fresh | 121, 179 | not run | T2 | CURRENT | `TIER_T2` |
| present-fresh | 180, 239 | pass | T2 | CURRENT | `TIER_T2` |
| present-fresh | 180, 239 | fail | T2 | CURRENT | `DIAGNOSTIC_FAILED` |
| present-fresh | 240, 359 | pass | T4 | T4 | `TIER_T4` |
| present-fresh | 240, 359 | fail | T4 | CURRENT | `DIAGNOSTIC_FAILED` |
| present-fresh | 360, 361 | pass | T6 | T6 | `TIER_T6` |
| present-fresh | 360, 361 | fail | T6 | CURRENT | `DIAGNOSTIC_FAILED` |
| present-fresh | 360 | pass, capped | T6 | T4 | `TIER_T6_CAPPED` |

Caps (row `TIER_T6_CAPPED`): T6 applies only when (a) the orchestrator's S9 runs the CI coverage gate (the Claude `orchestrate` skill after this item; the Codex `.agents/skills/orchestrate/SKILL.md` is not edited, so Codex runs cap at T4), (b) the item's PR head gets a CI run that is a merge condition (an epic child with `child_ci: integration_only`, or a fast-mode child without a PR from sibling item 3, caps at T4), and (c) the suite's CI run publishes per-file coverage (otherwise T4). These rows drive one data-driven Pester test (`-ForEach` over the table).

### 4. Diagnostic

Runs for a suite whose seconds are `>= 180`, against the artifacts of the same run as the timing record (`gh run download <id> -n <artifact> -D artifacts/test-cadence/run-<id>/<suite>`). It reads no clock and runs no test, so it needs no test-suite lock.

- (a) Parallel: measured worker count = number of shard JUnit files of the suite with `tests > 0` (pester: `pester-junit.xml` in each `poshqc-test-results-shard-<n>`, cross-checked with `shard-files.json` `shardCount`; pytest: `junit-shard-<n>.xml` in each `python-coverage-shard-<n>`). Pass when the count is above 1. A suite whose run publishes no JUnit (both Jest suites today) fails with `DIAGNOSTIC_NO_JUNIT`. The local route is parallel by policy (the launcher's worker-reduction token denial and `Invoke-PoshQCParallelTest` `WorkerCount`), so the CI measurement is the deciding one.
- (b) No integration or golden lane test: build the lane file set from the merged policy (`Get-TestExecutionPolicy` and `Get-TestExecutionExcludedLane` in `.claude/hooks/test-execution-policy.ps1`, so the classifier is the launcher's), with `fileNameSuffixes` and, for tags and markers, a static read of the test files through a reader seam (`-Tag 'Integration'`/`'Golden'`, `pytest.mark.integration`/`golden`). Intersect it with the file set of the CI JUnit (pester `testsuite` names; pytest `testcase` `classname` mapped to a module path). Pass when the intersection is empty; otherwise fail with `DIAGNOSTIC_LANE_IN_UNIT_RUN` naming the files. Finding: suffix-matching files exist under the CI scan roots (`tests/scripts/claude-lib/docs/DocsCompleteIntegration.Tests.ps1`, `tests/scripts/claude-lib/docs/DocsReferenceIntegration.Tests.ps1`, `tests/scripts/claude-lib/parallel-admission/Invoke-ParallelAdmission.Integration.Tests.ps1`, `tests/scripts/dev_tools/atomic_executor/test_unicode_integration.py`, `tests/scripts/dev_tools/test_pr_context_integration.py`), and CI passes no lane exclusion, so (b) is expected to fail for pester and pytest today. ORCHESTRATOR-CONFIRM: whether the launcher's suffix match is case-insensitive (the two `Docs*Integration.Tests.ps1` names match `integration.tests.ps1` only case-insensitively); the diagnostic must call the same matcher.
- (c) No outliers: per-file time from the CI JUnit (pester `testsuite` `time`; pytest sum of `testcase` `time` per module). A file is an outlier when its time exceeds `max(k x median, floor)` with `k = 10` and `floor = 60` seconds, both config values. Rationale: 60 s is half the lowest relaxation step and six times the brief's single-test indicator ("a single unit test above about 10 seconds"); `k x median` governs only for a suite whose median is above 6 s. Calibration against `config/poshqc-shard-weights.json` (per-file ms; provenance ORCHESTRATOR-CONFIRM): 820 file entries, median between 500 and 700 ms, so the floor governs, and 9 files exceed 60 s (`PreToolUseDispatch.Parity.Tests.ps1`, `enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1`, `DocsInventoryProperties.Tests.ps1`, `DocsLedgerCommands.UpdateLedger.Tests.ps1`, `DocsPythonTokens.Tests.ps1`, `DocsReferenceWriter.Split.Tests.ps1`, `hook-dependency-guard-completeness.Tests.ps1`, `hook-import-failure-exemptions.Guard.Tests.ps1`, `hook-imported-modules-no-stdout.Tests.ps1`). A lower floor of 30 s would flag 18 files. pytest per-file times are not in the tree; ORCHESTRATOR-CONFIRM from `python-coverage-shard-*`.
- Output: one result object per suite (`suite`, `passed`, `checks` with reason codes and file lists), written into the tier evidence file.
- Consequence to state in the plan: on today's data the diagnostic is expected to fail for pester (b and c) and pytest (b), so the item delivers the mechanism with no relaxation in this repository until the lane files leave the CI unit jobs and the outliers are fixed. Recommendation: record the diagnostic result as evidence and file one follow-up issue for CI lane separation and the outlier files; those are defects in other test files and workflows, not in this item's deliverable. Autonomous mode: decide and record, do not halt.

### 5. 4-minute tier: CI merge-base baseline (D2)

- Locate: `git merge-base origin/main HEAD`, then `gh run list --commit <merge base> --workflow CI --json databaseId,event,status,conclusion,headSha,createdAt`; select the newest `push` run with `status` `completed`, `conclusion` `success`, `headSha` equal to the merge base, and `CI full run` success.
- Artifacts per suite: pester `poshqc-test-results` (`pester-junit-shard-*.xml` for pass and fail counts, `powershell-coverage.koverage.xml` for per-file line coverage with relative paths); pytest `python-coverage-shard-<n>` (`junit-shard-<n>.xml` for counts) plus a new `python-coverage` artifact (`coverage.json`) that this item adds to the `python-coverage-combine` job, because the shard `.dat` files carry runner paths and need `coverage combine` with path remapping to yield per-file figures; Jest none.
- Fallback (issue constraint): no green full run on the exact merge base, an expired artifact (90-day retention), a missing artifact, or an unparseable file gives a local `Phase 0 baseline` run for that suite, recorded with reason `CI_BASELINE_UNAVAILABLE` in the baseline evidence. pytest falls back until the first `main` run that carries the new artifact; Jest always falls back (it is T0 anyway).
- Evidence: `<FEATURE>/evidence/baseline/ci-baseline.<suite>.<timestamp>.md` with `Command:` (the `Invoke-TestCadence.ps1 baseline` line), `EXIT_CODE:`, and `Output Summary:` holding run id, merge base, pass and fail counts, repo-wide coverage, and the coverage of each in-scope file. Raw downloads stay under `artifacts/test-cadence/` (not an evidence location; not on the forbidden list).
- The final-QA comparison is unchanged in kind: no new failing test, no per-file or repo-wide drop against this baseline, thresholds still apply, new files judged against thresholds.

### 6. 6-minute tier and S9

- Local final QA: static steps as today; the test step runs the selection of changed code (union of the task-check selection rule over the branch diff from the merge base) through the launcher in coverage mode, so the review's coverage hook receives a `selection` run-scope record (per-file evidence, #1228). No local full run.
- S9 change (`.claude/skills/orchestrate/SKILL.md`, `## Step S9 — CI Green Gate`): one new paragraph, labelled `Runtime-tier coverage gate (issue #1244):`, inserted after the `CI-dependent acceptance criteria:` paragraph and before `DONE is not written while ...`. Text: when the tier evidence records T6 for a suite, after step 5 observes `ci_gate.conclusion == "success"`, S9 runs `Invoke-TestCadence.ps1 compare` over the PR-head run's coverage artifacts and the D2 baseline evidence, writes `<FEATURE>/evidence/qa-gates/ci-coverage-gate.<timestamp>.md`, and records `step9_status: "passed"` only when the comparison passes; a failed comparison is a synthetic Blocking finding handled by `## Remediation Loop — CI-Failure Handling`; missing artifacts keep `step9_status` `pending` and follow the wait branch. No checkpoint key is added (the validators ignore unknown keys, but evidence suffices), so no validator changes.
- Planning hook (`## Delegation Model`): one new `### Runtime Tier Before Planning (issue #1244)` subsection before `## Preparation Mode`: the orchestrator runs `refresh` and `resolve`, commits the tier evidence, and passes one line `Runtime tiers: <suite>=<tier>, ...` in the planner prompt.

### 7. #1095 scoped restart

- Applies at T4 only (T0/T2 keep the full restart because their full run is short; T6 has no local full run).
- Sequence: first final-QA pass is full. On a failure or an auto-fix, fix and run a scoped pass: format and lint on the changed files, type check, then the failed tests plus the task-check selection (the `## Test Cadence (Mandatory)` rule: mirrored tests, every test file that imports, dot-sources, or names a changed module or file, and for a changed Markdown or configuration path the contract tests that read it) of the files changed since the last full pass. No coverage in a scoped pass. After the scoped passes are clean, one full confirmation pass runs on the exact tree that goes to review; coverage thresholds and the baseline comparison are evaluated only there; a failure there restarts the cycle.
- Full-pass triggers (a scoped pass is replaced by a full pass): a merge or rebase that brings other branches' changes; a change to a shared fixture or test-support path (`tests/fixtures/`, `conftest.py`, `src/test-support/`, test helper modules), a manifest (`pyproject.toml`, `package.json`, `*.psd1`), a lockfile (`poetry.lock`, `package-lock.json`), tool configuration (`config/*.json`, `jest.config.cjs`, `scripts/powershell/PoshQC/settings/`), or a workflow (`.github/workflows/`); changed files in more than one of PowerShell, Python, TypeScript; more than N changed files; any doubt. N = 10 (config value `scopedRestart.maxChangedFiles`), counting tracked files outside the feature folder; rationale: a fix larger than 10 files is a redesign rather than a contained fix (light remediation is capped at 3 findings), and #1034's restarts followed one-file fixes. The pattern lists are config values.
- `Get-TestCadenceRestartDecision -ChangedPath -MergeOccurred` (pure) returns `scoped` or `full` with the trigger and files; "any doubt" stays the executor's judgment.
- Evidence fields on each final-QC test artifact: `Pass type: full|scoped|confirmation`, `Tier:`, `Restart reason:`, `Trigger files:`, `Duration seconds:`.
- Pilot: out of scope. Record it later as a ledger 0016 revert signal and as `stage_timing` of the first T4 orchestration, compared with the #1034 count of full passes.

### 8. Plan validators and templates

- No validator asserts cadence or final-QA wording: `validate_orchestration_artifacts.py` and the plan-gate modules (G1-G13) have no such rule; `plan_parser.py` only requires a final phase matching `Phase\s+\d+.*(validation|release|qa|toolchain|gate)` or a toolchain sequence, which amended wording still satisfies. `validate-planner-output.ps1` checks structure, Pre-Mortem, and the internal review, not cadence.
- Decision: no validator or hook change. #1095's "reject a plan that omits a confirmation pass" is met by the plan templates (one instruction bullet in the three `.dev/templates/*/plan.yyyy-MM-ddTHH-mm.md` files and their bundles), the planner source requirement, and a contract test row per template; a rule in the planner hook was rejected because a docs-only plan or a T0 plan has no confirmation pass, so a mechanical rejection needs the tier as input and risks false blocks. Recorded as an accepted deviation from the #1095 AC wording.

### 9. Interaction with sibling item 3 (epic fast mode, ledger 0017)

- Shared files (expected; ORCHESTRATOR-CONFIRM against the fast-mode research, which is not in this worktree): `.claude/skills/orchestrate/SKILL.md` and bundle (S9), `.agents/skills/execution-environment/SKILL.md` and its three copies, `.claude/rules/orchestrator-state.md` source (this item does not edit it), `.dev/engineering/process-reductions/README.md`. This item must not edit `.claude/skills/epic-orchestrate/SKILL.md` or `.claude/agents/epic-orchestrator.md` (`PINNED_FROZEN_SURFACE_HASHES`).
- Mergeability rules: the S9 paragraph is a new paragraph between existing paragraphs, with no reordering and no edit to steps 1-7 or to the `Child CI opt-out (issue #1233):` paragraph; the brief gains a new final section `## Runtime-Tiered Test Cadence` after `## Test Execution Policy` and one appended clause in the `quality-checks7` bullet of `## CI Shape and Required Checks`, plus one bullet in `## Contract Tests That Pin Mirrored Files`; the README index rows of 0016 and 0017 conflict textually (adjacent appended rows) and resolve by keeping both in number order.
- Ledger chain: README `## Revert Order` requires number order to equal landing order wherever regions overlap. Keep 0016's recorded regions disjoint from 0017's, and record 0016 with `## Prior Text` blocks rather than a stored patch (a patch's three context lines widen the region). If 0017 lands first, re-check that no 0016 block lies inside a 0017 region before merging.
- Cap rule (section 3): a fast-mode child or a `child_ci: integration_only` child is capped at T4.

### 10. Ledger entry 0016 (`0016-runtime-tiered-test-cadence.md`)

Reductions: (R1) the local Phase 0 test-suite run is replaced at T4 and T6 by the CI merge-base results (amends the 2026-11-07 ruling recorded in 0006: the baseline stays, its producer moves to CI); (R2) the final-QA full restart is replaced at T4 by scoped restarts and one full confirmation pass; (R3) the local full final run is removed at T6, and the coverage gate moves to the PR-head CI run read by S9. Additive passages take blocks whose `Prior` is the surrounding text without the insertion. Exact prior text of the edited sentences, read from the tree:

- `.claude/skills/atomic-plan-contract/SKILL.md` and `.agents/...`, `## Test Cadence (Mandatory)`: `- **Final QA loop (unchanged).** The final QA loop in the next section remains a full run with coverage compared with the `Phase 0 baseline`, and the no-SKIPPED rule is unchanged.`
- Same files, `## Final QA Loop (Required for Code/Test Changes)`: `If any step fails or changes files, restart the loop from step 1 until a clean pass completes.`
- Same files, `## Phase 0 Requirements` (anchor for the precedence sentence; unchanged text): `Phase 0 must also capture static baselines (format, lint, type check, and analyzer findings) for the languages touched and, for each language in scope with coverage policy, one `Phase 0 baseline` run of its test gate: one `Invoke-PoshQCParallelTest`, one `pytest -n auto` with coverage, and one Jest coverage run where TypeScript is in scope. ...` (full paragraph as in entry 0006 `Current`).
- `scripts/harness-generation/sources/rules/general-code-change.md`, `## Mandatory Toolchain Loop`: `**Restart from step 1** if any stage fails or auto-fixes any files. Do not stop the loop until every stage it runs completes without errors in a single pass; at phase gates and in the final QA loop, stage 7 runs in CI.`
- `AGENTS.md`, `## Mandatory Toolchain Loop`: `**Restart from step 1** whenever a step fails or rewrites a file, and finish only after one clean pass of every step.`
- `scripts/harness-generation/sources/agents/atomic-executor.md`, `## Toolchain Commands`: `The Phase 0 baseline and the final gate are each one run of these gates, and the final gate is compared with the `Phase 0 baseline`: no new failing test and no per-file or repo-wide coverage drop.`
- `scripts/harness-generation/sources/agents/atomic-planner.md`, `## Plan Structure` and `## Requirements`: `- Phase 0: baseline capture (language-specific static tool baselines and one parallel test-suite baseline run per gate, the `Phase 0 baseline`)` and `3. Include explicit coverage-bearing baseline and final-QA testing tasks ...`. Each line occurs twice in the source (Claude and Codex sections), so a block's `Current` must include unique surrounding text to occur exactly once, as the README requires.
- `.agents/skills/evidence-and-timestamp-conventions/SKILL.md`, `### Baseline Evidence Output Summary (Required)`: `A Phase 0 test-suite baseline artifact's `Output Summary:` records the pass and fail counts and the numeric coverage of its one parallel gate run (one `Invoke-PoshQCParallelTest`, one `pytest -n auto` with coverage, or one Jest coverage run); the final gate is compared with this `Phase 0 baseline`.`
- Revert signals: a regression that a local full final run would have caught reaches CI at T6; T4 confirmation passes fail after clean scoped passes; a CI merge-base baseline differs from a local baseline on the same tree; the diagnostic passes a suite that later shows an outlier.

## Proposed Contract Wording (shape)

- `## Test Cadence (Mandatory)`: replace the `**Final QA loop (unchanged).**` bullet with one that keeps the token `runs only at the `Phase 0 baseline` and in the final QA loop` true by stating that at the 6-minute tier the full run of the final QA loop is the CI run on the PR head; append `### Runtime Tiers` (level 3, so `TCW-CANONICAL` still reads it as part of the section and `## Final QA Loop (Required for Code/Test Changes)` stays the next level-2 heading). The subsection states the tier table, the diagnostic, the caps, the freeze rule, the evidence names, and precedence over `## Phase 0 Requirements`, `## Short-Path Minimal Plan Contract`, `## Coverage Evidence Contract`, and `## Final QA Loop` for a suite at T4 or T6.
- `## Final QA Loop`: keep the restart sentence and add "for a suite at the 4-minute tier the restart is a scoped pass followed by one full confirmation pass, as `### Runtime Tiers` states".
- Wording to avoid (forbidden in existing contract tests): `the full unit suite`, `a phase gate or the final QA loop`, `targeted tests`, `Targeted runs are allowed`, `no test suite runs`, `no earlier figure`, `repeat until clean`, `single-process`, `seeded`, `shuffled`.

## Automation Feasibility

Every step is automatable with tools already on the routes the brief states:

- `gh run list`, `gh run view --json jobs`, and `gh run download` are allowed Bash text in an agent worktree (brief `## Command-Text Restrictions`: "Text that passes includes ... `gh`"); the orchestrator has Bash, and the executor reaches PowerShell through `sh <SCRATCH>/<file>.sh` launching `pwsh -NoProfile -File .claude/skills/test-execution-policy/scripts/Invoke-TestCadence.ps1 <command>`.
- `git merge-base` and `git merge-base --is-ancestor` are worktree-scoped git calls.
- JUnit and JaCoCo XML parsing, JSON parsing, the tier table, the diagnostic, the restart decision, and the coverage comparison are pure PowerShell functions tested with in-memory text through reader, `gh`, `git`, and clock seams; no test writes a file.
- The resolver runs no test suite, so `enforce-test-execution-policy.ps1` does not apply to it; the selection runs still go through `run-test-suite.sh`.
- Manual steps: none. The only non-mechanical input is the "any doubt" full-pass trigger, which is the executor's judgment by design.
- Limits: the researcher could not run `gh`; the ORCHESTRATOR-CONFIRM items below must be verified before the plan asserts field or job names.

## ORCHESTRATOR-CONFIRM

1. `gh run view <id> --json jobs` field names (`name`, `startedAt`, `completedAt`, `conclusion`) and job name format.
2. Pester JUnit `testsuite` `name` is the repository-relative file path; pytest JUnit `classname` maps to the module path.
3. `powershell-coverage.koverage.xml` format and per-file element names.
4. Case sensitivity of the launcher's lane suffix match.
5. pytest per-file times from `python-coverage-shard-*` of run 46196706404 for the outlier check.
6. Whether the Codex `core.json` pack manifest is generated.
7. The fast-mode item's file list (sibling item 3).

## Files the Implementation Writes

Created:

- `config/test-cadence.json` (repository-local, not bundled: suite mapping, thresholds 120/180/240/360, staleness 7 days, `k` 10, floor 60 s, `scopedRestart.maxChangedFiles` 10, trigger patterns). A repository without it gets the current cadence.
- `.agents/skills/test-execution-policy/scripts/TestCadenceTier.psm1` (record parse and validity, boundary table, caps, restart decision; pure)
- `.agents/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1` (JUnit parse, parallel, lane, outlier checks)
- `.agents/skills/test-execution-policy/scripts/TestCadenceCoverage.psm1` (JaCoCo koverage and coverage.json parse, baseline and PR-head comparison)
- `.agents/skills/test-execution-policy/scripts/Invoke-TestCadence.ps1` (entry: `refresh`, `resolve`, `diagnose`, `baseline`, `compare`, `restart-decision`; `gh`/`git` wrapper seams)
- Generated copies: `.claude/skills/test-execution-policy/scripts/TestCadenceTier.psm1`, `TestCadenceDiagnostic.psm1`, `TestCadenceCoverage.psm1`, `Invoke-TestCadence.ps1`, and the same four under `extensions/drm-copilot/resources/claude-customizations/.claude/skills/test-execution-policy/scripts/`
- Hand-copied: the same four under `extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/test-execution-policy/scripts/`
- Tests: `tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1` (the boundary table as one `-ForEach` test), `TestCadenceDiagnostic.Tests.ps1`, `TestCadenceCoverage.Tests.ps1`, `Invoke-TestCadence.Tests.ps1`
- Contract test: `tests/scripts/claude-runtime/runtime-tier-wording.Tests.ps1` (new file, because `test-cadence-wording.Tests.ps1` is already near the 700-line advisory tier): rows for the four atomic-plan-contract copies, four brief copies, the general-code-change outputs, `AGENTS.md` and bundle, executor and planner targets, the orchestrate S9 paragraph and bundle, the three templates and bundles, the evidence-conventions copies, and the `_quality-checks.yml` upload step text.
- Ledger: `.dev/engineering/process-reductions/0016-runtime-tiered-test-cadence.md`

Edited:

- `.claude/skills/atomic-plan-contract/SKILL.md`, `.agents/skills/atomic-plan-contract/SKILL.md`, and both bundle copies
- `.agents/skills/execution-environment/SKILL.md` and its `.agents` bundle copy; generated `.claude/skills/execution-environment/SKILL.md` and its bundle
- `.agents/skills/test-execution-policy/SKILL.md` and its `.agents` bundle copy; generated `.claude` copy and bundle
- `.agents/skills/evidence-and-timestamp-conventions/SKILL.md` and its `.agents` bundle copy; generated `.claude` copy and bundle
- `scripts/harness-generation/sources/rules/general-code-change.md`; generated `.claude/rules/general-code-change.md`, `.agents/skills/general-code-change/SKILL.md`, `.github/instructions/general-code-change.instructions.md`, and the three bundles
- `AGENTS.md` and `extensions/drm-copilot/resources/codex-and-agents-customizations/AGENTS.md`
- `scripts/harness-generation/sources/agents/atomic-executor.md`, `scripts/harness-generation/sources/agents/atomic-planner.md`; generated `.claude/agents/atomic-executor.md`, `.claude/agents/atomic-planner.md`, `.codex/agents/atomic-executor.toml`, `.codex/agents/atomic-planner.toml`, their bundles, and the ten Codex variants with bundles via `generate_codex_agent_variants.py`
- `.claude/skills/orchestrate/SKILL.md` and its bundle copy
- `.claude/skills/feature-review-workflow/SKILL.md`, `.agents/skills/feature-review-workflow/SKILL.md`, and both bundles (one sentence in `## Ordered Procedure`: at T6 repo-wide totals come from the `ci-coverage-gate` evidence)
- `.dev/templates/bug/plan.yyyy-MM-ddTHH-mm.md`, `.dev/templates/feature/plan.yyyy-MM-ddTHH-mm.md`, `.dev/templates/refactor/plan.yyyy-MM-ddTHH-mm.md`, and the three `extensions/drm-copilot/resources/feature-templates/` copies
- `.github/workflows/_quality-checks.yml` (step `Upload combined Python coverage`, artifact `python-coverage`, paths `coverage.xml` and `artifacts/python/coverage.json`, gated on `inputs.run-heavy`)
- `extensions/drm-copilot/resources/claude-customizations/pack-manifests/core.json`, `extensions/drm-copilot/resources/codex-and-agents-customizations/pack-manifests/core.json`
- `.dev/engineering/process-reductions/README.md` (index row)

## Existing Tests Whose Assertions Change or Must Be Checked

- `tests/scripts/claude-runtime/test-cadence-wording.Tests.ps1`: `TCW-CANONICAL-*` requires `restart from step 1`, `one clean pass`, and `runs only at the `Phase 0 baseline` and in the final QA loop` inside `## Test Cadence (Mandatory)` with `## Final QA Loop (Required for Code/Test Changes)` as the next heading; the wording above keeps them, so the file is unchanged. `TCW-POLICY-*` requires `from step 1` in `## Mandatory Toolchain Loop` of the general-code-change outputs and `AGENTS.md`; kept. `TCW-CADENCE-SWEEP-*` forbids ten tokens and asserts their count; the new text avoids them and no token is added, so the count assertion is unchanged. `TCW-BUNDLE-*` byte-identity of `AGENTS.md` and the instruction: kept by re-copying. Disposition: unchanged.
- `tests/scripts/claude-runtime/parallel-gate-wording.Tests.ps1`: `PGW-PLAN-*`, `PGW-EXEC-*`, `PGW-BRIEF-*` required tokens stay; forbidden `no test suite runs`, `no earlier figure`, and the sweep tokens must not appear. Disposition: unchanged.
- `tests/scripts/claude-runtime/planning-contract-wording.Tests.ps1`: pins `## Hook Execution Context`, `## Command-Text Restrictions`, `## CI Shape and Required Checks` (`review_mode`, `merge_status: ci_green`), and other brief sections plus design tokens in executor surfaces; additive edits keep them. Disposition: unchanged.
- `tests/scripts/dev_tools/test_execution_environment_brief_contracts.py`: `test_brief_copies_are_byte_identical` (all four copies must be re-copied), `test_brief_has_required_headings` (order check over the listed headings only, so a new final section is allowed), `test_brief_ci_section_names_jobs_and_required_contexts`, `test_brief_has_no_g11_or_g12_findings` (no line numbers or SHAs in the new section). Disposition: unchanged; run.
- `tests/scripts/dev_tools/test_quality_checks_workflow_contracts.py`: `step_using` asserts a single step only for the Codecov action and `test_shard_uploads_python_coverage_shard_artifact` reads the shard job, so a second `upload-artifact` step in the combine job keeps them passing. Disposition: unchanged; run.
- `tests/scripts/claude-runtime/child-ci-opt-out-skill-contract.Tests.ps1`, `concurrent-review-skill-contract.Tests.ps1`, `light-remediation-skill-contract.Tests.ps1`, `regeneration-path-skill-contract.Tests.ps1`: pin orchestrate units the new S9 paragraph does not touch. Disposition: unchanged; run.
- `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1`, `test_push_down_claude_resource_contracts.py`, `test_push_down_codex_and_agents_resource_contracts.py`, both `*_pack_manifest_completeness.py`, `test_push_down_pack_manifest_dependency_closure.py` (the new scripts dot-source `.claude/hooks/test-execution-policy.ps1`, which must be in core), `test_codex_agent_wrapper_contracts.py`, the Codex generator `--check`: pass after one generator run, the hand copies, and the manifest entries.
- `tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1`, `ProcessReductionLedger.Index.Tests.ps1`: must pass with entry 0016.
- `parallel_orchestrator_surface_expectations.py` (`PINNED_FROZEN_SURFACE_HASHES`): unchanged because no frozen surface is edited.
- `tests/scripts/ci/FileSizePolicy.RepoGate.Tests.ps1`: new modules stay under 500 lines each.

## Testing Implications

- Pure-function Pester suites with in-memory JSON and XML fixtures and seam mocks (`Invoke-TestCadenceGhExe`, `Invoke-TestCadenceGitExe`, `-NowProvider`, reader seam). The boundary table is one data-driven `It -ForEach`. Each diagnostic check has a pass case and a failing case with its reason code; each record state has a fallback case; the restart decision has one case per trigger and the N boundary (10 scoped, 11 full).
- Task checks run selections through `run-test-suite.sh pester -TestPath <files>`; the Phase 0 baseline and final QA follow the current cadence for this item itself, because the tier mechanism is not live until merge.
- Gates: one `Invoke-PoshQCParallelTest` run, one `pytest -n auto` run (contract tests in Python are run, not edited), Jest unaffected.

## Pre-Mortem

- Review checklists: a reviewer can mark a T6 final-QC artifact FAIL for lacking repo-wide coverage, and a policy audit can flag the absent confirmation-pass record. Mitigation: the feature-review-workflow sentence and the evidence fields (`Pass type`, `Tier`) are part of the plan, and the self-review task walks the three templates against the diff.
- Coverage: four new PowerShell modules under `.claude/skills/` enter the `config/poshqc-coverage.json` population and need at least 85% line coverage; the `gh`/`git` entry script is the risk. Mitigation: keep `Invoke-TestCadence.ps1` thin wiring over the modules and test it through the wrapper-seam mocks.
- Mirror parity: four atomic-plan-contract copies, four brief copies, four copies of each new script, the evidence-conventions and test-execution-policy `.agents` bundles, both pack manifests, and the Codex variants. Mitigation: one generator run, one Codex generator run, an explicit hand-copy task listing every hand-copied path, and the brief-update task named in this bullet, because the plan changes brief facts (a new artifact in `## CI Shape and Required Checks`, a new contract test, a new section).
- File size: `test-cadence-wording.Tests.ps1` (688 lines) would cross the 700-line advisory tier if extended. Mitigation: a new contract test file and four modules each below 500 lines.
- Test isolation: tests must not download artifacts or read `artifacts/test-cadence/`. Mitigation: every read goes through seams with in-memory content, no `$global:` state, module-scoped mocks restored by Pester, and `Invoke-PoshQCLeakScan` in the static job.
- CI-only behavior: the Linux hook-suite job runs `tests/scripts/claude-hooks` and `codex-hooks` only, so the new tests under `tests/scripts/claude-skills/` run on Windows shards; path literals must still use forward slashes and `Join-Path` because the modules run in destinations on Linux. The workflow upload step is verified only by a green CI run on the branch head (`modified-workflow-needs-green-run`).
- Evidence: tier evidence and CI-baseline evidence must carry `Timestamp:`, `Command:`, `EXIT_CODE:`, `Output Summary:` with clock-read stamps and no absolute paths; raw downloads stay under `artifacts/test-cadence/`, which is not an evidence location. Mitigation: the `resolve` and `baseline` commands emit the artifact text, and the evidence location hook guards the path.

## Numeric Derivation Evidence

No numeric count, enumeration, or population is proposed for an approved `spec.md` acceptance criterion (the spec is `Draft`). The counts in this document (820 weight entries, 9 files above 60 s, 5 lane-suffix files) are research observations for calibration, not acceptance assertions; a plan that turns any of them into an acceptance criterion must first record the two independent derivations this agent's contract requires.

## Rejected Alternatives (summary)

- Committed timing record: refresh churn and staleness; no destination producer.
- Executor-side tier resolution with conditional plan tasks: the planner cannot know the tier; conflicts with the No-SKIPPED rule.
- Sum of shard times as the runtime: multiplies setup cost and matches no end-to-end wait.
- Planner-hook rule rejecting plans without a confirmation pass: needs the tier as input and blocks docs-only and T0 plans.
- Combining shard `.dat` files locally for Python baselines: runner paths need remapping; an uploaded `coverage.json` is simpler.
