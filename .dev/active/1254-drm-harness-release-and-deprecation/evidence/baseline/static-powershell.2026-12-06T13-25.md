# Phase 0 Static Baseline (PowerShell)

Timestamp: 2026-12-06T13-25
Command: sh SCRATCH/issue-1254-base-static.sh (Invoke-ScriptAnalyzer with scripts/powershell/PoshQC/settings/pssa.settings.psd1, Invoke-Formatter with the same settings, and scripts/dev-tools/run-actionlint.ps1 over each workflow)
EXIT_CODE: 0
Output Summary:
- Invoke-ScriptAnalyzer on scripts/dev-tools/Invoke-ReleaseReconciliation.ps1: exit 0, findings=0
- Invoke-Formatter on scripts/dev-tools/Invoke-ReleaseReconciliation.ps1: exit 0, output equals input (0 changes)
- run-actionlint.ps1 .github/workflows/publish-extension.yml: exit 0, findings=0
- run-actionlint.ps1 .github/workflows/publish-mcp-npm.yml: exit 0, findings=0
- run-actionlint.ps1 .github/workflows/verify-published-releases.yml: exit 0, findings=0
