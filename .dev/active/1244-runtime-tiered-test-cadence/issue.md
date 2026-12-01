# runtime-tiered-test-cadence (Issue #1244)

- Date captured: 2026-11-28
- Author: Dan Moisan
- Status: Promoted -> .dev/active/1244-runtime-tiered-test-cadence/ (Issue #1244)
- Absorbs: #1095 (qa-loop-scoped-restart-with-confirmation-pass); this item closes #1095.

- Issue: #1244
- Issue URL: https://github.com/drmoisan/drm-copilot/issues/1244
- Last Updated: 2026-11-28
- Work Mode: full-feature

## Problem / Why

Owner instruction, 2026-11-28: "when a test suite reaches a point where it requires more than 3-4 minutes to run, check for the following: ensure that it is being run in parallel. ensure that integration tests are not being run. ensure that there is not a problem with any outlying tests. If all of these checks prove that the tests are properly designed, running in parallel, and are truly unit tests, begin to relax the orchestration requirements. First, turn off the requirements to run the full suite at the end of each phase once the tests run longer than 2 minutes end-to-end. At four minutes, drop the baseline run. At six minutes, drop the local run entirely and rely on the CI. At this point, local tests are only run if they cover code that was changed."

The cadence of #1228 (reduction 0014) is fixed: the full suite always runs locally at the Phase 0 baseline and in the final QA loop, whatever the suite costs. #1095 records that a restart of the final QA loop after a one-file fix pays for the full suite again (#1034 needed five full passes).

## Proposed Behavior

Owner decisions taken 2026-11-28:

- D1, runtime source: the wall-clock time of each language's parallel unit-test job on the latest green `CI` run on `main`, recorded per language. Local runs do not set the tier.
- D2, the 4-minute tier keeps a baseline: the local Phase 0 test run is skipped, and the baseline becomes the test results and per-file coverage of the green `CI` run on the merge-base commit of `main`. The no-regression comparison stays. This amends the 2026-11-07 ruling "baseline capture stays" (reduction 0006): the baseline is kept, only the local run moves to CI.
- D3, #1095 is folded in: the scoped restart with one full confirmation pass is designed together with the tiers.

Tiers, per language suite, applied only when the diagnostic below passes:

| Measured runtime | Phase gates | Phase 0 baseline | Final QA loop |
|---|---|---|---|
| up to 2 min | targeted (as #1228) | local full run | local full run |
| over 2 min | targeted (as #1228; the owner's 2-minute step is already met) | local full run | local full run |
| 4 min or more | targeted | CI merge-base results and coverage (D2) | local full run, scoped restarts (#1095) |
| 6 min or more | targeted | CI merge-base results and coverage (D2) | no local full run; local tests only for the test selection of changed code; the `CI` run on the PR head is the full run and the coverage gate |

Diagnostic (runs when a suite reaches 3 minutes; it must pass before any tier relaxes a requirement):

1. Parallel: the suite runs through its parallel launcher (`Invoke-PoshQCParallelTest`, `pytest -n auto`, Jest workers) and the measured worker count is above 1.
2. No integration tests: no integration or golden lane test is in the unit run.
3. No outliers: per-test-file timings (JUnit or equivalent) show no file far above the median; the threshold is set in research. An outlier is a defect to fix (memory note: a multi-hour pytest run was a per-validation registry rebuild), not a reason to relax.

A failed diagnostic keeps the current cadence and files or fixes the cause.

## Acceptance Criteria (early draft)

- [ ] A tier resolver (PowerShell) reads the recorded CI timings and returns the tier per language; the timing record is refreshed from the latest green `main` CI run.
- [ ] A diagnostic (PowerShell) checks parallel execution, absence of integration and golden tests, and outlier files, and reports pass or fail with reasons.
- [ ] The `atomic-plan-contract` `## Test Cadence (Mandatory)` section, the `execution-environment` brief, and the rule and agent sources state the tiers; the generator regenerates every surface and bundle copy.
- [ ] The 4-minute tier sources the baseline from the CI merge-base run, and the final-QA comparison uses it.
- [ ] The 6-minute tier replaces the local full run with the PR-head CI run as the coverage gate; local runs cover only the selection of changed code.
- [ ] The #1095 scoped restart and full confirmation pass are part of the final QA loop.
- [ ] A process-reduction ledger entry records every reduction with the prior text and revert steps.

## Constraints & Risks

- No new Python: PowerShell for the resolver and diagnostic; TypeScript only for MCP surfaces.
- Parallel-only test runs; full suite only at the baseline and final QC below the tiers.
- CI coverage artifacts per file must exist for the merge-base commit; if they do not, the 4-minute tier falls back to a local baseline run.
- The 6-minute tier moves the coverage gate to CI, so S9 must read the coverage result, not only the green status.

## Test Conditions to Consider

- [ ] Tier boundaries at exactly 2, 4, and 6 minutes.
- [ ] Missing or stale CI timing record falls back to the current cadence.
- [ ] Diagnostic failure on each of the three checks.
- [ ] Contract tests over the regenerated wording on every surface.

## Next Step

- [ ] Promote to GitHub issue (feature request template)
- [ ] Create `.dev/active/runtime-tiered-test-cadence/` folder from the template
