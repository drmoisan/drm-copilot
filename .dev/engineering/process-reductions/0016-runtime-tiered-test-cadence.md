# 0016: Runtime-tiered test cadence

## Summary

reduction: 0016
Date: 2026-11-28
Issue: #1244
Merge commit: pending (PR #1244)

Resolves the test cadence of each launcher suite from the measured wall-clock time of its CI unit-test shard jobs, so that a suite whose CI runtime places it at the 4-minute tier (T4) or the 6-minute tier (T6), and whose diagnostic passes, runs less locally. The entry records three reductions:

- R1: at T4 and T6 the local `Phase 0 baseline` test-suite run is replaced by the test results and per-file coverage of the green CI run on the merge base of `origin/main` and `HEAD`. This amends the 2026-11-07 ruling recorded in entry 0006: the baseline stays, and only its producer moves to CI.
- R2: at T4 a final-QA restart is a scoped pass over the changed files, followed by one full confirmation pass, in place of a full restart.
- R3: at T6 the local full final run is removed; the local step runs the selection of the changed code, and the coverage gate moves to the PR-head CI run that S9 reads.

The item closes #1095, whose scoped restart with one full confirmation pass is rule SR of this item.

## Reason and Evidence

The owner instruction, verbatim (2026-11-28): "when a test suite reaches a point where it requires more than 3-4 minutes to run, check for the following: ensure that it is being run in parallel. ensure that integration tests are not being run. ensure that there is not a problem with any outlying tests. If all of these checks prove that the tests are properly designed, running in parallel, and are truly unit tests, begin to relax the orchestration requirements. First, turn off the requirements to run the full suite at the end of each phase once the tests run longer than 2 minutes end-to-end. At four minutes, drop the baseline run. At six minutes, drop the local run entirely and rely on the CI. At this point, local tests are only run if they cover code that was changed."

Owner decisions taken 2026-11-28:

- D1, runtime source: the wall-clock time of each language's parallel unit-test job on the latest green `CI` run on `main`, recorded per language. Local runs do not set the tier.
- D2, the 4-minute tier keeps a baseline: the local Phase 0 test run is skipped, and the baseline becomes the test results and per-file coverage of the green `CI` run on the merge-base commit of `main`. The no-regression comparison stays. This amends the 2026-11-07 ruling "baseline capture stays" (reduction 0006): the baseline is kept, only the local run moves to CI.
- D3, #1095 is folded in: the scoped restart with one full confirmation pass is designed together with the tiers.

Runtime values (rule RT-3), from CI run 46196706404 and recorded for calibration only: `pester` 867 s, `pytest` 484 s, `jest` 66 s, `jest-extension` 77 s.

Expected diagnostic result (rule DG-6): CI runs the unit shards without the local lane exclusion, and integration-suffix files exist under the CI scan roots, so the lanes check is expected to fail for `pester` and `pytest`; the recorded PoshQC shard weights show Pester files above 60 seconds, so the outliers check is expected to fail for `pester`. No tier relaxes a requirement in this repository until those causes are fixed; they are recorded in `.dev/potential/2026-11-28-ci-lane-separation-and-outlier-tests.md`.

## Files Changed

Derivation: the changed paths of the rows of `### Ledger Chain Keys and Ordering (rule LG-8)` of the item spec, in row order, other than the unchanged Copilot instruction and its bundle copy (decision DEC-48); the generated Codex variants and the created files are expanded in the order of their rows. Each path carries one kind marker: `source`, `generated`, or `byte-identical copy`.

- `.claude/skills/atomic-plan-contract/SKILL.md`, source
- `.agents/skills/atomic-plan-contract/SKILL.md`, source
- `extensions/drm-copilot/resources/claude-customizations/.claude/skills/atomic-plan-contract/SKILL.md`, byte-identical copy
- `extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/atomic-plan-contract/SKILL.md`, byte-identical copy
- `scripts/harness-generation/sources/rules/general-code-change.md`, source
- `.claude/rules/general-code-change.md`, generated
- `.agents/skills/general-code-change/SKILL.md`, generated
- `extensions/drm-copilot/resources/claude-customizations/.claude/rules/general-code-change.md`, generated
- `extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/general-code-change/SKILL.md`, generated
- `AGENTS.md`, source
- `extensions/drm-copilot/resources/codex-and-agents-customizations/AGENTS.md`, byte-identical copy
- `scripts/harness-generation/sources/agents/atomic-executor.md`, source
- `.claude/agents/atomic-executor.md`, generated
- `extensions/drm-copilot/resources/claude-customizations/.claude/agents/atomic-executor.md`, generated
- `.codex/agents/atomic-executor.toml`, generated
- `extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/agents/atomic-executor.toml`, generated
- `.codex/agents/atomic-executor-c1.toml`, generated
- `.codex/agents/atomic-executor-c2.toml`, generated
- `.codex/agents/atomic-executor-c3.toml`, generated
- `.codex/agents/atomic-executor-c3-elevated.toml`, generated
- `.codex/agents/atomic-executor-c4.toml`, generated
- `extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c1.toml`, generated
- `extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c2.toml`, generated
- `extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c3.toml`, generated
- `extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c3-elevated.toml`, generated
- `extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c4.toml`, generated
- `scripts/harness-generation/sources/agents/atomic-planner.md`, source
- `.claude/agents/atomic-planner.md`, generated
- `extensions/drm-copilot/resources/claude-customizations/.claude/agents/atomic-planner.md`, generated
- `.codex/agents/atomic-planner.toml`, generated
- `extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/agents/atomic-planner.toml`, generated
- `.codex/agents/atomic-planner-c1.toml`, generated
- `.codex/agents/atomic-planner-c2.toml`, generated
- `.codex/agents/atomic-planner-c3.toml`, generated
- `.codex/agents/atomic-planner-c3-elevated.toml`, generated
- `.codex/agents/atomic-planner-c4.toml`, generated
- `extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/agents/atomic-planner-c1.toml`, generated
- `extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/agents/atomic-planner-c2.toml`, generated
- `extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/agents/atomic-planner-c3.toml`, generated
- `extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/agents/atomic-planner-c3-elevated.toml`, generated
- `extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/agents/atomic-planner-c4.toml`, generated
- `.agents/skills/execution-environment/SKILL.md`, source
- `.claude/skills/execution-environment/SKILL.md`, generated
- `extensions/drm-copilot/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md`, generated
- `extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md`, byte-identical copy
- `.agents/skills/test-execution-policy/SKILL.md`, source
- `.claude/skills/test-execution-policy/SKILL.md`, generated
- `extensions/drm-copilot/resources/claude-customizations/.claude/skills/test-execution-policy/SKILL.md`, generated
- `extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/test-execution-policy/SKILL.md`, byte-identical copy
- `.agents/skills/evidence-and-timestamp-conventions/SKILL.md`, source
- `.claude/skills/evidence-and-timestamp-conventions/SKILL.md`, generated
- `extensions/drm-copilot/resources/claude-customizations/.claude/skills/evidence-and-timestamp-conventions/SKILL.md`, generated
- `extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/evidence-and-timestamp-conventions/SKILL.md`, byte-identical copy
- `.claude/skills/orchestrate/SKILL.md`, source
- `extensions/drm-copilot/resources/claude-customizations/.claude/skills/orchestrate/SKILL.md`, byte-identical copy
- `.claude/skills/feature-review-workflow/SKILL.md`, source
- `.agents/skills/feature-review-workflow/SKILL.md`, source
- `extensions/drm-copilot/resources/claude-customizations/.claude/skills/feature-review-workflow/SKILL.md`, byte-identical copy
- `extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/feature-review-workflow/SKILL.md`, byte-identical copy
- `.dev/templates/bug/plan.yyyy-MM-ddTHH-mm.md`, source
- `.dev/templates/feature/plan.yyyy-MM-ddTHH-mm.md`, source
- `.dev/templates/refactor/plan.yyyy-MM-ddTHH-mm.md`, source
- `extensions/drm-copilot/resources/feature-templates/bug/plan.yyyy-MM-ddTHH-mm.md`, byte-identical copy
- `extensions/drm-copilot/resources/feature-templates/feature/plan.yyyy-MM-ddTHH-mm.md`, byte-identical copy
- `extensions/drm-copilot/resources/feature-templates/refactor/plan.yyyy-MM-ddTHH-mm.md`, byte-identical copy
- `.github/workflows/_quality-checks.yml`, source
- `extensions/drm-copilot/resources/claude-customizations/pack-manifests/core.json`, source
- `extensions/drm-copilot/resources/codex-and-agents-customizations/pack-manifests/core.json`, source
- `.dev/engineering/process-reductions/README.md`, source
- `config/test-cadence.json`, source
- `.agents/skills/test-execution-policy/scripts/TestCadenceTier.psm1`, source
- `.agents/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1`, source
- `.agents/skills/test-execution-policy/scripts/TestCadenceCoverage.psm1`, source
- `.agents/skills/test-execution-policy/scripts/Invoke-TestCadence.ps1`, source
- `.claude/skills/test-execution-policy/scripts/TestCadenceTier.psm1`, generated
- `.claude/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1`, generated
- `.claude/skills/test-execution-policy/scripts/TestCadenceCoverage.psm1`, generated
- `.claude/skills/test-execution-policy/scripts/Invoke-TestCadence.ps1`, generated
- `extensions/drm-copilot/resources/claude-customizations/.claude/skills/test-execution-policy/scripts/TestCadenceTier.psm1`, generated
- `extensions/drm-copilot/resources/claude-customizations/.claude/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1`, generated
- `extensions/drm-copilot/resources/claude-customizations/.claude/skills/test-execution-policy/scripts/TestCadenceCoverage.psm1`, generated
- `extensions/drm-copilot/resources/claude-customizations/.claude/skills/test-execution-policy/scripts/Invoke-TestCadence.ps1`, generated
- `extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/test-execution-policy/scripts/TestCadenceTier.psm1`, byte-identical copy
- `extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1`, byte-identical copy
- `extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/test-execution-policy/scripts/TestCadenceCoverage.psm1`, byte-identical copy
- `extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/test-execution-policy/scripts/Invoke-TestCadence.ps1`, byte-identical copy
- `tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1`, source
- `tests/scripts/claude-skills/test-execution-policy/TestCadenceDiagnostic.Tests.ps1`, source
- `tests/scripts/claude-skills/test-execution-policy/TestCadenceCoverage.Tests.ps1`, source
- `tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1`, source
- `tests/scripts/claude-runtime/runtime-tier-wording.Tests.ps1`, source
- `tests/scripts/claude-runtime/runtime-tier-ledger.Tests.ps1`, source
- `tests/scripts/claude-skills/test-execution-policy/data/timing-record-fields.json`, source
- `tests/scripts/claude-skills/test-execution-policy/data/tier-resolution.json`, source
- `tests/scripts/claude-skills/test-execution-policy/data/refresh-job-mapping.json`, source
- `tests/scripts/claude-skills/test-execution-policy/data/refresh-run-selection.json`, source
- `tests/scripts/claude-skills/test-execution-policy/data/restart-path-normalization.json`, source
- `tests/scripts/claude-runtime/data/runtime-tier-wording.json`, source
- `tests/scripts/claude-runtime/data/runtime-tier-ledger.json`, source
- `.dev/potential/2026-11-28-ci-lane-separation-and-outlier-tests.md`, source
- `.dev/engineering/process-reductions/0016-runtime-tiered-test-cadence.md`, source
- `extensions/drm-copilot/src/lib/push-down/push-down-shared-layer.ts`, source
- `extensions/drm-copilot/test/lib/push-down/push-down-shared-layer.test.ts`, source

## Prior Text

### Revert Block: .claude/skills/atomic-plan-contract/SKILL.md

````Current
- **Sync check.** After a main sync, an integration sync, an early-start sync, or the regenerate path of a merge conflict, the local gate is the phase-gate form whose unit stage runs the test selection of the paths the merge changed on either side since the merge base. A step that re-runs the local gate after a merge runs this form.
- **Final QA loop (by runtime tier).** At the CURRENT and T4 cadences the final QA loop in the next section remains a full run with coverage compared with the `Phase 0 baseline`; for a suite at the T6 cadence the full run of the final QA loop is the CI run on the PR head, as `### Runtime Tiers` states. The no-SKIPPED rule is unchanged.
- **CI-only suites.** Integration and golden suites run in CI only.
````

````Prior
- **Sync check.** After a main sync, an integration sync, an early-start sync, or the regenerate path of a merge conflict, the local gate is the phase-gate form whose unit stage runs the test selection of the paths the merge changed on either side since the merge base. A step that re-runs the local gate after a merge runs this form.
- **Final QA loop (unchanged).** The final QA loop in the next section remains a full run with coverage compared with the `Phase 0 baseline`, and the no-SKIPPED rule is unchanged.
- **CI-only suites.** Integration and golden suites run in CI only.
````

### Revert Block: .claude/skills/atomic-plan-contract/SKILL.md

````Current

### Runtime Tiers

Each test suite runs at one effective cadence, resolved per suite from the wall-clock time of its CI unit-test shard jobs on the newest green `CI` push run on `main` (issue #1244). The orchestrator runs `Invoke-TestCadence.ps1 resolve` before delegating the planner and passes one line Runtime tiers: followed by the suite=cadence pairs in the planner prompt; the tier is binding for that plan, the executor does not re-resolve it, and a planner prompt without that line means CURRENT for every suite. The tier evidence is the feature folder's `evidence/baseline/` file whose name starts with test-cadence-tier.

| Measured CI runtime of the suite | Measured tier | Effective cadence |
|---|---|---|
| 120 seconds or less | T0 | CURRENT |
| 121 to 239 seconds | T2 | CURRENT |
| 240 to 359 seconds | T4 | T4 |
| 360 seconds or more | T6 | T6 |

- **Diagnostic.** A suite at or above 180 seconds is diagnosed against the artifacts of the same CI run: its tests run in parallel shards, its unit jobs run no integration or golden lane file, and no test file is an outlier. A suite whose diagnostic fails or cannot run stays at CURRENT.
- **Caps.** A suite at T6 whose diagnostic passes is capped at T4 when any of these applies, listed in this order: CAP_CODEX_RUNTIME (a Codex run, which has no S9 coverage gate), CAP_CHILD_CI_INTEGRATION_ONLY (an epic child with child_ci integration_only), CAP_FAST_MODE (a fast-mode epic child, which has no child pull request), and CAP_NO_CI_PER_FILE_COVERAGE (the CI run publishes no per-file coverage for the suite).
- **CURRENT.** The cadence of this section applies unchanged.
- **T4 (the 4-minute tier).** The `Phase 0 baseline` of the suite is the green CI run on the merge base of `origin/main` and `HEAD`, read by `Invoke-TestCadence.ps1 baseline` and recorded in the feature folder's `evidence/baseline/` file whose name starts with ci-baseline. When that run or its artifacts are unavailable, one local `Phase 0 baseline` run of the suite is the fallback. The first final-QA pass is a full pass. After a failure or an auto-fix, the restart is a scoped pass, which measures no coverage: format and lint on the changed files, type check, then the failed tests plus the task-check selection of the files changed since the last full pass. At the 4-minute tier, before each scoped pass the executor calls restart-decision and a full decision replaces the scoped pass with a full pass. After the scoped passes are clean, one full confirmation pass runs on the tree that goes to review, and coverage thresholds and the baseline comparison are evaluated only in the confirmation pass; a failure in the confirmation pass restarts the cycle (fix, scoped passes, confirmation pass). A change to any file outside the feature folder's `evidence/` directory after the confirmation pass requires a new confirmation pass.
- **T6 (the 6-minute tier).** The `Phase 0 baseline` follows the T4 rule. At T6 there is no local full run in the final QA loop: the local test step runs the selection of changed code in coverage mode, and the CI run on the PR head is the full run and the coverage gate, compared at S9 by `Invoke-TestCadence.ps1 compare` and recorded in the feature folder's `evidence/qa-gates/` file whose name starts with ci-coverage-gate.
- **Evidence fields.** Each final-QA test artifact records Pass type: (full, scoped, confirmation, or selection), Tier: (the effective cadence), Restart reason: (the failure or rewrite that caused the pass, or none), Trigger files: (the restart-decision trigger files, or none), and Duration seconds: (whole seconds from the clock).
- **Precedence.** For a suite at T4 or T6, this subsection takes precedence over ## Phase 0 Requirements, ## Short-Path Minimal Plan Contract, ## Coverage Evidence Contract (Mandatory when policy requires coverage), and ## Final QA Loop (Required for Code/Test Changes) wherever they state the local test runs of that suite. Static stages are unchanged at every tier.

## Final QA Loop (Required for Code/Test Changes)
````

````Prior

## Final QA Loop (Required for Code/Test Changes)
````

### Revert Block: .claude/skills/atomic-plan-contract/SKILL.md

````Current
If any step fails or changes files, restart the loop from step 1 until a clean pass completes.

For a suite at the 4-minute tier (T4), a restart is a scoped pass followed by one full confirmation pass, and coverage thresholds and the baseline comparison are evaluated only in the confirmation pass, as `### Runtime Tiers` states; for a suite at the 6-minute tier (T6), the full run of the final QA loop is the CI run on the PR head.

The format, lint, and type-check results of each language are recorded in one final-QC static artifact per language, with each step's command, exit code, and finding count; reviewers read that artifact and do not re-run format, lint, or type checks.
````

````Prior
If any step fails or changes files, restart the loop from step 1 until a clean pass completes.

The format, lint, and type-check results of each language are recorded in one final-QC static artifact per language, with each step's command, exit code, and finding count; reviewers read that artifact and do not re-run format, lint, or type checks.
````

### Revert Block: .agents/skills/atomic-plan-contract/SKILL.md

````Current
- **Sync check.** After a main sync, an integration sync, an early-start sync, or the regenerate path of a merge conflict, the local gate is the phase-gate form whose unit stage runs the test selection of the paths the merge changed on either side since the merge base. A step that re-runs the local gate after a merge runs this form.
- **Final QA loop (by runtime tier).** At the CURRENT and T4 cadences the final QA loop in the next section remains a full run with coverage compared with the `Phase 0 baseline`; for a suite at the T6 cadence the full run of the final QA loop is the CI run on the PR head, as `### Runtime Tiers` states. The no-SKIPPED rule is unchanged.
- **CI-only suites.** Integration and golden suites run in CI only.
````

````Prior
- **Sync check.** After a main sync, an integration sync, an early-start sync, or the regenerate path of a merge conflict, the local gate is the phase-gate form whose unit stage runs the test selection of the paths the merge changed on either side since the merge base. A step that re-runs the local gate after a merge runs this form.
- **Final QA loop (unchanged).** The final QA loop in the next section remains a full run with coverage compared with the `Phase 0 baseline`, and the no-SKIPPED rule is unchanged.
- **CI-only suites.** Integration and golden suites run in CI only.
````

### Revert Block: .agents/skills/atomic-plan-contract/SKILL.md

````Current

### Runtime Tiers

Each test suite runs at one effective cadence, resolved per suite from the wall-clock time of its CI unit-test shard jobs on the newest green `CI` push run on `main` (issue #1244). The orchestrator runs `Invoke-TestCadence.ps1 resolve` before delegating the planner and passes one line Runtime tiers: followed by the suite=cadence pairs in the planner prompt; the tier is binding for that plan, the executor does not re-resolve it, and a planner prompt without that line means CURRENT for every suite. The tier evidence is the feature folder's `evidence/baseline/` file whose name starts with test-cadence-tier.

| Measured CI runtime of the suite | Measured tier | Effective cadence |
|---|---|---|
| 120 seconds or less | T0 | CURRENT |
| 121 to 239 seconds | T2 | CURRENT |
| 240 to 359 seconds | T4 | T4 |
| 360 seconds or more | T6 | T6 |

- **Diagnostic.** A suite at or above 180 seconds is diagnosed against the artifacts of the same CI run: its tests run in parallel shards, its unit jobs run no integration or golden lane file, and no test file is an outlier. A suite whose diagnostic fails or cannot run stays at CURRENT.
- **Caps.** A suite at T6 whose diagnostic passes is capped at T4 when any of these applies, listed in this order: CAP_CODEX_RUNTIME (a Codex run, which has no S9 coverage gate), CAP_CHILD_CI_INTEGRATION_ONLY (an epic child with child_ci integration_only), CAP_FAST_MODE (a fast-mode epic child, which has no child pull request), and CAP_NO_CI_PER_FILE_COVERAGE (the CI run publishes no per-file coverage for the suite).
- **CURRENT.** The cadence of this section applies unchanged.
- **T4 (the 4-minute tier).** The `Phase 0 baseline` of the suite is the green CI run on the merge base of `origin/main` and `HEAD`, read by `Invoke-TestCadence.ps1 baseline` and recorded in the feature folder's `evidence/baseline/` file whose name starts with ci-baseline. When that run or its artifacts are unavailable, one local `Phase 0 baseline` run of the suite is the fallback. The first final-QA pass is a full pass. After a failure or an auto-fix, the restart is a scoped pass, which measures no coverage: format and lint on the changed files, type check, then the failed tests plus the task-check selection of the files changed since the last full pass. At the 4-minute tier, before each scoped pass the executor calls restart-decision and a full decision replaces the scoped pass with a full pass. After the scoped passes are clean, one full confirmation pass runs on the tree that goes to review, and coverage thresholds and the baseline comparison are evaluated only in the confirmation pass; a failure in the confirmation pass restarts the cycle (fix, scoped passes, confirmation pass). A change to any file outside the feature folder's `evidence/` directory after the confirmation pass requires a new confirmation pass.
- **T6 (the 6-minute tier).** The `Phase 0 baseline` follows the T4 rule. At T6 there is no local full run in the final QA loop: the local test step runs the selection of changed code in coverage mode, and the CI run on the PR head is the full run and the coverage gate, compared at S9 by `Invoke-TestCadence.ps1 compare` and recorded in the feature folder's `evidence/qa-gates/` file whose name starts with ci-coverage-gate.
- **Evidence fields.** Each final-QA test artifact records Pass type: (full, scoped, confirmation, or selection), Tier: (the effective cadence), Restart reason: (the failure or rewrite that caused the pass, or none), Trigger files: (the restart-decision trigger files, or none), and Duration seconds: (whole seconds from the clock).
- **Precedence.** For a suite at T4 or T6, this subsection takes precedence over ## Phase 0 Requirements, ## Short-Path Minimal Plan Contract, ## Coverage Evidence Contract (Mandatory when policy requires coverage), and ## Final QA Loop (Required for Code/Test Changes) wherever they state the local test runs of that suite. Static stages are unchanged at every tier.

## Final QA Loop (Required for Code/Test Changes)
````

````Prior

## Final QA Loop (Required for Code/Test Changes)
````

### Revert Block: .agents/skills/atomic-plan-contract/SKILL.md

````Current
If any step fails or changes files, restart the loop from step 1 until a clean pass completes.

For a suite at the 4-minute tier (T4), a restart is a scoped pass followed by one full confirmation pass, and coverage thresholds and the baseline comparison are evaluated only in the confirmation pass, as `### Runtime Tiers` states; for a suite at the 6-minute tier (T6), the full run of the final QA loop is the CI run on the PR head.

The format, lint, and type-check results of each language are recorded in one final-QC static artifact per language, with each step's command, exit code, and finding count; reviewers read that artifact and do not re-run format, lint, or type checks.
````

````Prior
If any step fails or changes files, restart the loop from step 1 until a clean pass completes.

The format, lint, and type-check results of each language are recorded in one final-QC static artifact per language, with each step's command, exit code, and finding count; reviewers read that artifact and do not re-run format, lint, or type checks.
````

### Revert Block: scripts/harness-generation/sources/rules/general-code-change.md

````Current
**Restart from step 1** if any stage fails or auto-fixes any files. Do not stop the loop until every stage it runs completes without errors in a single pass; at phase gates and in the final QA loop, stage 7 runs in CI.

At the 4-minute runtime tier of a suite (`### Runtime Tiers` in the `atomic-plan-contract` skill), a restart of the final QA loop is a scoped pass, and one full confirmation pass on the tree that goes to review evaluates coverage and the baseline comparison.

This loop is the phase-gate and final-QA requirement; integration tests (stage 7) run in CI for phase gates and the final QA loop. At a phase gate, stage 5 runs the union of the test selections of the phase's tasks. Test cadence follows `## Test Cadence (Mandatory)` in the `atomic-plan-contract` skill: the full test suite runs only at the `Phase 0 baseline` and in the final QA loop, a task check runs its test selection after each task, and each phase gate runs its unit stage over the union of the test selections of the phase's tasks.
````

````Prior
**Restart from step 1** if any stage fails or auto-fixes any files. Do not stop the loop until every stage it runs completes without errors in a single pass; at phase gates and in the final QA loop, stage 7 runs in CI.

This loop is the phase-gate and final-QA requirement; integration tests (stage 7) run in CI for phase gates and the final QA loop. At a phase gate, stage 5 runs the union of the test selections of the phase's tasks. Test cadence follows `## Test Cadence (Mandatory)` in the `atomic-plan-contract` skill: the full test suite runs only at the `Phase 0 baseline` and in the final QA loop, a task check runs its test selection after each task, and each phase gate runs its unit stage over the union of the test selections of the phase's tasks.
````

### Revert Block: AGENTS.md

````Current
**Restart from step 1** whenever a step fails or rewrites a file, and finish only after one clean pass of every step.

At the 4-minute runtime tier of a suite (`### Runtime Tiers` in the `atomic-plan-contract` skill), a restart of the final QA loop is a scoped pass, and one full confirmation pass on the tree that goes to review evaluates coverage and the baseline comparison.

This loop is the phase-gate and final-QA requirement; integration tests run in CI for phase gates and the final QA loop. Test cadence follows `## Test Cadence (Mandatory)` in the `atomic-plan-contract` skill: the full test suite runs only at the `Phase 0 baseline` and in the final QA loop, a task check runs its test selection after each task, and each phase gate runs its unit stage over the union of the test selections of the phase's tasks.
````

````Prior
**Restart from step 1** whenever a step fails or rewrites a file, and finish only after one clean pass of every step.

This loop is the phase-gate and final-QA requirement; integration tests run in CI for phase gates and the final QA loop. Test cadence follows `## Test Cadence (Mandatory)` in the `atomic-plan-contract` skill: the full test suite runs only at the `Phase 0 baseline` and in the final QA loop, a task check runs its test selection after each task, and each phase gate runs its unit stage over the union of the test selections of the phase's tasks.
````

### Revert Block: scripts/harness-generation/sources/agents/atomic-executor.md

````Current
The format, lint, and type-check results of each language go into one final-QC static artifact per language, with each step's command, exit code, and finding count; each test gate keeps its own artifact.

At the T4 and T6 runtime tiers (`### Runtime Tiers` in the `atomic-plan-contract` skill), the `Phase 0 baseline` of a suite is its CI merge-base baseline evidence, with one local run as the fallback; a final-QA restart at T4 is a scoped pass, followed by one full confirmation pass; and at T6 the local test step runs the selection of changed code in coverage mode, while the CI run on the PR head is the full run.

<!-- harness-section: scratch-location -->
````

````Prior
The format, lint, and type-check results of each language go into one final-QC static artifact per language, with each step's command, exit code, and finding count; each test gate keeps its own artifact.

<!-- harness-section: scratch-location -->
````

### Revert Block: scripts/harness-generation/sources/agents/atomic-planner.md

````Current
- Final phase: full QA loop for each applicable language, with one final-QC static artifact per language for the format, lint, and type-check steps, ending with the self-review task that writes `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md`
- Runtime tiers: the test tasks of each suite follow the cadence that the Runtime tiers: line of the planner prompt names for that suite, as `### Runtime Tiers` in the `atomic-plan-contract` skill states.

Every plan is design-level per `## Design-Level Plan Contract (Mandatory)` in the `atomic-plan-contract` skill: tasks name files, symbols, behavior, tests, and acceptance; anchors are symbols, headings, or test names, never line numbers or commit SHAs; literals appear only where they are the asserted value; tool routes and launchers are not restated because the `execution-environment` skill owns them; and a plan above the G13 guideline of 20 tasks and 250 lines (40 and 400 for a plan file stamped before `PLAN_GUIDELINE_CUTOFF`) carries a `## Size Justification` section. Every plan carries a `## Pre-Mortem` section with one bullet for each of `Review checklists`, `Coverage`, `Mirror parity`, `File size`, `Test isolation`, `CI-only behavior`, and `Evidence`; the planner SubagentStop hook blocks a plan without it.

<!-- harness-section: requirements -->
````

````Prior
- Final phase: full QA loop for each applicable language, with one final-QC static artifact per language for the format, lint, and type-check steps, ending with the self-review task that writes `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md`

Every plan is design-level per `## Design-Level Plan Contract (Mandatory)` in the `atomic-plan-contract` skill: tasks name files, symbols, behavior, tests, and acceptance; anchors are symbols, headings, or test names, never line numbers or commit SHAs; literals appear only where they are the asserted value; tool routes and launchers are not restated because the `execution-environment` skill owns them; and a plan above the G13 guideline of 20 tasks and 250 lines (40 and 400 for a plan file stamped before `PLAN_GUIDELINE_CUTOFF`) carries a `## Size Justification` section. Every plan carries a `## Pre-Mortem` section with one bullet for each of `Review checklists`, `Coverage`, `Mirror parity`, `File size`, `Test isolation`, `CI-only behavior`, and `Evidence`; the planner SubagentStop hook blocks a plan without it.

<!-- harness-section: requirements -->
````

### Revert Block: scripts/harness-generation/sources/agents/atomic-planner.md

````Current
5. Do not execute implementation; produce the plan only.

The tier of each suite comes from the Runtime tiers: line of the planner prompt, and a planner prompt without that line means CURRENT for every suite. A plan with a suite at the T4 tier carries a final-QA task for one full confirmation pass after the scoped passes, as `### Runtime Tiers` in the `atomic-plan-contract` skill states.

<!-- harness-section: scratch-location -->
````

````Prior
5. Do not execute implementation; produce the plan only.

<!-- harness-section: scratch-location -->
````

### Revert Block: scripts/harness-generation/sources/agents/atomic-planner.md

````Current
- Final phase: full QA loop for each applicable language, with one final-QC static artifact per language for the format, lint, and type-check steps
- Runtime tiers: the test tasks of each suite follow the cadence that the Runtime tiers: line of the planner prompt names for that suite, as `### Runtime Tiers` in the `atomic-plan-contract` skill states.

<!-- harness-section: requirements-2 -->
````

````Prior
- Final phase: full QA loop for each applicable language, with one final-QC static artifact per language for the format, lint, and type-check steps

<!-- harness-section: requirements-2 -->
````

### Revert Block: scripts/harness-generation/sources/agents/atomic-planner.md

````Current
6. In every plan, every phase between Phase 0 and the final QA phase ends with a `[phase-gate]` task, placed after the task ID. Test cadence follows `## Test Cadence (Mandatory)` in the `atomic-plan-contract` skill: the full test suite runs only at the `Phase 0 baseline` and in the final QA loop, a task check runs its test selection after each task, and each phase gate runs its unit stage over the union of the test selections of the phase's tasks. A phase that ends with `[expect-fail]` tests keeps its `[phase-gate]` task, whose unit stage accepts only those named expected failures; a no-change phase, one that changes no tracked file, needs no gate task.

The tier of each suite comes from the Runtime tiers: line of the planner prompt, and a planner prompt without that line means CURRENT for every suite. A plan with a suite at the T4 tier carries a final-QA task for one full confirmation pass after the scoped passes, as `### Runtime Tiers` in the `atomic-plan-contract` skill states.

<!-- harness-section: preflight-validation-2 -->
````

````Prior
6. In every plan, every phase between Phase 0 and the final QA phase ends with a `[phase-gate]` task, placed after the task ID. Test cadence follows `## Test Cadence (Mandatory)` in the `atomic-plan-contract` skill: the full test suite runs only at the `Phase 0 baseline` and in the final QA loop, a task check runs its test selection after each task, and each phase gate runs its unit stage over the union of the test selections of the phase's tasks. A phase that ends with `[expect-fail]` tests keeps its `[phase-gate]` task, whose unit stage accepts only those named expected failures; a no-change phase, one that changes no tracked file, needs no gate task.

<!-- harness-section: preflight-validation-2 -->
````

### Revert Block: .agents/skills/evidence-and-timestamp-conventions/SKILL.md

````Current
A Phase 0 test-suite baseline artifact's `Output Summary:` records the pass and fail counts and the numeric coverage of its one parallel gate run (one `Invoke-PoshQCParallelTest`, one `pytest -n auto` with coverage, or one Jest coverage run); the final gate is compared with this `Phase 0 baseline`.

For a suite at the T4 or T6 runtime tier (issue #1244, `### Runtime Tiers` of the `atomic-plan-contract` skill), the baseline artifact is the CI baseline evidence of that suite, the `evidence/baseline/` file whose name starts with ci-baseline. and the suite name, or the local `Phase 0 baseline` run artifact when the CI baseline falls back.

If a fail-before run is required but impossible, include a short exception dossier with:
````

````Prior
A Phase 0 test-suite baseline artifact's `Output Summary:` records the pass and fail counts and the numeric coverage of its one parallel gate run (one `Invoke-PoshQCParallelTest`, one `pytest -n auto` with coverage, or one Jest coverage run); the final gate is compared with this `Phase 0 baseline`.

If a fail-before run is required but impossible, include a short exception dossier with:
````

### Revert Block: .claude/skills/orchestrate/SKILL.md

````Current
3. If round two still returns a substantive defect, halt with `blocked_reason: "validator_failed"` and record both preflight returns in the checkpoint. Do not open a third round.

### Runtime Tier Before Planning (issue #1244)

Before delegating `atomic-planner`, the orchestrator runs Invoke-TestCadence.ps1 refresh and then Invoke-TestCadence.ps1 resolve with `-Suite` naming each launcher suite the item's tests use, `-Runtime claude`, `-ChildCi` from the checkpoint, `-FastMode` for a fast-mode epic child, and `-Format evidence` (both through a `.sh` file under `SCRATCH`, as the `test-execution-policy` skill states). It writes the output to the feature folder's `evidence/baseline/` file whose name starts with test-cadence-tier. and the clock-read timestamp, commits that file, and passes one line Runtime tiers: followed by the suite=cadence pairs in the planner prompt. The tier is binding for that plan, and the executor does not re-resolve it. A resolve exit 2 or 3 gives CURRENT for the affected suites, and the evidence records the reason.

Memory commit point: run the sequence of `## Agent Memory Commit Points` for this commit. The runtime-tier evidence commit carries the memory written during research, spec, plan, and preflight fixes in execution mode.

## Preparation Mode
````

````Prior
3. If round two still returns a substantive defect, halt with `blocked_reason: "validator_failed"` and record both preflight returns in the checkpoint. Do not open a third round.

## Preparation Mode
````

### Revert Block: .claude/skills/orchestrate/SKILL.md

````Current
CI-dependent acceptance criteria: when the item has acceptance criteria whose verification requires the result of CI on the PR head, the item's own orchestrator run owns their check-off, and a parent or coordinating session never commits them from its own root. After step 5 records `ci_gate.conclusion == "success"`, check off each CI-dependent criterion in the item's own worktree, commit, push to the PR branch, and re-run S9 from step 1 against the new head SHA, so that `ci_gate.head_sha` equals the final PR head before DONE. In epic mode this completes before step 6 merges. A failed re-run enters `## Remediation Loop — CI-Failure Handling` below; the shared `remediation_loop.completed_attempts` count and its halt after three completed attempts are unchanged.

Runtime-tier coverage gate (issue #1244): when the tier evidence of the item records T6 for a suite, after step 5 records `ci_gate.conclusion == "success"`, S9 runs Invoke-TestCadence.ps1 compare -HeadRunId with the PR-head CI run id over that run's coverage artifacts and the CI baseline evidence of the suite, writes the comparison evidence to the feature folder's `evidence/qa-gates/` file whose name starts with ci-coverage-gate. and the clock-read timestamp, and records step9_status as passed only when the compare command exits 0. A compare exit 1 is a synthetic Blocking finding handled by ## Remediation Loop — CI-Failure Handling. A compare exit 3 on a completed run (COMPARE_ARTIFACT_MISSING) is also a synthetic Blocking finding, and its remediation runs the local full run with coverage for that suite as the coverage gate. No checkpoint key is added.

DONE is not written while `step9_status` is anything other than `passed`.
````

````Prior
CI-dependent acceptance criteria: when the item has acceptance criteria whose verification requires the result of CI on the PR head, the item's own orchestrator run owns their check-off, and a parent or coordinating session never commits them from its own root. After step 5 records `ci_gate.conclusion == "success"`, check off each CI-dependent criterion in the item's own worktree, commit, push to the PR branch, and re-run S9 from step 1 against the new head SHA, so that `ci_gate.head_sha` equals the final PR head before DONE. In epic mode this completes before step 6 merges. A failed re-run enters `## Remediation Loop — CI-Failure Handling` below; the shared `remediation_loop.completed_attempts` count and its halt after three completed attempts are unchanged.

DONE is not written while `step9_status` is anything other than `passed`.
````

### Revert Block: .claude/skills/feature-review-workflow/SKILL.md

````Current
   - Report artifact paths and a concise go/no-go recommendation for PR readiness.

Runtime-tier coverage source (issue #1244): for a suite at the T6 runtime tier, repository-wide coverage totals come from the ci-coverage-gate evidence of the feature folder, and a local selection coverage file supplies per-file figures only.

## Required Artifact Shapes
````

````Prior
   - Report artifact paths and a concise go/no-go recommendation for PR readiness.

## Required Artifact Shapes
````

### Revert Block: .agents/skills/feature-review-workflow/SKILL.md

````Current
     - `REMEDIATION_PLAN: <path-or-NONE>`

Runtime-tier coverage source (issue #1244): for a suite at the T6 runtime tier, repository-wide coverage totals come from the ci-coverage-gate evidence of the feature folder, and a local selection coverage file supplies per-file figures only.

## Required Artifact Shapes
````

````Prior
     - `REMEDIATION_PLAN: <path-or-NONE>`

## Required Artifact Shapes
````

### Revert Block: docs/features/templates/bug/plan.yyyy-MM-ddTHH-mm.md

````Current
**Evidence accounting rule:** Record the expected artifact path or location in each evidence-producing task. Do not mark evidence-backed work complete without the artifact.

**Runtime tier rule:** the test tasks of each suite follow the cadence that the Runtime tiers: line of the planner prompt names for that suite, and CURRENT when the line is absent, as `### Runtime Tiers` in the `atomic-plan-contract` skill states. A suite at the T4 tier gets a final-QA task for one full confirmation pass after the scoped passes; a suite at the T6 tier runs the selection of changed code locally, and the CI run on the PR head is its full run.

## Pre-Mortem
````

````Prior
**Evidence accounting rule:** Record the expected artifact path or location in each evidence-producing task. Do not mark evidence-backed work complete without the artifact.

## Pre-Mortem
````

### Revert Block: docs/features/templates/feature/plan.yyyy-MM-ddTHH-mm.md

````Current
- [ ] [P2-T2] <Atomic task>

**Runtime tier rule:** the test tasks of each suite follow the cadence that the Runtime tiers: line of the planner prompt names for that suite, and CURRENT when the line is absent, as `### Runtime Tiers` in the `atomic-plan-contract` skill states. A suite at the T4 tier gets a final-QA task for one full confirmation pass after the scoped passes; a suite at the T6 tier runs the selection of changed code locally, and the CI run on the PR head is its full run.

## Pre-Mortem
````

````Prior
- [ ] [P2-T2] <Atomic task>

## Pre-Mortem
````

### Revert Block: docs/features/templates/refactor/plan.yyyy-MM-ddTHH-mm.md

````Current
- [ ] Final pass for stray references to old locations

**Runtime tier rule:** the test tasks of each suite follow the cadence that the Runtime tiers: line of the planner prompt names for that suite, and CURRENT when the line is absent, as `### Runtime Tiers` in the `atomic-plan-contract` skill states. A suite at the T4 tier gets a final-QA task for one full confirmation pass after the scoped passes; a suite at the T6 tier runs the selection of changed code locally, and the CI run on the PR head is its full run.

## Pre-Mortem
````

````Prior
- [ ] Final pass for stray references to old locations

## Pre-Mortem
````

### Revert Block: .github/workflows/_quality-checks.yml

````Current
          poetry run coverage json -o artifacts/python/coverage.json

      # Issue #1244 (rule BL-6): the combined report carries repository-relative paths, so the
      # runtime-tier CI baseline and the PR-head coverage gate read per-file coverage from it.
      - name: Upload combined Python coverage
        if: ${{ inputs.run-heavy }}
        uses: actions/upload-artifact@v7
        with:
          name: python-coverage
          path: |
            coverage.xml
            artifacts/python/coverage.json
          if-no-files-found: error

      - name: Enforce Python coverage thresholds
````

````Prior
          poetry run coverage json -o artifacts/python/coverage.json

      - name: Enforce Python coverage thresholds
````

### Revert Block: extensions/drm-copilot/resources/claude-customizations/pack-manifests/core.json

````Current
    ".claude/skills/test-execution-policy/scripts/Invoke-PesterSuite.ps1",
    ".claude/skills/test-execution-policy/scripts/TestCadenceTier.psm1",
    ".claude/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1",
    ".claude/skills/test-execution-policy/scripts/TestCadenceCoverage.psm1",
    ".claude/skills/test-execution-policy/scripts/Invoke-TestCadence.ps1",
    ".claude/skills/test-execution-policy/scripts/Invoke-TestSuite.ps1",
````

````Prior
    ".claude/skills/test-execution-policy/scripts/Invoke-PesterSuite.ps1",
    ".claude/skills/test-execution-policy/scripts/Invoke-TestSuite.ps1",
````

### Revert Block: extensions/drm-copilot/resources/codex-and-agents-customizations/pack-manifests/core.json

````Current
    ".agents/skills/test-execution-policy/scripts/Invoke-PesterSuite.ps1",
    ".agents/skills/test-execution-policy/scripts/TestCadenceTier.psm1",
    ".agents/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1",
    ".agents/skills/test-execution-policy/scripts/TestCadenceCoverage.psm1",
    ".agents/skills/test-execution-policy/scripts/Invoke-TestCadence.ps1",
    ".agents/skills/test-execution-policy/scripts/Invoke-TestSuite.ps1",
````

````Prior
    ".agents/skills/test-execution-policy/scripts/Invoke-PesterSuite.ps1",
    ".agents/skills/test-execution-policy/scripts/Invoke-TestSuite.ps1",
````

### Revert Block: .claude/rules/general-code-change.md

````Current
**Restart from step 1** if any stage fails or auto-fixes any files. Do not stop the loop until every stage it runs completes without errors in a single pass; at phase gates and in the final QA loop, stage 7 runs in CI.

At the 4-minute runtime tier of a suite (`### Runtime Tiers` in the `atomic-plan-contract` skill), a restart of the final QA loop is a scoped pass, and one full confirmation pass on the tree that goes to review evaluates coverage and the baseline comparison.

This loop is the phase-gate and final-QA requirement; integration tests (stage 7) run in CI for phase gates and the final QA loop. At a phase gate, stage 5 runs the union of the test selections of the phase's tasks. Test cadence follows `## Test Cadence (Mandatory)` in the `atomic-plan-contract` skill: the full test suite runs only at the `Phase 0 baseline` and in the final QA loop, a task check runs its test selection after each task, and each phase gate runs its unit stage over the union of the test selections of the phase's tasks.
````

````Prior
**Restart from step 1** if any stage fails or auto-fixes any files. Do not stop the loop until every stage it runs completes without errors in a single pass; at phase gates and in the final QA loop, stage 7 runs in CI.

This loop is the phase-gate and final-QA requirement; integration tests (stage 7) run in CI for phase gates and the final QA loop. At a phase gate, stage 5 runs the union of the test selections of the phase's tasks. Test cadence follows `## Test Cadence (Mandatory)` in the `atomic-plan-contract` skill: the full test suite runs only at the `Phase 0 baseline` and in the final QA loop, a task check runs its test selection after each task, and each phase gate runs its unit stage over the union of the test selections of the phase's tasks.
````

### Revert Block: .agents/skills/general-code-change/SKILL.md

````Current
**Restart from step 1** if any stage fails or auto-fixes any files. Do not stop the loop until every stage it runs completes without errors in a single pass; at phase gates and in the final QA loop, stage 7 runs in CI.

At the 4-minute runtime tier of a suite (`### Runtime Tiers` in the `atomic-plan-contract` skill), a restart of the final QA loop is a scoped pass, and one full confirmation pass on the tree that goes to review evaluates coverage and the baseline comparison.

This loop is the phase-gate and final-QA requirement; integration tests (stage 7) run in CI for phase gates and the final QA loop. At a phase gate, stage 5 runs the union of the test selections of the phase's tasks. Test cadence follows `## Test Cadence (Mandatory)` in the `atomic-plan-contract` skill: the full test suite runs only at the `Phase 0 baseline` and in the final QA loop, a task check runs its test selection after each task, and each phase gate runs its unit stage over the union of the test selections of the phase's tasks.
````

````Prior
**Restart from step 1** if any stage fails or auto-fixes any files. Do not stop the loop until every stage it runs completes without errors in a single pass; at phase gates and in the final QA loop, stage 7 runs in CI.

This loop is the phase-gate and final-QA requirement; integration tests (stage 7) run in CI for phase gates and the final QA loop. At a phase gate, stage 5 runs the union of the test selections of the phase's tasks. Test cadence follows `## Test Cadence (Mandatory)` in the `atomic-plan-contract` skill: the full test suite runs only at the `Phase 0 baseline` and in the final QA loop, a task check runs its test selection after each task, and each phase gate runs its unit stage over the union of the test selections of the phase's tasks.
````

### Revert Block: .claude/agents/atomic-executor.md

````Current
The format, lint, and type-check results of each language go into one final-QC static artifact per language, with each step's command, exit code, and finding count; each test gate keeps its own artifact.

At the T4 and T6 runtime tiers (`### Runtime Tiers` in the `atomic-plan-contract` skill), the `Phase 0 baseline` of a suite is its CI merge-base baseline evidence, with one local run as the fallback; a final-QA restart at T4 is a scoped pass, followed by one full confirmation pass; and at T6 the local test step runs the selection of changed code in coverage mode, while the CI run on the PR head is the full run.

## Scratch Location
````

````Prior
The format, lint, and type-check results of each language go into one final-QC static artifact per language, with each step's command, exit code, and finding count; each test gate keeps its own artifact.

## Scratch Location
````

### Revert Block: .codex/agents/atomic-executor.toml

````Current
The format, lint, and type-check results of each language go into one final-QC static artifact per language, with each step's command, exit code, and finding count; each test gate keeps its own artifact.

At the T4 and T6 runtime tiers (`### Runtime Tiers` in the `atomic-plan-contract` skill), the `Phase 0 baseline` of a suite is its CI merge-base baseline evidence, with one local run as the fallback; a final-QA restart at T4 is a scoped pass, followed by one full confirmation pass; and at T6 the local test step runs the selection of changed code in coverage mode, while the CI run on the PR head is the full run.

## Scratch Location
````

````Prior
The format, lint, and type-check results of each language go into one final-QC static artifact per language, with each step's command, exit code, and finding count; each test gate keeps its own artifact.

## Scratch Location
````

### Revert Block: .claude/agents/atomic-planner.md

````Current
- Final phase: full QA loop for each applicable language, with one final-QC static artifact per language for the format, lint, and type-check steps, ending with the self-review task that writes `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md`
- Runtime tiers: the test tasks of each suite follow the cadence that the Runtime tiers: line of the planner prompt names for that suite, as `### Runtime Tiers` in the `atomic-plan-contract` skill states.

Every plan is design-level per `## Design-Level Plan Contract (Mandatory)` in the `atomic-plan-contract` skill: tasks name files, symbols, behavior, tests, and acceptance; anchors are symbols, headings, or test names, never line numbers or commit SHAs; literals appear only where they are the asserted value; tool routes and launchers are not restated because the `execution-environment` skill owns them; and a plan above the G13 guideline of 20 tasks and 250 lines (40 and 400 for a plan file stamped before `PLAN_GUIDELINE_CUTOFF`) carries a `## Size Justification` section. Every plan carries a `## Pre-Mortem` section with one bullet for each of `Review checklists`, `Coverage`, `Mirror parity`, `File size`, `Test isolation`, `CI-only behavior`, and `Evidence`; the planner SubagentStop hook blocks a plan without it.
````

````Prior
- Final phase: full QA loop for each applicable language, with one final-QC static artifact per language for the format, lint, and type-check steps, ending with the self-review task that writes `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md`

Every plan is design-level per `## Design-Level Plan Contract (Mandatory)` in the `atomic-plan-contract` skill: tasks name files, symbols, behavior, tests, and acceptance; anchors are symbols, headings, or test names, never line numbers or commit SHAs; literals appear only where they are the asserted value; tool routes and launchers are not restated because the `execution-environment` skill owns them; and a plan above the G13 guideline of 20 tasks and 250 lines (40 and 400 for a plan file stamped before `PLAN_GUIDELINE_CUTOFF`) carries a `## Size Justification` section. Every plan carries a `## Pre-Mortem` section with one bullet for each of `Review checklists`, `Coverage`, `Mirror parity`, `File size`, `Test isolation`, `CI-only behavior`, and `Evidence`; the planner SubagentStop hook blocks a plan without it.
````

### Revert Block: .claude/agents/atomic-planner.md

````Current
5. Do not execute implementation; produce the plan only.

The tier of each suite comes from the Runtime tiers: line of the planner prompt, and a planner prompt without that line means CURRENT for every suite. A plan with a suite at the T4 tier carries a final-QA task for one full confirmation pass after the scoped passes, as `### Runtime Tiers` in the `atomic-plan-contract` skill states.

## Scratch Location
````

````Prior
5. Do not execute implementation; produce the plan only.

## Scratch Location
````

### Revert Block: .codex/agents/atomic-planner.toml

````Current
- Final phase: full QA loop for each applicable language, with one final-QC static artifact per language for the format, lint, and type-check steps
- Runtime tiers: the test tasks of each suite follow the cadence that the Runtime tiers: line of the planner prompt names for that suite, as `### Runtime Tiers` in the `atomic-plan-contract` skill states.

## Requirements
````

````Prior
- Final phase: full QA loop for each applicable language, with one final-QC static artifact per language for the format, lint, and type-check steps

## Requirements
````

### Revert Block: .codex/agents/atomic-planner.toml

````Current
6. In every plan, every phase between Phase 0 and the final QA phase ends with a `[phase-gate]` task, placed after the task ID. Test cadence follows `## Test Cadence (Mandatory)` in the `atomic-plan-contract` skill: the full test suite runs only at the `Phase 0 baseline` and in the final QA loop, a task check runs its test selection after each task, and each phase gate runs its unit stage over the union of the test selections of the phase's tasks. A phase that ends with `[expect-fail]` tests keeps its `[phase-gate]` task, whose unit stage accepts only those named expected failures; a no-change phase, one that changes no tracked file, needs no gate task.

The tier of each suite comes from the Runtime tiers: line of the planner prompt, and a planner prompt without that line means CURRENT for every suite. A plan with a suite at the T4 tier carries a final-QA task for one full confirmation pass after the scoped passes, as `### Runtime Tiers` in the `atomic-plan-contract` skill states.

## Scratch Location
````

````Prior
6. In every plan, every phase between Phase 0 and the final QA phase ends with a `[phase-gate]` task, placed after the task ID. Test cadence follows `## Test Cadence (Mandatory)` in the `atomic-plan-contract` skill: the full test suite runs only at the `Phase 0 baseline` and in the final QA loop, a task check runs its test selection after each task, and each phase gate runs its unit stage over the union of the test selections of the phase's tasks. A phase that ends with `[expect-fail]` tests keeps its `[phase-gate]` task, whose unit stage accepts only those named expected failures; a no-change phase, one that changes no tracked file, needs no gate task.

## Scratch Location
````

### Revert Block: .claude/skills/execution-environment/SKILL.md

````Current
- Combined Python coverage (issue #1244): job `python-coverage-combine` (`quality-checks7 / Code Quality & Tests (3.13)`) uploads the artifact `python-coverage` in its step `Upload combined Python coverage`, directly after `Combine Python shard coverage` and gated on `inputs.run-heavy`; it holds `coverage.xml` and `artifacts/python/coverage.json` with repository-relative paths, and the runtime-tier CI baseline and the PR-head coverage gate read per-file Python coverage from it.
- PowerShell CI (`_poshqc.yml`): `poshqc / PowerShell QC static` (format, analyze, and the `Invoke-PoshQCLeakScan` leak scan on `windows-latest`); the shard matrix `poshqc / PowerShell QC shard 1`, `shard 2`, `shard 3`, `shard 4`, `shard 5`, and `shard 6` (six shards since issue #1190; `Invoke-PoshQCTest -ShardIndex -ShardCount` over the scan folders of `config/poshqc-scan.json`, with coverage, on `windows-latest`); the aggregator `poshqc / PowerShell QC`, which requires the static and shard jobs to succeed, verifies shard completeness against a Pester discovery count, and merges shard coverage; and `poshqc / PowerShell hook suites (Linux)`, which runs only `tests/scripts/claude-hooks` and `tests/scripts/codex-hooks` on `ubuntu-latest` with coverage disabled. A new test file under a scanned folder is assigned to a shard automatically and is counted by the completeness check.
````

````Prior
- PowerShell CI (`_poshqc.yml`): `poshqc / PowerShell QC static` (format, analyze, and the `Invoke-PoshQCLeakScan` leak scan on `windows-latest`); the shard matrix `poshqc / PowerShell QC shard 1`, `shard 2`, `shard 3`, `shard 4`, `shard 5`, and `shard 6` (six shards since issue #1190; `Invoke-PoshQCTest -ShardIndex -ShardCount` over the scan folders of `config/poshqc-scan.json`, with coverage, on `windows-latest`); the aggregator `poshqc / PowerShell QC`, which requires the static and shard jobs to succeed, verifies shard completeness against a Pester discovery count, and merges shard coverage; and `poshqc / PowerShell hook suites (Linux)`, which runs only `tests/scripts/claude-hooks` and `tests/scripts/codex-hooks` on `ubuntu-latest` with coverage disabled. A new test file under a scanned folder is assigned to a shard automatically and is counted by the completeness check.
````

### Revert Block: .claude/skills/execution-environment/SKILL.md

````Current
- `tests/scripts/claude-runtime/test-cadence-wording.Tests.ps1`: the test-cadence wording of issue #1167 in the four `atomic-plan-contract` copies and the referring surfaces, the sweep for per-task full-suite wording, the issue #1228 sweep for full-suite wording outside the `Phase 0 baseline` and the final QA loop, and the byte identity of the edited Copilot files and their bundles.
- `tests/scripts/claude-runtime/runtime-tier-wording.Tests.ps1`: the runtime-tier wording of issue #1244 on every surface of its data file `tests/scripts/claude-runtime/data/runtime-tier-wording.json`, including the four copies of this brief; `tests/scripts/claude-runtime/runtime-tier-ledger.Tests.ps1`: the block keys, block order, and `## Files Changed` list of process-reduction entry 0016.

## Preflight Defect Classes the Validator Cannot See
````

````Prior
- `tests/scripts/claude-runtime/test-cadence-wording.Tests.ps1`: the test-cadence wording of issue #1167 in the four `atomic-plan-contract` copies and the referring surfaces, the sweep for per-task full-suite wording, the issue #1228 sweep for full-suite wording outside the `Phase 0 baseline` and the final QA loop, and the byte identity of the edited Copilot files and their bundles.

## Preflight Defect Classes the Validator Cannot See
````

### Revert Block: .claude/skills/execution-environment/SKILL.md

````Current
- `config/test-execution-policy.json` holds the repository's settings; `requireLauncher`, `localLanes.exclude`, and `machineLock.enabled` switch the three behaviors off.

## Runtime-Tiered Test Cadence

- Each launcher suite runs at an effective cadence that is resolved before planning (issue #1244; `### Runtime Tiers` in the `atomic-plan-contract` skill states the cadence of each tier). The orchestrator runs Invoke-TestCadence.ps1 with `refresh` and then `resolve` (in the `scripts/` folder of the `test-execution-policy` skill, through a `.sh` file under `SCRATCH`), writes the result to the feature folder's `evidence/baseline/` file whose name starts with test-cadence-tier. and the clock-read timestamp, and passes one `Runtime tiers:` line in the planner prompt.
- The runtime of a suite is the longest wall-clock time of its CI unit-test shard jobs on the newest green `CI` push run on `main`. `config/test-cadence.json` maps the launcher suites `pester`, `pytest`, `jest`, and `jest-extension` to their job-name prefixes; every other suite stays at CURRENT. The timing record `artifacts/test-cadence/ci-timings.json` is an uncommitted cache.
- A suite at or above 180 seconds is diagnosed for parallel shards, integration or golden lane files in its unit jobs, and outlier test files; a failing or unavailable diagnostic keeps CURRENT. At the time of issue #1244 the diagnostic fails for `pester` and `pytest`, so no suite of this repository relaxes a requirement yet.
- At T4 the green CI run on the merge base replaces the local `Phase 0 baseline` run, and a final-QA restart is a scoped pass followed by one full confirmation pass. At T6 there is also no local full run: the local step runs the selection of changed code in coverage mode, and S9 compares the PR-head CI coverage with the baseline in the feature folder's `ci-coverage-gate.` evidence. A Codex run, a `child_ci: integration_only` child, a fast-mode child, and a suite whose CI run publishes no per-file coverage are capped at T4.
````

````Prior
- `config/test-execution-policy.json` holds the repository's settings; `requireLauncher`, `localLanes.exclude`, and `machineLock.enabled` switch the three behaviors off.
````

### Revert Block: .claude/skills/test-execution-policy/SKILL.md

````Current
`mcp__drm-copilot__run_poshqc_test` and `mcp__drm-copilot__run_poshqc_suite` are denied while the lock is busy, naming the holder. The MCP templates hold the lock and pass the lane exclusions only after the extension release that carries them is installed; until then an MCP Pester run does not itself hold the lock. An MCP result carries no exit code, so a template exit 75 is not visible in it, and an MCP Pester run is not gate evidence.

## Runtime Tier Commands

The entry script Invoke-TestCadence.ps1 in the `scripts/` folder of this skill implements the runtime-tiered test cadence of issue #1244, which `### Runtime Tiers` of the `atomic-plan-contract` skill states. It runs no test suite and does not take the machine test-suite lock. A Claude agent runs it through a `.sh` file under `SCRATCH` that invokes `pwsh -NoProfile -File .claude/skills/test-execution-policy/scripts/Invoke-TestCadence.ps1` followed by the command name; Codex and humans may run that `pwsh -NoProfile -File` form directly, with the `.agents/skills/test-execution-policy/scripts/` copy in a Codex-only destination. The command name is the first argument, every path parameter is repository-relative, and each command prints one JSON object, or with `-Format evidence` the evidence body, and exits 0 (success), 1 (a check failed), 2 (invalid input), or 3 (fallback).

| Command | Purpose |
|---|---|
| refresh | Write the uncommitted timing record `artifacts/test-cadence/ci-timings.json` from the newest green CI push run on main whose CI full run job succeeded. |
| resolve | Return the measured tier, diagnostic result, caps, and effective cadence of each requested suite. |
| diagnose | Run the parallel, lanes, and outliers checks against the artifacts of one CI run. |
| baseline | Read the CI merge-base baseline of each suite, or report the local fallback. |
| compare | Compare head results (a CI run or local coverage outputs) with the baseline evidence. |
| restart-decision | Return scoped or full for a final-QA restart at the 4-minute tier. |

`config/test-cadence.json` holds the boundaries, caps inputs, restart triggers, and the CI job mapping of each mapped suite. It is repository-local and is not pushed down; a repository without it resolves every suite to CURRENT with reason TIER_CONFIG_MISSING.
````

````Prior
`mcp__drm-copilot__run_poshqc_test` and `mcp__drm-copilot__run_poshqc_suite` are denied while the lock is busy, naming the holder. The MCP templates hold the lock and pass the lane exclusions only after the extension release that carries them is installed; until then an MCP Pester run does not itself hold the lock. An MCP result carries no exit code, so a template exit 75 is not visible in it, and an MCP Pester run is not gate evidence.
````

### Revert Block: .claude/skills/evidence-and-timestamp-conventions/SKILL.md

````Current
A Phase 0 test-suite baseline artifact's `Output Summary:` records the pass and fail counts and the numeric coverage of its one parallel gate run (one `Invoke-PoshQCParallelTest`, one `pytest -n auto` with coverage, or one Jest coverage run); the final gate is compared with this `Phase 0 baseline`.

For a suite at the T4 or T6 runtime tier (issue #1244, `### Runtime Tiers` of the `atomic-plan-contract` skill), the baseline artifact is the CI baseline evidence of that suite, the `evidence/baseline/` file whose name starts with ci-baseline. and the suite name, or the local `Phase 0 baseline` run artifact when the CI baseline falls back.

If a fail-before run is required but impossible, include a short exception dossier with:
````

````Prior
A Phase 0 test-suite baseline artifact's `Output Summary:` records the pass and fail counts and the numeric coverage of its one parallel gate run (one `Invoke-PoshQCParallelTest`, one `pytest -n auto` with coverage, or one Jest coverage run); the final gate is compared with this `Phase 0 baseline`.

If a fail-before run is required but impossible, include a short exception dossier with:
````

### Revert Block: extensions/drm-copilot/src/lib/push-down/push-down-shared-layer.ts

````Current
      reason: "runs the sibling Invoke-TestSuite.ps1",
    }),
    Object.freeze({
      path: ".agents/skills/test-execution-policy/scripts/Invoke-TestCadence.ps1",
      layer: "codex",
      reason:
        "reads config/test-cadence.json and imports the three sibling test-cadence modules, none of which is in the shared set",
    }),
    Object.freeze({
      path: ".agents/skills/test-execution-policy/scripts/TestCadenceCoverage.psm1",
      layer: "codex",
      reason:
        "is imported only by the sibling Invoke-TestCadence.ps1, an ecosystem-layer script",
    }),
    Object.freeze({
      path: ".agents/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1",
      layer: "codex",
      reason:
        "dot-sources test-execution-policy.ps1 from .claude/hooks or .codex/hooks, none of which is in the shared set",
    }),
    Object.freeze({
      path: ".agents/skills/test-execution-policy/scripts/TestCadenceTier.psm1",
      layer: "codex",
      reason:
        "is imported only by the sibling Invoke-TestCadence.ps1, an ecosystem-layer script",
    }),
  ] as const);
````

````Prior
      reason: "runs the sibling Invoke-TestSuite.ps1",
    }),
  ] as const);
````

### Revert Block: extensions/drm-copilot/test/lib/push-down/push-down-shared-layer.test.ts

````Current
    expect(SHARED_LAYER_ECOSYSTEM_EXCEPTIONS).toHaveLength(7);
````

````Prior
    expect(SHARED_LAYER_ECOSYSTEM_EXCEPTIONS).toHaveLength(3);
````

## Revert Steps

1. Apply the blocks: replace each `Current` fence with its `Prior` fence in the named file, the blocks recorded before generation first and then the blocks recorded after generation; for the three `docs/features/templates/` keys apply the block to the same path under `.dev/templates/`. Then delete each created file listed in `## Files Changed` (`config/test-cadence.json`, the four `.agents/skills/test-execution-policy/scripts/` files with their `.claude` outputs and bundle copies, their pack-manifest entries, the four test files and their data files, the two runtime-tier contract tests and their data files, the potential entry, and this entry), and remove the 0016 row from `README.md`.
2. Re-copy mirrors and bundles: copy each source listed in `## Files Changed` to every byte-identical copy listed with it, including `AGENTS.md` to `extensions/drm-copilot/resources/codex-and-agents-customizations/AGENTS.md`, the three plan templates under `.dev/templates/` to `extensions/drm-copilot/resources/feature-templates/`, and `.claude/skills/orchestrate/SKILL.md` to its `claude-customizations` copy.
3. Regenerate Codex variants: run `scripts/harness-generation/Invoke-HarnessGeneration.ps1` (write), then `scripts/dev_tools/generate_codex_agent_variants.py` in module form, then `Invoke-HarnessGeneration.ps1 -Check` and the Codex generator `--check`, each reporting no drift.
4. Restore pinned hashes: not applicable, because no `PINNED_FROZEN_SURFACE_HASHES` entry covers a file this entry changes.
5. Restore contract-test literals: remove `tests/scripts/claude-runtime/runtime-tier-wording.Tests.ps1`, `tests/scripts/claude-runtime/runtime-tier-ledger.Tests.ps1`, and their data files; no existing contract test was changed.
6. Run the contract tests: run `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1`, `tests/scripts/claude-runtime/test-cadence-wording.Tests.ps1`, the five ledger tests under `tests/scripts/dev-tools/`, the push-down resource contract and pack-manifest tests, and `test_execution_environment_brief_contracts.py`.

## Revert Signals

- A regression that a local full final run would have caught reaches CI for a suite at T6.
- T4 confirmation passes fail after clean scoped passes.
- A CI merge-base baseline differs from a local baseline taken on the same tree.
- The diagnostic passes a suite that later shows an outlier test file.
- The #1095 pilot measurement (rule SR-9), read from `stage_timing` and the `Pass type` evidence of the first T4 orchestrations, shows no reduction in full passes.
