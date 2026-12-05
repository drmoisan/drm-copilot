# Final QC Static: PowerShell (P3-T1), loop pass 3

Timestamp: 2026-12-05T03-21
Command: sh SCRATCH/issue-1272-ps-static.sh (runs pwsh -NoProfile -File SCRATCH/issue-1272-ps-static.ps1 -Root <worktree>; imports scripts/powershell/PoshQC/PoshQC.psd1; step 1 Invoke-PoshQCFormat with a -GetFileList seam returning the three files and a non-writing -WriteFile seam; step 2 Invoke-ScriptAnalyzer -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1 per file)
EXIT_CODE: 0
Output Summary:
- Restart reason: the [P3-T5] pass 1 per-file branch drop of push-down-privacy-guard.ts (final-qc-jest-extension.2026-12-05T03-21.md), fixed in its Jest test.
- Files: scripts/ci/PushDownPrivacyScan.psm1, tests/scripts/ci/PushDownPrivacyScan.Tests.ps1, tests/scripts/ci/PushDownPrivacy.RepoGate.Tests.ps1
- Step 1 format check (Invoke-PoshQCFormat, non-writing seam): exit 0; finding count (Formatted: lines) 0; Already formatted: 3
- Step 2 PSScriptAnalyzer: exit 0; finding count 0
- Result: no file needs formatting; zero analyzer findings.
