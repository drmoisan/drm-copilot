# Static Baseline: Physical Line Counts

Timestamp: 2026-12-10T16-53
Command: @(Get-Content -LiteralPath <file>).Count per PowerShell file (SCRATCH/issue-1296-static.ps1); wc -l for both core.json manifests
EXIT_CODE: 0
Output Summary:
- .claude/hooks/enforce-orchestration-preimplementation-gate.ps1: 501
- .codex/hooks/enforce-orchestration-preimplementation-gate.ps1: 497 (pinned at or below 500)
- .claude/hooks/enforce-model-routing-receipt.ps1: 441
- .claude/lib/review-verdict/ReviewVerdictEligibility.psm1: 517
- .claude/hooks/hook-docs-only-diff.ps1: 515
- .codex/hooks/hook-docs-only-diff.ps1: 515
- .claude/hooks/enforce-pr-author-skill.docs-only.ps1: 225
- .claude/hooks/enforce-pr-author-skill.ps1: 366
- extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json: 541
- extensions/drm-harness/resources/codex-and-agents-customizations/pack-manifests/core.json: 315
