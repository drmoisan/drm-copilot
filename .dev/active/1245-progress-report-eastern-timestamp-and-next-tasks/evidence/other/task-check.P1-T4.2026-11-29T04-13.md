# Task Check [P1-T4] (issue #1245)

Timestamp: 2026-11-29T04-13
Changed files:
- .claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.Logic.ps1 (Get-EpicProgressNextStep, Get-EpicProgressNextStepMap)
- tests/scripts/claude-skills/epic-progress-report/Get-EpicProgressReport.NextStep.Tests.ps1 (X15 label clause; Describe `Next steps (issue #1245, decisions D6 to D8)`)
Selection: tests/scripts/claude-skills/epic-progress-report (plan Conventions).

## Format and analyzer (changed files)

Command: Invoke-Formatter (check mode) and Invoke-ScriptAnalyzer with scripts/powershell/PoshQC/settings/pssa.settings.psd1 (SCRATCH/issue-1245-check-files.ps1)
EXIT_CODE: 0
Output Summary: FORMAT_DIFF_COUNT: 0; ANALYZER_TOTAL: 0. Logic 524 lines.

## Pester selection

Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-skills/epic-progress-report
EXIT_CODE: 1
Output Summary: 496 passed, 1 failed (shard logs). The only failure is EF-1, `mirrors every skill-folder file byte-identically in the bundle`, message "... Get-EpicProgressReport.Logic.ps1 must be byte-identical in the bundle, but they were different.". New tests pass: X21, X22, X23, `orders fixtures S1 to S11 as Table B states`, `returns the first Count candidates`, `maps only running features of fixture S12`, and the X15 label clause (`P1-T5`).
Result: green in the EF-1 form.
