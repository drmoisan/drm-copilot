# Baseline: PowerShell format check ([P0-T1])

Timestamp: 2026-12-06T08-41
Command: sh SCRATCH/exec/issue-1256-ps.sh (PowerShell 7 imports the branch-current scripts/powershell/PoshQC/PoshQC.psm1 and runs Invoke-PoshQCFormat over the existing PoshQC scan folders `scripts` and `tests/scripts`, with an injected -WriteFile that records the files the formatter would rewrite instead of writing them)
EXIT_CODE: 0
Output Summary:
- FORMAT_WOULD_CHANGE=0 (no file would be reformatted).
- Finding count: 0.
- The scan folder `tests/powershell` of config/poshqc-scan.json does not exist in the tree and was skipped.
- The MCP PoshQC tools return no output (execution-environment brief), so the module was run directly.
