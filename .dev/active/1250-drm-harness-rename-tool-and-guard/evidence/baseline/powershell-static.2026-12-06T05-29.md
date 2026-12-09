# PowerShell Static Baseline ([P0-T1])

Timestamp: 2026-12-06T05-29
Command: sh SCRATCH/issue-1250-static.sh SCRATCH/issue-1250-p0-static.txt (pwsh 7: for every tracked `.ps1`/`.psm1` under `scripts/` and `tests/`, `Invoke-Formatter -ScriptDefinition <LF-normalized text> -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1` compared in memory with the file text, writing nothing; then `Invoke-ScriptAnalyzer -Path <file> -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1` per file)
EXIT_CODE: 0
Output Summary:
- Files scanned: 1066
- Format: 0 differing files
- Analyzer: 0 findings
- Scope note: no existing PowerShell production file is in scope; the five new production files have no pre-change state.
