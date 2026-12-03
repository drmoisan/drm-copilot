# Final-QC static artifact: PowerShell (second remediation)

Timestamp: 2026-12-03T20-31
Command: mcp run_poshqc_format (scan folder tests/scripts/workflows); Invoke-ScriptAnalyzer -Recurse over tests/scripts/workflows with pssa.settings.psd1 via sh script under SCRATCH
EXIT_CODE: 0
Output Summary:
- Format step (MCP, no check mode): ok true, 0 tracked-file changes. Porcelain status of the tracked tree (untracked excluded) before: 0 entries; after: 0 entries, identical.
- Analysis step (direct Invoke-ScriptAnalyzer): exit 0, 0 findings.
- Type check: not applicable to PowerShell.
- One clean pass, no restart.
