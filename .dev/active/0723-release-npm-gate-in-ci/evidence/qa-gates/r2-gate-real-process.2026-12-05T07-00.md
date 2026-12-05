# R2 Real-Process Gate Run: Unlisted Version, Empty Stderr (Issue 723)

Timestamp: 2026-12-05T07-00
Finding: R2 (code review F1), light fix task P0-T2
Command: sh SCRATCH/issue-723-r2-gate.sh (from the item worktree: pwsh -NoProfile -File ./scripts/ci/Wait-PinnedMcpServerVersion.ps1 -ConfigPath SCRATCH/r2/config.toml -IntervalSeconds 1 -MaxAttempts 2, stdout and stderr redirected to separate files under SCRATCH)
EXIT_CODE: 1
ExpectedExitCode: 1
Scratch configuration: SCRATCH/r2/config.toml, outside the repository, with one args entry "@danmoisan/drm-copilot-mcp@0.0.9999" (a version npm does not list). Real npm was queried; nothing was published.

Output Summary:
- Gate exit code 1, the documented result when the pinned version is not listed after the attempt budget.
- stderr: 0 bytes (empty). Before the fix, Invoke-PinnedMcpNpmView raised "You cannot call a method on a null-valued expression." on each unlisted attempt.
- stdout, 4 lines: the pinned-version line (version 0.0.9999; the configuration path printed by the gate is the SCRATCH location), "Attempt 1 of 2: @danmoisan/drm-copilot-mcp@0.0.9999 is not listed on npm yet.", "Attempt 2 of 2: @danmoisan/drm-copilot-mcp@0.0.9999 is not listed on npm yet.", and one "::error::@danmoisan/drm-copilot-mcp@0.0.9999 was not listed on npm after 2 attempts" annotation with the recovery sentence.
- Fail-before (unit): the new seam-body test "npm view seam returns an empty string without an error record when the executable emits no output" failed before the fix with RuntimeException at Invoke-PinnedMcpNpmView (the return expression), through the launcher pester suite with -TestPath tests/scripts/ci/Wait-PinnedMcpServerVersion.Tests.ps1.
- Result: PASS.
