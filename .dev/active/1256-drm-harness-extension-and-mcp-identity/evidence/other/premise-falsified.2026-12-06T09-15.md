# Premise Falsified ([P1-T2], halting rule)

Timestamp: 2026-12-06T09-15
Command: sh SCRATCH/exec/issue-1256-pwsh.sh SCRATCH/exec/issue-1256-contracts.ps1 against rename-dry-run.2026-12-06T09-08.md; git ls-files packages/discovery-runtime/src; git ls-tree -r --name-only origin/epic/drm-harness-rename-integration packages/discovery-runtime/src (after git fetch origin)
EXIT_CODE: 1
Output Summary:
- blocked_reason: premise_falsified
- Row: [P1-T2] cross-child test row `tests/scripts/dev_tools/test_discovery_documentation_contracts.py::test_gateway_operations_and_modes_match_the_service_contract`, which the plan states is "PASS only when python child #1251 has merged into the integration branch and `packages/discovery-runtime/src/drm_harness_discovery/` is tracked here". Result: FAIL.
- Data and sections read: the `## Files` section of `rename-dry-run.2026-12-06T09-08.md` (the test file is extension-owned under X-6 and is listed with `drm_copilot` x1, the unmasked occurrence on line 221 that names `packages/discovery-runtime/src/drm_copilot_discovery/service_contracts.py`); `git ls-files packages/discovery-runtime/src` (only `drm_copilot_discovery`); and `origin/epic/drm-harness-rename-integration`, whose tip is the #1250 merge and which tracks no `drm_harness_discovery` path.
- Consequence if applied: the full-mapping apply rewrites that line to `packages/discovery-runtime/src/drm_harness_discovery/service_contracts.py`, which does not exist on this branch, so the test fails in the [P1-T5] gate and the final QA loop. The plan forbids a hand edit of swept content or of the test and forbids tagging it `[expect-fail]`.
- Every other pre-apply contract row is PASS (69 of 70), and the split-aware reference-completeness check lists 794 files with 0 FAIL (contract-check-pre-apply.2026-12-06T09-15.md).
- State at the stop: [P0-T1], [P0-T2], and [P1-T1] are complete and committed; the dry run and its records are written; no apply was run, so the tree holds no folder move and no swept content.

## Resolution Options for the Orchestrator

1. Merge python child #1251 into `epic/drm-harness-rename-integration`, merge the integration branch into this branch, and resume from [P1-T2] (re-run the dry run; the row then passes). This is the ordering the plan names (wave-1 ordering).
2. A plan revision that changes the disposition of this cross-child row (for example, a protected span or exclusion that keeps line 221 until #1251 lands), which is outside the executor's authority.
