# Static Baseline: PowerShell Format (check-only)

Timestamp: 2026-12-10T16-53
Command: pwsh -NoProfile -File SCRATCH/issue-1296-static.ps1 -Root <worktree> -FileList <changed-existing set> (Invoke-Formatter -ScriptDefinition <LF-normalized text> -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1, compared with the input; no file written)
EXIT_CODE: 0
Output Summary:
- .claude/hooks/enforce-orchestration-preimplementation-gate.ps1: differing=0
- .codex/hooks/enforce-orchestration-preimplementation-gate.ps1: differing=0
- .claude/hooks/enforce-model-routing-receipt.ps1: differing=0
- .claude/lib/review-verdict/ReviewVerdictEligibility.psm1: differing=0
- .claude/hooks/hook-docs-only-diff.ps1: differing=0
- .codex/hooks/hook-docs-only-diff.ps1: differing=0
- .claude/hooks/enforce-pr-author-skill.docs-only.ps1: differing=0
- .claude/hooks/enforce-pr-author-skill.ps1: differing=0
- Total differing files: 0 of 8. `git status --porcelain` before and after the run: identical (no file rewritten).
