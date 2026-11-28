# Preflight fixes (round 1)

Timestamp: 2026-11-28T23-33
Plan: .dev/active/1245-progress-report-eastern-timestamp-and-next-tasks/plan.2026-11-28T17-43.md

Each fix edits task text or preamble only. No task was added, removed, or reordered.

## Fix 1: Conventions, test cadence bullet

- Defect class: validator-blind; tests that name a changed file are absent from the task selections.
- Finding: `tests/scripts/dev-tools/Get-EpicProgressReport.Tests.ps1` names the entry script `Get-EpicProgressReport.ps1`. `tests/scripts/dev_tools/test_epic_skill_script_citations_shipped.py` reads `.claude/skills/epic-progress-report/SKILL.md`. Neither file was in the plan's selections, so a task check would not run either one.
- Change: the selections of [P1-T2] and [P2-T4] and the Phase 1 and Phase 2 gate unions now include the forwarder test file. [P3-T1] now includes the citation test through the launcher `pytest` suite, and the [P3-T3] union holds both pytest files. Each new entry states its disposition: unaffected.

## Fix 2: [P1-T3], X15 and X10

- Defect class: assertion assigned to the wrong task (the correction keeps the assertion); validator-blind CRLF fixture class.
- Finding: X15 asserts that an execution step with an empty title prints the label `P1-T5`. That label comes from `Get-EpicProgressNextStep`, which [P1-T4] adds, so the X15 test cannot pass at the [P1-T3] task check. Separately, X10 needs CR LF endings, and a literal carriage return in a committed test file is normalized by the `eol=lf` attribute rule.
- Change: in [P1-T3], X15 asserts the empty title only. X10 builds its CR LF endings with the `` `r`n `` escape.

## Fix 3: [P1-T4], X15 label clause and TitleOf scope

- Defect class: assertion assigned to the wrong task (the second half of Fix 2); unambiguous clarification of intent.
- Finding: every kickoff plan file has the basename `plan.md` (`Get-EpicProgressItemInput` uses the last path segment as `PlanFile`). A `TitleOf` map shared across items would therefore mix titles between features.
- Change: the X15 `It` gains its label clause in [P1-T4]. `Get-EpicProgressNextStepMap` builds one `TitleOf` per item.

## Fix 4: [P2-T4], CriticalPath test dispositions

- Defect class: validator-blind; existing tests that assert the changed output were not named with their disposition.
- Finding: after the stamp line is added and the next-steps table appears, three tests in `Get-EpicProgressReport.CriticalPath.Tests.ps1` fail as written, and the plan had listed them as unaffected:
  - `prints the built-in cap source with no routing config and the config source with one (AC-31)` reads `$absent[1]`, which becomes the TL;DR line.
  - `drops a stored span ending before the start, the samples, and the anchor and prints the same velocity line (CR4)` reads `$withSpan[3]` and `$withoutSpan[3]`, which become the Now line.
  - `reads the per-feature rate from the ledger merged this run (E3)` filters `| #101 |*`. The new next-steps row `| #101 | P0-T6 t | review |` matches that filter and comes before the per-feature row.
- Change: these three tests are now named as updated. AC-31 reads index 2, CR4 reads index 4, and the E3 filter is narrowed to `| #101 | Running |*`. Each assertion keeps its meaning.

## Fix 5: [P4-T1], contract run

- Defect class: validator-blind; the final loop omitted the contract test that reads `SKILL.md`.
- Change: the citation test runs together with `test_push_down_claude_resource_contracts.py` in one launcher `pytest` run. The acceptance condition reads "contract run exit 0".
