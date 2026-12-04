# Preflight Fixes (Round 2)

Timestamp: 2026-12-04T02-31
Plan: .dev/active/1270-push-down-privacy-leaks/plan.2026-12-03T20-23.md

## Fixes

1. [P2-T4] | placement of a coverage-threshold entry (validator-blind) | `extensions/drm-copilot/jest.config.cjs` holds 697 lines, and its header states that the push-down pipeline modules keep their per-file thresholds in `extensions/drm-copilot/jest.push-down-coverage.json`, which the config spreads into `coverageThreshold` (issue #1029). A direct entry would take the config past the 700-line advisory tier. The task text now places the entry in that map, so the entry is part of the `coverageThreshold` of `jest.config.cjs` as AC-32 requires. The asserted thresholds (85 percent line, 75 percent branch) are unchanged.
2. [P2-T4] | test bullet aligned with its acceptance criterion | The task already specifies that `assertNoPrivacyFindings` throws one error listing `<relative path> (<pattern id>)`, and AC-28 states the same format, but the test bullet asserted only that the error text excludes the matched value. The bullet now also asserts the stated listing format, so a test fails when the format is broken. The meaning of AC-28 is unchanged.
3. [P2-T5] | disposition of named existing suites (validator-blind) | `repo-automation-service.push-down-claude.test.ts` and `repo-automation-service.push-down-codex.test.ts`, already named by the task, construct the service without a `runner`; after the change the default `SubprocessRunner` would run a real `git config user.name` in a unit test, contrary to the plan's `Test isolation` Pre-Mortem bullet. The task text now states that both suites are updated to inject a fake `CommandRunner` that answers the lookup with a non-zero exit. No file outside the task's named set is added, and the acceptance condition is unchanged.

## Validation

The plan was validated after the fixes with the branch-current Python CLI `scripts/dev_tools/validate_orchestration_artifacts.py`, `plan` subcommand, run through Poetry in module form against the worktree.
