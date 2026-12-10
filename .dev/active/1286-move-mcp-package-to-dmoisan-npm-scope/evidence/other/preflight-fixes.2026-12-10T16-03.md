# Preflight Fixes - Issue #1286

Timestamp: 2026-12-10T16-03
Plan: .dev/active/1286-move-mcp-package-to-dmoisan-npm-scope/plan.2026-12-10T10-02.md
Signal: PREFLIGHT: ALL CLEAR

## Fixes

1. [P1-T1] | literal-formatting / fixture state | The new Its kept fixture independence only for `scope_moves`. Before P1-T2 the fixture entry `@danmoisan/drm-copilot-mcp` still maps to the old `to`, and after P1-T2 a removed `scope_moves` fails M2, so `validates a mapping without scope_moves as before` could not hold in both states without restoring the old `to` literal, which AC-1 forbids in a live file. Task text now states that each case also sets that entry's `to` explicitly, that `validates a mapping without scope_moves as before` removes the entry instead, and that the test file gains no `@danmoisan/drm-harness-mcp` literal. The asserted behavior of each It is unchanged.
2. [P2-T1] | task-text clarification | The release runbook has intro paragraphs directly after the `# ` title with no heading. Inserting `## Start here` first would place that intro inside the extracted section and break the byte identity that P2-T2 asserts. Task text now states that the intro moves below `## Start here` under its own `## ` heading.
3. [P1-T4] | literal-formatting | "the two edited workflow files that carry steps" was ambiguous among three edited workflows; the acceptance now names `.github/workflows/publish-mcp-npm.yml` and `.github/workflows/verify-published-releases.yml`.
4. Changed Existing Behavior table, `Wait-PinnedMcpServerVersion.ps1` row | citation completion | Added the Its `queries the exact-version operand and never the bare package name` and `fails after MaxAttempts queries with MaxAttempts minus one sleeps and one recovery error`, which hold the package literal; P1-T3 already updates every package literal in the file.
5. Changed Existing Behavior table, `Invoke-ReleaseVerification.ps1` row | citation completion | Added the It `runs the npm seam body through the injected command and returns its output and exit code`, whose argument literal must change for AC-1; P1-T4 already updates the file.
6. Changed Existing Behavior table, mapping row | citation completion | Added `extensions/drm-harness/test/lib/push-down-integration/integration-items.test.ts` (reads `LEGACY_NAME_TOKENS`) with disposition unchanged.

## Validation

- Branch-current Python CLI `plan` subcommand: passed before the fixes; re-run after the fixes.
- `mcp__drm-harness__validate_orchestration_artifacts` (`plan`): ok before the fixes; re-run after the fixes.
