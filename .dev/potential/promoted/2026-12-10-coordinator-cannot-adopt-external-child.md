# coordinator-cannot-adopt-external-child (Issue #1293)

- Date captured: 2026-12-10
- Author: repository owner
- Status: Promoted -> .dev/active/1293-coordinator-cannot-adopt-external-child/ (Issue #1293)

> Automation note: Keep the section headings below unchanged; the promotion tooling maps each of them into the GitHub bug issue template.

- Issue: #1293
- Issue URL: https://github.com/drmoisan/drm-copilot/issues/1293
- Last Updated: 2026-12-10
## Summary

`parallel-orchestrator` has no supported way to adopt an item child orchestrator that the main session launched. When the coordinator is blocked on one child, the main session may launch other item children itself to keep the owner's schedule, and the coordinator then cannot track or merge them.

## Environment

- OS/version: any
- Python version: not applicable
- Command/flags used: `/parallel-run` with three items, in a destination repository; the main session launched two item children in their prepared worktrees
- Data source or fixture: not applicable

## Steps to Reproduce

1. Start a parallel run and let the coordinator block on one child.
2. From the main session, launch the child orchestrators of other items in their prepared worktrees.
3. Let those items open pull requests and reach green CI.

## Expected Behavior

One of these:

- an `adopt` operation, similar to `parallel-add`, registers an externally launched child against an existing item, records its agent id and worktree, and resumes CI polling and merging for it;
- or, preferably, the coordinator never blocks (filed separately), so the main session never has to launch children around it.

## Actual Behavior

- The coordinator received no completion notice for the externally launched children and has no field for an adopted child.
- It asked by message for their pull-request numbers and head SHAs, and asked to be told about merges.
- It recorded the run as having three cohort-barrier violations.
- When the main session merged such an item, it needed a `standalone_merge_authorizations` record, because the coordinator's merge path does not cover it.

## Logs / Screenshots

- [ ] Attached minimal logs or screenshot
- Snippet: three recorded cohort-barrier violations for items launched by the main session.

## Impact / Severity

- [ ] Blocker
- [ ] High
- [ ] Medium
- [ ] Low

## Suspected Cause / Notes

The run manifest and checkpoint model only children the coordinator launched itself. Related: the parallel coordinator blocks on one child (filed separately).

## Proposed Fix / Validation Ideas

- [ ] Add an `adopt` operation that registers an external child and resumes polling and merging for its item.
- [ ] Or remove the need for it by making the coordinator event-driven.
- [ ] Test that an adopted item is merged by the coordinator without a standalone authorization record.

## Next Step

- [ ] Promote to GitHub issue (bug-report template)
- [ ] Move to active fix folder / branch
