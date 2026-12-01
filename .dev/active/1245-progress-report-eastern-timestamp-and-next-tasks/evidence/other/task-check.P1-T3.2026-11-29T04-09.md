# Task Check [P1-T3] (issue #1245)

Timestamp: 2026-11-29T04-09
Changed files:
- .claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.Logic.ps1 (ConvertTo-EpicProgressTaskTitle, Get-EpicProgressPlanTaskTitle)
- tests/scripts/claude-skills/epic-progress-report/Get-EpicProgressReport.NextStep.Tests.ps1 (new; Describe `Task titles (issue #1245, decision D9)`)
Selection: tests/scripts/claude-skills/epic-progress-report (plan Conventions; the entry script is unchanged in this task).

## Format and analyzer (changed files)

Command: Invoke-Formatter (check mode) and Invoke-ScriptAnalyzer with scripts/powershell/PoshQC/settings/pssa.settings.psd1 (SCRATCH/issue-1245-check-files.ps1)
EXIT_CODE: 0
Output Summary: FORMAT_DIFF_COUNT: 0; ANALYZER_TOTAL: 0. Logic 423 lines.

## Pester selection

Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-skills/epic-progress-report
EXIT_CODE: 1
Output Summary: 490 passed, 1 failed (shard logs). The only failure is EF-1, `mirrors every skill-folder file byte-identically in the bundle`, message "... Get-EpicProgressReport.Logic.ps1 must be byte-identical in the bundle, but they were different.". The 13 new tests (X10 to X20, `maps the Table B plan fixture to its five titles`, and the empty-text case) pass; X15 asserts the empty title only, as the task states.
Result: green in the EF-1 form.
