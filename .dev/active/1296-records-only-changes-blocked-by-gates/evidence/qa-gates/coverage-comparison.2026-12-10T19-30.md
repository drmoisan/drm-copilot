# Coverage Comparison

Timestamp: 2026-12-10T19-30
Command: per-file line coverage read from artifacts/pester/powershell-coverage.xml of the final union run (2026-12-10T19-22) and of the supplementary targeted run (2026-12-10T19-27), compared with the [P0-T2] full-run baseline (pester-baseline.2026-12-10T17-07.md)
EXIT_CODE: 0
Output Summary:
- Measurement scope: under owner directive OD-1296-3 (OD-4 in this run) the final runs are targeted, so post-change figures come from targeted runs while the baseline comes from a full run. A lower targeted figure on an unchanged line reflects the narrower selection, not the change. Changed lines were checked line by line in the coverage report.

| File | Baseline (full run) | Post-change (targeted) | Changed lines |
| --- | --- | --- | --- |
| .claude/hooks/enforce-orchestration-preimplementation-gate.ps1 | 175/181, 96.69% | 177/183, 96.72% (union) | covered (dot-source and records call line) |
| .codex/hooks/enforce-orchestration-preimplementation-gate.ps1 | 186/186, 100.00% | 188/188, 100.00% (union) | covered |
| .claude/hooks/enforce-model-routing-receipt.ps1 | 112/116, 96.55% | 118/122, 96.72% (union) | covered (records leg call and suffix) |
| .claude/lib/review-verdict/ReviewVerdictEligibility.psm1 | 208/208, 100.00% | 200/200, 100.00% (union) | covered |
| .claude/hooks/hook-docs-only-diff.ps1 | 129/131, 98.47% | 131/134, 97.76% (supplementary) | covered (M1 `--admin` lines); the extra missed line, the unchanged "not a structural gh pr merge" return, is reached by a suite outside both targeted runs |
| .codex/hooks/hook-docs-only-diff.ps1 | 128/131, 97.71% | 131/134, 97.76% (union) | covered |
| .claude/hooks/enforce-pr-author-skill.docs-only.ps1 | 54/55, 98.18% | 54/55, 98.18% (union) | comment-only change |
| .claude/hooks/enforce-pr-author-skill.ps1 | 52/57, 91.23% | 49/57, 85.96% (supplementary) | comment-only change; the extra missed lines are unchanged module-load and entrypoint lines reached by suites outside the targeted runs |

| New file | Post-change (union run) |
| --- | --- |
| .claude/hooks/hook-records-only-context.ps1 | 157/158, 99.37% |
| .codex/hooks/hook-records-only-context.ps1 | 157/158, 99.37% |
| .claude/hooks/enforce-orchestration-preimplementation-gate-records.ps1 | 99/101, 98.02% |
| .codex/hooks/enforce-orchestration-preimplementation-gate-records.ps1 | 99/101, 98.02% |
| .claude/hooks/enforce-model-routing-receipt-records.ps1 | 36/36, 100.00% |

- Every new file is at or above 85%, and every changed executable line is covered. Each file in the changed-existing set is at or above 85% in its targeted measurement. Two files read lower than their full-run baseline (`.claude/hooks/hook-docs-only-diff.ps1` by 0.71 points, `enforce-pr-author-skill.ps1` by 5.27 points) only on unchanged lines outside the targeted selection; the like-for-like full-run comparison, and the repo-wide Pester and pytest totals, are left to the CI full run on the pull request under the waiver.
