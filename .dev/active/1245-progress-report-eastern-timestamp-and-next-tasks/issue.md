# progress-report-eastern-timestamp-and-next-tasks (Issue #1245)

- Date captured: 2026-11-28
- Author: Dan Moisan
- Status: Promoted -> .dev/active/1245-progress-report-eastern-timestamp-and-next-tasks/ (Issue #1245)

- Issue: #1245
- Issue URL: https://github.com/drmoisan/drm-copilot/issues/1245
- Last Updated: 2026-11-28
- Work Mode: full-feature

## Problem / Why

Owner instruction, 2026-11-28: "the epic-progress-report should always begin each type of report with a timestamp in eastern time. It should also provide the next two tasks for each branch being executed."

The TL;DR starts with the progress sentence and carries no time, and the Full report heading prints `HH:mm UTC`. Neither report names upcoming work per branch.

## Proposed Behavior

- Both report types (TL;DR and Full, epic mode and item mode) print a first line `<yyyy-MM-dd HH:mm> ET (<EST|EDT>)`, converted from the injected clock with the `America/New_York` zone (Windows id `Eastern Standard Time` as fallback). The push-notification text starts with the same timestamp.
- For each running feature (each branch being executed), the report lists its next two steps: the next two unchecked `[P#-T#]` tasks of its plan with their task titles during execution, otherwise the next two typed steps of the step model (for example `review`, `pr`). The TL;DR adds one `**Next:**` line; the Full report adds a column or a per-feature list.

## Acceptance Criteria (early draft)

- [ ] Every report type begins with the Eastern-time timestamp, with the correct EST or EDT label across a DST change.
- [ ] Each running feature shows its next two tasks or steps; a feature with fewer remaining shows what remains.
- [ ] `SKILL.md` documents the new lines; the bundle copies are regenerated.

## Constraints & Risks

- PowerShell only; pure logic in the existing Logic/Render files, the clock injected.
- `Get-EpicProgressReport` files stay under the file-size tiers.

## Test Conditions to Consider

- [ ] DST boundary dates; a clock in UTC near midnight.
- [ ] Plan with zero, one, two, and many unchecked tasks.

## Next Step

- [ ] Promote to GitHub issue (feature request template)
