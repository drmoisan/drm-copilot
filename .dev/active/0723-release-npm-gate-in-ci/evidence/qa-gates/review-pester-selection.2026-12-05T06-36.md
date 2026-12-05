# Review re-run: Pester selection with coverage (feature review)

Timestamp: 2026-12-05T06-36
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/ci/Wait-PinnedMcpServerVersion.Tests.ps1 tests/scripts/dev-tools/Invoke-ReleaseTagPush.Tests.ps1 tests/scripts/dev-tools/Invoke-ReleaseTagPush.Resume.Tests.ps1 tests/scripts/dev-tools/Invoke-ReleaseTagPushCallSiteBudgets.Tests.ps1 tests/scripts/dev-tools/Invoke-ReleaseVerification.Tests.ps1 tests/scripts/workflows/PublishExtensionWorkflow.Tests.ps1 tests/scripts/workflows/PublishMcpNpmWorkflow.Tests.ps1 (run from a SCRATCH launcher in the item worktree, with a retry loop on exit 75)
EXIT_CODE: 0
Pass type: selection
Head: 489e77bf57192b2b80be19426c2ec8f5a2f7f865 (worktree clean apart from the review artifacts and the AC9 checkbox revert in spec.md)

Reason: the feature-review coverage Stop hook reported `artifacts/pester/powershell-coverage.xml` (written 2026-12-05T05:49:57Z) as older than the newest commit touching PowerShell files (`489e77bf5`, 05:54:50Z). That commit changes one test file (`Invoke-ReleaseTagPush.Resume.Tests.ps1`, the ED5 test) and no production file. This selection run refreshes the report at the head.

Output Summary:
- Invoke-PoshQCParallelTest: workers=7; wall-clock 157.23 s; every shard exited 0. Two earlier launches ended with exit 75 (machine lock held by other worktrees) and one with exit 1 because the test paths were passed comma-joined; none of them started a shard.
- Tests (artifacts/pester/pester-junit.xml): 104 total; 104 passed; 0 failed; 0 errors.
- Per-file line coverage (artifacts/pester/powershell-coverage.xml):
  - scripts/ci/Wait-PinnedMcpServerVersion.ps1: 51 covered, 4 missed (lines 265, 266, 267, 269) = 92.73%
  - scripts/dev-tools/Invoke-ReleaseTagPush.ps1: 105 covered, 2 missed (lines 80, 81) = 98.13%
  - scripts/dev-tools/Invoke-ReleaseVerification.ps1: 32 covered, 0 missed = 100.00%
- These equal the final-QC full-run figures in `final-qc-pester.2026-12-05T05-50.md` exactly.
- The root counter of this selection report (188 covered, 51199 missed) is not a repo-wide figure. The repo-wide figure stays the final-QC full-run value, 96.97% (49831 covered, 1556 missed).
