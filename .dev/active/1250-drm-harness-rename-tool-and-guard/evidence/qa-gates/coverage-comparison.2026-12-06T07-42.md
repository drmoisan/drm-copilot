# Coverage Comparison ([P4-T4])

Timestamp: 2026-12-06T07-42
Command: sh SCRATCH/issue-1250-pester-summary.sh (reads artifacts/pester/powershell-coverage.xml and artifacts/pester/pester-junit.xml of the [P4-T2] run) and sh SCRATCH/issue-1250-pycov.sh (reads artifacts/python/coverage.json of the [P4-T3] run)
EXIT_CODE: 0
Output Summary: each of the five new production files is at or above 85% line coverage (lowest 96.82%); repo-wide Pester line coverage 97.04% against a 97.00% baseline; repo-wide pytest line 98.03% and branch 95.52%, equal to the baseline. Result: PASS.

| File | Covered | Missed | Line coverage | Threshold | Pre-change run | Result |
| --- | --- | --- | --- | --- | --- | --- |
| scripts/product-rename/ProductRename.Mapping.psm1 | 199 | 0 | 100.00% | 85% | none (new file) | PASS |
| scripts/product-rename/ProductRename.Surface.psm1 | 286 | 0 | 100.00% | 85% | none (new file) | PASS |
| scripts/product-rename/ProductRename.Report.psm1 | 128 | 1 | 99.22% | 85% | none (new file) | PASS |
| scripts/product-rename/Invoke-ProductRename.ps1 | 152 | 5 | 96.82% | 85% | none (new file) | PASS |
| scripts/product-rename/Invoke-ProductRenameGuard.ps1 | 63 | 1 | 98.44% | 85% | none (new file) | PASS |

| Suite | Phase 0 baseline | Final gate | Change | Result |
| --- | --- | --- | --- | --- |
| Pester repo-wide line | 97.00% (50581/52143), evidence/baseline/pester.2026-12-06T05-41.md | 97.04% (51409/52978), evidence/qa-gates/pester-final.2026-12-06T07-38.md | +0.04 points | PASS |
| pytest repo-wide line | 98.03% (35429/36140), evidence/baseline/pytest.2026-12-06T05-46.md | 98.03% (35429/36140), evidence/qa-gates/pytest-final.2026-12-06T07-42.md | 0.00 points | PASS |
| pytest repo-wide branch | 95.52% (13124/13740) | 95.52% (13124/13740) | 0.00 points | PASS |

New and changed code: the five new production files above (Pester measures line coverage only; no PowerShell branch gate applies). No Python or TypeScript production file changed. The uncovered lines are the guarded script-entry blocks and the default store's write and directory closures, which the unit tests cannot run without writing files.
