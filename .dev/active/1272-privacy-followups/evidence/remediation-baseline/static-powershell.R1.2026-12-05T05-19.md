# Remediation Baseline: PowerShell static (R1 P0-T1)

Timestamp: 2026-12-05T05-18
Plan: remediation-plan.2026-12-05T04-34.md
Command: sh SCRATCH/issue-1272-r1-ps-static.sh scripts/ci/PushDownPrivacyScan.psm1,tests/scripts/ci/PushDownPrivacyScan.Tests.ps1 (runs pwsh -NoProfile -File SCRATCH/issue-1272-r1-ps-static.ps1; imports scripts/powershell/PoshQC/PoshQC.psd1; step 1 Invoke-PoshQCFormat with a -GetFileList seam returning the two files and a non-writing -WriteFile seam; step 2 Invoke-ScriptAnalyzer -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1 per file)
EXIT_CODE: 0
Output Summary:
- Files: scripts/ci/PushDownPrivacyScan.psm1, tests/scripts/ci/PushDownPrivacyScan.Tests.ps1
- Step 1 format check (Invoke-PoshQCFormat, non-writing seam): exit 0; finding count (Formatted: lines) 0; Already formatted: 2
- Step 2 PSScriptAnalyzer: exit 0; finding count 0
- No file was written by the format step (the WriteFile seam is a no-op).
