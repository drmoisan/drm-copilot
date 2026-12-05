# PowerShell Static Remediation Baseline (P0-T1)

Timestamp: 2026-12-05T12-23
Plan: remediation-plan.2026-12-05T11-32.md
Command: sh SCRATCH/issue-1274-static.sh SCRATCH/issue-1274-r1-list.txt (pwsh 7: Invoke-Formatter -ScriptDefinition <LF-normalized content> -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1 compared with the content, no write; Invoke-ScriptAnalyzer -Path <file> -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1); then sh SCRATCH/leak.sh (Import-Module scripts/powershell/PoshQC/PoshQC.psd1; Invoke-PoshQCLeakScan -Root <worktree>; per-file Get-PoshQCLeakFinding with a control probe)
EXIT_CODE: 0
Output Summary:

| File | Formatter (check-only) drift | PSScriptAnalyzer findings |
|---|---|---|
| `.claude/lib/child-recovery/ChildWorktreeRecovery.psm1` | 0 | 0 |
| `.claude/hooks/enforce-orchestration-preimplementation-gate-child-recovery.ps1` | 0 | 0 |
| `tests/scripts/claude-lib/child-recovery/ChildWorktreeRecovery.Tests.ps1` | 0 | 0 |
| `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-child-recovery.Tests.ps1` | 0 | 0 |
| `tests/scripts/claude-hooks/interrupted-child-scenario.Tests.ps1` | 0 | 0 |
| `tests/scripts/claude-runtime/child-worktree-resume-recovery-skill-contract.Tests.ps1` | 0 | 0 |

- Static step: exit 0; totals formatter drift 0 files, PSScriptAnalyzer 0 findings.
- `git status --porcelain` before and after the formatter step: identical (both empty).
- Leak scan: exit 0; `Leak scan: 965 files, 80 findings, 78 exempt, 2 allowlisted, 0 failures.`; control probe 1 finding (the zero per-file counts are not vacuous); per-file findings 0 for each of the four test files above that the scan covers and for `Invoke-ChildWorktreeRecovery.Tests.ps1`, `hook-epic-bound-child.Tests.ps1`, and `enforce-orchestration-preimplementation-gate.BoundChild.Tests.ps1`.

## Phase 0 Baseline Citation

No test suite runs in this cycle's Phase 0; the orchestration's `Phase 0 baseline` artifacts are cited.

| Artifact (greatest match) | Passed | Failed | Skipped | Repo-wide coverage |
|---|---|---|---|---|
| `evidence/baseline/pester-baseline.2026-12-05T04-11.md` | 32598 | 0 | 18 | line 96.96% (49803 covered, 1561 missed) |
| `evidence/baseline/pytest-baseline.2026-12-05T04-30.md` | 17146 | 0 | 6 | line 98.03%, branch 96.16% |

Both cited artifacts exist.
