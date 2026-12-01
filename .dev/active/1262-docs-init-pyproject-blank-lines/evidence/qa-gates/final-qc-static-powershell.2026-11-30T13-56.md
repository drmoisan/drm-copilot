# Final QC static - PowerShell (P2-T1)

Timestamp: 2026-11-30T13-56
Command: mcp run_poshqc_format (scan folders .claude/lib/docs and tests/scripts/claude-lib/docs); SCRATCH/issue-1262-static.sh (Invoke-Formatter drift check, then Invoke-ScriptAnalyzer with scripts/powershell/PoshQC/settings/pssa.settings.psd1, on the five changed files)
EXIT_CODE: 0
Output Summary: One pass with no change and no failure, so the loop did not restart. There is no type checker for PowerShell.

| Step | Command | Exit code | Finding count |
|---|---|---|---|
| format (write) | run_poshqc_format over the two folders | 0 | 0 files changed (git status porcelain unchanged: no modified path beyond the committed five) |
| format check | Invoke-Formatter drift check | 0 | FORMAT_DRIFT_COUNT=0 |
| lint | Invoke-ScriptAnalyzer (Error, Warning, Information) | 0 | PSSA_FINDING_COUNT=0 |

Files checked: both DocsProfileSourceRoot.psm1 copies, DocsProfileSourceRoot.Tests.ps1, DocsProfileCommands.Tests.ps1, Invoke-DocsCommand.Tests.ps1. The format check reports no change on the last pass.
