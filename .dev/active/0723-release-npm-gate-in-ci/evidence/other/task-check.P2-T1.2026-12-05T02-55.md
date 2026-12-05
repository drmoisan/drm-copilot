# Task check: P2-T1

Timestamp: 2026-12-05T02-55
Changed files:
- tests/scripts/workflows/PublishMcpNpmWorkflow.Tests.ps1 (edited)

Selection rule: the changed file is a test file; its selection is the file itself. No production file changed.

Commands:
1. Format and lint: sh SCRATCH/issue-723-static-run.sh tests/scripts/workflows/PublishMcpNpmWorkflow.Tests.ps1 (Invoke-PoshQCFormat with a non-writing -WriteFile seam, then Invoke-ScriptAnalyzer with scripts/powershell/PoshQC/settings/pssa.settings.psd1)
   EXIT_CODE: 0 (Formatted: 0; PSSA findings: 0; git status --porcelain unchanged)
2. Tests ([expect-fail]): sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/workflows/PublishMcpNpmWorkflow.Tests.ps1
   EXIT_CODE: 1 (expected; 14 tests, 9 passed, 5 failed; the failures are the two rewritten Its and the three new R4 Its, listed in evidence/regression-testing/fail-before.P2-T1.2026-12-05T02-55.md)

Output Summary: format and lint pass; the test outcome matches the [expect-fail] acceptance. Not a gate; no coverage is claimed.
