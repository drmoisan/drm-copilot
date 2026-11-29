# Preflight Fixes

Timestamp: 2026-11-29T03-03
Plan: .dev/active/1252-drm-harness-harness-sources-regeneration/plan.2026-11-28T21-23.md
Mode: preparation-mode single-pass preflight (no task executed, no checkbox changed)

## Fix 1 - [P1-T1] stale cross-reference and incomplete changed-behavior test list

- Defect class: stale anchor; validator-blind changed-behavior test naming.
- Before: the disposition for `test_frozen_epic_surface_matches_pinned_baseline_digest` read "Updated in P2-T3"; P2-T3 adds the guard marker, and the re-baseline is P1-T5. The list also omitted existing harness-surface tests that assert `mcp__drm-copilot__` literals.
- Change: "Updated in P2-T3" became "Updated in P1-T5". The following tests were added to the "updated by the tool" list: `DiscoveryAuthorization.Tests.ps1`, `DiscoveryObservation.Tests.ps1`, `DiscoveryPayload.Tests.ps1`, and `DiscoveryStart.TestSupport.ps1` under `tests/scripts/claude-lib/discovery-validation/`; `tests/scripts/claude-lib/hook-dispatch/HookDispatch.Tests.ps1`; `PreToolUseDispatch.ParityCorpus.Claude.ps1`, `PreToolUseDispatch.ParityCorpus.Codex.ps1`, and `cleanup-merged-worktrees.SkillText.Tests.ps1` under `tests/scripts/claude-hooks/`; `checkpoint-hygiene-skill-contract.Tests.ps1`, the three `docs-authoring-roles.*.Tests.ps1` files, and `parallel-gate-wording.Tests.ps1` under `tests/scripts/claude-runtime/`; and `tests/scripts/codex-hooks/hook-dispatch.Tests.ps1`. `tests/scripts/dev-tools/HookProcessCost.Tests.ps1` was added as unchanged (it uses the generic `mcp__.*` matcher).
- Source: a search of `tests/` for `mcp__drm-copilot__`.
- Meaning kept: the task's behavior and acceptance condition are unchanged.

## Fix 2 - [P2-T4] hand-edit check could not pass

- Defect class: validator-blind porcelain-companion state.
- Before: the porcelain companion was required to list "exactly the new test file and the marker". During Phase 2 the run also writes evidence files and plan and AC check-offs inside the feature folder. These appear in `git status --porcelain` and in the diff from the P1-T6 head, so the check could not pass.
- Change: the check now applies outside the feature folder `.dev/active/1252-drm-harness-harness-sources-regeneration/`.
- Meaning kept: the asserted hand-edited source set (the new test file and the marker) is unchanged.

## Fix 3 - [P3-T5] recorded head lacked the Phase 2 changes

- Defect class: literal wording; the commit scope was ambiguous.
- Before: only the local-QC file was committed. No task commits the Phase 2 changes after the P1-T6 commit, so the `Head:` that the file records would not contain the new test file or the marker that the final gates tested.
- Change: the outstanding Phase 2 and Phase 3 changes are committed first, and that commit is the recorded `Head:`.
- Meaning kept: the acceptance fields are unchanged.
