# Final QC: PowerShell static ([P4-T1])

Timestamp: 2026-12-06T13-04
Command: pwsh -NoProfile -File SCRATCH/exec/issue-1256-psstatic.ps1 -Root <worktree> -Out <dir> (through SCRATCH/exec/issue-1256-static.sh in pass 4): Invoke-PoshQCFormat with a recording -WriteFile over `scripts` and `tests/scripts` (ED-2, ED-3), then Invoke-PoshQCAnalyze over the same folders with the repository settings
EXIT_CODE: 0
Output Summary:
- Head: 2d2e7c6531e571143bba475517bbce624a0af6ba (clean tree).
- Format: exit 0, FORMAT_WOULD_CHANGE=0 (no file would change).
- Analyze (PSScriptAnalyzer): exit 0, ANALYZE_FINDINGS=0.
- Type check: not applicable for PowerShell.
- New static findings against the Phase 0 baseline: 0.
