# parallel-default-maximum-concurrency (Issue #1294)

- Date captured: 2026-12-10
- Author: repository owner
- Status: Promoted -> .dev/active/1294-parallel-default-maximum-concurrency/ (Issue #1294)

- Issue: #1294
- Issue URL: https://github.com/drmoisan/drm-copilot/issues/1294
- Last Updated: 2026-12-10
## Problem / Why

The owner's standing instruction is that parallel runs prioritize speed: execute as many items concurrently as possible, and serialize two items only when the expected time to reconcile their overlapping changes exceeds the time that running them in sequence would add. In practice it almost always pays to run in parallel and integrate afterwards.

The parallel planner and orchestrator do not encode this rule:

- Conflict edges come from path overlap weighted by `config/blast-radius.json`. The weights are not in units of time (for example `same_file` 8 against a C3 benefit of 4), so a single shared file can serialize two items whose overlap would take minutes to merge.
- Read-only citations count as writes (#1288), which adds edges with no reconciliation cost at all.
- The tolerance for an overlap is not a time comparison, and the default favors safety over speed.
- The owner has restated the instruction in two earlier runs (2026-10-10 and 2026-11-09), and a run on 2026-12-10 still executed three unrelated items one at a time against an explicit instruction to run them concurrently.

## Proposed Behavior

- **Default:** the parallel planner and orchestrator maximize concurrency and prioritize wall-clock speed unless the run is told otherwise (for example by an explicit owner directive or a recorded run setting).
- **Per-edge decision in time units:** for each pair of items with overlapping write sets, estimate (a) the wall-clock time saved by running the pair concurrently, which is about the shorter item's remaining duration, and (b) the expected time to reconcile the overlap after both finish. Keep the pair sequential only when (b) is greater than (a). Otherwise run both and integrate.
- **Reconciliation-cost classes**, as a starting point:
  - read-only on one side: no cost;
  - separable or append-style writes (lists, configuration entries, regenerated mirrors, documentation sections): minutes, resolved by a merge or regeneration;
  - both sides change the same functions or rules: a remediation pass, priced at a measured remediation-cycle duration.
- **Records:** each decision is recorded in the run manifest with both estimates and the verdict, so it can be reviewed afterwards.
- **Integration:** overlapping items are integrated by merging `main` into the later item and resolving the conflict (the regenerate path and the additive index pass where they apply), never by rebasing.
- **Concurrency cap:** the default cap stays the only limit on how many items run at once, and it defaults to the highest value the runtime supports.

## Acceptance Criteria (early draft)

- [ ] With no owner instruction to the contrary, a run whose items overlap only in read-only files, append-style files, or regenerated files places them in one cohort.
- [ ] Every edge that keeps two items sequential records the estimated time saved and the estimated reconciliation cost, both in minutes, and reconciliation cost is the larger.
- [ ] Cost estimates use measured durations where they exist (stage timing, remediation-cycle durations) and stated defaults otherwise.
- [ ] An owner directive or run setting can select a safety-first mode, which uses today's behavior.
- [ ] The parallel-plan and parallel-orchestrate skills, and the planner and orchestrator agents, state the speed-first default.

## Constraints & Risks

- Depends on, or overlaps with, #1288 (write sets instead of citations), #1287 (the coordinator must stay responsive to merge items as they finish), and #1293.
- More concurrent items means more merge-conflict remediation; the time estimates must account for it so the default does not cost more time than it saves.
- The cohort recomputation-parity check and the scheduling entry points (`compute-cohorts.sh`, `Invoke-ParallelAdmission.ps1`) must use the same decision rule.

## Test Conditions to Consider

- [ ] Planner tests: read-only, append-style, and same-function overlaps produce the expected verdicts.
- [ ] Admission tests for a mid-run `parallel-add` under the same rule.
- [ ] A replay of a recorded run whose items were serialized, showing the new cohorts.

## Next Step

- [ ] Promote to GitHub issue (feature request template)
- [ ] Create `.dev/active/parallel-default-maximum-concurrency/` folder from the template
