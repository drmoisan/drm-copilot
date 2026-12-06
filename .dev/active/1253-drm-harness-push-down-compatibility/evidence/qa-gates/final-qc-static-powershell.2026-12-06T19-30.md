Timestamp: 2026-12-06T19-30
Command: pwsh -NoProfile -File SCRATCH/issue-1253-static-ps.ps1 -ListFile <every tracked .ps1/.psm1 outside tests/fixtures> (Invoke-Formatter check against scripts/powershell/PoshQC/settings/pssa.settings.psd1, then Invoke-ScriptAnalyzer per file with the same settings)
EXIT_CODE: 0
Head: a824b30e77197f94720c332998e212b8ad7165cf
Output Summary: final QA pass 2 static stages for PowerShell: formatter check 0 files needing change; PSScriptAnalyzer 0 findings. The repository-wide pass raised one analyzer-internal exception on the unchanged file extensions/drm-harness/resources/powershell/PoshQC/PoshQC.psm1; the file re-analyzed alone with 0 tool errors and 0 findings (decision D11). Type check is not applicable to PowerShell.

| Step | Command | Exit | Findings |
| --- | --- | --- | --- |
| format | Invoke-Formatter check, every tracked .ps1/.psm1 outside tests/fixtures | 0 | 0 |
| lint | Invoke-ScriptAnalyzer per file, pssa.settings.psd1 | 0 (after the D11 single-file re-run) | 0 |
| type check | not applicable | N/A | - |
