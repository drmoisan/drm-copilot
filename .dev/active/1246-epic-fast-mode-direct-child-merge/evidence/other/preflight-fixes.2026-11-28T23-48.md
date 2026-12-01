# Preflight Fixes — Issue #1246

Timestamp: 2026-11-28T23-48
Plan: .dev/active/1246-epic-fast-mode-direct-child-merge/plan.2026-11-28T17-43.md

Each entry is a trivial in-place fix to task text or plan preamble. No task was added, removed, or reordered.

## Fix 1 — Planner Decisions PD-7

- Defect class: read-only path tokens in plan preamble.
- Change: PD-7 no longer names the pr-context collector-core and autoclose source paths as inline-code tokens. It now refers to the modules named in P0-T3. The decision content is unchanged. The preamble sits outside every task window, so write-intent rule W3 did not drop those tokens, and they would have entered the derived blast radius as write paths for files this plan only reads.

## Fix 2 — P2-T1 floor test

- Defect class: unsatisfiable literal on a branch the plan authorizes.
- Change: "a floor test asserting 9 cases" now reads "a floor test asserting the committed case count (9, or 10 when P0-T3 records `UA-1: FALSIFIED`)". On the DEC-14 branch, which this same task authorizes, P2-T1 adds one corpus case, and a fixed floor of 9 would then fail. The new wording matches spec `## Shared corpus`, which defines the floor as the committed case count.

## Fix 3 — P2-T2 floor

- Defect class: same as Fix 2.
- Change: "a floor of 9" now reads "a floor equal to the committed case count (9, or 10 on `UA-1: FALSIFIED`)".

## Fix 4 — P2-T3 floor

- Defect class: same as Fix 2.
- Change: "a floor of 9" now reads "a floor equal to the committed case count (9, or 10 on `UA-1: FALSIFIED`)".

## Fix 5 — P3-T2 template placement

- Defect class: validator-blind ledger-region defect whose correction keeps the assertion's meaning.
- Change: the commented `# fast_mode: true` line is now a paragraph beside the `child_ci` comment block, placed after the blank line that ends that block. The ledger 0015 `Current` fence for `.dev/templates/epic/epic.md` ends with the `child_ci` line followed by a blank line. A line inserted directly after the `child_ci` line would break that fence, and `ProcessReductionChain.Ledger.Tests.ps1` would then fail. AC-23 ("beside the `child_ci` line") is still met.

## Fix 6 — P3-T3 existing-test dispositions

- Defect class: citation completion for a changed existing file.
- Change: the acceptance now names the existing brief contract suites `test_execution_environment_brief_contracts.py` (byte identity of the four copies, no G11/G12 findings, no removed run tokens) and `test_bash_command_shape_surfaces.py`, both unchanged. Both read the edited brief and are selected by the task check. Nothing they assert changes.
