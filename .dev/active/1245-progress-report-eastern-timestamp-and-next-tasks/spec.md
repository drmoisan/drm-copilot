# progress-report-eastern-timestamp-and-next-tasks — Spec

- **Issue:** #1245
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2026-11-28T23-10
- **Status:** Draft
- **Version:** 0.3
- **Work Mode:** full-feature
- **Research:** `.dev/active/1245-progress-report-eastern-timestamp-and-next-tasks/research/research.2026-11-28T22-45.md` (design)
- **Numeric evidence:** `.dev/active/1245-progress-report-eastern-timestamp-and-next-tasks/research/2026-11-28T23-20-tldr-line-count-research.md` (claim L1, backing AC-04)

## Overview

Owner instruction, 2026-11-28: "the epic-progress-report should always begin each type of report with a timestamp in eastern time. It should also provide the next two tasks for each branch being executed."

The TL;DR starts with the progress sentence and carries no time, and the Full report heading prints `HH:mm UTC`. Neither report names upcoming work per branch. This item adds a US Eastern timestamp as the first line of every report, converts the Full heading and elapsed text to US Eastern time, and lists the next two steps of each running feature in the TL;DR and the Full report. The design is the selected approach of research section 2.1.

## Behavior

- Every report (TL;DR mode and Full mode, epic mode and item mode) prints as line 1 the plain-text timestamp `<yyyy-MM-dd HH:mm> ET (<EST|EDT>)`, converted from the injected now instant. The line carries no `**`.
- TL;DR-mode output is the timestamp line, the five existing TL;DR lines unchanged and in their current order, then one `**Next:**` line. Full-mode output is the same seven lines followed by the Full lines.
- The Full heading is `## <title>: status at <HH:mm> ET (<EST|EDT>), <MMM d>` with the Eastern date. The Full elapsed line reads `since <HH:mm> ET (<EST|EDT>)`, labelled from the start instant, so the start and the now instant can carry different labels across a transition.
- The `**Next:**` line lists the next two steps of each running feature in kickoff order: `**Next:** #<i>: <step>; <step>. #<j>: <step>.` With no running feature the line is `**Next:** no feature is running.`
- The Full report prints a next-steps table directly after the State table when at least one feature is running, and omits it otherwise:

  ```text
  | Feature | Next step | Step after |
  |---|---|---|
  | #<i> | <step> | <step or none> |
  ```

- The push-notification text is the timestamp, one space, and the TL;DR head line, with every `**` removed; the running sentence is dropped when the whole text is 200 characters or longer.
- The next steps and the timestamp are computed per run and never persisted. The state file is unchanged.

## Decisions

Each decision below is recorded under autonomous mode. Where the research left a choice, the recommended option was taken.

- **D1. Full heading and elapsed text convert to ET.** The issue names the `HH:mm UTC` heading as the defect. Both the heading and the elapsed `since` text print US Eastern time with their own EST/EDT label. The `SKILL.md` sentence "Times use invariant culture and UTC." is replaced by a sentence stating that printed times use the invariant culture and US Eastern time. No report line contains the text ` UTC` after this item.
- **D2. Zone resolution order.** `Resolve-EpicProgressEasternZone` asks the injected resolver for `America/New_York`, then for `Eastern Standard Time`, then returns the built-in US Eastern rule from `New-EpicProgressEasternZone` (base offset -05:00; daylight time from the second Sunday of March at 02:00 local to the first Sunday of November at 02:00 local, delta one hour, effective from 2007-01-01). A `TimeZoneNotFoundException` or an `InvalidTimeZoneException` moves to the next id. A resolver that returns `$null` also moves to the next id. Any other exception propagates unchanged. The function never throws for a missing zone.
- **D3. Single zone seam.** The only `FindSystemTimeZoneById` call is the entry wrapper `Get-EpicProgressTimeZone -Id <string>`. The entry calls `Resolve-EpicProgressEasternZone` once per run with a resolver that calls this wrapper.
- **D4. Label source.** The EST/EDT label comes from `IsDaylightSavingTime` with the `DateTimeOffset` overload on the UTC instant, so a time inside the repeated local hour is labelled by its instant. The local value is `[TimeZoneInfo]::ConvertTime` of that instant. Formatting uses the invariant culture.
- **D5. DateTime kind handling.** A new pure function `ConvertTo-EpicProgressUtcInstant -Value <datetime>` in `Get-EpicProgressReport.Logic.ps1` builds the zero-offset `DateTimeOffset` that `Get-EpicProgressSummary` passes to `ConvertTo-EpicProgressEasternTime`. Kind `Utc` is used as is. Kind `Unspecified` is read as UTC through `[datetime]::SpecifyKind`. Kind `Local` throws an `ArgumentException` that names the parameter and the kind, because converting a local value requires the host zone, which the pure layer must not read; every production caller already passes kind `Utc` (the entry calls `ToUniversalTime` on the clock reading, and the baseline start is normalized the same way).
- **D6. Population.** Only features whose `State` is `Running` are listed, in kickoff order; in item mode the item is listed when it is running. `Completed`, `Blocked`, and `Pending` features are not listed.
- **D7. Candidate steps and stable ordering.** Candidates are the feature's steps with `Status` `in_progress` or `remaining`; `done` and `blocked` steps are skipped. Each candidate gets a rank: rank 0 for cycle-0 steps of type `research`, `spec`, `plan`, `preflight`, `execution`, or `review`; rank 1 for remediation-cycle steps, ordered by cycle and then list order; rank 2 for cycle-0 `pr`, `ci`, and `merge`. Ties break on the step's index in the step list. The sort uses an explicit index key and does not rely on `Sort-Object` stability. The first two candidates are printed; a feature with fewer candidates prints what remains.
- **D8. Step label.** An `execution` step prints `<task id> <title>`, with the plan file and the task id taken from the third and fourth `|` segments of the step key and the title looked up by `<plan file>|<task id>`. A task with no title entry, or with an empty title, prints its task id alone. Any other step prints its type. A remediation-cycle step appends ` (cycle <n>)`. The Full table prints `none` in the `Step after` cell when the feature has one candidate.
- **D9. Title rule.** `ConvertTo-EpicProgressTaskTitle` applies, in this order: take the text after `[P#-T#]` to the end of the line, excluding any carriage return; remove backticks; replace every `|` with `/`; collapse each run of whitespace to one space and trim both ends; cut at the first `. `; remove one trailing `.`; when the result is longer than 60 characters, keep the first 57 characters and append `...`. Leading tags such as `[phase-gate]` are kept. `Get-EpicProgressPlanTaskTitle` keeps the first occurrence of a duplicated task id.
- **D10. Push text rule.** `Get-EpicProgressPushText` returns the timestamp, one space, and the head-line text it returns today, with every `**` removed, and drops the running sentence when the whole text, timestamp included, is 200 characters or longer. The `SKILL.md` `## Scheduling Prompts` note that selects "the first TL;DR output line with every `**` removed" is replaced by this rule, because line 1 is now the timestamp alone.
- **D11. No script parameter is added.** The zone and the next steps are internal. The parameter-contract tests `documents every parameter in comment-based help` and `keeps the name, type, default, mandatory status and validation of every existing parameter` pass unchanged.
- **D12. No new file in the skill folder.** The production change touches `Get-EpicProgressReport.ps1`, `Get-EpicProgressReport.Logic.ps1`, and `Get-EpicProgressReport.Render.ps1` only. Gather, Steps, and every other script are unchanged.
- **D13. Composition function in Render.** A pure Render function `Get-EpicProgressReportLine -Summary <object> -Mode <TLDR|Full>` returns the composed lines in the order of research section 2.1 item 4 (timestamp, the five lines of `Get-EpicProgressTldrLine`, the `**Next:**` line, then the Full lines in Full mode). `Invoke-EpicProgressReport` keeps all wiring and returns the result of this function in place of its current three composition statements. Reason: the normative data-driven test then asserts the exact composed output without running the gather path, and the entry script shrinks by the composition lines. The composition order is unchanged from the research.
- **D14. Summary parameters.** `Get-EpicProgressSummary` gains `[AllowNull()] [System.TimeZoneInfo] $EasternZone = $null` (null selects `New-EpicProgressEasternZone`, so existing callers stay valid and deterministic) and `[hashtable] $NextStep = @{}`, and returns `Timestamp` and `StartEastern` (records from `ConvertTo-EpicProgressEasternTime`) and `NextStep`.
- **D15. New tests go into new test files.** `tests/scripts/claude-skills/epic-progress-report/Get-EpicProgressReport.Tests.ps1` has 699 lines, so its changes are limited to the updated assertions and the added mock; the seam test and every new unit test go into the new test files named under `## Implementation Strategy`.
- **D16. Pre-2007 instants are out of scope.** The built-in rule starts on 2007-01-01; the report never prints an earlier instant.
- **D17. SKILL.md decision labels (planner decision, autonomous mode).** The `## Decisions` section of `SKILL.md` already uses `D1:` to `D13:` (issue #1118) and `E1:` to `E15:` (issue #1153), and the contract test `states the step model, default durations and decisions` pins them. Decisions D1 to D16 of this spec are therefore recorded in `SKILL.md` as `F1:` to `F16:` under an `Issue #1245 decisions` lead-in, in the same order; AC-11 is read with that mapping.
- **D18. Next-steps rendering source (planner decision, autonomous mode).** `Get-EpicProgressNextLine` and the Full next-steps table iterate `Summary.Running` in kickoff order and print each feature that has a non-empty entry in `Summary.NextStep`; when no feature qualifies, the Next line is `**Next:** no feature is running.` and the table is omitted. In Full mode the table block is one empty line followed by the header, the separator, and one row per feature, inserted after the last State-table row and before the empty line that precedes the Wave table.
- **D19. Definition of Done platform wording (orchestrator decision, autonomous mode, 2026-11-29).** The Definition of Done item that required behavior to match "on the Windows CI shards and the Linux devcontainer" cannot be proven by CI as worded: in `.github/workflows/_poshqc.yml` the `tests/scripts/claude-skills/epic-progress-report` suites run only in the `poshqc / PowerShell QC` shards on `windows-latest`, and the Linux job `poshqc / PowerShell hook suites (Linux)` runs only the hook-suite folders. The item is amended to name the CI evidence that exists, the green `poshqc / PowerShell QC` and `CI Required Gate` checks on the pull request head. Linux behavior rests on the host-independent test design: no test reads the host zone or culture (AC-14), unit tests use `New-EpicProgressEasternZone` or a stub resolver, and the only system zone lookup is `UTC`, which resolves on both platforms.
- **Orchestrator-relayed corrections (2026-11-28).** (1) The Constraints bullet on evidence named the non-canonical kinds `baselines`, `qa`, and `coverage`; it now names the canonical kinds `baseline`, `qa-gates`, and `other` of the evidence-and-timestamp-conventions skill. (2) AC-16 took per-file coverage from a selection run, which `## Test Cadence (Mandatory)` of the atomic-plan-contract skill does not allow; it now requires the selection to pass at each phase gate and reads per-file coverage from the final QA loop's full gate run, compared with the Phase 0 baseline run.

## Inputs / Outputs

- Inputs: the injected now instant from `Get-EpicProgressUtcNow`; the baseline start instant; the zone from `Get-EpicProgressTimeZone` through `Resolve-EpicProgressEasternZone`; the item records already gathered (`PlanFile`, `PlanText`, `CycleText`); the feature records from `Get-EpicProgressStepReport` (`Issue`, `State`, `Step`).
- Outputs: the report lines described under `## Behavior`; the push text from `Get-EpicProgressPushText`.
- Config keys and defaults: none added.
- Backward compatibility: every existing parameter of `Get-EpicProgressReport.ps1` keeps its name, type, default, mandatory status, and validation. `Get-EpicProgressSummary` callers that pass neither new parameter receive the built-in zone and an empty next-step map.

## API / CLI Surface

New functions in `.claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.Logic.ps1` (pure; no clock, file, process, or host-zone read):

- `New-EpicProgressEasternZone` returns `[System.TimeZoneInfo]`.
- `Resolve-EpicProgressEasternZone -ZoneResolver <scriptblock>` returns `[System.TimeZoneInfo]`.
- `ConvertTo-EpicProgressUtcInstant -Value <datetime>` returns `[DateTimeOffset]`.
- `ConvertTo-EpicProgressEasternTime -UtcInstant <DateTimeOffset> -Zone <TimeZoneInfo>` returns a record with `Local` (`DateTimeOffset`), `Label` (`EST` or `EDT`), `Stamp` (`yyyy-MM-dd HH:mm ET (EST)`), `Clock` (`HH:mm ET (EST)`), and `Day` (`MMM d`).
- `Get-EpicProgressPlanTaskTitle -PlanText <string>` returns a hashtable from task id to shortened title, matching `(?m)^\s*- \[( |x)\] \[(P\d+-T\d+)\][ \t]*([^\r\n]*)`.
- `ConvertTo-EpicProgressTaskTitle -Text <string> [-MaxLength 60]` returns a string.
- `Get-EpicProgressNextStep -Step <object[]> -TitleOf <hashtable> [-Count 2]` returns records with `Type`, `Cycle`, `TaskId`, `Title`, and `Label`.
- `Get-EpicProgressNextStepMap -Item <object[]> -Feature <object[]> [-Count 2]` returns a hashtable from issue to next-step records, for running features only.

New or changed functions in `.claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.Render.ps1`:

- `Get-EpicProgressSummary`: parameters and fields of D14.
- `Get-EpicProgressNextLine -Summary <object>` returns the `**Next:**` line.
- `Get-EpicProgressFullLine`: ET heading, ET elapsed text, next-steps table.
- `Get-EpicProgressPushText`: D10.
- `Get-EpicProgressReportLine -Summary <object> -Mode <TLDR|Full>`: D13.

New function in `.claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.ps1`:

- `Get-EpicProgressTimeZone -Id <string>` returns `[System.TimeZoneInfo]::FindSystemTimeZoneById($Id)` (D3).

## Data & State

- Transformations: UTC instant to Eastern record (D4, D5); plan text to title map (D9); step list to next-step records (D7, D8).
- Invariants: line 1 of every report is the timestamp; the five existing TL;DR lines keep their text and order; at most two next steps per feature; only running features are listed.
- Persistence: none. No state-file field is added or read.
- Migration: none.

## Normative Behavior Tables

One data-driven Pester test, `prints the normative ET line, Next line and Full heading for every row (issue #1245)` in `tests/scripts/claude-skills/epic-progress-report/Get-EpicProgressReport.Normative.Tests.ps1`, runs every row of Tables A, B, and C. For each row it builds the summary with `Get-EpicProgressSummary -EasternZone (New-EpicProgressEasternZone)` and `-NextStep` from `Get-EpicProgressNextStepMap` over the row's fixture, calls `Get-EpicProgressReportLine` with `-Mode TLDR` and with `-Mode Full`, and asserts:

- line 1 of both outputs equals the `Line 1` cell;
- line 7 of both outputs equals the `Next line` cell;
- the TL;DR output has exactly seven lines, and lines 1 to 7 of the Full output equal the TL;DR output;
- the Full heading line equals the `Full heading` cell;
- for Table B, the Full next-steps table rows equal the `Full table rows` cell, and the table is absent when that cell is `absent`;
- for Table C, the Full elapsed line contains the `Elapsed fragment` cell.

Fixture conventions: epic mode uses `Subject = 'Epic'`, `EpicIssue = '42'`, and `EpicName = ''`; item mode uses `Subject = 'Item'`, `EpicIssue = '1118'`, `EpicName = ''`, and `-NoEpicStep`. The start instant is 2026-01-05T09:00:00Z unless a row states otherwise.

### Table A: timestamp rows (keyed by instant)

Fixture: epic mode uses step fixture S0 (no running feature); item mode uses item #1118 with `State = 'Completed'`. Each row runs in both modes and both report types.

| Row | Now instant (UTC) | Case | Line 1 | Next line | Full heading, epic mode | Full heading, item mode |
|---|---|---|---|---|---|---|
| A1 | 2026-03-08T06:59:00Z | 2026 DST start, before | `2026-03-08 01:59 ET (EST)` | `**Next:** no feature is running.` | `## Epic #42: status at 01:59 ET (EST), Mar 8` | `## Item #1118: status at 01:59 ET (EST), Mar 8` |
| A2 | 2026-03-08T07:00:00Z | 2026 DST start, after | `2026-03-08 03:00 ET (EDT)` | `**Next:** no feature is running.` | `## Epic #42: status at 03:00 ET (EDT), Mar 8` | `## Item #1118: status at 03:00 ET (EDT), Mar 8` |
| A3 | 2026-11-01T05:59:00Z | 2026 DST end, before | `2026-11-01 01:59 ET (EDT)` | `**Next:** no feature is running.` | `## Epic #42: status at 01:59 ET (EDT), Nov 1` | `## Item #1118: status at 01:59 ET (EDT), Nov 1` |
| A4 | 2026-11-01T06:00:00Z | 2026 DST end, after | `2026-11-01 01:00 ET (EST)` | `**Next:** no feature is running.` | `## Epic #42: status at 01:00 ET (EST), Nov 1` | `## Item #1118: status at 01:00 ET (EST), Nov 1` |
| A5 | 2026-11-01T05:30:00Z | Repeated hour, first pass (EDT) | `2026-11-01 01:30 ET (EDT)` | `**Next:** no feature is running.` | `## Epic #42: status at 01:30 ET (EDT), Nov 1` | `## Item #1118: status at 01:30 ET (EDT), Nov 1` |
| A6 | 2026-11-01T06:30:00Z | Repeated hour, second pass (EST) | `2026-11-01 01:30 ET (EST)` | `**Next:** no feature is running.` | `## Epic #42: status at 01:30 ET (EST), Nov 1` | `## Item #1118: status at 01:30 ET (EST), Nov 1` |
| A7 | 2027-03-14T06:59:00Z | 2027 DST start, before | `2027-03-14 01:59 ET (EST)` | `**Next:** no feature is running.` | `## Epic #42: status at 01:59 ET (EST), Mar 14` | `## Item #1118: status at 01:59 ET (EST), Mar 14` |
| A8 | 2027-03-14T07:00:00Z | 2027 DST start, after | `2027-03-14 03:00 ET (EDT)` | `**Next:** no feature is running.` | `## Epic #42: status at 03:00 ET (EDT), Mar 14` | `## Item #1118: status at 03:00 ET (EDT), Mar 14` |
| A9 | 2027-11-07T05:59:00Z | 2027 DST end, before | `2027-11-07 01:59 ET (EDT)` | `**Next:** no feature is running.` | `## Epic #42: status at 01:59 ET (EDT), Nov 7` | `## Item #1118: status at 01:59 ET (EDT), Nov 7` |
| A10 | 2027-11-07T06:00:00Z | 2027 DST end, after | `2027-11-07 01:00 ET (EST)` | `**Next:** no feature is running.` | `## Epic #42: status at 01:00 ET (EST), Nov 7` | `## Item #1118: status at 01:00 ET (EST), Nov 7` |
| A11 | 2026-11-29T03:30:00Z | UTC near midnight, date rolls back (EST) | `2026-11-28 22:30 ET (EST)` | `**Next:** no feature is running.` | `## Epic #42: status at 22:30 ET (EST), Nov 28` | `## Item #1118: status at 22:30 ET (EST), Nov 28` |
| A12 | 2026-07-01T02:00:00Z | UTC near midnight, date and month roll back (EDT) | `2026-06-30 22:00 ET (EDT)` | `**Next:** no feature is running.` | `## Epic #42: status at 22:00 ET (EDT), Jun 30` | `## Item #1118: status at 22:00 ET (EDT), Jun 30` |
| A13 | 2027-01-01T04:59:00Z | UTC near midnight, year rolls back | `2026-12-31 23:59 ET (EST)` | `**Next:** no feature is running.` | `## Epic #42: status at 23:59 ET (EST), Dec 31` | `## Item #1118: status at 23:59 ET (EST), Dec 31` |
| A14 | 2026-07-15T16:00:00Z | Mid-summer | `2026-07-15 12:00 ET (EDT)` | `**Next:** no feature is running.` | `## Epic #42: status at 12:00 ET (EDT), Jul 15` | `## Item #1118: status at 12:00 ET (EDT), Jul 15` |
| A15 | 2027-01-15T17:00:00Z | Mid-winter | `2027-01-15 12:00 ET (EST)` | `**Next:** no feature is running.` | `## Epic #42: status at 12:00 ET (EST), Jan 15` | `## Item #1118: status at 12:00 ET (EST), Jan 15` |

The skipped local hour (02:00 to 02:59 on 2026-03-08 and 2027-03-14) never appears in any output; rows A1, A2, A7, and A8 bound it.

### Table B: next-step rows (keyed by step list)

Now instant for every row: 2026-01-05T12:00:00Z. Plan fixtures (test data strings, not repository files):

- Plan file `plan.md`, plan text:

  ```text
  - [x] [P0-T1] Record the baseline.
  - [ ] [P1-T1] Add the `New-EpicProgressEasternZone` rule. Acceptance: tests pass.
  - [ ] [P1-T2] Write the zone resolver.
  - [ ] [P1-T3] Render the `| Feature | Next step |` table.
  - [ ] [P1-T4] [phase-gate] Run the phase gate.
  ```

  Titles: `P0-T1` `Record the baseline`; `P1-T1` `Add the New-EpicProgressEasternZone rule`; `P1-T2` `Write the zone resolver`; `P1-T3` `Render the / Feature / Next step / table`; `P1-T4` `[phase-gate] Run the phase gate`.

- Cycle plan key `remediation-1.md`, cycle plan text `- [ ] [P1-T1] Fix the label.` Title: `P1-T1` `Fix the label`.

The next-step functions read titles only from the plan texts and statuses only from the step list. Step-list notation: `type:status`; `exec <plan file>/<task id>:status` is an `execution` step whose key is `<issue>|exec|<plan file>|<task id>`; a `c1` prefix marks a remediation-cycle-1 step; steps appear in the list order that `Get-EpicProgressItemStep` produces (cycle steps after `merge`).

Step fixtures (feature `State = 'Running'` unless stated):

- S0: #101 `Completed`, #150 `Blocked`, #300 `Pending`; no running feature.
- S1 (0 tasks remain): research, spec, plan, preflight `done`; exec `plan.md`/P0-T1, P1-T1, P1-T2, P1-T3, P1-T4 `done`; review `in_progress`; pr, ci, merge `remaining`.
- S2 (1 task remains): research to preflight `done`; exec P0-T1 to P1-T3 `done`; exec P1-T4 `in_progress`; review, pr, ci, merge `remaining`.
- S3 (2 tasks remain): research to preflight `done`; exec P0-T1, P1-T1, P1-T2 `done`; exec P1-T3 `in_progress`; exec P1-T4 `remaining`; review, pr, ci, merge `remaining`.
- S4 (many tasks remain): research to preflight `done`; exec P0-T1 `done`; exec P1-T1 `in_progress`; exec P1-T2, P1-T3, P1-T4 `remaining`; review, pr, ci, merge `remaining`.
- S5 (no plan in execution, typed steps only): research `done`; spec `in_progress`; plan, preflight, review, pr, ci, merge `remaining`; no execution step.
- S6 (running feature with no plan text): `PlanText` empty; research, spec, plan `done`; preflight `in_progress`; review, pr, ci, merge `remaining`; no execution step.
- S7 (remediation cycle before pr): research to review `done` including every exec step; pr, ci, merge `remaining`; c1 plan, c1 preflight, c1 exec `remediation-1.md`/P1-T1, c1 review `remaining`.
- S8 (light remediation cycle): research to review `done`; pr, ci, merge `remaining`; c1 exec `remediation-1.md`/P1-T1 `in_progress`; c1 review `remaining`.
- S9 (cycle opened after a PR): research to ci `done`; merge `remaining`; c1 exec `remediation-1.md`/P1-T1 `done`; c1 review `done`; c1 ci `remaining`.
- S10 (blocked step skipped): research to preflight `done`; exec P0-T1 `done`; exec P1-T1 `blocked`; exec P1-T2, P1-T3, P1-T4 `remaining`; review, pr, ci, merge `remaining`.
- S11 (one candidate remains): every step `done` except merge `remaining`.
- S12 (several features, kickoff order): #205 with S4 steps; #101 `Completed`; #150 `Blocked`; #300 `Pending`; #120 with S11 steps.

| Row | Mode | Fixture | Line 1 | Next line | Full heading | Full table rows |
|---|---|---|---|---|---|---|
| B1 | epic | S0 | `2026-01-05 07:00 ET (EST)` | `**Next:** no feature is running.` | `## Epic #42: status at 07:00 ET (EST), Jan 5` | absent |
| B2 | epic | #101 S1 | `2026-01-05 07:00 ET (EST)` | `**Next:** #101: review; pr.` | `## Epic #42: status at 07:00 ET (EST), Jan 5` | `\| #101 \| review \| pr \|` |
| B3 | epic | #101 S2 | `2026-01-05 07:00 ET (EST)` | `**Next:** #101: P1-T4 [phase-gate] Run the phase gate; review.` | `## Epic #42: status at 07:00 ET (EST), Jan 5` | `\| #101 \| P1-T4 [phase-gate] Run the phase gate \| review \|` |
| B4 | epic | #101 S3 | `2026-01-05 07:00 ET (EST)` | `**Next:** #101: P1-T3 Render the / Feature / Next step / table; P1-T4 [phase-gate] Run the phase gate.` | `## Epic #42: status at 07:00 ET (EST), Jan 5` | `\| #101 \| P1-T3 Render the / Feature / Next step / table \| P1-T4 [phase-gate] Run the phase gate \|` |
| B5 | epic | #101 S4 | `2026-01-05 07:00 ET (EST)` | `**Next:** #101: P1-T1 Add the New-EpicProgressEasternZone rule; P1-T2 Write the zone resolver.` | `## Epic #42: status at 07:00 ET (EST), Jan 5` | `\| #101 \| P1-T1 Add the New-EpicProgressEasternZone rule \| P1-T2 Write the zone resolver \|` |
| B6 | epic | #101 S5 | `2026-01-05 07:00 ET (EST)` | `**Next:** #101: spec; plan.` | `## Epic #42: status at 07:00 ET (EST), Jan 5` | `\| #101 \| spec \| plan \|` |
| B7 | epic | #101 S6 | `2026-01-05 07:00 ET (EST)` | `**Next:** #101: preflight; review.` | `## Epic #42: status at 07:00 ET (EST), Jan 5` | `\| #101 \| preflight \| review \|` |
| B8 | epic | #101 S7 | `2026-01-05 07:00 ET (EST)` | `**Next:** #101: plan (cycle 1); preflight (cycle 1).` | `## Epic #42: status at 07:00 ET (EST), Jan 5` | `\| #101 \| plan (cycle 1) \| preflight (cycle 1) \|` |
| B9 | epic | #101 S8 | `2026-01-05 07:00 ET (EST)` | `**Next:** #101: P1-T1 Fix the label (cycle 1); review (cycle 1).` | `## Epic #42: status at 07:00 ET (EST), Jan 5` | `\| #101 \| P1-T1 Fix the label (cycle 1) \| review (cycle 1) \|` |
| B10 | epic | #101 S9 | `2026-01-05 07:00 ET (EST)` | `**Next:** #101: ci (cycle 1); merge.` | `## Epic #42: status at 07:00 ET (EST), Jan 5` | `\| #101 \| ci (cycle 1) \| merge \|` |
| B11 | epic | #101 S10 | `2026-01-05 07:00 ET (EST)` | `**Next:** #101: P1-T2 Write the zone resolver; P1-T3 Render the / Feature / Next step / table.` | `## Epic #42: status at 07:00 ET (EST), Jan 5` | `\| #101 \| P1-T2 Write the zone resolver \| P1-T3 Render the / Feature / Next step / table \|` |
| B12 | epic | #101 S11 | `2026-01-05 07:00 ET (EST)` | `**Next:** #101: merge.` | `## Epic #42: status at 07:00 ET (EST), Jan 5` | `\| #101 \| merge \| none \|` |
| B13 | epic | S12 | `2026-01-05 07:00 ET (EST)` | `**Next:** #205: P1-T1 Add the New-EpicProgressEasternZone rule; P1-T2 Write the zone resolver. #120: merge.` | `## Epic #42: status at 07:00 ET (EST), Jan 5` | `\| #205 \| P1-T1 Add the New-EpicProgressEasternZone rule \| P1-T2 Write the zone resolver \|`, then `\| #120 \| merge \| none \|` |
| B14 | item | #1118 S1 | `2026-01-05 07:00 ET (EST)` | `**Next:** #1118: review; pr.` | `## Item #1118: status at 07:00 ET (EST), Jan 5` | `\| #1118 \| review \| pr \|` |
| B15 | item | #1118 S4 | `2026-01-05 07:00 ET (EST)` | `**Next:** #1118: P1-T1 Add the New-EpicProgressEasternZone rule; P1-T2 Write the zone resolver.` | `## Item #1118: status at 07:00 ET (EST), Jan 5` | `\| #1118 \| P1-T1 Add the New-EpicProgressEasternZone rule \| P1-T2 Write the zone resolver \|` |
| B16 | item | #1118 S11 | `2026-01-05 07:00 ET (EST)` | `**Next:** #1118: merge.` | `## Item #1118: status at 07:00 ET (EST), Jan 5` | `\| #1118 \| merge \| none \|` |
| B17 | item | #1118 `Completed` | `2026-01-05 07:00 ET (EST)` | `**Next:** no feature is running.` | `## Item #1118: status at 07:00 ET (EST), Jan 5` | absent |

In the `Full table rows` cells, `\|` is the escaped form of `|` inside this Markdown table; the expected output line uses a plain `|`.

### Table C: elapsed rows (start and now labelled independently)

Fixture: epic mode, step fixture S0.

| Row | Start instant (UTC) | Now instant (UTC) | Line 1 | Next line | Full heading | Elapsed fragment |
|---|---|---|---|---|---|---|
| C1 | 2026-11-01T05:30:00Z | 2026-11-01T06:30:00Z | `2026-11-01 01:30 ET (EST)` | `**Next:** no feature is running.` | `## Epic #42: status at 01:30 ET (EST), Nov 1` | `since 01:30 ET (EDT).` |
| C2 | 2026-03-08T06:30:00Z | 2026-03-08T07:30:00Z | `2026-03-08 03:30 ET (EDT)` | `**Next:** no feature is running.` | `## Epic #42: status at 03:30 ET (EDT), Mar 8` | `since 01:30 ET (EST).` |
| C3 | 2026-01-05T09:00:00Z | 2026-01-05T12:00:00Z | `2026-01-05 07:00 ET (EST)` | `**Next:** no feature is running.` | `## Epic #42: status at 07:00 ET (EST), Jan 5` | `since 04:00 ET (EST).` |

## Adversarial Input Enumeration

Each case is a named unit test in the new test files under `## Implementation Strategy`. Expected outcomes are literal.

| Case | Input | Expected outcome |
|---|---|---|
| X1 | `ConvertTo-EpicProgressUtcInstant -Value ([datetime]::new(2026, 3, 8, 7, 0, 0, [System.DateTimeKind]::Unspecified))`, then `ConvertTo-EpicProgressEasternTime` with `New-EpicProgressEasternZone` | Read as UTC; `Stamp` is `2026-03-08 03:00 ET (EDT)` on every host. |
| X2 | `ConvertTo-EpicProgressUtcInstant -Value ([datetime]::new(2026, 3, 8, 7, 0, 0, [System.DateTimeKind]::Local))` | Throws `ArgumentException`; the message names `Value` and `Local`; no host zone is read. |
| X3 | `ConvertTo-EpicProgressUtcInstant -Value ([datetime]::new(2026, 3, 8, 7, 0, 0, [System.DateTimeKind]::Utc))` | Returns a `DateTimeOffset` with offset `00:00:00` and `UtcDateTime` equal to the input. |
| X4 | Resolver that returns a zone for `America/New_York` | That zone is returned; the resolver was called once, with `America/New_York`. |
| X5 | Resolver that throws `TimeZoneNotFoundException` for `America/New_York` and returns a zone for `Eastern Standard Time` | The second zone is returned; calls were `America/New_York`, then `Eastern Standard Time`. |
| X6 | Resolver that throws `InvalidTimeZoneException` for `America/New_York` and returns a zone for `Eastern Standard Time` | The second zone is returned. |
| X7 | Resolver that throws `TimeZoneNotFoundException` for `America/New_York` and `InvalidTimeZoneException` for `Eastern Standard Time` | The built-in zone is returned (base offset `-05:00:00`); A2 and A6 instants convert to `2026-03-08 03:00 ET (EDT)` and `2026-11-01 01:30 ET (EST)` with it. |
| X8 | Resolver that returns `$null` for both ids | The built-in zone is returned. |
| X9 | Resolver that throws `InvalidOperationException` | The exception propagates; no fallback is returned. |
| X10 | Plan text with CRLF line endings: `- [ ] [P1-T1] Add the zone.` followed by CR LF, then `- [ ] [P1-T2] Write the resolver.` followed by CR LF | Titles `Add the zone` and `Write the resolver`; neither contains a carriage return. |
| X11 | Duplicate task id: `- [ ] [P1-T2] First text.` then `- [ ] [P1-T2] Second text.` | One entry, `P1-T2` `First text`. |
| X12 | Backticks: `Add the` followed by a backtick-quoted `ConvertTo-EpicProgressEasternTime` and ` tests.` | `Add the ConvertTo-EpicProgressEasternTime tests` |
| X13 | Pipe: `Render the` followed by a backtick-quoted `\| Feature \| Next step \|` and ` table.` | `Render the / Feature / Next step / table` |
| X14 | Leading tag: `[phase-gate] Run the phase gate.` | `[phase-gate] Run the phase gate` |
| X15 | Empty title: `- [ ] [P1-T5]` and `- [ ] [P1-T5]` followed by three spaces | Title is empty; the execution step label is `P1-T5`. |
| X16 | Title longer than 60 characters: `Resolve the Eastern zone from the system zone data and fall back to the built-in rule` (85 characters) | `Resolve the Eastern zone from the system zone data and fa...` (60 characters). |
| X17 | Title of exactly 60 characters: `Resolve the Eastern zone from the system zone data and falls` | Unchanged (60 characters). |
| X18 | 61 characters ending in a period: `Resolve the Eastern zone from the system zone data and falls.` | `Resolve the Eastern zone from the system zone data and falls` (the trailing period is removed before the cap). |
| X19 | Sentence cut: `Write the zone function. Acceptance: tests pass.` | `Write the zone function` |
| X20 | Whitespace runs: `Write` followed by three spaces, `the`, a tab, `zone resolver.` | `Write the zone resolver` |
| X21 | Execution step whose key has no title entry: steps exec `plan.md`/P9-T1 and exec `plan.md`/P9-T2 `remaining`, `TitleOf` empty | Labels `P9-T1` and `P9-T2`. |
| X22 | Same task id in the main plan and a cycle plan: `plan.md\|P1-T1` and `remediation-1.md\|P1-T1` | Each step takes the title of its own plan file (`Add the New-EpicProgressEasternZone rule` and `Fix the label`). |
| X23 | Running feature with no plan text (fixture S6) | Typed steps only: `preflight` and `review`. |
| X24 | Push text whose whole text, timestamp included, is 199 characters with the running sentence | The running sentence is kept; the text starts with the timestamp and one space; it contains no `**`. |
| X25 | Push text whose whole text, timestamp included, is 200 characters with the running sentence | The running sentence is dropped; the text starts with the timestamp and one space. |

## Constraints & Risks

- PowerShell only. No new Python file, and no change to any existing Python file.
- Pure logic goes in `.claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.Logic.ps1`; rendering and composition go in `.claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.Render.ps1`; wiring and the single zone seam `Get-EpicProgressTimeZone` go in `.claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.ps1`.
- The clock is injected through the existing `Get-EpicProgressUtcNow` seam. No new function reads the clock.
- Test gates are parallel-only: each task check and each phase gate runs one `Invoke-PoshQCParallelTest` run through the test-execution launcher, `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-skills/epic-progress-report`. No serial, single-process, shuffled, or reversed run.
- The full suite runs only at the Phase 0 baseline and in the final QA loop. Task checks and phase gates run the targeted selection above.
- Evidence is append-only and stamped with clock-read UTC times, written under `.dev/active/1245-progress-report-eastern-timestamp-and-next-tasks/evidence/` in the canonical `baseline`, `qa-gates`, and `other` kinds of the evidence-and-timestamp-conventions skill. Pass and fail counts are read from the JUnit output of a launcher run, not from a PoshQC MCP summary.
- No artifact, test, or fixture encodes an absolute host path or a drive-letter path.
- This item is not a process reduction and writes no process-reduction ledger entry.
- Risk: `SKILL.md` has 498 lines and a pinned bound below 500 lines. Mitigation: remove the fictional TL;DR example block and join the `## Decisions` bullets (research section 4.5); measure the count before handoff.
- Risk: `Get-EpicProgressReport.Render.ps1` reaches about 515 lines (500 guidance tier, no gate). Mitigation: compact comment-based help; it stays below 700.
- Risk: zone data differs between the Windows CI shards and the Linux devcontainer. Mitigation: unit tests use `New-EpicProgressEasternZone` only; entry-level tests mock `Get-EpicProgressTimeZone`; the one seam test resolves `UTC`.

## Implementation Strategy

- Production files changed: `.claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.ps1`, `.claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.Logic.ps1`, `.claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.Render.ps1`.
- Documentation changed: `.claude/skills/epic-progress-report/SKILL.md` (frontmatter description, `## Report Formats`, `## Calculation Rules`, `## Scheduling Prompts` notes, `## Decisions`).
- Bundle copies refreshed by byte copy after the last source edit, using a copy script under the issue-scoped scratch directory (precedent: task P4-T5 of `.dev/active/1162-cross-epic-dependencies/plan.2026-11-09T16-32.md`). No generator produces these files. Copies:
  - `extensions/drm-copilot/resources/claude-customizations/.claude/skills/epic-progress-report/SKILL.md`
  - `extensions/drm-copilot/resources/claude-customizations/.claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.ps1`
  - `extensions/drm-copilot/resources/claude-customizations/.claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.Logic.ps1`
  - `extensions/drm-copilot/resources/claude-customizations/.claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.Render.ps1`
- New test files:
  - `tests/scripts/claude-skills/epic-progress-report/Get-EpicProgressReport.Normative.Tests.ps1` (the data-driven test over Tables A, B, and C)
  - `tests/scripts/claude-skills/epic-progress-report/Get-EpicProgressReport.EasternTime.Tests.ps1` (zone, resolver, conversion, kind, and seam tests; cases X1 to X9; the seam test `Get-EpicProgressTimeZone -Id 'UTC'` returns a zone with base offset zero)
  - `tests/scripts/claude-skills/epic-progress-report/Get-EpicProgressReport.NextStep.Tests.ps1` (title, next-step, next line, table, and push-text tests; cases X10 to X25)
- Existing test files updated per research section 6.1:
  - `tests/scripts/claude-skills/epic-progress-report/Get-EpicProgressReport.Render.Tests.ps1`
  - `tests/scripts/claude-skills/epic-progress-report/Get-EpicProgressReport.Render.CriticalPath.Tests.ps1`
  - `tests/scripts/claude-skills/epic-progress-report/Get-EpicProgressReport.Tests.ps1` (adds `Mock Get-EpicProgressTimeZone { param([string] $Id) $null = $Id; return (New-EpicProgressEasternZone) }` to the `BeforeEach` of Describe `Invoke-EpicProgressReport`; `$script:expectedTldr` gains `2026-01-05 07:00 ET (EST)` first and `**Next:** #12345: P1-T1 a; P1-T2 b.` last; `$script:expectedFull` gains the ET heading, the ET elapsed text, and the row `| #12345 | P1-T1 a | P1-T2 b |`; the issue #1162 first-line comparison moves to index 1)
  - `tests/scripts/claude-skills/epic-progress-report/Get-EpicProgressReport.ItemMode.Tests.ps1` (adds the same mock; expected Next line `**Next:** #1118: review; pr.`)
  - `tests/scripts/claude-skills/epic-progress-report/Get-EpicProgressReport.CriticalPath.Tests.ps1` (adds the same mock to Describe `Invoke-EpicProgressReport critical-path wiring (issue #1153)`)
  - `tests/scripts/claude-skills/epic-progress-report/EpicProgressReport.SkillContract.Tests.ps1` (updated description fragment, new format fragments for the stamp, `**Next:**`, the ET heading, and the next-steps table, and the new push-text wording)
- Dependency changes: none.
- Logging: none added.
- Rollout: the pushed-down skill reaches destination repositories after an extension rebuild and reinstall.

## Acceptance Criteria

- [x] AC-01: For every row of Table A, both report types (TL;DR and Full) in both modes (epic and item) begin with the row's `Line 1` value, and the data-driven test `prints the normative ET line, Next line and Full heading for every row (issue #1245)` passes for rows A1 to A15.
- [x] AC-02: The EST/EDT label is correct on both sides of the 2026 and 2027 DST start and end instants, at both offsets of the repeated local hour, and across UTC-near-midnight date, month, and year roll-backs, as stated by rows A1 to A13; rows A14 and A15 print `EDT` and `EST`.
- [x] AC-03: The Full heading equals the `Full heading` value of every row of Tables A, B, and C, the Full elapsed line contains the `Elapsed fragment` of rows C1 to C3 (start and now labelled independently), and no line of any report output contains ` UTC`.
- [x] AC-04: TL;DR-mode output has exactly seven lines (the timestamp, the five existing TL;DR lines with unchanged text and order, and the `**Next:**` line), and Full-mode output begins with the same seven lines, for every row of Tables A, B, and C (count derived in claim L1 of the numeric evidence record).
- [x] AC-05: Each running feature shows its next two steps under the ordering of D7 and the labels of D8, and a feature with fewer candidates shows what remains: rows B2 to B16 match their `Next line` and `Full table rows` values, covering zero (B2, B14), one (B3), two (B4), and many (B5, B15) remaining tasks, typed steps with no plan in execution (B6), a running feature with no plan text (B7), remediation cycles before `pr` (B8, B9, B10), a skipped `blocked` step (B11), and a single remaining step (B12, B16).
- [x] AC-06: Only `Running` features are listed, in kickoff order (row B13 lists #205 before #120 and omits #101, #150, and #300); with no running feature the Next line is `**Next:** no feature is running.` and the Full next-steps table is absent (rows B1 and B17).
- [x] AC-07: The zone is resolved in the order `America/New_York`, `Eastern Standard Time`, built-in US Eastern rule, with the exception handling of D2, as verified by cases X4 to X9; the only `FindSystemTimeZoneById` call is in `Get-EpicProgressTimeZone`, which the test `Get-EpicProgressTimeZone -Id 'UTC'` covers.
- [x] AC-08: `DateTime` kind handling follows D5, as verified by cases X1 to X3.
- [x] AC-09: Task titles follow D9, as verified by cases X10 to X22, and a running feature with no plan text prints typed steps only (case X23).
- [x] AC-10: The push-notification text starts with the same timestamp as line 1 followed by one space, contains no `**`, keeps the running sentence at 199 characters, and drops it at 200 characters (cases X24 and X25).
- [x] AC-11: `.claude/skills/epic-progress-report/SKILL.md` documents the timestamp line, the `**Next:**` line, the ET heading and elapsed text, the next-steps table, the next-step ordering and title rules, and the push-text rule in `## Scheduling Prompts`, and records decisions D1 to D16 for issue #1245 (as `F1:` to `F16:`, decision D17); the contract tests `stays under 500 lines`, `states the report format fragments`, `describes a five-line TL;DR every 20 minutes (issue #1153, AC-45)` (updated fragment), and `states the push-notification text rule, local cron time and jitter` (updated wording) pass.
- [x] AC-12: The bundle copies `extensions/drm-copilot/resources/claude-customizations/.claude/skills/epic-progress-report/SKILL.md`, `extensions/drm-copilot/resources/claude-customizations/.claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.ps1`, `extensions/drm-copilot/resources/claude-customizations/.claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.Logic.ps1`, and `extensions/drm-copilot/resources/claude-customizations/.claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.Render.ps1` are byte-identical to their sources and were made by the documented byte-copy mechanism, not by a generator; the contract tests `mirrors every skill-folder file byte-identically in the bundle` and `lists every skill-folder file exactly once in core.json` pass.
- [x] AC-13: No file is added to the skill folder and no script parameter is added: the tests `documents every parameter in comment-based help`, `keeps the name, type, default, mandatory status and validation of every existing parameter`, and the production-path check of Describe `Get-EpicProgressReport.ps1 repository constraints` pass with their current expected values.
- [x] AC-14: No test reads the wall clock or the host's local time zone, and no test creates a temporary file: every entry-level `BeforeEach` that runs `Invoke-EpicProgressReport` mocks `Get-EpicProgressUtcNow` and `Get-EpicProgressTimeZone`; unit tests pass `New-EpicProgressEasternZone` or a stub resolver; every instant is a literal of kind `Utc` or an explicit kind under test; the only system zone lookup in tests is `UTC` in the seam test.
- [x] AC-15: Every changed or added PowerShell file has at most 800 logical lines; each of `.claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.ps1`, `.claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.Logic.ps1`, and `.claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.Render.ps1` has fewer than 700 logical lines; a changed test file at or above 700 lines is reported as an advisory Warning in the QA evidence.
- [x] AC-16: The test selection `tests/scripts/claude-skills/epic-progress-report` passes in the unit stage of each phase gate (one `Invoke-PoshQCParallelTest` run through the test-execution launcher), and per-file line coverage of at least 85% for each of `Get-EpicProgressReport.ps1`, `Get-EpicProgressReport.Logic.ps1`, and `Get-EpicProgressReport.Render.ps1` in `.claude/skills/epic-progress-report/scripts/` is read from the final QA loop's full `Invoke-PoshQCParallelTest` gate run (launcher `pester` suite), compared with the Phase 0 baseline run of the same gate.

## Definition of Done

- [x] Acceptance criteria documented and mapped to tests
- [x] Behavior matches acceptance criteria on the Windows CI shards (`poshqc / PowerShell QC` and `CI Required Gate` green on the pull request head); Linux behavior rests on the host-independent test design of D19
- [x] Tests updated and added (unit and data-driven)
- [x] Edge cases and error handling covered by tests (Adversarial Input Enumeration)
- [x] `SKILL.md` and the bundle copies updated
- [x] Toolchain pass completed (format, lint, test) for PowerShell

## Seeded Test Conditions (from potential)

- [x] DST boundary dates; a clock in UTC near midnight. (Table A rows A1 to A13.)
- [x] Plan with zero, one, two, and many unchecked tasks. (Table B rows B2 to B5, B14, B15.)
