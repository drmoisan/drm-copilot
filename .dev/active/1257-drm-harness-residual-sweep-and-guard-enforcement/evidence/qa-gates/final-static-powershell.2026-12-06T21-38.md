# Final Static - PowerShell [P4-T1]

Timestamp: 2026-12-06T21-38
Command: sh SCRATCH/issue-1257-static-ps.sh (Invoke-PoshQCFormat -Root <worktree> with a non-writing -WriteFile seam; Invoke-PoshQCAnalyze -Root <worktree> with scripts/powershell/PoshQC/settings/pssa.settings.psd1)
EXIT_CODE: 0
Output Summary: Format check exit 0, 0 files with drift; analyzer exit 0, 0 findings. Matches the P0-T2 baseline (static-powershell.2026-12-06T20-25.md: 0 and 0); no step changed a file, so no restart.

| Step | Exit code | Finding count | Baseline |
| --- | --- | --- | --- |
| Format check | 0 | 0 | 0 |
| Lint (PSScriptAnalyzer) | 0 | 0 | 0 |
| Type check | - | not applicable | - |
