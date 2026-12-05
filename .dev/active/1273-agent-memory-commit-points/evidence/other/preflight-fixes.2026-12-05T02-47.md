# Preflight Fixes

Timestamp: 2026-12-05T02-47
Plan: .dev/active/1273-agent-memory-commit-points/plan.2026-12-04T07-33.md
Signal: PREFLIGHT: REVISIONS REQUIRED (substantive defects returned separately to the planner)

## Fix 1

- Location: [P3-T3]
- Defect class: citation correction (stale description of the parity-matrix entry shape)
- Before: "`config/harness-parity-matrix.json` entries for the hook and for its registration per matched agent"
- After: the one hook-registration entry that the live inventory derives for the new settings registration (one entry named by the combined matcher, as for `validate-discovery-artifact-gate`), with a gap note for the absent Codex twin.
- Reason: the inventory derives one `hook-registration` entry per settings registration, not one per matched agent, and the matrix has no hook-script kind; `HarnessParityMatrix.RepoGate.Tests.ps1` rejects entries the live inventory does not derive, and `HarnessHookParity.RepoGate.Tests.ps1` rejects a Claude group with no Codex member and no gap class. The intent (match the live inventory) is unchanged.

## Fix 2

- Location: [P2-T1]
- Defect class: citation completeness (existing-test disposition missing)
- Change: added the disposition of `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.Tests.ps1` and `tests/scripts/codex-hooks/enforce-epic-merge-gate-direct.Tests.ps1` (unchanged; no row lists a memory path).
- Reason: `enforce-epic-merge-gate-direct.ps1` calls `Get-EpicMergeGateReviewHeadState`, so these suites assert the changed function's behavior. No assertion changes.

## Fix 3

- Location: [P2-T2]
- Defect class: citation completeness (parity suite omitted from the acceptance list)
- Change: added `tests/scripts/codex-hooks/cross-tree-helper-identity.Tests.ps1` to the acceptance suites.
- Reason: the AC map assigns AC-06 to P2-T2, which changes the four copies of `hook-docs-only-diff.ps1`; that suite pins their identity, and the task-check selection rule already selects it because it names the file. No assertion changes.
