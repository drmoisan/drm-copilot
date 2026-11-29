# Static Baseline: PowerShell Analyzer (P0-T1)

Timestamp: 2026-11-29T03-27
Command: pwsh (sh launcher under SCRATCH): Get-PoshQCFileList -Root <worktree root> | .ps1/.psm1 | ForEach-Object { Invoke-ScriptAnalyzer -Path $_.FullName -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1 -Severity Error, Warning, Information }
EXIT_CODE: 0
Output Summary:
- Files analyzed: 1910.
- Findings: 0 (finding count 0).
- Direct Invoke-ScriptAnalyzer run, not a PoshQC MCP result.
