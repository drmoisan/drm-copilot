# Task Check [P2-T2] (issue #1245)

Timestamp: 2026-11-29T04-29
Changed files:
- .claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.Render.ps1 (Get-EpicProgressNextLine, Get-EpicProgressReportLine, the next-steps table in Get-EpicProgressFullLine, and the shared helper Get-EpicProgressNextQualified that both the Next line and the table use for the D18 qualifying set)
- tests/scripts/claude-skills/epic-progress-report/Get-EpicProgressReport.Normative.Tests.ps1 (new; the data-driven test over rows A1 to A15 in both modes, B1 to B17, and C1 to C3: 50 cases)
- tests/scripts/claude-skills/epic-progress-report/Get-EpicProgressReport.NextStep.Tests.ps1 (Describe `Next line and next-steps table (issue #1245, decisions D8 and D18)`)
Selection: tests/scripts/claude-skills/epic-progress-report (plan Conventions).

## Format and analyzer (changed files)

Command: Invoke-Formatter (check mode) and Invoke-ScriptAnalyzer with scripts/powershell/PoshQC/settings/pssa.settings.psd1 (SCRATCH/issue-1245-check-files.ps1)
EXIT_CODE: 0
Output Summary: FORMAT_DIFF_COUNT: 0; ANALYZER_TOTAL: 0. Render 530 lines.

## Pester selection

Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-skills/epic-progress-report
EXIT_CODE: 1
Output Summary: 501 passed, 1 failed (shard logs). The only failure is EF-1, `mirrors every skill-folder file byte-identically in the bundle`, message "... Get-EpicProgressReport.Logic.ps1 must be byte-identical in the bundle, but they were different.". New tests pass: `prints the normative ET line, Next line and Full heading for every row (issue #1245)` (50 cases, each asserting line 1, line 7, the seven-line TL;DR, the Full prefix, the Full heading, the Table B rows or their absence, the Table C elapsed fragment, and no ` UTC`), `prints the Next line for one, several, and no running feature`, and `omits the next-steps table without a qualifying feature`. `composes the five TL;DR lines` and the five-line count assertions are unaffected.
Result: green in the EF-1 form.
