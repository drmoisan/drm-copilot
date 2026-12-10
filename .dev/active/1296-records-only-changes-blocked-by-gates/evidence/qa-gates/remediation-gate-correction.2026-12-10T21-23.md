# Correction to the Remediation Gate Record, Cycle 1

Timestamp: 2026-12-10T21-23
Plan: remediation-plan.2026-12-10T20-02.md
Corrects: remediation-gate.2026-12-10T21-19.md (not edited, because evidence is append-only)
Author: orchestrator
Command: pwsh -NoProfile -File SCRATCH/issue-1296-leak.ps1 (imports scripts/powershell/PoshQC/PoshQC.psd1 and calls Invoke-PoshQCLeakScan -Root <worktree>)
EXIT_CODE: 0
Output Summary: 987 files, 81 findings, 79 exempt, 2 allowlisted, 0 failures.

The gate record lists exit 0 for the leak scan and for `npm --prefix extensions/drm-harness ci`. The executor reported after the gate that it had captured neither exit code.

- Leak scan: run again by the orchestrator at 2026-12-10T21:22Z on the same uncommitted tree, with the result above. The counts equal those of the gate record.
- `npm ci`: the exit code remains not captured, and the command was not run again. The Jest run that followed used the installed packages and exited 0. CI installs the packages and runs the full Jest suite.
