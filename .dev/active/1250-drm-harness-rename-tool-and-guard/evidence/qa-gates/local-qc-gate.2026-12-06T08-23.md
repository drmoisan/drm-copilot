# Local QC Gate: #1250 (epic child, child_ci integration_only, fast mode)

Timestamp: 2026-12-06T08-23
Command: S9 local QC gate assembled by the orchestrator from the committed final-QC artifacts under evidence/qa-gates/
EXIT_CODE: 0
Head: bd72c35d23a5853a8fff89e0fe8872ffe20eec89
Output Summary: final static QC, final Pester gate, final pytest gate, coverage comparison, scope check, and self-review all report EXIT_CODE 0 and PASS; the last review_outcomes entry is PASS at the head above; a workflow_dispatch CI run at the same head concluded success.

## Sources

| Gate | Artifact | EXIT_CODE | Result |
|---|---|---|---|
| PowerShell static (format, analyzer, leak scan, actionlint) | evidence/qa-gates/final-qc-powershell-static.2026-12-06T07-25.md | 0 | 0 differing files of 1080; 0 analyzer findings; 0 leak failures; 0 actionlint findings |
| Pester full suite with coverage | evidence/qa-gates/pester-final.2026-12-06T07-38.md | 0 | 33920 passed, 0 failed; repo line coverage 97.04% |
| pytest full suite with coverage | evidence/qa-gates/pytest-final.2026-12-06T07-42.md | 0 | 17146 passed, 0 failed; 98.03% line, 95.52% branch |
| Coverage comparison | evidence/qa-gates/coverage-comparison.2026-12-06T07-42.md | 0 | five new production files at or above 96.82% line coverage; no repo-wide drop |
| Scope and acceptance criteria | evidence/qa-gates/scope-and-ac.2026-12-06T07-43.md | 0 | spec 18 of 19 and user-story 9 of 10 checked; AC-18 and US-10 pending integration CI |
| Self-review | evidence/qa-gates/self-review.2026-12-06T07-44.md | 0 | no FAIL row |

## Head Binding

- The final-QC artifacts were produced at code head bdf2a4bed343ad1496f811a4eed1b3a173219e65.
- The head above adds only review records under this feature folder on top of that code head, so the code under QC is unchanged.
- Review: policy-audit.2026-12-06T08-20.md, code-review.2026-12-06T08-20.md, and feature-audit.2026-12-06T08-20.md record PASS at the head above.
- CI: workflow `CI`, event workflow_dispatch, run 47625310934, head bd72c35d23a5853a8fff89e0fe8872ffe20eec89, conclusion success (CI Required Gate, CI full run, poshqc / PowerShell QC, product-rename-guard / Product Rename Guard all success).
