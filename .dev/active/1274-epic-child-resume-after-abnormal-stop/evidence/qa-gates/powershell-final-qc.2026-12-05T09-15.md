# PowerShell Final QC Static Artifact (issue #1274)

- Timestamp (UTC): 2026-12-05T09-15
- Branch: bug/epic-child-resume-1274
- Head: fe5db535d
- File set: every `*.ps1` and `*.psm1` added, modified, or renamed in `git diff --name-only --diff-filter=AMR <BASE> HEAD` (26 files: 8 production, 8 bundle copies, 10 test files).

## Steps

| Step | Command | Exit | Findings |
|---|---|---|---|
| 1 Format | `Invoke-Formatter -ScriptDefinition <LF-normalized text> -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1`, compared with the file text, over the 26 files (SCRATCH static script, check mode) | 0 | 0 files with drift; `git status --porcelain` unchanged before and after |
| 2 Lint | `Invoke-ScriptAnalyzer -Path <file> -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1` over the 26 files | 0 | 0 findings |
| 3 Type check | not applicable to PowerShell | n/a | n/a |

## Files

- `.claude/hooks/enforce-orchestration-preimplementation-gate-child-recovery.ps1`
- `.claude/hooks/enforce-orchestration-preimplementation-gate-epic-scope.ps1`
- `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1`
- `.claude/hooks/hook-epic-bound-child.ps1`
- `.claude/hooks/validate-orchestrator-output-owner-pass-down.ps1`
- `.claude/lib/child-recovery/ChildWorktreeRecovery.psm1`
- `.claude/lib/child-recovery/Invoke-ChildWorktreeRecovery.ps1`
- `.claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.Stages.ps1`
- the 8 byte-identical bundle copies of the files above under `extensions/drm-copilot/resources/claude-customizations/`
- `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-child-recovery.Tests.ps1`
- `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.BoundChild.Tests.ps1`
- `tests/scripts/claude-hooks/hook-epic-bound-child.Tests.ps1`
- `tests/scripts/claude-hooks/interrupted-child-scenario.Tests.ps1`
- `tests/scripts/claude-hooks/validate-orchestrator-output-target.Tests.ps1`
- `tests/scripts/claude-hooks/validate-orchestrator-output.OwnerDirectivePassDown.Tests.ps1`
- `tests/scripts/claude-lib/child-recovery/ChildWorktreeRecovery.Tests.ps1`
- `tests/scripts/claude-lib/child-recovery/Invoke-ChildWorktreeRecovery.Tests.ps1`
- `tests/scripts/claude-runtime/child-worktree-resume-recovery-skill-contract.Tests.ps1`
- `tests/scripts/claude-skills/epic-progress-report/Get-EpicProgressReport.Stages.Tests.ps1`

## Result

PASS: 0 format drift, 0 PSScriptAnalyzer findings, no file rewritten.
