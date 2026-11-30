# Task Check [P2-T4] (issue #1245)

Timestamp: 2026-11-29T04-52
Changed files:
- .claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.ps1 (Invoke-EpicProgressReport: one Resolve-EpicProgressEasternZone call through Get-EpicProgressTimeZone, Get-EpicProgressNextStepMap, -EasternZone and -NextStep to Get-EpicProgressSummary, Get-EpicProgressReportLine in place of the composition statements; the -Mode and function help text updated; no parameter added)
- tests/scripts/claude-skills/epic-progress-report/Get-EpicProgressReport.Tests.ps1 (zone mock; stamp first and Next line last in `$script:expectedTldr`; the next-steps table after `| Pending, wave 3 | #77 (11) |`; index updates named by the task; 706 lines)
- tests/scripts/claude-skills/epic-progress-report/Get-EpicProgressReport.ItemMode.Tests.ps1 (zone mock; `Should -Invoke Get-EpicProgressTimeZone -Times 1 -Exactly` with `$Id -eq 'America/New_York'`; goldens and index shifts named by the task)
- tests/scripts/claude-skills/epic-progress-report/Get-EpicProgressReport.CriticalPath.Tests.ps1 (zone mock; AC-55 golden with the stamp and `**Next:** no feature is running.`; index shifts; both E3 filters narrowed to `| #101 | Running |*`)
- tests/scripts/claude-skills/epic-progress-report/Get-EpicProgressReport.EasternTime.Tests.ps1 (`mocks the clock and the zone seam in every entry-level test file (AC-14)`)
Selection: tests/scripts/claude-skills/epic-progress-report plus tests/scripts/dev-tools/Get-EpicProgressReport.Tests.ps1 (the entry script changed; plan Conventions).

## Format and analyzer (changed files)

Command: Invoke-Formatter (check mode) and Invoke-ScriptAnalyzer with scripts/powershell/PoshQC/settings/pssa.settings.psd1 over the five changed files (SCRATCH/issue-1245-check-files.ps1)
EXIT_CODE: 0
Output Summary: FORMAT_DIFF_COUNT: 0; ANALYZER_TOTAL: 0. Line counts: entry 548, Get-EpicProgressReport.Tests.ps1 706 (at or above 700: advisory Warning, below the 800 limit), ItemMode 268, CriticalPath 452, EasternTime 293.

## Pester selection

Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-skills/epic-progress-report tests/scripts/dev-tools/Get-EpicProgressReport.Tests.ps1 (re-run through SCRATCH/issue-1245-retry-launcher.sh after two exit-75 queue timeouts; the recorded run is attempt 1 of that script)
EXIT_CODE: 1
Output Summary: 512 passed, 1 failed (shard logs). The only failure is EF-1, `mirrors every skill-folder file byte-identically in the bundle`, message "... Get-EpicProgressReport.Logic.ps1 must be byte-identical in the bundle, but they were different.". Every updated test and the new AC-14 guard pass; `documents every parameter in comment-based help` (17 parameters) and `keeps the name, type, default, mandatory status and validation of every existing parameter` pass unchanged.
Result: green in the EF-1 form.
