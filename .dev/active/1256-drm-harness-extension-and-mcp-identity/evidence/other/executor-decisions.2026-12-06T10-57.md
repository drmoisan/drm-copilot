# Executor Decisions (#1256, resumed run 2)

Timestamp: 2026-12-06T10-57
Plan: .dev/active/1256-drm-harness-extension-and-mcp-identity/plan.2026-11-28T21-25.md
Continues: executor-decisions.2026-12-06T08-41.md and executor-decisions.2026-12-06T09-34.md (ED-1 to ED-14 remain in force).

Append-only record of plan-to-tool deviations and autonomous-mode decisions made during the execution resumed at [P1-T5] under orchestrator-decision.2026-12-06T10-29.md.

- ED-15 ([P1-T5] and later local gates): pending-integration handling per suite. pytest deselects by node id. Jest has no per-test exclusion other than `--testNamePattern`, which the orchestrator decision excludes, so a Jest file is excluded (omitted from the launcher's file list) only when every test in it is a listed pending node (the two push-down files); the other three files stay in the run and the gate shows that every failure is a listed node. `Invoke-PoshQCParallelTest` exposes no per-`It` exclusion, so the four Pester nodes are handled by the failure-to-list match, read from the per-shard JUnit files because the merged JUnit is written only after a green run. The list is pending-integration.2026-12-06T10-33.md (31 nodes).
- ED-16 ([P1-T5]): the re-run reused the union and the part and half lists of the failed run (same tree; only evidence commits since); the result is phase-gate.P1.2026-12-06T10-56.md, which supersedes phase-gate.P1.2026-12-06T10-27.md without changing it.
