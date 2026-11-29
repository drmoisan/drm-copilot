# Task Check [P1-T2] (issue #1245)

Timestamp: 2026-11-29T04-06
Changed files:
- .claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.ps1 (Get-EpicProgressTimeZone seam, not yet wired)
- tests/scripts/claude-skills/epic-progress-report/Get-EpicProgressReport.EasternTime.Tests.ps1 (Describe `issue #1245 seam and repository constraints`)
Selection: tests/scripts/claude-skills/epic-progress-report plus tests/scripts/dev-tools/Get-EpicProgressReport.Tests.ps1 (rule: the folder dot-sources the entry script or the Logic hub or reads SKILL.md; the dev-tools file names the changed entry script; plan Conventions).

## Format and analyzer (changed files)

Command: Invoke-Formatter (check mode) and Invoke-ScriptAnalyzer with scripts/powershell/PoshQC/settings/pssa.settings.psd1 (SCRATCH/issue-1245-check-files.ps1)
EXIT_CODE: 0
Output Summary: FORMAT_DIFF_COUNT: 0; ANALYZER_TOTAL: 0. Entry script 548 lines.

## Pester selection

Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-skills/epic-progress-report tests/scripts/dev-tools/Get-EpicProgressReport.Tests.ps1
EXIT_CODE: 1
Output Summary: 485 passed, 1 failed (shard logs). The only failure is EF-1, `mirrors every skill-folder file byte-identically in the bundle`, message "... Get-EpicProgressReport.Logic.ps1 must be byte-identical in the bundle, but they were different." (hash mismatch of a changed source). New tests pass: `returns a zone with base offset zero for the id UTC`, `calls FindSystemTimeZoneById only inside Get-EpicProgressTimeZone`, `keeps each changed production script below 700 lines (AC-15)`. `confines native commands to their wrappers`, `confines file writes to Write-EpicProgressState`, and `documents every parameter in comment-based help` pass unchanged.
Result: green in the EF-1 form.

Note: a first attempt passed the two paths comma-joined and found no test file (exit 1, no shard started); the documented space-separated form was used for the recorded run.
