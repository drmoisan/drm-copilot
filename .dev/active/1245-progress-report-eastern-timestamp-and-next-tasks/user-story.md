# `progress-report-eastern-timestamp-and-next-tasks` — User Story

- Issue: #1245
- Owner: drmoisan
- Status: Draft
- Last Updated: 2026-11-28T23-10
- Spec: `.dev/active/1245-progress-report-eastern-timestamp-and-next-tasks/spec.md`

## Story Statement

- As the coordinating operator who reads the hourly and 20-minute epic progress reports and their push notifications, I want every report and notification to begin with the current US Eastern time labelled EST or EDT, and each running feature to show its next two steps, so that I can tell at a glance when the report was produced in my local time and what each branch will do next without opening plans or checkpoints.

## Problem / Why

Owner instruction, 2026-11-28: "the epic-progress-report should always begin each type of report with a timestamp in eastern time. It should also provide the next two tasks for each branch being executed."

The TL;DR starts with the progress sentence and carries no time, and the Full report heading prints `HH:mm UTC`. Neither report names upcoming work per branch.

## Personas & Scenarios

- Persona: coordinating operator.
  - Runs epics and parallel batches from a coordinator session and is often away from the terminal.
  - Reads the 20-minute TL;DR, the hourly Full report, and the hourly push notification on a phone.
  - Works in US Eastern time; UTC times require a mental conversion that changes at each DST transition.
  - Needs to judge from the report alone whether a branch is progressing and what it will do next.
- Scenario: hourly check during execution.
  - Trigger: the hourly push notification arrives.
  - The operator reads the notification, which begins with `2026-01-05 07:00 ET (EST)`, and confirms the report is current.
  - The operator opens the TL;DR and reads the `**Next:**` line, for example `**Next:** #205: P1-T1 Add the New-EpicProgressEasternZone rule; P1-T2 Write the zone resolver. #120: merge.`
  - The operator sees that #205 is mid-execution and #120 is waiting only on merge, and decides whether to intervene.
  - Expected outcome: the operator knows the report time and the next steps of each running branch without reading any plan file.
- Scenario: report across a DST change.
  - Trigger: the report runs during the night of 2026-11-01, when the local hour 01:00 to 01:59 occurs twice.
  - The operator reads `2026-11-01 01:30 ET (EDT)` on one report and `2026-11-01 01:30 ET (EST)` on the next.
  - Expected outcome: the label distinguishes the two reports, and the Full heading and elapsed text use the same Eastern time.

## Acceptance Criteria

- [x] Every report the operator reads (TL;DR and Full, epic mode and item mode) begins with a line `<yyyy-MM-dd HH:mm> ET (<EST|EDT>)` that matches Table A of the spec, with the correct EST or EDT label on both sides of the 2026 and 2027 DST changes and at both offsets of the repeated hour.
- [x] The Full report heading and elapsed text show US Eastern time with their own labels (spec Tables A and C), and no report line shows a UTC time.
- [x] The TL;DR shows a `**Next:**` line listing, for each running feature in kickoff order, its next two tasks with titles during execution or its next two typed steps otherwise, and shows what remains when fewer than two steps remain (spec Table B).
- [x] When no feature is running, the TL;DR prints `**Next:** no feature is running.` and the Full report prints no next-steps table.
- [x] The Full report shows a `| Feature | Next step | Step after |` table directly after the State table, with `none` in the `Step after` cell when only one step remains.
- [x] The push-notification text begins with the same timestamp as the report's first line, contains no `**`, and stays under 200 characters by dropping the running sentence when needed.
- [x] Task titles in the report are short and readable: backticks removed, `|` replaced with `/`, cut at the first sentence, and at most 60 characters (spec D9 and cases X10 to X22).
- [ ] `.claude/skills/epic-progress-report/SKILL.md` documents the timestamp line, the `**Next:**` line, the ET heading, the next-steps table, and the push-text rule, and stays under its pinned 500-line bound.
- [ ] The bundle copies of the changed skill files under `extensions/drm-copilot/resources/claude-customizations/.claude/skills/epic-progress-report/` are byte-identical to their sources and were made by the documented byte-copy mechanism.
- [ ] The tests that prove these criteria never read the wall clock or the host's local time zone and create no temporary files, and every changed file stays within the file-size tiers stated in spec AC-15.

## Non-Goals

- No change to the state file, the gather path, the step model, or any script other than the entry, Logic, and Render scripts.
- No new script parameter and no configurable time zone.
- No change to the hourly and 20-minute schedule or to which session sends the push notification.
- No support for instants before 2007-01-01 in the built-in US Eastern rule.
