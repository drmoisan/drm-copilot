# <refactor-name> - Refactor Plan

- **Issue:** <issue>
- **Parent (optional):** <parent-id>
- **Owner:** <name>
- **Last Updated:** <yyyy-MM-ddTHH-mm>
- **Status:** <template>
- **Version:** <version_number>

## Required References (read, do not restate)

- Coding workflow and standards: [`docs/code-change.instructions.md`](../../code-change.instructions.md)
- Unit test policy: [`docs/unit-test-policy.md`](../../unit-test-policy.md)

## Strategy

Brief approach to reach the target structure while keeping behavior stable.

Fail-closed evidence rule: include explicit baseline artifact tasks (static baselines and one `Phase 0 baseline` run of each test gate), final-QA artifact tasks, and coverage-comparison tasks for each in-scope language when policy requires coverage. If any required baseline artifact, QA artifact, or coverage-comparison artifact is missing, the audit verdict must be BLOCKED or INCOMPLETE, never PASS.

Evidence accounting rule: record the expected artifact path or location in each evidence-producing task. Do not mark evidence-backed work complete without the artifact.

## Work Breakdown

### Phase 1: Inventory & Plan [0%]
- [ ] Enumerate current entry points/paths/imports to touch
- [ ] Confirm invariants and non-goals

### Phase 2: Execute Structural Changes [0%]
- [ ] Apply moves/renames to reach the target layout
- [ ] Update imports/tooling/entry points
- [ ] Remove or redirect legacy paths
- [ ] [phase-gate] Run the phase gate (stages 1 to 6, unit stage over the union of the phase's task test selections) per `## Test Cadence (Mandatory)` in the `atomic-plan-contract` skill and record `<FEATURE>/evidence/qa-gates/phase-gate.P2.<timestamp>.md`

### Phase 3: Verification & Cleanup [0%]
- [ ] Run tests/type checks; fix fallout
- [ ] Update docs/tasks/initiative references
- [ ] Final pass for stray references to old locations

**Runtime tier rule:** the test tasks of each suite follow the cadence that the Runtime tiers: line of the planner prompt names for that suite, and CURRENT when the line is absent, as `### Runtime Tiers` in the `atomic-plan-contract` skill states. A suite at the T4 tier gets a final-QA task for one full confirmation pass after the scoped passes; a suite at the T6 tier runs the selection of changed code locally, and the CI run on the PR head is its full run.

## Pre-Mortem

<!-- One bullet per label; state how the next review or CI run could fail on that dimension and the mitigation, or "not applicable" with the reason. -->
- Review checklists:
- Coverage:
- Mirror parity:
- File size:
- Test isolation:
- CI-only behavior:
- Evidence:

## Test Plan

- Unit/Integration: impacted modules and any regression tests for invariants
- CLI/Workflow: end-to-end commands/tasks expected to remain stable
- Tooling: lint/type checks after path updates
- Coverage evidence: list baseline artifact paths (static and `Phase 0 baseline`), post-change artifact paths, and comparison artifact paths, with the per-file threshold results from the single gate run, for each in-scope language

## Rollback / Contingency

How to revert or isolate if the refactor breaks downstream consumers (e.g., keep branch snapshot, git move plan).

## Open Questions / Notes

Capture decisions, risks, and follow-ups.
