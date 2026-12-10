# parallel-coordinator-blocks-on-one-child (Issue #1287)

- Date captured: 2026-12-10
- Author: repository owner
- Status: Promoted -> .dev/active/1287-parallel-coordinator-blocks-on-one-child/ (Issue #1287)

> Automation note: Keep the section headings below unchanged; the promotion tooling maps each of them into the GitHub bug issue template.

- Issue: #1287
- Issue URL: https://github.com/drmoisan/drm-copilot/issues/1287
- Last Updated: 2026-12-10
## Summary

The parallel coordinator (`parallel-orchestrator`) delegates a child `Agent(orchestrator)` and blocks until it returns. While it blocks, it does not read queued messages (they arrive only at its next tool round), does not notice other items whose CI has gone green, and cannot merge other items.

## Environment

- OS/version: any
- Python version: not applicable
- Command/flags used: `/parallel-run` with three items, in a destination repository
- Data source or fixture: not applicable

## Steps to Reproduce

1. Start a parallel run with three items.
2. Let the coordinator delegate the child orchestrator of one item.
3. While that child runs, send the coordinator an owner directive, and let another item's pull request reach green CI.

## Expected Behavior

- The coordinator launches item children in the background and stays responsive.
- On each child completion or CI-green signal, it merges that item.
- It processes incoming messages between events.

## Actual Behavior

- The coordinator's `next_step` was `await_item_11_done` for over an hour.
- An owner scheduling directive sent mid-run waited in its queue the whole time.
- Item 13's pull request reached green CI and sat unmerged until the main session merged it by hand.

## Logs / Screenshots

- [ ] Attached minimal logs or screenshot
- Snippet: coordinator checkpoint `next_step: await_item_11_done` for more than one hour.

## Impact / Severity

- [ ] Blocker
- [ ] High
- [ ] Medium
- [ ] Low

## Suspected Cause / Notes

The coordinator waits synchronously on each child delegation instead of reacting to completion notifications. Related: the coordinator cannot adopt a child launched by the main session (filed separately).

## Proposed Fix / Validation Ideas

- [ ] Launch children with `run_in_background: true`.
- [ ] Drive the coordinator from completion notifications (an event loop) instead of a synchronous wait per item.
- [ ] Poll CI per item, under a cap.

## Next Step

- [ ] Promote to GitHub issue (bug-report template)
- [ ] Move to active fix folder / branch
