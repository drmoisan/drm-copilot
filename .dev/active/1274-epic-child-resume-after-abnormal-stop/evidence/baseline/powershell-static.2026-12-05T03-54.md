# PowerShell Static Baseline (P0-T2)

Timestamp: 2026-12-05T03-54
Command: sh SCRATCH/issue-1274-static.sh SCRATCH/issue-1274-p0-static.txt (pwsh 7: Invoke-Formatter -ScriptDefinition <LF-normalized content> -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1 compared with the content, no write; Invoke-ScriptAnalyzer -Path <file> -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1)
EXIT_CODE: 0
Output Summary:

| File | Formatter (check-only) drift | PSScriptAnalyzer findings |
|---|---|---|
| `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` | 0 | 0 |
| `.claude/hooks/enforce-orchestration-preimplementation-gate-epic-scope.ps1` | 0 | 0 |
| `.claude/hooks/validate-orchestrator-output-owner-pass-down.ps1` | 0 | 0 |
| `.claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.Stages.ps1` | 0 | 0 |

- Totals: formatter drift 0 files; PSScriptAnalyzer 0 findings.
- The formatter step is check-only (it compares the formatted text and writes nothing); `git status --porcelain` was empty after the run.
