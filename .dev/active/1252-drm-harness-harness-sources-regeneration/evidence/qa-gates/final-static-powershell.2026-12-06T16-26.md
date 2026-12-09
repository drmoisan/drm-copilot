# Final Static QC: PowerShell

Timestamp: 2026-12-06T16-19
Command: sh SCRATCH/issue-1252-static.sh p3 -> pwsh -NoProfile -File SCRATCH/issue-1252-ps-static.ps1 (Invoke-PoshQCFormat with a non-writing WriteFile seam, check mode; Invoke-PoshQCAnalyze with scripts/powershell/PoshQC/settings/pssa.settings.psd1); sh SCRATCH/issue-1252-pwsh.sh issue-1252-leak.ps1 (imports the branch-current scripts/powershell/PoshQC/PoshQC.psd1 and runs Invoke-PoshQCLeakScan -Root <worktree>)
EXIT_CODE: 0
Head: 7a2e16b34
Output Summary: format check exit 0, 0 files would change (no-change output: no file recorded by the write seam); Invoke-ScriptAnalyzer exit 0, 0 findings; Invoke-PoshQCLeakScan exit 0, "Leak scan: 979 files, 81 findings, 79 exempt, 2 allowlisted, 0 failures." (one configuration warning: scan folder tests/powershell does not exist and is skipped).

| Step | Exit code | Findings |
| --- | --- | --- |
| Format check (Invoke-Formatter, check mode) | 0 | 0 |
| Invoke-ScriptAnalyzer (repo settings) | 0 | 0 |
| Invoke-PoshQCLeakScan -Root | 0 | 0 failures |

