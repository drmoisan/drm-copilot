# Coverage and File-Size Delta (issue #1245, [P4-T3])

Timestamp: 2026-11-29T06-20
Command: sh SCRATCH/issue-1245-run-ps.sh SCRATCH/issue-1245-coverage-delta.ps1 (per-file line coverage from artifacts/pester/powershell-coverage.xml of the final gate run; changed lines from `git diff -U0` between the merge base of origin/main and HEAD and the working tree, matched to the covered and missed line entries); physical line counts from @(Get-Content -LiteralPath <file>).Count
EXIT_CODE: 0
Output Summary: every production file is at least 85% and not below its baseline, changed-line coverage is 100% in each, repo-wide coverage is not below baseline, and every file is within its size bound. Outcome: PASS.

Sources: baseline from evidence/baseline/pester-gate.2026-11-29T03-31.md (the greatest `pester-gate.*.md` under evidence/baseline/); post-change from evidence/qa-gates/final-qc-pester-gate.2026-11-29T06-20.md (the greatest `final-qc-pester-gate.*.md` under evidence/qa-gates/).

## Coverage

| File | Baseline line coverage | Post-change line coverage | Changed executable lines covered | Result |
|---|---|---|---|---|
| .claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.ps1 | 96.49% (110 of 114) | 96.49% (110 of 114) | 5 of 5 (100%) | PASS |
| .claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.Logic.ps1 | 100% (74 of 74) | 100% (150 of 150) | 76 of 76 (100%) | PASS |
| .claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.Render.ps1 | 100% (226 of 226) | 100% (249 of 249) | 28 of 28 (100%) | PASS |
| Repository (PowerShell) | 96.91% (48369 of 49910) | 96.92% (48468 of 50009) | n/a | PASS |

Loop history: the first final gate (final-qc-pester-gate.2026-11-29T05-47.md) measured the Logic file at 98.04% (150 of 153) because three lines of an unreachable catch block were never executed; the block was removed (evidence/other/task-check.P4-T3-remediation.2026-11-29T05-56.md), the bundle copy was repeated, and the loop re-ran from [P4-T1]. The figures above are from the re-run.

## File sizes (physical lines)

| File | Lines | Bound | Result |
|---|---|---|---|
| .claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.ps1 | 548 | below 700 | PASS |
| .claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.Logic.ps1 | 521 | below 700 | PASS |
| .claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.Render.ps1 | 531 | below 700 | PASS |
| .claude/skills/epic-progress-report/SKILL.md | 496 | at most 499 | PASS |
| tests/scripts/claude-skills/epic-progress-report/Get-EpicProgressReport.Tests.ps1 | 706 | at most 800 | PASS, advisory Warning (at or above 700) |
| tests/scripts/claude-skills/epic-progress-report/Get-EpicProgressReport.EasternTime.Tests.ps1 (new) | 299 | at most 800 | PASS |
| tests/scripts/claude-skills/epic-progress-report/Get-EpicProgressReport.NextStep.Tests.ps1 (new) | 309 | at most 800 | PASS |
| tests/scripts/claude-skills/epic-progress-report/Get-EpicProgressReport.Normative.Tests.ps1 (new) | 207 | at most 800 | PASS |
| tests/scripts/claude-skills/epic-progress-report/Get-EpicProgressReport.ItemMode.Tests.ps1 | 268 | at most 800 | PASS |
| tests/scripts/claude-skills/epic-progress-report/Get-EpicProgressReport.CriticalPath.Tests.ps1 | 452 | at most 800 | PASS |
| tests/scripts/claude-skills/epic-progress-report/Get-EpicProgressReport.Render.Tests.ps1 | 506 | at most 800 | PASS |
| tests/scripts/claude-skills/epic-progress-report/Get-EpicProgressReport.Render.CriticalPath.Tests.ps1 | 289 | at most 800 | PASS |
| tests/scripts/claude-skills/epic-progress-report/EpicProgressReport.SkillContract.Tests.ps1 | 352 | at most 800 | PASS |

Advisory Warning: Get-EpicProgressReport.Tests.ps1 has 706 lines (699 at Phase 0), at or above the 700-line advisory tier; no gate fails at this tier.
