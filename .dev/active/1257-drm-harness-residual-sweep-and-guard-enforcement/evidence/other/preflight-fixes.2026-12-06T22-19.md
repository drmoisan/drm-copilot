# Preflight Fixes: remediation cycle 1 (#1257)

Timestamp: 2026-12-06T22-19
Plan: .dev/active/1257-drm-harness-residual-sweep-and-guard-enforcement/remediation-plan.2026-12-06T22-05.md
Command: env -u VIRTUAL_ENV poetry run python -m scripts.dev_tools.validate_orchestration_artifacts plan <plan>
EXIT_CODE: 0
Output Summary: Single-pass preflight with the design check against spec.md and user-story.md. Branch-current plan validation passed before and after the fixes. Two trivial defects were fixed in task text; no substantive defect remains.

## Fixes

1. Plan preamble, [P0-T1], [P0-T4], [P2-T1] | evidence filename spelling (scratch name) | Scratch names changed from the `issue-1257-` prefix to `issue-1257-cycle1-` (`issue-1257-cycle1-static-ps.sh`, `issue-1257-cycle1-shell-static.sh`, `issue-1257-cycle1-zero-change.sh`) so that this cycle cannot overwrite scripts that earlier cycles left in SCRATCH, as the delegation's scratch rule requires.
2. [P1-T6] | literal formatting (ambiguous diff anchor) | "no other line of the file changed against `HEAD~1`" now reads "the P1-T6 task commit (`git diff HEAD~1 HEAD` taken right after that commit) changes no other line of the file". Before the commit, `HEAD~1` would also include the P1-T5 commit; the assertion is unchanged.

## Design-check observations (no change)

- The current ledger chain errors name `0017-epic-fast-mode.md`, `0015-epic-child-ci-opt-out.md`, and the `0010-early-dependent-starts.patch` hunk, all on `tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py`, and the only post-merge-base change to that file is the #1252 re-baseline. [P1-T1] already directs the later landing to the highest-numbered recording entry and re-runs until both nodes pass, so the lower-entry failures are expected to clear through the newest-first chain.
