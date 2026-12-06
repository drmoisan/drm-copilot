# PowerShell Final QC Static Artifact, QA-Loop Restart (issue #1274)

- Timestamp (UTC): 2026-12-05T10-05
- Branch: bug/epic-child-resume-1274
- Head: 2ce914d27
- Supersedes: `powershell-final-qc.2026-12-05T09-15.md` (kept unchanged). The first full Pester run of [P6-T2] failed `enforcement-hooks-no-python-invocation.Tests.ps1` on local script blocks invoked with `&` in three new files and one edited file; commit 2ce914d27 replaced them with named helper functions, and the QA loop restarted from [P6-T1].
- File set: every `*.ps1` and `*.psm1` added, modified, or renamed in `git diff --name-only --diff-filter=AMR <BASE> HEAD` (26 files, the same set as the superseded artifact).

## Steps

| Step | Command | Exit | Findings |
|---|---|---|---|
| 1 Format | `Invoke-Formatter -ScriptDefinition <LF-normalized text> -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1`, compared with the file text, over the 26 files (SCRATCH static script, check mode) | 0 | 0 files with drift; `git status --porcelain` unchanged before and after |
| 2 Lint | `Invoke-ScriptAnalyzer -Path <file> -Settings scripts/powershell/PoshQC/settings/pssa.settings.psd1` over the 26 files | 0 | 0 findings |
| 3 Type check | not applicable to PowerShell | n/a | n/a |

## Fix-Loop Note

During the fix, the first helper names used the `New-` verb, and PSScriptAnalyzer reported `PSUseShouldProcessForStateChangingFunctions` (3 warnings). The helpers were renamed to `Get-` verbs before the commit; this pass reports 0 findings.

## Result

PASS: 0 format drift, 0 PSScriptAnalyzer findings, no file rewritten.
