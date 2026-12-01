# Expected Failure EF-1 After [P1-T1] (issue #1245)

Timestamp: 2026-11-29T04-02
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-skills/epic-progress-report
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: EF-1, `mirrors every skill-folder file byte-identically in the bundle` (Describe `epic-progress-report delivery`, tests/scripts/claude-skills/epic-progress-report/EpicProgressReport.SkillContract.Tests.ps1), fails with "Expected strings to be the same, because .claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.Logic.ps1 must be byte-identical in the bundle, but they were different." It is the only failure in the selection (474 passed, 1 failed).

The failure is expected from the first source edit in [P1-T1] until the byte copy of the four sources to the bundle in [P3-T2]; [P3-T2] makes it pass, and it must pass from [P3-T2] on.
