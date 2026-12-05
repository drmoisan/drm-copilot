# Remediation Baseline: PowerShell static (R2 P0-T1)

Timestamp: 2026-12-05T08-03
Plan: remediation-plan.2026-12-05T07-21.md
Command: sh SCRATCH/issue-1272-r2-ps-static.sh scripts/ci/PushDownPrivacyScan.psm1,tests/scripts/ci/PushDownPrivacyScan.Tests.ps1 (runs pwsh -NoProfile -File SCRATCH/issue-1272-r2-ps-static.ps1 under a 150-second timeout, up to 3 attempts on exit 124; imports scripts/powershell/PoshQC/PoshQC.psd1; step 1 Invoke-PoshQCFormat with a -GetFileList seam returning the two files and a non-writing -WriteFile seam, findings read as the count of Formatted: log lines; step 2 Invoke-ScriptAnalyzer -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1 per file)
EXIT_CODE: 0
Output Summary:
- Files: scripts/ci/PushDownPrivacyScan.psm1, tests/scripts/ci/PushDownPrivacyScan.Tests.ps1
- Attempt 1: format step exit 0 (Formatted: 0, Already formatted: 2); the analyzer step threw "Object reference not set to an instance of an object." (analyzer exit 1, no findings reported) and the process ended at the timeout (attempt exit 124), so the wrapper retried.
- Attempt 2 (recorded result): step 1 format check exit 0, finding count (Formatted: lines) 0, Already formatted: 2; step 2 PSScriptAnalyzer exit 0, finding count 0; script exit 0.
- No file was written by the format step (the WriteFile seam is a no-op).
