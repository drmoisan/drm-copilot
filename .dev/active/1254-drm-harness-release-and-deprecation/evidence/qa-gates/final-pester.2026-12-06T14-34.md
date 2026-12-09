# Final QC: Pester Gate

Timestamp: 2026-12-06T14-34
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester (one full Invoke-PoshQCParallelTest, 8 workers, coverage on, integration and golden lanes excluded by the launcher)
EXIT_CODE: 0
Pass type: full
Tier: CURRENT
Restart reason: none
Trigger files: none
Duration seconds: 843
Output Summary:
- 33951 test cases, 33933 passed, 0 failed, 18 skipped (same 18 skips as the baseline); the merged JUnit and coverage files were written (launcher exit 0).
- Baseline comparison (Phase 0 baseline pester artifact): tests 33934 to 33951 (+17: 11 floor cases, 5 workflow cases, 1 needs case); failures 4 to 0 (the 4 baseline failures were release-surface tests fixed by the sweep); no new failing test.
- Repo-wide line coverage: 97.04% (51422 of 52992 lines), baseline 97.04% (51409 of 52978): no drop.
- scripts/dev-tools/Invoke-ReleaseReconciliation.ps1: 90.7% (39 of 43 lines), baseline 89.66%: above the baseline and above 85%.
- Other changed release files: Invoke-FullRelease.ps1 91.35% (baseline 91.35%), SideloadedExtensionPublish.psm1 97.86% (97.86%), Publish-DrmHarnessExtension.ps1 93.97% (93.97%, renamed from the old file name), Invoke-ReleaseVerification.ps1 100% (100%).
- Pending-integration deselections: none. No test failed in a file owned by another surface.
