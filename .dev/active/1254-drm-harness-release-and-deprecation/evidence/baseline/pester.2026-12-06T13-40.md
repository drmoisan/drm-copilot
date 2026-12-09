# Phase 0 Baseline: Pester Gate

Timestamp: 2026-12-06T13-40
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester (one Invoke-PoshQCParallelTest, 8 workers, integration and golden lanes excluded by the launcher, coverage on)
EXIT_CODE: 1
Pass type: full
Tier: CURRENT
Restart reason: none
Trigger files: none
Duration seconds: 800
Output Summary:
- 33934 test cases, 33912 passed, 4 failed, 18 skipped (summed from the 8 shard JUnit files; shards 2, 6, 7 exited 1, so the launcher wrote no merged artifact).
- Repo-wide line coverage merged across the 8 shard coverage files (a line is covered when any shard covers it): 97.04% (51409 of 52978 lines, 515 files).
- scripts/dev-tools/Invoke-ReleaseReconciliation.ps1: 89.66% (26 of 29 lines).
- Other release-surface files: Invoke-FullRelease.ps1 91.35%, SideloadedExtensionPublish.psm1 97.86%, Publish-DrmCopilotExtension.ps1 93.97%, Invoke-ReleaseVerification.ps1 100%.
- The 4 failures are all in release-surface-owned tests and are caused by the merged extension move (#1256) leaving release scripts on pre-rename tokens; this child's sweep owns and fixes them:
  - tests/scripts/dev-tools/publish-sideloaded-extension.Tests.ps1: AC05-PUBLISH-WHATIF-NOSEAMS and AC15-PUBLISH-INHERITED-WHATIF-NOSEAMS (expects drm-harness-*.vsix, module still emits drm-copilot-*.vsix)
  - tests/scripts/dev-tools/Invoke-MarketplacePublish.Tests.ps1: confirmed run opens a PR / bumps only the extension manifest (expects extensions/drm-copilot, script uses extensions/drm-harness)
  - tests/scripts/dev-tools/Invoke-FullRelease.Tests.ps1: confirmed run opens a PR / bumps both manifests (same cause)
