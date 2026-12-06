# Phase 0 Baseline: Pester Gate

Timestamp: 2026-12-06T13-34
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester (full suite, one Invoke-PoshQCParallelTest with coverage; run through sh SCRATCH/issue-1252-pester.sh p0)
EXIT_CODE: 1
Head: f1fd45a0877b48b035f22f6ef6063551f65e08d6
Pass type: full
Tier: CURRENT
Output Summary: launcher attempts: 2026-12-06T13-32 exit 75 (queue timeout: lock held by another worktree's pester suite), 2026-12-06T13-34 attempt 1 exit 75 and attempt 2 exit 75 (queue timeouts, recorded, not failures), attempt 3 ran to completion at 2026-12-06T13-51 with exit 1 (8 shards; wall-clock 782 s). Counts: 33934 test cases, 33912 passed, 4 failed, 18 skipped or not run. The 4 failures are pre-existing on the unchanged head and lie in files owned by other rename surfaces (tests/scripts/dev-tools/publish-sideloaded-extension.Tests.ps1: extension surface; tests/scripts/dev-tools/Invoke-MarketplacePublish.Tests.ps1 and Invoke-FullRelease.Tests.ps1: release surface). Because the run was not fully green, Invoke-PoshQCParallelTest wrote no merged artifacts/pester/pester-junit.xml or powershell-coverage.xml; the counts are read from the eight shard JUnit files under artifacts/pester/parallel/shard-<i>/, and coverage from the eight shard coverage reports merged in memory with Merge-PoshQCCoverageReport (SCRATCH/issue-1252-pester-shards.ps1). Repo-wide line coverage 97.04% (51409/52978 lines, 515 files). Per-file line coverage of every production PowerShell file the P0-T2 report lists is in the table below (test files are outside the coverage population; bundle copies under extensions/drm-harness/resources/ and .psd1 manifests are not in the population).

## Shard Aggregate and Per-File Coverage


SHARDS=8 TESTS_TOTAL=33934 PASSED=33912 FAILED=4 SKIPPED_OR_NOTRUN=18
FAILED_CASE: tests/scripts/dev-tools/publish-sideloaded-extension.Tests.ps1 :: publish-sideloaded-extension.ps1 entry point - real orchestrator.AC05-PUBLISH-WHATIF-NOSEAMS makes no state-changing seam call under -WhatIf
FAILED_CASE: tests/scripts/dev-tools/publish-sideloaded-extension.Tests.ps1 :: publish-sideloaded-extension.ps1 entry point - real orchestrator.AC15-PUBLISH-INHERITED-WHATIF-NOSEAMS makes no state-changing seam call under an inherited WhatIfPreference
FAILED_CASE: tests/scripts/dev-tools/Invoke-MarketplacePublish.Tests.ps1 :: Invoke-MarketplacePublish.ps1 - Invoke-MarketplacePublishGuarded.confirmed run opens a PR.bumps only the extension manifest and opens a PR against main
FAILED_CASE: tests/scripts/dev-tools/Invoke-FullRelease.Tests.ps1 :: Invoke-FullRelease.ps1 - Invoke-FullReleaseGuarded.confirmed run opens a PR.bumps both manifests and opens a PR against main
REPO_LINE_COVERAGE=97.04% (51409/52978) merged from 8 shard reports
COVERAGE_FILES=515

| File | Line coverage | Covered/Total |
| --- | --- | --- |
| `.claude/hooks/enforce-pr-author-skill-helpers.ps1` | 97.73% | 129/132 |
| `.claude/hooks/enforce-pr-author-skill.ps1` | 91.23% | 52/57 |
| `.claude/hooks/enforce-promotion-mcp-only.ps1` | 92.42% | 61/66 |
| `.claude/hooks/enforce-test-execution-policy.ps1` | 91.67% | 121/132 |
| `.claude/hooks/validate-executor-output.ps1` | 100.00% | 167/167 |
| `.claude/lib/discovery-validation/DiscoveryAuthority.psd1` | not in coverage population | - |
| `.claude/lib/discovery-validation/DiscoveryCapability.psm1` | 99.48% | 193/194 |
| `.claude/lib/discovery-validation/DiscoveryObservation.psm1` | 100.00% | 65/65 |
| `.claude/lib/discovery-validation/DiscoveryToolRouting.psm1` | 98.59% | 70/71 |
| `.claude/lib/docs/DocsReceipt.psm1` | 100.00% | 95/95 |
| `.claude/lib/orchestrator-state/OrchestratorState.psm1` | 100.00% | 113/113 |
| `.claude/lib/orchestrator-state/OrchestratorStateRoutingMatrix.psm1` | 100.00% | 74/74 |
| `.codex/hooks/enforce-epic-child-worktree-binding.ps1` | 95.78% | 159/166 |
| `.codex/hooks/enforce-epic-planning-only.ps1` | 95.93% | 165/172 |
| `.codex/hooks/enforce-epic-wave-barrier.ps1` | 95.89% | 140/146 |
| `.codex/hooks/enforce-promotion-mcp-only.ps1` | 100.00% | 71/71 |
| `.codex/hooks/enforce-test-execution-policy.ps1` | 98.54% | 135/137 |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-pr-author-skill-helpers.ps1` | not in coverage population | - |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-pr-author-skill.ps1` | not in coverage population | - |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-promotion-mcp-only.ps1` | not in coverage population | - |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-test-execution-policy.ps1` | not in coverage population | - |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/validate-executor-output.ps1` | not in coverage population | - |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/discovery-validation/DiscoveryAuthority.psd1` | not in coverage population | - |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/discovery-validation/DiscoveryCapability.psm1` | not in coverage population | - |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/discovery-validation/DiscoveryObservation.psm1` | not in coverage population | - |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/discovery-validation/DiscoveryToolRouting.psm1` | not in coverage population | - |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/docs/DocsReceipt.psm1` | not in coverage population | - |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/orchestrator-state/OrchestratorState.psm1` | not in coverage population | - |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/orchestrator-state/OrchestratorStateRoutingMatrix.psm1` | not in coverage population | - |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-epic-child-worktree-binding.ps1` | not in coverage population | - |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-epic-planning-only.ps1` | not in coverage population | - |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-epic-wave-barrier.ps1` | not in coverage population | - |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-promotion-mcp-only.ps1` | not in coverage population | - |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-test-execution-policy.ps1` | not in coverage population | - |
| `extensions/drm-harness/resources/lib/discovery-validation/DiscoveryAuthority.psd1` | not in coverage population | - |
| `extensions/drm-harness/resources/lib/discovery-validation/DiscoveryCapability.psm1` | not in coverage population | - |
| `extensions/drm-harness/resources/lib/discovery-validation/DiscoveryObservation.psm1` | not in coverage population | - |
| `extensions/drm-harness/resources/lib/discovery-validation/DiscoveryToolRouting.psm1` | not in coverage population | - |

