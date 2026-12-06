# Baseline: PowerShell analyzer ([P0-T1])

Timestamp: 2026-12-06T08-41
Command: sh SCRATCH/exec/issue-1256-ps.sh (Invoke-PoshQCAnalyze over the scan folders `scripts` and `tests/scripts` with scripts/powershell/PoshQC/settings/pssa.settings.psd1)
EXIT_CODE: 0
Output Summary:
- ANALYZE_FINDINGS=0 (Invoke-PoshQCAnalyze completed without throwing; it throws on any finding).
- Finding count: 0.
