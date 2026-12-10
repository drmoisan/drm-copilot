# blast-radius-counts-read-only-citations (Issue #1288)

- Date captured: 2026-12-10
- Author: repository owner
- Status: Promoted -> .dev/active/1288-blast-radius-counts-read-only-citations/ (Issue #1288)

> Automation note: Keep the section headings below unchanged; the promotion tooling maps each of them into the GitHub bug issue template.

- Issue: #1288
- Issue URL: https://github.com/drmoisan/drm-copilot/issues/1288
- Last Updated: 2026-12-10
## Summary

The `parallel-plan` blast-radius computation treats any file a plan cites inside a writing task, or in prose, as written. Read-only citations of shared files therefore create conflict edges and force unrelated items into sequential cohorts.

## Environment

- OS/version: any
- Python version: not applicable
- Command/flags used: `/parallel-plan` with three unrelated items, in a destination repository
- Data source or fixture: plans that cite shared configuration files they only read, for example `config/poshqc-coverage.json`, `config/ci-docs-only-paths.json`, and `.claude/lib/docs/Invoke-DocsCommand.ps1`

## Steps to Reproduce

1. Prepare three unrelated items whose plans cite the same shared files without changing them.
2. Run `/parallel-plan`.
3. Inspect the computed blast radii and the cohort assignment.

## Expected Behavior

Only paths a plan creates, modifies, or deletes count toward conflict edges.

## Actual Behavior

- Three unrelated items (a PowerShell bug fix, a CI workflow wiring change, and a records-only commit) were placed in three separate cohorts.
- The run executed one item at a time, against an explicit owner instruction to run all three concurrently.
- The planner reported that it was not permitted to drop the read-only citations from the radii.

## Logs / Screenshots

- [ ] Attached minimal logs or screenshot
- Snippet: three cohorts of one item each for three unrelated items.

## Impact / Severity

- [ ] Blocker
- [ ] High
- [ ] Medium
- [ ] Low

## Suspected Cause / Notes

The plan contract does not distinguish a read citation from a write, so the blast-radius computation cannot tell them apart.

## Proposed Fix / Validation Ideas

- [ ] Mark citations as read or write in the plan contract, for example a write-set section or a per-task `writes:` list.
- [ ] Compute conflict edges from write sets only.
- [ ] Alternatively, let an owner override the cohort assignment, recorded in the run manifest.

## Next Step

- [ ] Promote to GitHub issue (bug-report template)
- [ ] Move to active fix folder / branch
