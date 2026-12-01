# Coverage comparison against the Phase 0 baseline (P2-T3)

Timestamp: 2026-11-30T13-56
Command: comparison of evidence/qa-gates/final-qc-pester.2026-11-30T13-56.md with the greatest evidence/baseline/pester-gate.*.md (2026-11-30T13-21)
EXIT_CODE: 0
Output Summary: No new failing test, no coverage drop, and the changed file is above 85 percent.

| Metric | Phase 0 baseline | Post-change | Result |
|---|---|---|---|
| Tests | 30625 (30603 passed, 22 disabled) | 30633 (30611 passed, 22 disabled) | +8 new tests, all passing |
| Failures and errors | 0 | 0 | no new failing test |
| Repo-wide line coverage | 48467 covered, 1542 missed, 96.92 percent | 48467 covered, 1542 missed, 96.92 percent | no drop |
| DocsProfileSourceRoot.psm1 line coverage | 45 covered, 1 missed, 97.83 percent | 45 covered, 1 missed, 97.83 percent | at least 85 percent, no drop |

New and changed code: the production change is one attribute on an existing parameter line, so no line is added. The new behavior is exercised by the eight new Pester cases (six in DocsProfileSourceRoot.Tests.ps1: four from the two-form by two-line-ending case, the does-not-throw case, and the retains-src case; one in DocsProfileCommands.Tests.ps1; one in Invoke-DocsCommand.Tests.ps1). PowerShell has no branch-coverage gate.
