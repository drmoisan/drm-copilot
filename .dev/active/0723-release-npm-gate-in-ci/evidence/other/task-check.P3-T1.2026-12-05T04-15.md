# Task check: P3-T1

Timestamp: 2026-12-05T04-15
Changed files:
- tests/scripts/dev-tools/Invoke-ReleaseTagPush.Resume.Tests.ps1 (created)

Selection rule: the changed file is a test file; its selection is the file itself.

Commands:
1. Format and lint: sh SCRATCH/issue-723-static-run.sh tests/scripts/dev-tools/Invoke-ReleaseTagPush.Resume.Tests.ps1
   EXIT_CODE: 0 (Formatted: 0; PSSA findings: 0; git status --porcelain unchanged)
2. Tests ([expect-fail]): sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/dev-tools/Invoke-ReleaseTagPush.Resume.Tests.ps1
   EXIT_CODE: 1 (expected; 13 tests, 13 failed; listed with reasons in evidence/regression-testing/fail-before.P3-T1.2026-12-05T04-15.md)

Test purity: every executable is reached through a mocked seam (Invoke-GitExe, Invoke-NpmExe, Invoke-GhExe, Invoke-Sleep, Wait-ForWorkflowRun); no temporary file, sleep, Start-Process, or Mock of git, gh, or npm; commits, versions, and URLs are synthetic.

Output Summary: format and lint pass; the test outcome matches the [expect-fail] acceptance. Not a gate; no coverage is claimed.
