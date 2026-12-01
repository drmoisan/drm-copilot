# ci-lane-separation-and-outlier-tests (Potential)

- Date captured: 2026-11-28
- Author: drmoisan
- Status: Draft

## Problem / Why

The runtime-tier diagnostic of issue #1244 (rule DG) fails for `pester` and `pytest`, so neither suite can move to the 4-minute or 6-minute tier even though both run above 180 seconds on CI (CI run 46196733975: `pester` 1065 s, `pytest` 538 s). Two causes keep the diagnostic failing; this item records them. Issue #1244 changes no CI lane and no slow test (decision DEC-13).

## Lane Cause

The CI unit-test shard jobs run integration-lane test files. The local launcher excludes the integration and golden lanes, but the CI shard steps (`Invoke-PoshQCTest -ShardIndex -ShardCount` in `.github/workflows/_poshqc.yml` and the pytest shard step of `.github/workflows/_quality-checks.yml`) pass no lane exclusion, so files whose names end with an integration suffix of `config/test-execution-policy.json`, or that carry an integration tag or marker, run inside the unit jobs and inflate their runtime. The diagnostic reports `DIAGNOSTIC_LANE_IN_UNIT_RUN` for both suites.

## Outlier Cause

A small number of test files take far longer than the median file: the `pester` median file time is 0.58 s and the `pytest` median module time is 0.038 s, against an outlier threshold of 60 s (`max(10 x median, 60)`). The slowest `pester` file takes 555 s. The diagnostic reports `DIAGNOSTIC_OUTLIER` for both suites.

## Reported Files

Files the diagnostic reported for CI run 46196733975 (`Invoke-TestCadence.ps1 diagnose -Suite pester,pytest`, recorded in `.dev/active/1244-runtime-tiered-test-cadence/evidence/baseline/test-cadence-tier.2026-11-29T06-29.md`):

- `pester` lanes (integration): `tests/scripts/claude-hooks/test-execution-policy.Tests.ps1`, `tests/scripts/claude-lib/hook-dispatch/HookDispatchRunner.Tests.ps1`, `tests/scripts/claude-lib/parallel-admission/Invoke-ParallelAdmission.Integration.Tests.ps1`, `tests/scripts/dev-tools/Measure-HookProcessCost.Tests.ps1`, `tests/scripts/codex-hooks/codex-pretooluse-integration.Tests.ps1`, `tests/scripts/claude-lib/docs/DocsCompleteIntegration.Tests.ps1`, `tests/scripts/claude-lib/docs/DocsReferenceIntegration.Tests.ps1`, `tests/scripts/codex-hooks/hook-dispatch.Tests.ps1`
- `pester` outliers: `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1` (555.421 s), `tests/scripts/claude-runtime/hook-imported-modules-no-stdout.Tests.ps1` (114.697 s), `tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1` (90.756 s), `tests/scripts/claude-hooks/PreToolUseDispatch.Parity.Tests.ps1` (106.52 s), `tests/scripts/claude-runtime/hook-import-failure-exemptions.Guard.Tests.ps1` (81.736 s), `tests/scripts/claude-lib/docs/DocsPythonTokens.Tests.ps1` (66.899 s), `tests/scripts/claude-lib/docs/DocsReferenceWriter.Split.Tests.ps1` (89.206 s), `tests/scripts/claude-lib/docs/DocsInventoryProperties.Tests.ps1` (111.726 s), `tests/scripts/claude-lib/docs/DocsLedgerCommands.UpdateLedger.Tests.ps1` (108.365 s), `tests/scripts/claude-lib/docs/DocsValidateCommands.Tests.ps1` (71.968 s)
- `pytest` lanes (integration): `tests/scripts/dev_tools/atomic_executor/test_unicode_integration.py`, `tests/scripts/dev_tools/test_pr_context_integration.py`
- `pytest` outliers: `tests/discovery_runtime/test_service_publication.py` (143.724 s), `tests/discovery_runtime/test_public_source_workflow.py` (130.186 s), `tests/scripts/dev_tools/test_blast_radius_scheduling_properties.py` (71.745 s), `tests/discovery_runtime/test_public_combined_workflow.py` (84.149 s), `tests/scripts/dev_tools/test_blast_radius_historical_runs.py` (73.862 s)

Some lane entries come from the diagnostic's static tag and marker read (for example a test file that names an `Integration` tag as data); the fix item confirms each entry before moving it.

## Proposed Behavior

Separate the integration and golden lanes from the CI unit shard jobs (pass the launcher's lane exclusion to the CI shard steps and run the lane files in their own CI job), and reduce each reported outlier file below the threshold (profile first, then remove repeated work in the code under test or its fixtures, as the `## Test Runtime` section of the execution-environment brief states).

## Acceptance Criteria (early draft)

- [ ] `Invoke-TestCadence.ps1 diagnose` reports `LANES_OK` for `pester` and `pytest` on a green `main` run.
- [ ] `Invoke-TestCadence.ps1 diagnose` reports `OUTLIERS_OK` for `pester` and `pytest` on a green `main` run.

## Constraints & Risks

- Moving lane files out of the unit shards changes the required-check shape; the CI Required Gate and the brief's `## CI Shape and Required Checks` section change in the same item.
- An outlier fix must keep test independence and the existing coverage.

## Test Conditions to Consider

- [ ] Unit coverage areas: the shard selection with the lane exclusion.
- [ ] Integration scenarios: the separate lane job on CI.
- [ ] CLI/API examples: `Invoke-TestCadence.ps1 resolve` after the fix.

## Next Step

- [ ] Promote to GitHub issue (feature request template)
- [ ] Create `docs/features/active/<feature-name>/` folder from the template
