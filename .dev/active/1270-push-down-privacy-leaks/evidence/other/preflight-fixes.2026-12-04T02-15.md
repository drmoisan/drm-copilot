# Preflight Fixes

Timestamp: 2026-12-04T02-15
Plan: .dev/active/1270-push-down-privacy-leaks/plan.2026-12-03T20-23.md

## Fixes

1. [P4-T3] | citation correction (count) | The task text cited "the four forbidden fixed-default phrasings" of spec AC-21 and the research `## Item 6` table. The research table lists five rows, each with one phrasing, and those rows include the two phrasings that spec AC-21 names. The text now names the five phrasings of the research table, one per row. The set of forbidden phrasings that the new wording suite asserts is the set the research table already fixes, so the assertion is unchanged.
2. [P5-T8] | wording correction of a stated reason | The task text gave the reason for reading the templates from `.dev/templates/policy_audit/` as "the `atomic-executor` tool change applies to isolated runs only after merge". The executor that runs the task is loaded from the session root's `atomic-executor` definition, isolated or not, so the tool is unavailable to any run before merge. The text now states that reason and identifies the task as the one stated exception to the [P4-T1] contract wording. The read location and every acceptance condition are unchanged.

## Validation

The plan was validated after the fixes with the branch-current Python CLI `scripts/dev_tools/validate_orchestration_artifacts.py`, `plan` subcommand, run through Poetry in module form against the worktree.
