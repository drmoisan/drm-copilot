# `2026-11-28-runtime-tiered-test-cadence` — User Story

- Issue: #1244 (closes #1095)
- Owner: drmoisan
- Status: Draft
- Last Updated: 2026-11-28
- Spec: `.dev/active/1244-runtime-tiered-test-cadence/spec.md`

## Story Statement

- As the repository owner, I want the local test cadence of an orchestration to relax per language suite as the suite's CI runtime grows, only after a diagnostic shows the suite is parallel, free of integration and golden tests, and free of outlier files, so that slow suites stop costing repeated local full runs without hiding design defects in the tests.
- As an orchestrator, I want one resolver command that returns the tier and cadence per suite from the latest green `main` CI run, with fixed reason codes and exit codes, so that I can freeze the tier before planning and fall back to the current cadence whenever the data is missing, stale, or invalid.
- As an atomic executor, I want the plan to state for each suite where the `Phase 0 baseline` comes from and whether a final-QA restart is scoped or full, so that I run the required passes once and record them with the evidence fields the review expects.

## Problem / Why

Owner instruction, 2026-11-28: "when a test suite reaches a point where it requires more than 3-4 minutes to run, check for the following: ensure that it is being run in parallel. ensure that integration tests are not being run. ensure that there is not a problem with any outlying tests. If all of these checks prove that the tests are properly designed, running in parallel, and are truly unit tests, begin to relax the orchestration requirements. First, turn off the requirements to run the full suite at the end of each phase once the tests run longer than 2 minutes end-to-end. At four minutes, drop the baseline run. At six minutes, drop the local run entirely and rely on the CI. At this point, local tests are only run if they cover code that was changed."

The cadence of #1228 (reduction 0014) is fixed: the full suite always runs locally at the Phase 0 baseline and in the final QA loop, whatever the suite costs. #1095 records that a restart of the final QA loop after a one-file fix pays for the full suite again (#1034 needed five full passes).

## Personas & Scenarios

- Persona: Repository owner
  - Owns the harness policy and the process-reduction ledger.
  - Cares that every relaxation is evidence-based, recorded with prior text, and revertible.
  - Constraint: a relaxation must never hide a non-parallel run, an integration test in a unit job, or a slow test file.
  - Goal: shorter orchestrations for slow suites; frustration: paying a multi-minute full suite again after a one-file fix.
- Persona: Orchestrator
  - Runs an item from preparation through the CI green gate (S9).
  - Cares about deterministic inputs to the planner and a merge gate that still measures coverage.
  - Constraint: cannot let a stale or unparseable record, or an unavailable artifact, relax a requirement.
  - Goal: resolve the tier once, record it, and pass it to the planner in one line.
- Persona: Atomic executor
  - Runs plan tasks, task checks, the `Phase 0 baseline`, and the final QA loop.
  - Cares about knowing which passes are required and which evidence fields to record.
  - Constraint: parallel-only test runs, append-only evidence, no absolute host paths, no hook bypass.
  - Goal: fix a final-QA failure with a scoped pass and finish with one full confirmation pass.

- Scenario: Tier resolution before planning
  - Actor: orchestrator, at the start of an item.
  - Trigger: the item is ready for planning.
  - Steps: runs `Invoke-TestCadence.ps1 refresh`, then `resolve -Runtime claude`; `resolve` validates the timing record, runs the diagnostic for each suite at 180 seconds or more, and applies caps; the orchestrator writes the tier evidence and passes `Runtime tiers:` with one value per suite to the planner.
  - Decision: a missing, stale, unparseable, or off-`main` record, an unmapped suite, or a diagnostic that cannot run gives `CURRENT` for that suite with its reason code and exit 3.
  - Outcome: a binding per-suite cadence for the plan.
- Scenario: Diagnostic blocks a relaxation
  - Actor: orchestrator.
  - Trigger: `pester` measures 867 seconds on the latest green `main` run.
  - Steps: `diagnose` finds integration-suffix files in the CI unit shards and Pester files above the outlier threshold.
  - Outcome: `pester` stays at `CURRENT` with reason `DIAGNOSTIC_FAILED`; the causes are recorded in `.dev/potential/2026-11-28-ci-lane-separation-and-outlier-tests.md` for a later item.
- Scenario: 4-minute tier with a scoped restart
  - Actor: atomic executor, for a suite at `T4`.
  - Trigger: Phase 0 of the plan.
  - Steps: runs `baseline`; the green CI run on the merge-base commit supplies results and per-file coverage, or a recorded fallback runs the local baseline. In the final QA loop the first pass is full; one test fails; the executor fixes one file, calls `restart-decision`, which returns `scoped`, runs the scoped pass without coverage, then one full confirmation pass that compares coverage with the baseline.
  - Decision: a merge from `main`, a lockfile change, or more than 10 changed files would have returned `full`.
  - Outcome: one extra full pass instead of one per restart, with `Pass type:`, `Tier:`, `Restart reason:`, `Trigger files:`, and `Duration seconds:` recorded.
- Scenario: 6-minute tier with the CI coverage gate
  - Actor: atomic executor, then orchestrator at S9, for a suite at `T6`.
  - Steps: the executor runs only the selection of changed code in coverage mode; after the PR-head CI run succeeds, S9 runs `compare` over its coverage artifacts and the baseline evidence and writes the coverage-gate evidence.
  - Decision: a failed comparison, or missing coverage artifacts on the completed run, is a Blocking finding handled by the CI-failure remediation loop.
  - Outcome: the coverage gate is enforced by CI instead of a local full run.
- Scenario: Capped context
  - Actor: orchestrator in a Codex run, an epic child with `child_ci: integration_only`, or a fast-mode child.
  - Outcome: a suite that measures `T6` is capped at `T4` with reason `TIER_T6_CAPPED`, because no S9 coverage gate runs on a PR head in that context.

## Acceptance Criteria

- [x] `Invoke-TestCadence.ps1 refresh` writes the timing record from the newest qualifying green `main` CI run, stores no path or host value, and leaves an existing record unchanged on failure (spec AC-2, AC-3).
- [x] `resolve` returns, for each suite, the measured tier, diagnostic result, caps applied, effective cadence, cadence object, reason, and exit code exactly as the normative tier table of the spec states, verified by one data-driven Pester test over that table (spec AC-4, AC-5, AC-6).
- [x] `diagnose` checks parallel execution, absence of integration and golden lane tests (suffixes matched case-insensitively through the launcher's classifier), and outlier files above `max(10 x median, 60 s)`, and reports pass, fail, or not-run with the reason codes of the spec (spec AC-7 to AC-10).
- [x] The item records the expected diagnostic failure and creates `.dev/potential/2026-11-28-ci-lane-separation-and-outlier-tests.md` describing the causes, without changing CI lanes or slow tests (spec AC-11).
- [x] At the 4-minute tier the baseline comes from the green CI run on the merge-base commit, with the recorded fallbacks to a local baseline run, and the final-QA comparison uses it (spec AC-12, AC-13, AC-14).
- [x] At the 6-minute tier there is no local full run, local tests cover only the selection of changed code, and S9 runs the CI coverage comparison and routes a failure into the CI-failure remediation loop (spec AC-15, AC-16, AC-17, AC-18).
- [x] The #1095 scoped restart, its full-pass triggers with N = 10, the single full confirmation pass, and the evidence fields are part of the final QA loop, the plan templates, and the contract wording (spec AC-19, AC-20, AC-21, AC-22).
- [x] The generator runs report no drift, the hand-maintained copies are byte-identical to their sources, the frozen epic surfaces are unchanged, and edits to files shared with sibling item 3 are insertions only (spec AC-23 to AC-26).
- [x] Ledger entry 0016 records every reduction with prior-text blocks, the README revert-step labels, and the revert signals, and the ledger chain and index tests pass (spec AC-27).
- [x] The resolver and diagnostic are PowerShell with mirrored Pester tests using injected seams and no temporary files; test runs are parallel-only; evidence is append-only; no artifact contains an absolute host path (spec AC-28, AC-29, AC-30).

Combined scope note (2026-11-29): this item is delivered in one pull request with #1246 and #1247. The criterion on the frozen epic surfaces and the Non-Goal on the epic-orchestrate skill and the epic-orchestrator agent apply to the #1244 change set, as decision CS-1 of spec `## Combined Scope` states; the clause on insertions in files shared with sibling item 3 is read with decision CS-2 (decision CS-5).

## Non-Goals

- Separating integration and golden lane tests out of the CI unit jobs, and fixing the slow Pester test files; these are recorded in the potential entry for a later item.
- The #1095 pilot over later items; it is recorded later as a non-blocking follow-up measurement read from `stage_timing` and evidence.
- Changes to the Codex orchestrate skill; Codex runs are capped at the 4-minute tier instead.
- Epic fast mode (sibling item 3, ledger entry 0017).
- Any change to the epic-orchestrate skill or the epic-orchestrator agent.
- A plan validator or hook that rejects a plan mechanically for a missing confirmation pass.
