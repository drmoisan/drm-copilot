# Final QC: PowerShell Static Loop (P11-T2)

Timestamp: 2026-11-29T19-22
Command: sh SCRATCH/issue-1244-gate-static2.sh, PowerShell steps: Invoke-PoshQCFormat with a no-op -WriteFile seam (non-writing); Invoke-ScriptAnalyzer per file with scripts/powershell/PoshQC/settings/pssa.settings.psd1; Invoke-PoshQCLeakScan -Root; pwsh scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check
EXIT_CODE: 0
Output Summary:
- Step 1 format: `Invoke-PoshQCFormat` (non-writing), exit 0, 0 `Formatted:` lines, 1961 `Already formatted:` lines; finding count 0.
- Step 2 analyze: `Invoke-ScriptAnalyzer` over 1951 `.ps1` and `.psm1` files, exit 0, 0 engine retries, finding count 0.
- Step 3 leak scan: `Invoke-PoshQCLeakScan`, exit 0, "Leak scan: 949 files, 80 findings, 78 exempt, 2 allowlisted, 0 failures."; failure count 0.
- Step 4 generator check: `Invoke-HarnessGeneration.ps1 -Check`, exit 0, "harness-generation: no drift"; drift count 0.
- One clean pass with no rewriting step, so no restart was needed.
