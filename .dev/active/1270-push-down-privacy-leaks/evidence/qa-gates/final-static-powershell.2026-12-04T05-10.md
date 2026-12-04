# Final QC Static: PowerShell

Timestamp: 2026-12-04T05-10
Command: sh SCRATCH/issue-1270-ps2.sh SCRATCH/final-ps.txt (Invoke-PoshQCFormat with a non-writing -WriteFile seam, then Invoke-ScriptAnalyzer per file with scripts/powershell/PoshQC/settings/pssa.settings.psd1 under a timeout); per-file analyzer retry loop over the same list; pwsh SCRATCH/issue-1270-leak.ps1 (Invoke-PoshQCLeakScan -Root)
EXIT_CODE: 0
Output Summary:
- Files: the 19 PowerShell files that differ from the merge base of origin/main and HEAD (git diff --name-only, .ps1/.psm1/.psd1)
- format (PoshQC format check-only): EXIT_CODE 0; drift 0 ("Formatted:" lines 0); no file written
- lint (PSScriptAnalyzer): findings 0 across the 19 files. In two sequential passes the analyzer process timed out (exit 124) on one or two of the four TestCadenceDiagnostic.psm1 copies, and a single-process pass hit "Object reference not set to an instance of an object" inside Invoke-ScriptAnalyzer; this is the known intermittent PSScriptAnalyzer 1.25 null-reference and hang behavior on this host. The per-file retry loop then analyzed all 19 files with exit 0 in 1 to 2 seconds each, including all four TestCadenceDiagnostic.psm1 copies; the file text is a comment-only change relative to the Phase 0 baseline, which analyzed clean.
- type check: not applicable to PowerShell
- Invoke-PoshQCLeakScan: EXIT_CODE 0; "Leak scan: 957 files, 80 findings, 78 exempt, 2 allowlisted, 0 failures."
