# Static Baseline - PowerShell [P0-T2]

Timestamp: 2026-12-06T20-25
Command: sh SCRATCH/issue-1257-static-ps.sh (PowerShell 7: Import-Module scripts/powershell/PoshQC/PoshQC.psd1; Invoke-PoshQCFormat -Root <worktree> with a non-writing -WriteFile seam that records each file the formatter would change; Invoke-PoshQCAnalyze -Root <worktree>, which runs Invoke-ScriptAnalyzer with scripts/powershell/PoshQC/settings/pssa.settings.psd1)
EXIT_CODE: 0
Output Summary: Format check exit 0, 0 files would be reformatted. Analyzer exit 0, 0 findings. Observed on the child branch at the integration tip (HEAD = merge base).

| Step | Command | Exit code | Finding count |
| --- | --- | --- | --- |
| Format check | Invoke-PoshQCFormat -Root <worktree> (non-writing seam) | 0 | 0 files with format drift |
| Lint | Invoke-PoshQCAnalyze -Root <worktree> (pssa.settings.psd1) | 0 | 0 analyzer findings |
| Type check | not applicable (PowerShell has no type checker in the toolchain) | - | - |
