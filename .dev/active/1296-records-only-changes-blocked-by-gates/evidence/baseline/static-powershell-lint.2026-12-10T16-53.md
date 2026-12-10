# Static Baseline: PowerShell Lint

Timestamp: 2026-12-10T16-53
Command: pwsh -NoProfile -File SCRATCH/issue-1296-static.ps1 -Root <worktree> -FileList <changed-existing set> (Invoke-ScriptAnalyzer -Path <file> -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1)
EXIT_CODE: 0
Output Summary:
- .claude/hooks/enforce-orchestration-preimplementation-gate.ps1: findings=0
- .codex/hooks/enforce-orchestration-preimplementation-gate.ps1: findings=0
- .claude/hooks/enforce-model-routing-receipt.ps1: findings=0
- .claude/lib/review-verdict/ReviewVerdictEligibility.psm1: findings=0
- .claude/hooks/hook-docs-only-diff.ps1: findings=0
- .codex/hooks/hook-docs-only-diff.ps1: findings=0
- .claude/hooks/enforce-pr-author-skill.docs-only.ps1: findings=0
- .claude/hooks/enforce-pr-author-skill.ps1: findings=0
- Total findings: 0.
