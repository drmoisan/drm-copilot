# Static Baseline: PowerShell Format (P0-T1)

Timestamp: 2026-11-29T03-27
Command: pwsh (sh launcher under SCRATCH): Import-Module ./scripts/powershell/PoshQC/PoshQC.psd1; Invoke-PoshQCFormat -Root <worktree root> -WriteFile { param([string] $Path, [string] $Content) } -Logger <collecting logger> (whole root, as the CI step `poshqc / PowerShell QC static` runs it; the -WriteFile seam is a no-op, so no file is written)
EXIT_CODE: 0
Output Summary:
- Formatted: lines: 0 (finding count 0).
- Already formatted: lines: 1920.
- git status --porcelain after the run lists no changed tracked path.
- Note: the first attempt passed -ScanFolders from config/poshqc-scan.json and threw because the configured folder tests/powershell does not exist; the recorded run uses the whole root, matching CI.
