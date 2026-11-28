# Research: Eastern-time timestamp and next two steps in the epic progress report (Issue #1245)

- Issue: #1245
- Branch: feature/progress-report-eastern-timestamp-and-next-tasks-1245
- Requirements source: `.dev/active/1245-progress-report-eastern-timestamp-and-next-tasks/issue.md` and `spec.md` in the same folder (Status: Draft)
- Owner instruction (2026-11-28): "the epic-progress-report should always begin each type of report with a timestamp in eastern time. It should also provide the next two tasks for each branch being executed."
- Method: every finding below was read from the repository with Read, Grep, and Glob, or from the two cited web sources. Line counts come from a Grep `^` count per file, which equals the logical line count (the Read tool's last numbered line matched each count).

## 1. Current State

### 1.1 Files and size headroom

All files live in `.claude/skills/epic-progress-report/`. Tiers: 500 guidance (no gate), 700 advisory (non-blocking Warning), above 800 hard block.

| File | Logical lines | To 500 | To 700 | To 800 |
|---|---|---|---|---|
| `SKILL.md` | 498 | 2 | 202 | 302 |
| `scripts/Get-EpicProgressReport.ps1` (entry) | 534 | over by 34 | 166 | 266 |
| `scripts/Get-EpicProgressReport.Logic.ps1` | 264 | 236 | 436 | 536 |
| `scripts/Get-EpicProgressReport.Render.ps1` | 453 | 47 | 247 | 347 |
| `scripts/Get-EpicProgressReport.Gather.ps1` | 472 | 28 | 228 | 328 |
| `scripts/Get-EpicProgressReport.Steps.ps1` | 344 | 156 | 356 | 456 |
| `scripts/Get-EpicProgressReport.Stages.ps1` | 173 | 327 | 527 | 627 |
| `scripts/Get-EpicProgressReport.State.ps1` | 470 | 30 | 230 | 330 |
| `scripts/Get-EpicProgressReport.Metrics.ps1` | 174 | 326 | 526 | 626 |
| `scripts/Get-EpicProgressReport.Durations.ps1` | 386 | 114 | 314 | 414 |
| `scripts/Get-EpicProgressReport.Velocity.ps1` | 358 | 142 | 342 | 442 |
| `scripts/Get-EpicProgressReport.Schedule.ps1` | 505 | over by 5 | 195 | 295 |
| `scripts/Get-EpicProgressReport.CriticalPath.ps1` | 332 | 168 | 368 | 468 |
| `scripts/Get-EpicProgressReport.CrossEpic.ps1` | 182 | 318 | 518 | 618 |

Markdown is exempt from the file-size policy, but `SKILL.md` has its own pinned bound: test `stays under 500 lines` in `tests/scripts/claude-skills/epic-progress-report/EpicProgressReport.SkillContract.Tests.ps1` asserts `@(Get-Content -LiteralPath $script:skillPath).Count | Should -BeLessThan 500`. At 498 lines, `SKILL.md` can grow by one line net. Every addition must be offset by condensing (see section 4.4).

### 1.2 How the two report types are produced

- Entry script `Get-EpicProgressReport.ps1`, function `Invoke-EpicProgressReport`, does all wiring. After gathering, it calls `Get-EpicProgressSummary` (Render) once, then composes the output itself:
  - `$lines.AddRange([string[]] @(Get-EpicProgressTldrLine -Summary $summary))`
  - `if ($Mode -ne 'TLDR') { $lines.AddRange([string[]] @(Get-EpicProgressFullLine -Summary $summary)) }`
  Both modes therefore print the TL;DR block first, in epic mode and in item mode (parameter set `Item`, `$itemMode`). Item mode differs only in data (`Subject = 'Item'`, `EpicName = ''`, `-NoEpicStep`) and in wording branches inside Render.
- `Get-EpicProgressTldrLine` (Render) returns a five-element array: the TL;DR head (from `Get-EpicProgressTldrHead`), `**Elapsed:**`, `**Now:**`, `**Velocity:**`, and `**Estimated time remaining:**`.
- `Get-EpicProgressFullLine` (Render) returns the lines after the TL;DR block. Its second line is the heading `"## $($title): status at $($Summary.NowUtc.ToString('HH:mm', $culture)) UTC, $($Summary.NowUtc.ToString('MMM d', $culture))"`, and its fourth line is `**Elapsed:** ... since $($Summary.StartUtc.ToString('HH:mm', $culture)) UTC. **Progress:** ...`. These are the only two `UTC` prints in the scripts.
- Push-notification text: `Get-EpicProgressPushText` (Render) returns the TL;DR head, done sentence, and running sentence joined with `**` removed, dropping the running sentence at 200 characters or more. No production code calls it; only `Get-EpicProgressReport.Render.CriticalPath.Tests.ps1` does. The notification that is actually sent is composed by the coordinator session from the hourly cron prompt in `SKILL.md` `## Scheduling Prompts` ("send a PushNotification with the TL;DR line (under 200 characters)"), following the note "the first TL;DR output line with every `**` removed". Once a timestamp line becomes the first output line, that note would select the timestamp alone, so the note and `Get-EpicProgressPushText` must both change.

### 1.3 Clock seam

- Entry function `Get-EpicProgressUtcNow` returns `[datetime]::UtcNow`; `Invoke-EpicProgressReport` reads it once (`$nowUtc = (Get-EpicProgressUtcNow).ToUniversalTime()`) and passes `-NowUtc $nowUtc` and `-StartUtc $baseline.StartUtc` to `Get-EpicProgressSummary`. Every entry-level test mocks it (`Mock Get-EpicProgressUtcNow { return $script:fixedNow }` and similar) in `Get-EpicProgressReport.Tests.ps1`, `Get-EpicProgressReport.ItemMode.Tests.ps1`, and `Get-EpicProgressReport.CriticalPath.Tests.ps1`.
- Render, Logic, and every dot-sourced file other than Gather read no clock, file, or process (stated in each file's `.DESCRIPTION`). No PowerShell file in the repository uses `TimeZoneInfo` today (Grep over `.ps1` and `.psm1`: no match); the only `America/New_York` handling is TypeScript (`extensions/drm-copilot/src/lib/new-active-feature-folder/models.ts`, `extensions/drm-copilot/src/lib/validate/plan-gate-document.ts`).

### 1.4 Plan path, step position, and task data

- Epic mode: `ConvertFrom-EpicProgressKickoffRow` (Logic) gives each feature's `PlanPath` from the kickoff table. Item mode: `Find-EpicProgressItemWorktree` (Gather) returns the checkpoint, and the entry passes its `plan-path`.
- `Get-EpicProgressItemInput` (Gather) already reads the plan text (`Read-EpicProgressText`: live worktree first, then `git show` on the integration branch) and each remediation-cycle text keyed by `remediation_loop.cycles[].plan_path`. The item record carries `PlanText`, `PlanFile` (basename), and `CycleText`. No further read is needed.
- `Get-EpicProgressPlanTask` (Steps) matches `(?m)^\s*- \[( |x)\] \[(P\d+-T\d+)\]` and returns `Id` and `Done` only; no function extracts the text after the id. `Get-EpicProgressTaskCount` and `Get-EpicProgressCurrentPhase` (Logic) use the same checkbox shape.
- `Get-EpicProgressItemStep` (Steps) builds the ordered step list: `research`, `spec`, `plan`, `preflight`, one `execution` step per task (key `"$issue|exec|$planFile|$taskId"`), `review`, `pr`, `ci`, `merge`, then the remediation-cycle steps from `Get-EpicProgressCycleStep` (per cycle: `plan` and `preflight` unless `light`, one `execution` per cycle task keyed `"$Issue|exec|$planFile|$taskId"`, `review`, and `ci` when the cycle opened after a PR). Each record has `Type`, `Cycle`, `Ordinal`, `Status` (`done`, `in_progress`, `remaining`, `blocked`), `Key`, and `StartedUnixSeconds`. The in-progress step is the open `stage_timing` entry, else the step named by `next_step`.
- `Get-EpicProgressStepReport` (Gather) stores the ordered list on each feature record as `Step`, along with `State` (`Completed`, `Running`, `Blocked`, `Pending`). The entry keeps the item records in `$items`, so the plan texts and the steps are both available in `Invoke-EpicProgressReport` after `Get-EpicProgressStepReport` returns.
- Real plan task lines are long (for example `- [x] [P1-T2] Create \`tests/fixtures/...\` containing ... Acceptance: ...` in `.dev/active/0527-poshqc-coverage-denominator-not-reproducible/plan.2026-09-29T15-32.md`), carry inline code, and can carry a leading tag such as `[phase-gate]`. A title therefore needs a shortening rule.

## 2. Candidate Approaches and Recommendation

### 2.1 Selected approach

1. Pure Eastern-time functions in `Get-EpicProgressReport.Logic.ps1`, a one-line zone seam in the entry script, and a built-in US Eastern rule as the last resort (section 3).
2. Pure next-step functions in `Get-EpicProgressReport.Logic.ps1`, called from the entry with the item records and the feature records, producing a map from issue to its next two step records.
3. Rendering in `Get-EpicProgressReport.Render.ps1`: summary fields, a `**Next:**` line function, the Eastern heading and elapsed text, a Full-mode next-steps table, and the push text with the timestamp prefix.
4. Composition stays in `Invoke-EpicProgressReport`: timestamp line, the unchanged five lines of `Get-EpicProgressTldrLine`, the `**Next:**` line, then the Full lines.

Production PowerShell files changed: the entry, Logic, and Render (three). Gather, Steps, and every other script are unchanged. No new file is added to the skill folder (section 7).

### 2.2 Rejected alternatives

- Return seven lines from `Get-EpicProgressTldrLine`: rejected; it shifts every indexed assertion in `Get-EpicProgressReport.Render.Tests.ps1` and `Get-EpicProgressReport.Render.CriticalPath.Tests.ps1` and couples the timestamp to the TL;DR body.
- Resolve the system zone only and throw when it is missing: rejected; a scheduled report would print nothing on a host without zone data.
- Use only a hand-built zone: rejected; the issue names `America/New_York` with the Windows id as fallback.
- Compute the next steps inside `Get-EpicProgressStepReport` (Gather): rejected; it adds a fourth production file, and Gather has 28 lines to the 500 tier.
- Append the next steps to the Full `| Running |` row: rejected; `reads a live plan from the feature worktree`, `leaves the PR state empty when gh is not installed`, and `leaves the PR state empty when gh output is unparseable` (`Get-EpicProgressReport.Tests.ps1`) assert that row exactly, and long titles would make the cell unreadable.

## 3. Eastern-Time Conversion

### 3.1 Platform behavior (verified)

- Microsoft Learn, `TimeZoneInfo.FindSystemTimeZoneById(String)`, Remarks: "Starting with .NET 6, Windows systems also support IANA time zone identifiers ... IANA IDs are supported on Windows only if NLS isn't enabled and globalization invariant mode isn't enabled. On Linux and macOS, it uses time zone information available in the ICU Library." The same page names `TimeZoneNotFoundException` and `InvalidTimeZoneException` as the failure exceptions and states that `CreateCustomTimeZone` builds a zone that the system lacks.
- Consequence: `America/New_York` resolves on Windows with ICU and on Linux; `Eastern Standard Time` resolves on Windows through the registry in every mode. Trying `America/New_York` first and `Eastern Standard Time` second covers Windows in invariant or NLS mode. PowerShell 7.6.9 (the pinned toolchain in the `execution-environment` skill) runs on a .NET version later than 6.
- The EST/EDT label comes from `$zone.IsDaylightSavingTime($utcInstant)` with the `DateTimeOffset` overload, which identifies an instant and is therefore unambiguous inside the repeated local hour. The local value is `[TimeZoneInfo]::ConvertTime($utcInstant, $zone)` (returns a `DateTimeOffset` with offset -05:00 or -04:00).
- Kind hazard: `[DateTimeOffset]::new([datetime])` applies the host's local offset to a `DateTime` of kind `Unspecified`. The functions must build the instant as `[DateTimeOffset]::new([datetime]::SpecifyKind($value, [DateTimeKind]::Utc), [TimeSpan]::Zero)` so the result does not depend on the host zone.

### 3.2 US transition instants (verified against timeanddate.com, New York DST changes 2026 and 2027)

| Year | DST starts (local 02:00 EST becomes 03:00 EDT) | DST ends (local 02:00 EDT becomes 01:00 EST) |
|---|---|---|
| 2026 | Sunday 2026-03-08, 07:00:00Z | Sunday 2026-11-01, 06:00:00Z |
| 2027 | Sunday 2027-03-14, 07:00:00Z | Sunday 2027-11-07, 06:00:00Z |

- Skipped local hour: 02:00 to 02:59 never appears; 2026-03-08T06:59Z prints `2026-03-08 01:59 ET (EST)` and 07:00Z prints `2026-03-08 03:00 ET (EDT)`.
- Repeated local hour: 01:00 to 01:59 appears twice; 2026-11-01T05:30Z prints `2026-11-01 01:30 ET (EDT)` and 06:30Z prints `2026-11-01 01:30 ET (EST)`; 05:59Z is `01:59 ET (EDT)` and 06:00Z is `01:00 ET (EST)`.
- Date roll-back near UTC midnight: 2026-11-29T03:30Z prints `2026-11-28 22:30 ET (EST)`; 2026-07-01T02:00Z prints `2026-06-30 22:00 ET (EDT)`.
- The rule (second Sunday of March and first Sunday of November at 02:00 local) has applied since 2007.

### 3.3 Proposed functions (Logic, pure)

```powershell
function New-EpicProgressEasternZone {
    # Returns a custom TimeZoneInfo with base offset -05:00 and one adjustment rule from 2007-01-01:
    # CreateFloatingDateRule(02:00, month 3, week 2, Sunday) to CreateFloatingDateRule(02:00, month 11, week 1, Sunday), delta 1 h.
    [OutputType([System.TimeZoneInfo])] param()
}

function Resolve-EpicProgressEasternZone {
    # Calls $ZoneResolver with 'America/New_York', then 'Eastern Standard Time'; a TimeZoneNotFoundException or
    # InvalidTimeZoneException moves to the next id; after both fail, returns New-EpicProgressEasternZone. Never throws for a missing zone.
    [OutputType([System.TimeZoneInfo])]
    param([Parameter(Mandatory = $true)] [scriptblock] $ZoneResolver)
}

function ConvertTo-EpicProgressEasternTime {
    # Returns Local (DateTimeOffset), Label ('EST' or 'EDT'), Stamp ('yyyy-MM-dd HH:mm ET (EST)'), and Clock ('HH:mm ET (EST)'),
    # formatted with the invariant culture.
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory = $true)] [DateTimeOffset] $UtcInstant,
        [Parameter(Mandatory = $true)] [System.TimeZoneInfo] $Zone
    )
}
```

- Entry seam (wrapper pattern of `.claude/rules/powershell.md`, option 3): `Get-EpicProgressTimeZone -Id <string>` returns `[System.TimeZoneInfo]::FindSystemTimeZoneById($Id)`. The entry calls `Resolve-EpicProgressEasternZone -ZoneResolver { param([string] $Id) Get-EpicProgressTimeZone -Id $Id }` once per run. No script parameter is added (`documents every parameter in comment-based help` pins 17 parameters, and `keeps the name, type, default, mandatory status and validation of every existing parameter` pins 15).
- Tests never call the system zone through the report: unit tests pass `New-EpicProgressEasternZone` directly, and entry-level tests mock `Get-EpicProgressTimeZone`. No test reads the wall clock; every instant is a literal.
- The fallback is also the deterministic zone that tests use, so the label tests do not depend on host zone data.

## 4. Behavior Semantics

### 4.1 Timestamp line

- Output line 1 in both modes and both report types is `<yyyy-MM-dd HH:mm> ET (<EST|EDT>)` (plain text, no `**`), from the injected now instant.
- The Full heading becomes `## <title>: status at <HH:mm> ET (<EST|EDT>), <MMM d>` with the Eastern date, and the Full elapsed line becomes `since <HH:mm> ET (<EST|EDT>)` with the label of the start instant (start and now can carry different labels across a transition). This follows the issue's problem statement, which names the `HH:mm UTC` heading as the defect. Decision for the plan: convert both; the `SKILL.md` sentence "Times use invariant culture and UTC." changes accordingly.
- Push text: the timestamp, one space, and the TL;DR head line, with every `**` removed; the running sentence is dropped when the whole text is 200 characters or longer. The timestamp adds 26 characters; the shortened text (timestamp, head, done sentence) stays under 200 for the existing eight-feature, five-digit fixture (about 135 characters).

### 4.2 Next steps

- Population: features with `State` `Running` only, in kickoff order (item mode: the item). `Completed`, `Blocked`, and `Pending` features are not being executed and are not listed.
- Candidates: the feature's steps with `Status` `in_progress` or `remaining`. `done` and `blocked` steps are skipped.
- Order (stable): rank 0 for cycle-0 steps of types `research`, `spec`, `plan`, `preflight`, `execution`, `review`; rank 1 for remediation-cycle steps (by cycle, then list order); rank 2 for cycle-0 `pr`, `ci`, `merge`; ties by the step's index in the list. Reason: `Get-EpicProgressItemStep` appends cycle steps after `merge`, but a cycle runs before any remaining `pr`, `ci`, and `merge`. Sort on an explicit index key rather than relying on `Sort-Object` stability.
- Take the first two. Fewer than two candidates prints what remains (acceptance criterion 2). Because `merge` stays remaining until the feature is merged (and then `Completed`), a `Running` feature always has at least one candidate.
- Label: an `execution` step prints `<task id> <title>` (task id and plan file parsed from the key's third and fourth `|` segments); any other step prints its type; a cycle step appends ` (cycle <n>)`. A task without a title prints its id.
- Unified rule: during execution the next two unchecked tasks print with titles; with one task left the list is that task and `review`; before or after execution the typed steps print. This meets both branches of the spec sentence with one ordering.
- Title rule (`ConvertTo-EpicProgressTaskTitle`, pure): take the text after `[P#-T#]` up to the line end (CR excluded), remove backticks, replace `|` with `/` (table safety), collapse whitespace, cut at the first `. `, trim one trailing `.`, and cap at 60 characters (57 characters plus `...`). Leading tags such as `[phase-gate]` are kept.
- TL;DR line (after the five existing lines): `**Next:** #<i>: <step>; <step>. #<j>: <step>.`; with no running feature: `**Next:** no feature is running.`
- Full report: directly after the State table, when at least one running feature has a candidate:

  ```text
  | Feature | Next step | Step after |
  |---|---|---|
  | #<i> | <step> | <step or none> |
  ```

### 4.3 Proposed signatures (Logic, pure)

- `Get-EpicProgressPlanTaskTitle -PlanText <string>`: returns a hashtable from task id to shortened title; the first occurrence of an id wins; regex `(?m)^\s*- \[( |x)\] \[(P\d+-T\d+)\][ \t]*([^\r\n]*)`.
- `ConvertTo-EpicProgressTaskTitle -Text <string> [-MaxLength 60]`.
- `Get-EpicProgressNextStep -Step <object[]> -TitleOf <hashtable> [-Count 2]`: `TitleOf` is keyed `<plan file>|<task id>`; returns records `Type`, `Cycle`, `TaskId`, `Title`, `Label`.
- `Get-EpicProgressNextStepMap -Item <object[]> -Feature <object[]> [-Count 2]`: builds `TitleOf` from each item's `PlanFile`/`PlanText` and `CycleText` (basename of each key), and returns a hashtable from issue to next-step records for running features.

### 4.4 Render and entry changes

- `Get-EpicProgressSummary` gains `[AllowNull()] [System.TimeZoneInfo] $EasternZone = $null` (null uses `New-EpicProgressEasternZone`, so existing callers stay valid and deterministic) and `[hashtable] $NextStep = @{}`, and returns `Timestamp` and `StartEastern` (records from `ConvertTo-EpicProgressEasternTime`) and `NextStep`.
- New `Get-EpicProgressNextLine -Summary` returns the `**Next:**` line.
- `Get-EpicProgressFullLine`: Eastern heading and elapsed text; the next-steps table.
- `Get-EpicProgressPushText`: timestamp prefix and the 200-character rule over the whole text.
- `Invoke-EpicProgressReport`: resolve the zone, compute the next-step map, pass both to the summary, and add `$summary.Timestamp.Stamp` before and `Get-EpicProgressNextLine` after the five TL;DR lines.
- Estimated sizes after the change: Logic about 400 lines; Render about 500 (at the 500 guidance tier, which no gate enforces; write compact help to stay at or below 500); entry about 555 (under 700).

### 4.5 SKILL.md

- Changes: frontmatter description (the TL;DR is now timestamped and six lines), `## Report Formats` (timestamp line, `**Next:**` line, Full heading and elapsed in ET, next-steps table, push text), `## Calculation Rules` (next-step ordering and title rule), `## Scheduling Prompts` notes (push text), `## Decisions` (new decisions for #1245).
- Line budget: one line net is available. Offsets: remove the nine-line fictional TL;DR example block (the format block above it already states every line), and join the `## Decisions` E-list bullets into fewer lines. Measure with `@(Get-Content -LiteralPath .claude/skills/epic-progress-report/SKILL.md).Count` before handoff; the result must be at most 499.

## 5. Requirements Mapping

| Acceptance criterion | Design | Files |
|---|---|---|
| Every report type begins with the Eastern-time timestamp, with the correct EST or EDT label across a DST change | Sections 3.3, 4.1; entry prepends the stamp; the heading and elapsed text use `ConvertTo-EpicProgressEasternTime` | entry, Logic, Render |
| Each running feature shows its next two tasks or steps; fewer remaining shows what remains | Sections 4.2, 4.3 | Logic, Render, entry |
| `SKILL.md` documents the new lines; the bundle copies are regenerated | Section 4.5; byte copies (section 7) | `SKILL.md` and bundle copies |

State model: no state-file change; the next steps and the timestamp are computed per run and never persisted.

## 6. Tests

### 6.1 Existing tests and disposition

`tests/scripts/claude-skills/epic-progress-report/Get-EpicProgressReport.Render.Tests.ps1` (calls the Render functions directly):
- `composes the five TL;DR lines`: unaffected.
- `composes the Full lines in recovered order`: breaks (heading `12:00 UTC` becomes `07:00 ET (EST)`, `since 09:00 UTC` becomes `since 04:00 ET (EST)`); its features carry no next steps, so no table is added.
- `prints Item as the subject in item mode with the headline equal to the sum`: breaks (asserts `$full[1]` `## Item #42: status at 12:00 UTC, Jan 5`).
- `prints the item-mode Full golden`: breaks (heading and elapsed lines).
- Every other `It` in the file: unaffected (they assert TL;DR indices or Full lines other than the heading and elapsed line).

`tests/scripts/claude-skills/epic-progress-report/Get-EpicProgressReport.Render.CriticalPath.Tests.ps1`:
- `prints exactly five TL;DR lines with the E1 prefixes in order, and the same five before the Full report (AC-01)`: breaks only at `$fullMode[6] | Should -BeLike '## Epic #42: status at 12:10 UTC*'` (becomes `07:10 ET (EST)`).
- `keeps the running sentence at 199 characters`, `drops the running sentence at 200 characters`, `yields text under 200 characters for eight running features with five-digit task counts`: break (timestamp prefix).
- Every other `It`: unaffected.

`tests/scripts/claude-skills/epic-progress-report/Get-EpicProgressReport.Tests.ps1`, Describe `Invoke-EpicProgressReport` (output now: stamp, five lines, `**Next:**`, then Full):
- Break: `warns when git fetch fails`, `prints the five TL;DR lines in TLDR mode`, `prints the TL;DR block followed by the Full sections in Full mode`, `takes the epic issue from the kickoff when -EpicIssue is absent`, `uses -EpicIssue over the kickoff marker`, `prints n/a quota when cswap is not installed` (`$lines[1]`), `prints n/a quota when cswap output is unparseable`, `treats an unparseable state file as empty`, `prints the Full golden for a legacy four-sample state`. `$script:expectedTldr` gains `2026-01-05 07:00 ET (EST)` first and `**Next:** #12345: P1-T1 a; P1-T2 b.` last (hand-derived: #12345 has P0-T1 checked and P1-T1 to P1-T4 unchecked; titles `a.` and `b.` shorten to `a` and `b`); `$script:expectedFull` gains the ET heading, ET elapsed line, and the table row `| #12345 | P1-T1 a | P1-T2 b |`.
- Weakened without an edit: `prints the same TL;DR first line with a pending cross-epic edge, so external nodes add no steps (issue #1162)` compares index 0, which becomes the stamp; move it to index 1.
- Unaffected: `reads a live plan from the feature worktree`, `leaves the PR state empty when gh is not installed`, `leaves the PR state empty when gh output is unparseable` (Running row unchanged), and the state, git, and gh tests.
- Describe `Get-EpicProgressReport.ps1 repository constraints`: unaffected; `confines native commands to their wrappers` counts only `git`, `gh`, and `cswap` command ASTs, and `FindSystemTimeZoneById` is a method call. `$script:productionPaths.Count | Should -Be 13` stays true because no file is added.
- Describe `I/O seams without side effects`: add one test for `Get-EpicProgressTimeZone -Id 'UTC'` (base offset zero) so the seam is covered.
- `BeforeEach` of Describe `Invoke-EpicProgressReport`: add `Mock Get-EpicProgressTimeZone { param([string] $Id) $null = $Id; return (New-EpicProgressEasternZone) }`.

`tests/scripts/claude-skills/epic-progress-report/Get-EpicProgressReport.ItemMode.Tests.ps1`:
- Break: `reports one item in item mode without reading a kickoff or epic checkpoint` (`$lines[0]`, `Count 5`), `includes no epic-level step in item mode` (UTC heading), `prints the five TL;DR lines in item mode`, `counts review and ci steps from an item checkpoint` (`$lines[2]`), `shows an in-progress review on the Now line`, `reports a lower remaining estimate on a later run with no new checked task`, `prints the same TL;DR golden for the live stage names`, `reports a lower remaining estimate with an open feature_review stage`. Hand-derived Next line: `**Next:** #1118: review; pr.` (all four tasks checked, review in progress).
- Unaffected: `uses the item state path by default`, `places -EpicFolder and -Issue in different parameter sets`, `rejects -EpicFolder combined with -Issue`, `does not report a stalled item as blocked on a later run`, `binds the -EpicFolder TLDR and Full invocation shapes`, `keeps the name, type, default, mandatory status and validation of every existing parameter`.
- `BeforeEach`: add the `Get-EpicProgressTimeZone` mock.

`tests/scripts/claude-skills/epic-progress-report/Get-EpicProgressReport.CriticalPath.Tests.ps1`:
- Break: `prints the Full golden from checkpoints with max_parallel_features and depends_on and a fixture epic.md (AC-55)` (stamp, `**Next:** no feature is running.`, ET heading and elapsed; no table because no feature runs), `prints the aggregate over 0 intervals and writes the current task baseline on the first run after a version-2 migration (E12)` (`$lines[3]`), `reads no routing config in item mode (E5)` (`Count 5`, `$lines[1]`), `prints the five TL;DR lines and the Full report through the forwarder` (prefix indices and `$lines[6]`).
- Unaffected: the other `It` blocks, including `prints identical lines with and without -WaveOverheadHours (E10)` (compares two runs).
- `BeforeEach` of Describe `Invoke-EpicProgressReport critical-path wiring (issue #1153)`: add the `Get-EpicProgressTimeZone` mock (the forwarder test runs inside it).

`tests/scripts/claude-skills/epic-progress-report/EpicProgressReport.SkillContract.Tests.ps1`:
- `describes a five-line TL;DR every 20 minutes (issue #1153, AC-45)`: breaks when the description changes; update the fragment.
- `states the report format fragments`: the TL;DR head fragment stays valid; add fragments for the stamp, `**Next:**`, the ET heading, and the next-steps table.
- `states the push-notification text rule, local cron time and jitter`: breaks on `first TL;DR output line with every \`**\` removed`; update to the new wording.
- `stays under 500 lines`: at risk (section 4.5).
- `lists every skill-folder file exactly once in core.json` and `mirrors every skill-folder file byte-identically in the bundle`: pass only after the bundle copies are refreshed; the file count of 14 is unchanged.
- Unaffected: `tests/scripts/claude-skills/epic-progress-report/Get-EpicProgressReport.Logic.Tests.ps1`, `Get-EpicProgressReport.Gather.Tests.ps1`, `Get-EpicProgressReport.Steps.Tests.ps1`, and the Stages, State, State.V3, Metrics, Durations, Velocity, Schedule, Schedule.Range, and CrossEpic test files (no Render, entry, or heading assertion; no property-set assertion on feature records); `tests/scripts/dev-tools/Get-EpicProgressReport.Tests.ps1` (forwarder shape and exit codes only).

### 6.2 New tests (no temporary files, no wall clock)

- Logic: `New-EpicProgressEasternZone`, `Resolve-EpicProgressEasternZone` (resolver returns a zone; first id throws `TimeZoneNotFoundException` and the second resolves; both throw and the built-in zone returns; `InvalidTimeZoneException`), `ConvertTo-EpicProgressEasternTime` over the instants of section 3.2 (both transitions in 2026 and 2027, both sides of each, the repeated hour twice, UTC near midnight, a `DateTime` of kind `Unspecified`), `Get-EpicProgressPlanTaskTitle` (zero, one, two, and many unchecked tasks; CRLF text; duplicate ids), `ConvertTo-EpicProgressTaskTitle` (backticks, `|`, sentence cut, 60-character cap), `Get-EpicProgressNextStep` (two tasks; one task then `review`; no plan; in-progress first; a remediation cycle before `pr`; `blocked` skipped), `Get-EpicProgressNextStepMap` (only running features).
- Render: `Get-EpicProgressNextLine` (one, several, and no running feature), the next-steps table present and omitted, the ET heading and elapsed line with different labels for start and now, push text with the prefix at 199 and 200 characters.
- Place the new Logic tests in `tests/scripts/claude-skills/epic-progress-report/Get-EpicProgressReport.Logic.Tests.ps1` and the new Render tests in `tests/scripts/claude-skills/epic-progress-report/Get-EpicProgressReport.Render.Tests.ps1`, or add new test files under `tests/scripts/claude-skills/epic-progress-report/` (a new test file is assigned to a CI shard automatically).
- Task checks run through `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-skills/epic-progress-report` (the `execution-environment` skill, `## PowerShell Route and PoshQC MCP Limits`).

## 7. Generated and Bundle Copies

- Bundle copies: `extensions/drm-copilot/resources/claude-customizations/.claude/skills/epic-progress-report/SKILL.md` and the 13 scripts under `extensions/drm-copilot/resources/claude-customizations/.claude/skills/epic-progress-report/scripts/`; every file is listed in `extensions/drm-copilot/resources/claude-customizations/pack-manifests/core.json`.
- No generator produces these files. `config/harness-parity-matrix.json` entry `claude:skill:epic-progress-report` has disposition `shared` (target `.agents/skills/epic-progress-report/SKILL.md`, which does not exist), and `scripts/harness-generation/HarnessSkillMirror.psm1` renders only entries with disposition `generated` whose source is under `.agents/skills/`. No source exists under `scripts/harness-generation/sources/` for this skill.
- Documented mechanism: byte copies made by a copy script under `SCRATCH` (precedent: task P4-T5 of `.dev/active/1162-cross-epic-dependencies/plan.2026-11-09T16-32.md`). Pinned by `mirrors every skill-folder file byte-identically in the bundle` and `lists every skill-folder file exactly once in core.json` (`EpicProgressReport.SkillContract.Tests.ps1`) and by `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py` (every distributable `.claude` file exists in the bundle with equal text). `core.json` needs no edit because no file is added.
- `tests/scripts/dev_tools/test_epic_skill_script_citations_shipped.py` lists `.claude/skills/epic-progress-report/SKILL.md`; the change cites no new script path, so it is unaffected.
- The pushed-down skill reaches destinations only after an extension rebuild and reinstall (`SKILL.md` `## Notes`).

## 8. Other Consumers of the First Line and Notification Text

- Grep for `TL;DR` and `Get-EpicProgressReport` outside `.dev/`, `tests/`, the bundle, and the skill folder finds only `scripts/dev-tools/Get-EpicProgressReport.ps1` (a forwarder that passes every argument through), `extensions/drm-copilot/CHANGELOG.md`, and a CI shard-weight file. No hook, agent, rule, other skill, or monitor reads the TL;DR first line or the notification text.
- `Get-EpicProgressPushText` has no production caller. The only consumer of the first line is the coordinator session acting on the hourly cron prompt; the prompt and its notes in `SKILL.md` must therefore state the new push text.

## Numeric Derivation Evidence

### Claim N1: TLDR-mode output grows from 5 to 7 lines (stamp, five unchanged lines, `**Next:**`)

- Complete Family: the lines `Invoke-EpicProgressReport` returns in TLDR mode.
- Exhaustive Search Scope: the return array of `Get-EpicProgressTldrLine` in `Get-EpicProgressReport.Render.ps1`, the composition block of `Invoke-EpicProgressReport`, and the TL;DR format block of `SKILL.md` `## Report Formats`.
- Inclusion Rules: every element added to `$lines` when Mode is TLDR.
- Exclusion Rules: Full-mode lines from `Get-EpicProgressFullLine`.
- Primary Search Strategy or Query Expression: read the `return [string[]] @(...)` array of `Get-EpicProgressTldrLine`.
- Primary Member Set: TL;DR head, `**Elapsed:**`, `**Now:**`, `**Velocity:**`, `**Estimated time remaining:**`.
- Primary Count: 5.
- Cross-check Search Strategy or Query Expression: read the fenced TL;DR format block under `SKILL.md` `## Report Formats` and the `$prefixes` array of `prints exactly five TL;DR lines with the E1 prefixes in order, and the same five before the Full report (AC-01)`.
- Cross-check Member Set: `**TL;DR:**`, `**Elapsed:**`, `**Now:**`, `**Velocity:**`, `**Estimated time remaining:**`.
- Cross-check Count: 5.
- Member-set Comparison: the normalized sets are identical. The proposal adds exactly the stamp line and the `**Next:**` line, giving 7.

### Claim N2: the skill folder keeps 14 files (no file added)

- Complete Family: files under `.claude/skills/epic-progress-report/`.
- Exhaustive Search Scope: the folder, recursively.
- Inclusion Rules: every regular file.
- Exclusion Rules: none.
- Primary Search Strategy or Query Expression: Glob `.claude/skills/epic-progress-report/**`.
- Primary Member Set: `SKILL.md` and the scripts CriticalPath, CrossEpic, Durations, Gather, Logic, Metrics, Render, Schedule, Stages, State, Steps, Velocity, and the entry `Get-EpicProgressReport.ps1`.
- Primary Count: 14.
- Cross-check Search Strategy or Query Expression: Grep pattern `^` with output mode `count` over the folder.
- Cross-check Member Set: the same 14 file names, each with a line count.
- Cross-check Count: 14.
- Member-set Comparison: identical. The contract tests pin 14 (`$files.Count | Should -Be 14`) and the production-path list pins the 13 scripts; the recommendation adds no file.

## Pre-Mortem

- Review checklists: a reviewer can flag new pure functions that read the system (for example a default resolver in Logic) or a broad catch. Mitigation: the only `FindSystemTimeZoneById` call is in the entry seam `Get-EpicProgressTimeZone`; `Resolve-EpicProgressEasternZone` catches only `TimeZoneNotFoundException` and `InvalidTimeZoneException`; every new function has comment-based help, `CmdletBinding`, and `OutputType`.
- Coverage: the new seam and the fallback branch can leave uncovered lines in the entry and Logic files and drop per-file line coverage below 85%. Mitigation: the seam test with id `UTC`, resolver tests that throw each exception type, and next-step tests for every ordering rank; read per-file coverage from `artifacts/pester/powershell-coverage.xml` of the gate run.
- Mirror parity: the bundle copies of `SKILL.md`, the entry, Logic, and Render drift if any file is edited after the copy. Mitigation: one copy task under `SCRATCH` after the last source edit, followed by `mirrors every skill-folder file byte-identically in the bundle` and `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py`; the change alters no fact of the `execution-environment` brief, so no brief update is needed.
- File size: `SKILL.md` can exceed the pinned 499-line bound, and Render can pass the 500 guidance tier. Mitigation: the offsets of section 4.5 with a measured count before handoff; compact help in Render; the entry stays under 700 and no file approaches 800.
- Test isolation: an entry-level test without the `Get-EpicProgressTimeZone` mock reads host zone data, and a `DateTime` of kind `Unspecified` makes results depend on the host offset. Mitigation: the mock in each of the three `BeforeEach` blocks named in section 6.1; `SpecifyKind` to UTC inside the conversion; no global or environment change, so `Invoke-PoshQCLeakScan` has no new finding.
- CI-only behavior: the PowerShell shards run on `windows-latest` and the devcontainer is Linux, so zone data and globalization mode differ between hosts, and a host-zone dependency can pass on one host and fail on another. Mitigation: unit tests use `New-EpicProgressEasternZone` only; the one seam test uses `UTC`, which resolves on both platforms; no fixture uses a drive-letter path.
- Evidence: a gate artifact can cite counts from a PoshQC MCP result, which carries no output. Mitigation: pass and fail counts from `artifacts/pester/pester-junit.xml` of a launcher run, with evidence written under `.dev/active/1245-progress-report-eastern-timestamp-and-next-tasks/evidence/` with clock-read UTC stamps.

## Automation Feasibility

No human interaction is required. Every change is a file edit in the item worktree, the bundle refresh is a copy script under `SCRATCH`, and every check runs through the test-execution launcher or the PoshQC route of the `execution-environment` skill. No secret, network call, owner decision, or GitHub write is needed during implementation. The only remaining owner choice, converting the Full heading and elapsed text to ET, follows from the issue's problem statement and is recorded as a decision in section 4.1.

## Facts for the Orchestrator to Confirm

- None require `git show` or `gh`. The researcher has no Bash, so the PowerShell behaviors in section 3.1 are taken from the Microsoft Learn page and were not run here; the executor's new tests confirm them.
