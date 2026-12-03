# PowerShell static baseline

Timestamp: 2026-12-03T17-51
Command: mcp run_poshqc_format (scan folder tests/scripts/workflows); Invoke-ScriptAnalyzer -Recurse over tests/scripts/workflows with pssa.settings.psd1 via sh script under SCRATCH
EXIT_CODE: 0
Output Summary:
- Format step (MCP, no check mode): ok true, exit 0, 0 tracked-file changes. Porcelain status of the tracked tree before: only the untracked feature folder; after: identical.
- Analysis step (direct Invoke-ScriptAnalyzer): exit 0, 0 findings.
