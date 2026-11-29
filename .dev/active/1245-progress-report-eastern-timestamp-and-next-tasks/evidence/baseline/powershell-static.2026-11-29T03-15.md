# PowerShell Static Baseline (issue #1245, [P0-T1])

Scope: the three production files, `.claude/skills/epic-progress-report/SKILL.md` (line count only), and the six existing test files edited later. All steps ran in one launcher script `SCRATCH/issue-1245-static.ps1` started through `sh SCRATCH/issue-1245-run-ps.sh`.

## Step 1: format check (check mode)

Timestamp: 2026-11-29T03-15
Command: Invoke-Formatter -ScriptDefinition <file text> -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1, compared with the file text; no file written
EXIT_CODE: 0
Output Summary: FORMAT_DIFF_COUNT: 0 of 9 scoped .ps1 files. `git status --porcelain` identical before and after (PORCELAIN_UNCHANGED: True).

## Step 2: analyzer

Timestamp: 2026-11-29T03-15
Command: Invoke-ScriptAnalyzer -Path <file> -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1 (per file)
EXIT_CODE: 0
Output Summary: 0 findings in each file; total 0.
- Get-EpicProgressReport.ps1: 0
- Get-EpicProgressReport.Logic.ps1: 0
- Get-EpicProgressReport.Render.ps1: 0
- Get-EpicProgressReport.Tests.ps1: 0
- Get-EpicProgressReport.ItemMode.Tests.ps1: 0
- Get-EpicProgressReport.CriticalPath.Tests.ps1: 0
- Get-EpicProgressReport.Render.Tests.ps1: 0
- Get-EpicProgressReport.Render.CriticalPath.Tests.ps1: 0
- EpicProgressReport.SkillContract.Tests.ps1: 0

## Step 3: leak scan

Timestamp: 2026-11-29T03-15
Command: Import-Module scripts/powershell/PoshQC/PoshQC.psd1; Invoke-PoshQCLeakScan -Root <worktree root>
EXIT_CODE: 0
Output Summary: Leak scan: 934 files, 80 findings, 78 exempt, 2 allowlisted, 0 failures. One warning: scan folder `tests/powershell` does not exist (skipped).

## Step 4: physical line counts

Timestamp: 2026-11-29T03-15
Command: @(Get-Content -LiteralPath <file>).Count
EXIT_CODE: 0
Output Summary:
- .claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.ps1: 534
- .claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.Logic.ps1: 264
- .claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.Render.ps1: 453
- .claude/skills/epic-progress-report/SKILL.md: 498
- tests/scripts/claude-skills/epic-progress-report/Get-EpicProgressReport.Tests.ps1: 699
- tests/scripts/claude-skills/epic-progress-report/Get-EpicProgressReport.ItemMode.Tests.ps1: 261
- tests/scripts/claude-skills/epic-progress-report/Get-EpicProgressReport.CriticalPath.Tests.ps1: 449
- tests/scripts/claude-skills/epic-progress-report/Get-EpicProgressReport.Render.Tests.ps1: 506
- tests/scripts/claude-skills/epic-progress-report/Get-EpicProgressReport.Render.CriticalPath.Tests.ps1: 287
- tests/scripts/claude-skills/epic-progress-report/EpicProgressReport.SkillContract.Tests.ps1: 340
