# Static Baseline: PowerShell Leak Scan (P0-T1)

Timestamp: 2026-11-29T03-27
Command: pwsh (sh launcher under SCRATCH): Import-Module ./scripts/powershell/PoshQC/PoshQC.psd1; Invoke-PoshQCLeakScan -Root <worktree root>
EXIT_CODE: 0
Output Summary:
- Leak scan: 934 files, 80 findings, 78 exempt, 2 allowlisted, 0 failures.
- Finding count (failures): 0.
- Informational: the configured scan folder tests/powershell does not exist and was skipped by the scan.
