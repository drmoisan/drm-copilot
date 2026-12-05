# Baseline: PoshQC format (P0-T1a)

Timestamp: 2026-12-04T12-59
Command: sh SCRATCH/issue-723-p0-static.sh (pwsh -NoProfile -File SCRATCH/issue-723-static.ps1: Import-Module scripts/powershell/PoshQC/PoshQC.psd1; Invoke-PoshQCFormat with a -GetFileList seam limited to the eight files below and a non-writing -WriteFile seam; git status --porcelain captured before and after)
EXIT_CODE: 0
Output Summary:
- Files: 8 (scripts/dev-tools/Invoke-ReleaseTagPush.ps1, scripts/dev-tools/Invoke-ReleaseVerification.ps1, scripts/dev-tools/Invoke-ReleaseVerificationHelpers.ps1, tests/scripts/workflows/PublishExtensionWorkflow.Tests.ps1, tests/scripts/workflows/PublishMcpNpmWorkflow.Tests.ps1, tests/scripts/dev-tools/Invoke-ReleaseTagPush.Tests.ps1, tests/scripts/dev-tools/Invoke-ReleaseTagPushCallSiteBudgets.Tests.ps1, tests/scripts/dev-tools/Invoke-ReleaseVerification.Tests.ps1)
- Drift count (Formatted: log lines): 0
- git status --porcelain identical before and after: True
- Pre-existing findings: none
