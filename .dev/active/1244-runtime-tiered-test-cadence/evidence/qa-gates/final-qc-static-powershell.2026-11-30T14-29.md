# Final QC: PowerShell Static Loop (P11-T2, loop restart)

Timestamp: 2026-11-30T14-29
Command: SCRATCH/issue-1244-gate-ps2.ps1 (Invoke-PoshQCFormat over the whole root with a no-op -WriteFile seam; Invoke-ScriptAnalyzer with scripts/powershell/PoshQC/settings/pssa.settings.psd1 per file, retrying the intermittent engine exception; Invoke-PoshQCLeakScan -Root); scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check; run through SCRATCH/issue-1244-ps-loop-rerun.sh
EXIT_CODE: 0
Output Summary:
- Loop restart reason: after final-qc-static-powershell.2026-11-29T19-22.md and the Pester gate of P11-T5, PowerShell production files changed: the main block of `.agents/skills/test-execution-policy/scripts/Invoke-TestCadence.ps1` became `Invoke-TestCadenceMain` (regenerated to the `.claude` copy and its bundle, codex bundle copied), and `scripts/ci/Invoke-HarnessSelfTest.ps1` exits with the entry's return value directly, so that both new scripts meet the 90% new-code line coverage of the policy-audit template. The main sync also brought in main's PowerShell files.
- Run 2026-11-30T14-09-24 to 2026-11-30T14-14-28 (clock reads).
- Format: exit 0; 0 `Formatted:` lines; 1964 files print `Already formatted:`.
- Analyze: exit 0; 1954 files; 0 findings; 0 retries.
- Leak scan: exit 0; `Leak scan: 952 files, 80 findings, 78 exempt, 2 allowlisted, 0 failures.`
- Harness generation -Check: exit 0; `harness-generation: no drift`.
