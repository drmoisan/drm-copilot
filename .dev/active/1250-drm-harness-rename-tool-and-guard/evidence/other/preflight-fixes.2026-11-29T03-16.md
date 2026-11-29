# Preflight Fixes

Timestamp: 2026-11-29T03-16
Plan: .dev/active/1250-drm-harness-rename-tool-and-guard/plan.2026-11-28T21-22.md

Trivial defects fixed in place, in task text and the Pre-Mortem only. No task was added, removed, or reordered. After the fixes, the branch-current Python CLI (`scripts.dev_tools.validate_orchestration_artifacts plan`) and the installed MCP validator both pass. The plan has 20 canonical tasks and 125 physical lines.

## Fix 1 - [P2-T3] task ordering wording (validator-blind class)

- Defect: the TG-D3 resolution list names `tests/scripts/workflows/ProductRenameGuardWorkflow.Tests.ps1`, which [P3-T1] creates after [P2-T3] runs. If the path were read from the tracked list, the assertion could not pass at [P2-T3] or [P2-T4].
- Change: the path is now classified as a literal path, because [P3-T1] creates it later. The asserted surface (`tool`) is unchanged.

## Fix 2 - [P2-T4] phase-gate union wording

- Defect: the union is stated as "the five `tests/scripts/product-rename/` files". [P2-T1] permits splitting a test file into `Invoke-ProductRename.<Area>.Tests.ps1` siblings, and a split would leave those siblings out of the union.
- Change: the union is now every test file under `tests/scripts/product-rename/`, including any split siblings.

## Fix 3 - [P3-T1] README section coverage

- Defect: `## CI Required Gate (Issue #1074)` in `.github/workflows/README.md` lists the gate's `needs` jobs in prose. The task named only the docs-only rows, so the job enumeration would become stale once the job is added.
- Change: the task now also adds the job to the `needs` job enumeration in that section.

## Fix 4 - [P3-T2] asserting tests named with disposition (validator-blind class: changed existing behavior)

- Defect: three existing tests read the brief copies and were not named.
  - `tests/scripts/dev_tools/test_discovery_documentation_contracts.py` `test_execution_environment_fact_is_unchanged_across_copies` asserts that all four copies are byte-identical.
  - `extensions/drm-copilot/test/lib/push-down/push-down-ci-contract.test.ts` ("every brief copy names the CI data file after the refresh rule") asserts bullet order inside `## CI Shape and Required Checks`.
  - `extensions/drm-copilot/test/packaging/push-down-integration-brief.test.ts` reads the bundled Claude copy.
- Change: all three are named with the disposition "unchanged". The reason given for the order test is that the edit stays in the jobs bullet, before `- Refresh rule:`. The acceptance now also covers the Jest selection. The assertion is unchanged: the selections pass with zero failures.

## Fix 5 - [P3-T3] phase-gate union

- Defect: the union named only Pester and pytest, but Fix 4 adds two Jest files to the P3 selection.
- Change: the union now includes the two Jest files of [P3-T2].

## Fix 6 - Pre-Mortem `Test isolation` bullet

- Defect: the bullet stated "Jest not in scope", which Fix 4 makes incorrect.
- Change: the bullet now states that Jest runs through its normal parallel workers over the two brief-reading Jest files of [P3-T2] only. Because no TypeScript file changes, Jest has no baseline or final coverage gate.

## Rule self-check

Each fix uses neutral, literal wording (tonality rule). No fix adds a line-number or commit-SHA citation (G11, G12). No fix records an absolute path. The parallel-only gate wording is preserved: no serial, single-process, shuffled, or reversed run is introduced.
