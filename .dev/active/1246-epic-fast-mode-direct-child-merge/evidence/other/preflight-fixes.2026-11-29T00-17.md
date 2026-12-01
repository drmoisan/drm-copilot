# Preflight Fixes — Issue #1246 (round 2)

Timestamp: 2026-11-29T00-17
Plan: .dev/active/1246-epic-fast-mode-direct-child-merge/plan.2026-11-28T17-43.md

Each entry is a trivial in-place fix to task text or plan preamble. No task was added, removed, or reordered. The round 1 record `preflight-fixes.2026-11-28T23-48.md` is unchanged.

## Fix 1 — P1-T1 fixture root form

- Defect class: validator-blind CI-only defect whose correction keeps the assertion's meaning.
- Change: "forward-slash relative roots" now reads "forward-slash rooted synthetic roots under `/synthetic-worktrees/`". The Claude gate binds the readers through `Get-WorktreeRunCheckpointPath`, whose shared join (`Join-WorktreeResolutionPath`, pattern `$script:AbsolutePathPattern` in `WorktreeTargetResolution.psm1`) throws for a relative root. A relative root in the shared entry would make the P1-T3 gate wiring D1 row deny through the error path instead of allowing. The rooted `/synthetic-worktrees/` form is the form existing gate suites use; it carries no drive letter and passes on the Linux hook-suite job. What each row asserts is unchanged.

## Fix 2 — Pre-Mortem `CI-only behavior` bullet

- Defect class: same as Fix 1 (sibling region of the edited P1-T1 text).
- Change: "forward-slash relative roots" now reads "forward-slash rooted synthetic roots under `/synthetic-worktrees/`".

## Fix 3 — P1-T4 parity suite absence tokens

- Defect class: literal formatting that does not change what is asserted.
- Change: the absence tokens `.ps1'` and `.psm1'` now read "any single- or double-quoted string literal ending in `.ps1` or `.psm1` (DEC-20)". The quote-suffixed tokens missed a double-quoted literal, which the closure scanner (`Get-EpicStateClosureSuccessor`) also follows. The rule asserted is spec DEC-20 as written.

## Validator

- Branch-current Python CLI `plan` route: exit 0 after the fixes.
- Installed MCP `validate_orchestration_artifacts` (`plan`): ok after the fixes.
