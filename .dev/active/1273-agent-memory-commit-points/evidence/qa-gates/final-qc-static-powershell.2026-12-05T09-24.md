# final-qc-static-powershell

Timestamp: 2026-12-05T09-24
Command: Invoke-Formatter (check, no write) and Invoke-ScriptAnalyzer -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1 per file, via SCRATCH/static-ps.ps1 over every .ps1, .psm1, and .psd1 file changed or added on the branch since the merge base with origin/main (55 files)
EXIT_CODE: 0
Output Summary:
- Step 1 format: command Invoke-Formatter compared with the file text; exit 0; files 55; drift count 0.
- Step 2 lint: command Invoke-ScriptAnalyzer -Severity Error,Warning,Information; exit 0; files 55; finding count 0.
- Step 3 type check: not applicable to PowerShell.
- Baseline comparison (P0-T1 static-powershell-format and -lint, 32 files, 0 and 0): no finding beyond the baseline.
