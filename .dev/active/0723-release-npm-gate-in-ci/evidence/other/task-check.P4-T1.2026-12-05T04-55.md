# Task check: P4-T1

Timestamp: 2026-12-05T04-55
Changed files:
- scripts/dev-tools/Invoke-ReleaseVerification.ps1 (trimmed to Invoke-GhExe, Invoke-NpmExe, Invoke-Sleep, ConvertFrom-JsonSafely, Test-NpmVersionResolved, Wait-ForWorkflowRun; library help text; no param block, entry point, or helpers dot-source; -ExecutableName on the gh and npm seams with the Decision D4 exit-code read; Wait-ForWorkflowRun requests `databaseId,headBranch,status,conclusion,url` and returns the URL, the run identifier for an empty URL, or NO_RUN)
- scripts/dev-tools/Invoke-ReleaseVerificationHelpers.ps1 (deleted with git rm)
- tests/scripts/dev-tools/Invoke-ReleaseVerificationHelpers.Tests.ps1 (deleted with git rm)
- tests/scripts/dev-tools/Invoke-ReleaseVerification.Tests.ps1 (edited as the task states: kept seam, registry, and check (a) Its with URL fixtures and the `--json` field assertion; added the databaseId fallback It, the two moved ConvertFrom-JsonSafely Its, the module-surface It, and a second Describe with the real-body seam Its; removed the state-machine, classification, Codex pin, per-check budget, and check (b)/(c) Its and their fixtures)
- config/poshqc-shard-weights.json (key of the deleted test file removed)

Selection rule: the mirrored test file of each changed production file, every test file that dot-sources or names the changed library (Invoke-ReleaseTagPush.ps1 dot-sources it, so its five test files), and the readers of config/poshqc-shard-weights.json named by the task (copilot-layer-retirement.Tests.ps1, Select-PythonTestShard.Tests.ps1).

Commands:
1. Format and lint: sh SCRATCH/issue-723-static-run.sh over scripts/dev-tools/Invoke-ReleaseVerification.ps1 and its test file
   EXIT_CODE: 0 (Formatted: 0; PSSA findings: 0; git status --porcelain unchanged). config/poshqc-shard-weights.json parses as JSON.
2. Tests: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/dev-tools/Invoke-ReleaseVerification.Tests.ps1 tests/scripts/dev-tools/Invoke-ReleaseTagPush.Tests.ps1 tests/scripts/dev-tools/Invoke-ReleaseTagPush.Resume.Tests.ps1 tests/scripts/dev-tools/Invoke-ReleaseTagPushCallSiteBudgets.Tests.ps1 tests/scripts/dev-tools/Invoke-FullReleaseFlow.Tests.ps1 tests/scripts/dev-tools/Invoke-FullReleaseFlow.AdditionalFailurePaths.Tests.ps1 tests/scripts/claude-runtime/copilot-layer-retirement.Tests.ps1 tests/scripts/ci/Select-PythonTestShard.Tests.ps1
   EXIT_CODE: 0 (128 tests, 128 passed, 0 failed; one queue timeout, exit 75, re-run after the lock holder finished)
3. git status --porcelain: lists `D  scripts/dev-tools/Invoke-ReleaseVerificationHelpers.ps1` and `D  tests/scripts/dev-tools/Invoke-ReleaseVerificationHelpers.Tests.ps1`.
4. Acceptance search: git grep --untracked -c -F Invoke-ReleaseVerificationHelpers -- scripts tests config
   EXIT_CODE: 1 (no output). A repository-wide search outside .dev and docs for the removed function names (Invoke-TagPublishVerification, Get-CodexPinnedMcpVersion, Resolve-PublishStepConclusion, Test-PublishStepConclusion, Get-RecoveryInstruction, ConvertTo-VerificationResult) also returned no match.

Output Summary: format, lint, the selection, and the acceptance search pass. Not a gate; no coverage is claimed (the selection run reported 32 of 32 lines of Invoke-ReleaseVerification.ps1 covered, for information only).
