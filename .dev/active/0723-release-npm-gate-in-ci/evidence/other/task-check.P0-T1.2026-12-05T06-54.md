# Task Check P0-T1 (light remediation, finding R1)

Timestamp: 2026-12-05T06-54
Cycle: light remediation from remediation-inputs.2026-12-05T06-04.md
Changed files:
- scripts/dev-tools/Invoke-ReleaseTagPush.ps1 (ls-remote argument list adds refs/tags/<tag>^{} for both tags)
- tests/scripts/dev-tools/Invoke-ReleaseTagPush.Resume.Tests.ps1 (new It: requests the direct and peeled ref patterns of both release tags from ls-remote)

Selection rule: mirrored test files of the changed production file plus every test file under tests/ that names Invoke-ReleaseTagPush (Grep over tests/).
Selection:
- tests/scripts/dev-tools/Invoke-ReleaseTagPush.Resume.Tests.ps1
- tests/scripts/dev-tools/Invoke-ReleaseTagPushCallSiteBudgets.Tests.ps1
- tests/scripts/dev-tools/Invoke-ReleaseTagPush.Tests.ps1
- tests/scripts/dev-tools/Invoke-FullReleaseFlow.Tests.ps1
- tests/scripts/dev-tools/Invoke-FullReleaseFlow.AdditionalFailurePaths.Tests.ps1

## Format and lint (changed files)

Command: sh SCRATCH/issue-723-rstatic.sh scripts/dev-tools/Invoke-ReleaseTagPush.ps1,tests/scripts/dev-tools/Invoke-ReleaseTagPush.Resume.Tests.ps1 (Invoke-PoshQCFormat over the two files with a no-op writer, then Invoke-ScriptAnalyzer with scripts/powershell/PoshQC/settings/pssa.settings.psd1)
EXIT_CODE: 0
Output Summary: FORMAT files=2 formatted=0 porcelainUnchanged=True; PSSA files=2 findings=0.

Type check: not applicable (PowerShell).

## Test selection

Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <the five selected files> (through SCRATCH/issue-723-tcretry.sh)
EXIT_CODE: 0
Output Summary: Invoke-PoshQCParallelTest workers=5, exit code 0; JUnit tests=63 failures=0 errors=0 skipped=0 passed=63.

Queue and invocation notes:
- First attempt: launcher exit 75 (TEST_EXECUTION_QUEUE_TIMEOUT, the machine test-suite lock was held by a Pester run of another worktree). Recorded as a queue timeout, not a failure.
- Second attempt: launcher exit 1 with "no Pester test file was found" because the five paths were passed as one comma-joined argument. Invocation error, no test ran; re-run with one argument per path.
- Third attempt: the result above.

Related evidence: evidence/qa-gates/r1-ls-remote-real-git.2026-12-05T06-44.md (read-only real-git check, EXIT_CODE 0, parsed commits equal rev-parse <tag>^{commit} for mcp-server-v2.0.3 and v2.0.3).
This is a task check, not a gate; the merged coverage of this selection run is not gate evidence.
