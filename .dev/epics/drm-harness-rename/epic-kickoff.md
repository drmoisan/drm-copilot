# Epic Kickoff: drm-harness-rename

Planned by epic-planner on 2026-11-29T18:23:46Z. All child features are prepared: issues promoted, active
folders created, research complete, spec/user-story written, atomic plans approved, preflight
ALL CLEAR. Planning state: artifacts/orchestration/epic-planner-state.json (branch:
epic/drm-harness-rename-integration).

Epic issue: #1249. Child CI: `child_ci: integration_only` (the integration pull request into `main`
requires the full green CI run).

## Execution Hold (D4)

Do not run this kickoff until all of the following hold:

- #1248 has merged.
- The 2026-11-28 four-item parallel run has merged.
- #1244 has merged (coordinator message of 2026-11-29).
- No other work is in flight.

## Invocation Prompt

Run `/epic-run drm-harness-rename` to execute this epic, or paste the prompt below.

Use the epic-orchestrator subagent to execute the prepared epic at
.dev/epics/drm-harness-rename/epic.md. The integration branch
epic/drm-harness-rename-integration already contains every prepared feature folder and approved atomic
plan; child features resume at atomic execution from their committed plan-path rather than
re-planning. Execute per the epic-orchestrate skill: wave-scheduled child orchestrator runs in
isolated worktrees, merge-on-green fan-in to the integration branch, and the final
integration-to-main PR.

## Execution Notes

- The sweep is produced at execution time by the rename tool from #1250
  (`scripts/product-rename/Invoke-ProductRename.ps1`), never by hand edits. The tool's data must
  carry every row of `## Cross-Child Contracts` (X-1 to X-15) in `epic.md`; each surface child
  verifies its rows fail-closed from the dry-run report before applying.
- #1253 applies its legacy ruleset-name literal on a line containing `Legacy` (X-5a); #1256 applies
  X-10 to X-14 as its own Phase 1 data edits.
- During execution the session runs on `main`'s harness (`mcp__drm-copilot__*` tools and hooks).
  The new names take effect only after the integration PR merges, the `DanMoisan.drm-harness`
  extension is installed, and sessions restart; follow the #1255 runbook.
- Publishing and deprecation (D2) run only after the integration PR merges to `main`, per the #1254
  procedure.
- Every child records a missing `new_potential_entry` receipt as an accepted residual, because
  epic-planner authored the child potential entries.

## Feature Summary

| issue_num | feature_folder | wave | complexity | plan-path |
| --- | --- | --- | --- | --- |
| 1250 | .dev/active/1250-drm-harness-rename-tool-and-guard | 0 | C3 | .dev/active/1250-drm-harness-rename-tool-and-guard/plan.2026-11-28T21-22.md |
| 1255 | .dev/active/1255-drm-harness-rename-runbook | 0 | C1 | .dev/active/1255-drm-harness-rename-runbook/plan.2026-11-28T21-24.md |
| 1251 | .dev/active/1251-drm-harness-python-discovery-runtime | 1 | C2 | .dev/active/1251-drm-harness-python-discovery-runtime/plan.2026-11-28T21-23.md |
| 1256 | .dev/active/1256-drm-harness-extension-and-mcp-identity | 1 | C3 | .dev/active/1256-drm-harness-extension-and-mcp-identity/plan.2026-11-28T21-25.md |
| 1252 | .dev/active/1252-drm-harness-harness-sources-regeneration | 2 | C3 | .dev/active/1252-drm-harness-harness-sources-regeneration/plan.2026-11-28T21-23.md |
| 1254 | .dev/active/1254-drm-harness-release-and-deprecation | 2 | C2 | .dev/active/1254-drm-harness-release-and-deprecation/plan.2026-11-28T21-24.md |
| 1253 | .dev/active/1253-drm-harness-push-down-compatibility | 3 | C3 | .dev/active/1253-drm-harness-push-down-compatibility/plan.2026-11-28T21-24.md |
| 1257 | .dev/active/1257-drm-harness-residual-sweep-and-guard-enforcement | 4 | C2 | .dev/active/1257-drm-harness-residual-sweep-and-guard-enforcement/plan.2026-11-28T21-25.md |
