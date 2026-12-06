# Phase 0 Static Baseline: PowerShell

Timestamp: 2026-12-06T13-24
Command: sh SCRATCH/issue-1252-static.sh p0 -> pwsh -NoProfile -File SCRATCH/issue-1252-ps-static.ps1 (imports scripts/powershell/PoshQC/PoshQC.psd1; Invoke-PoshQCFormat -Root <worktree> -SettingsPath scripts/powershell/PoshQC/settings/pssa.settings.psd1 with a non-writing WriteFile seam that records each file the formatter would change (check mode); Invoke-PoshQCAnalyze -Root <worktree> -SettingsPath scripts/powershell/PoshQC/settings/pssa.settings.psd1)
EXIT_CODE: 0
Head: f1fd45a0877b48b035f22f6ef6063551f65e08d6
Output Summary: format check exit 0, 0 files would change (0 findings); Invoke-ScriptAnalyzer (via Invoke-PoshQCAnalyze, repo settings) exit 0, 0 findings.

| Step | Exit code | Findings |
| --- | --- | --- |
| Format check (Invoke-Formatter, check mode) | 0 | 0 |
| Invoke-ScriptAnalyzer (repo settings) | 0 | 0 |

