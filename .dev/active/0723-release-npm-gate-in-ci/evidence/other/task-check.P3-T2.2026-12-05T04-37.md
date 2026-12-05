# Task check: P3-T2

Timestamp: 2026-12-05T04-37
Changed files:
- scripts/dev-tools/Invoke-ReleaseTagPush.ps1 (edited: `ConvertFrom-LsRemoteTagOutput` added; `Invoke-ReleaseTagPushGuarded` rewritten with the remote-state decision, resume path, fresh path without waits, and run confirmation)
- tests/scripts/dev-tools/Invoke-ReleaseTagPush.Tests.ps1 (edited: verification, Codex pin, and Get-Content mocks removed; Wait-ForWorkflowRun and Write-Information mocked; Test-NpmVersionResolved reduced to "not resolved"; context "inter-push verification gate" and the It "verifies the mcp-server tag with the registry check and the extension tag without it" deleted; run-existence assertions added to "derives both tags from the committed manifests and pushes both"; the last assertion of the VERSION_CONSUMED_ELSEWHERE It replaced by a no-push assertion on the git seam; 365 lines)
- tests/scripts/dev-tools/Invoke-ReleaseTagPushCallSiteBudgets.Tests.ps1 (rewritten: three Its for the run-existence budget, the single npm call, and no npm or publish-step poll after the pushes; see ED3 in evidence/other/executor-decisions.2026-12-05T04-30.md)

Selection rule: every test file that names or dot-sources the changed script (search of tests/ for `Invoke-ReleaseTagPush`): Invoke-ReleaseTagPush.Tests.ps1, Invoke-ReleaseTagPushCallSiteBudgets.Tests.ps1, Invoke-ReleaseTagPush.Resume.Tests.ps1, Invoke-FullReleaseFlow.Tests.ps1, Invoke-FullReleaseFlow.AdditionalFailurePaths.Tests.ps1 (all under tests/scripts/dev-tools/).

Commands:
1. Format and lint: sh SCRATCH/issue-723-static-run.sh over the three changed files
   EXIT_CODE: 0 (Formatted: 0; PSSA findings: 0; git status --porcelain unchanged)
2. Tests: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <the five files above>
   First run EXIT_CODE: 1 (8 failures: an empty git seam output made the HEAD read call `.Trim()` on `$null`; fixed in the script, ED4).
   Second run EXIT_CODE: 1 (1 failure: a mock parameter filter does not see the default budget of Wait-ForWorkflowRun; the It was rewritten to observe the budget by behavior, ED3).
   Final run EXIT_CODE: 0 (61 tests, 61 passed, 0 failed, from artifacts/pester/pester-junit.xml). Queue timeouts (exit 75) before runs were re-run after the lock holder finished.
3. Acceptance search: git grep -c -F Invoke-TagPublishVerification -- scripts/dev-tools/Invoke-ReleaseTagPush.ps1 tests/scripts/dev-tools/Invoke-ReleaseTagPush.Tests.ps1 tests/scripts/dev-tools/Invoke-ReleaseTagPushCallSiteBudgets.Tests.ps1
   EXIT_CODE: 1 (no output)

Output Summary: format, lint, the selection, and the acceptance search pass. Invoke-FullReleaseFlow.Tests.ps1 and Invoke-FullReleaseFlow.AdditionalFailurePaths.Tests.ps1 are unchanged and pass. Not a gate; no coverage is claimed (the selection run reported 97.2% line coverage of Invoke-ReleaseTagPush.ps1 for information only).
