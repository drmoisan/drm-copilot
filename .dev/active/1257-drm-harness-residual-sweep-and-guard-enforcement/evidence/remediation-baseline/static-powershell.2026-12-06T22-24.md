# Remediation Static Baseline - PowerShell [P0-T1]

Timestamp: 2026-12-06T22-24
Command: sh SCRATCH/issue-1257-cycle1-static-ps.sh (PowerShell 7: Import-Module scripts/powershell/PoshQC/PoshQC.psd1; Invoke-PoshQCFormat -Root <worktree> with a non-writing -WriteFile seam that records each file the formatter would change; Invoke-PoshQCAnalyze -Root <worktree> with scripts/powershell/PoshQC/settings/pssa.settings.psd1; Invoke-PoshQCLeakScan -Root <worktree>)
EXIT_CODE: 0
Output Summary: Unchanged tree at the start of remediation cycle 1. Format check exit 0, drift count 0. Analyzer exit 0, finding count 0 (one informational warning that the scan folder `tests/powershell` named in config/poshqc-scan.json does not exist and is skipped). Leak scan PASS: "Leak scan: 979 files, 81 findings, 79 exempt, 2 allowlisted, 0 failures."

| Step | Exit code | Count |
| --- | --- | --- |
| Invoke-PoshQCFormat (drift check) | 0 | 0 files with drift |
| Invoke-PoshQCAnalyze | 0 | 0 findings |
| Invoke-PoshQCLeakScan | 0 | 0 failures (81 findings: 79 exempt, 2 allowlisted) |
