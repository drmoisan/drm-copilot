# Light Remediation QC: PowerShell Static Loop and Pester Selection (Issue 723)

Timestamp: 2026-12-05T07-11
Cycle: light remediation from remediation-inputs.2026-12-05T06-04.md (findings R1 and R2)
Command: sh SCRATCH/issue-723-rstatic.sh <four changed files>, then sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <ten selected files>
EXIT_CODE: 0
Pass type: selection

Changed PowerShell files:
- scripts/dev-tools/Invoke-ReleaseTagPush.ps1
- tests/scripts/dev-tools/Invoke-ReleaseTagPush.Resume.Tests.ps1
- scripts/ci/Wait-PinnedMcpServerVersion.ps1
- tests/scripts/ci/Wait-PinnedMcpServerVersion.Tests.ps1

## Static loop (changed files)

| Step | Command | EXIT_CODE | Findings |
|---|---|---|---|
| Format | Invoke-PoshQCFormat over the four files with a no-op writer (SCRATCH/issue-723-static.ps1) | 0 | 0 files formatted; git status porcelain unchanged |
| Lint | Invoke-ScriptAnalyzer -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1 over the four files | 0 | 0 findings |
| Type check | not applicable (PowerShell) | - | - |

## Pester selection

Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/ci/Wait-PinnedMcpServerVersion.Tests.ps1 tests/scripts/dev-tools/Invoke-ReleaseTagPush.Tests.ps1 tests/scripts/dev-tools/Invoke-ReleaseTagPush.Resume.Tests.ps1 tests/scripts/dev-tools/Invoke-ReleaseTagPushCallSiteBudgets.Tests.ps1 tests/scripts/dev-tools/Invoke-ReleaseVerification.Tests.ps1 tests/scripts/workflows/PublishExtensionWorkflow.Tests.ps1 tests/scripts/workflows/PublishMcpNpmWorkflow.Tests.ps1 tests/scripts/dev-tools/Invoke-FullReleaseFlow.Tests.ps1 tests/scripts/dev-tools/Invoke-FullReleaseFlow.AdditionalFailurePaths.Tests.ps1 tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1
EXIT_CODE: 0

Selection rule: the release test files of the review selection (review-pester-selection.2026-12-05T06-36.md), the P0-T1 task-check selection (test files under tests/ that name Invoke-ReleaseTagPush), the test files that name Wait-PinnedMcpServerVersion, and tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1, as P0-T2 of the inputs file names.

Output Summary:
- Invoke-PoshQCParallelTest: workers=8; wall-clock 196.13 s; exit code 0. Four earlier launches ended with exit 75 (TEST_EXECUTION_QUEUE_TIMEOUT, machine lock held by other worktrees); recorded as queue timeouts, not failures.
- Tests (artifacts/pester/pester-junit.xml): 139 total; 139 passed; 0 failed; 0 errors; 0 skipped.
- Per-file line coverage of this selection (artifacts/pester/powershell-coverage.xml):
  - scripts/ci/Wait-PinnedMcpServerVersion.ps1: 51 covered, 4 missed = 92.73% (equal to the review figure)
  - scripts/dev-tools/Invoke-ReleaseTagPush.ps1: 105 covered, 2 missed = 98.13% (equal to the review figure)
  - scripts/dev-tools/Invoke-ReleaseVerification.ps1: 32 covered, 0 missed = 100.00%
- The selection's root counter is not a repo-wide figure; the repo-wide figure stays the final-QC full-run value.

Real-process and real-git checks:
- R1: evidence/qa-gates/r1-ls-remote-real-git.2026-12-05T06-44.md (EXIT_CODE 0).
- R2: evidence/qa-gates/r2-gate-real-process.2026-12-05T07-00.md (gate exit 1 as expected, stderr empty).
