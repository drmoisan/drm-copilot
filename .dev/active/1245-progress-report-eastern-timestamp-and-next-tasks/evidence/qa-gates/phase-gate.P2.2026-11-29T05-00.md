# Phase 2 Gate (issue #1245, [P2-T5])

Timestamp: 2026-11-29T05-00
Form: expect-fail phase gate (`## Test Cadence (Mandatory)` of the atomic-plan-contract skill), as in [P1-T5].
Union: tests/scripts/claude-skills/epic-progress-report and tests/scripts/dev-tools/Get-EpicProgressReport.Tests.ps1.
Union rule: the union of the task selections of [P2-T1] to [P2-T4]: the folder selection (every file there dot-sources the entry script or the Logic hub, which dot-sources Render, or reads SKILL.md) plus the dev-tools file that names the entry script changed in [P2-T4].

## Stage 1: format (repository, check mode)

Command: Invoke-PoshQCFormat -Root <worktree root> with a recording WriteFile seam (no file written), SCRATCH/issue-1245-gate-static.ps1
EXIT_CODE: 0
Output Summary: 1923 files checked, 0 differences; `git status --porcelain` identical before and after.

## Stage 2: lint (repository)

Command: Invoke-PoshQCAnalyze -Root <worktree root> -SettingsPath scripts/powershell/PoshQC/settings/pssa.settings.psd1
EXIT_CODE: 0
Output Summary: PSScriptAnalyzer passed: no findings.

## Stage 3: type check

Command: none
EXIT_CODE: 0
Output Summary: not applicable for PowerShell.

## Stage 4: architecture-boundary tests

Command: none
EXIT_CODE: 0
Output Summary: no PowerShell architecture-boundary check exists in this repository.

## Stage 5: unit (union)

Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-skills/epic-progress-report tests/scripts/dev-tools/Get-EpicProgressReport.Tests.ps1 (through SCRATCH/issue-1245-retry-launcher.sh; attempt 1 was an exit-75 queue timeout, attempt 2 ran)
EXIT_CODE: 1
Output Summary: 512 passed, 1 failed (8 shards; counts from the shard logs, no coverage measured). Expected failure EF-1 only: `epic-progress-report delivery.mirrors every skill-folder file byte-identically in the bundle`, message "Expected strings to be the same, because .claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.Logic.ps1 must be byte-identical in the bundle, but they were different." This is the hash mismatch of a changed source file; [P3-T2] makes it pass. Every other test in the union passes.

## Stage 6: contract check (leak scan)

Command: Import-Module scripts/powershell/PoshQC/PoshQC.psd1; Invoke-PoshQCLeakScan -Root <worktree root>
EXIT_CODE: 0
Output Summary: Leak scan: 937 files, 80 findings, 78 exempt, 2 allowlisted, 0 failures.

Result: one clean pass of stages 1 to 6 in the expect-fail form.

Deviation note: the filename stamp of evidence/other/task-check.P2-T3.2026-11-29T04-36.md was not read from the clock before the write (the clock read 2026-11-29T04-38 immediately after); its `Timestamp:` field (04-34) is the clock reading of the run it records. The file is kept unchanged because evidence is append-only.
