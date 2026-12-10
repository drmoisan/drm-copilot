# configurable-commit-cadence (Issue #1290)

- Date captured: 2026-12-10
- Author: repository owner
- Status: Promoted -> .dev/active/1290-configurable-commit-cadence/ (Issue #1290)

- Issue: #1290
- Issue URL: https://github.com/drmoisan/drm-copilot/issues/1290
- Last Updated: 2026-12-10
## Problem / Why

`atomic-executor` commits after every checked task (issue #1274). A 20-task plan produces about 20 commits plus baseline and gate commits, and one small bug fix produced 16 commits.

## Proposed Behavior

The commit cadence of atomic execution follows a configurable setting. The owner's preferred cadence is:

- one commit immediately before execution starts;
- one commit every 50 tasks;
- one commit at the end of each feature-audit cycle.

## Acceptance Criteria (early draft)

- [ ] A `commit_cadence` setting exists, for example in `config/orchestration-routing.json`, with the values `per_task` (current behavior), `per_phase`, and `checkpoints`, plus a task interval.
- [ ] `per_task` stays the default, for backward compatibility.
- [ ] Evidence files stay on disk between commits, so the gates still read them.
- [ ] The toolchain loop and phase-gate text that assume a commit per task are updated.

## Constraints & Risks

- The resume path after an abnormal stop (issue #1274) relies on committed tasks; a longer cadence leaves more uncommitted work at risk, so the recovery path must still cover it.
- Task assertions that read `git diff <base>...HEAD` must still hold when tasks are not yet committed.

## Test Conditions to Consider

- [ ] Executor tests for each cadence value.
- [ ] Resume and recovery tests with uncommitted tasks under a longer cadence.
- [ ] Gate tests that read evidence written between commits.

## Next Step

- [ ] Promote to GitHub issue (feature request template)
- [ ] Create `.dev/active/configurable-commit-cadence/` folder from the template
