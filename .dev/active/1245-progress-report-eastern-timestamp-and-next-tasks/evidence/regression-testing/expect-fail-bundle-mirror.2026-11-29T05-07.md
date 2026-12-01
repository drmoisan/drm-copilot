# Expected Failure EF-1 After [P3-T1] (issue #1245)

Timestamp: 2026-11-29T05-07
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-skills/epic-progress-report
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: EF-1, `mirrors every skill-folder file byte-identically in the bundle` (Describe `epic-progress-report delivery`, tests/scripts/claude-skills/epic-progress-report/EpicProgressReport.SkillContract.Tests.ps1), fails with "Expected strings to be the same, because .claude/skills/epic-progress-report/SKILL.md must be byte-identical in the bundle, but they were different." It is the only failure in the selection (504 passed, 1 failed); the four changed sources (SKILL.md, Get-EpicProgressReport.ps1, Get-EpicProgressReport.Logic.ps1, Get-EpicProgressReport.Render.ps1) all differ from their bundle copies at this point.

[P3-T2] makes it pass by byte-copying the four sources to the bundle; it must pass from [P3-T2] on.
