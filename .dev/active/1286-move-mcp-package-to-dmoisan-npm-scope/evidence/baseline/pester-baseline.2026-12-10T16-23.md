# Phase 0 Baseline: Pester Gate (P0-T2)

Timestamp: 2026-12-10T16-11
Command: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester (one `Invoke-PoshQCParallelTest` run with coverage, 8 workers, integration and golden lanes excluded by the launcher)
EXIT_CODE: 0
Pass type: full
Tier: CURRENT
Output Summary:
- Run finished at 2026-12-10T16-23 (wall-clock 705.95 s, `Invoke-PoshQCParallelTest: workers=8; exit code=0`).
- Counts from `artifacts/pester/pester-junit.xml` (root element totals): tests=34014, failures=0, errors=0, skipped=18. Passed = 33996.
- Pre-existing failures: none.
- Repo-wide line coverage from `artifacts/pester/powershell-coverage.xml`: 51431 of 52996 lines = 97.05%.
- Per-file line coverage of the in-scope production files:
  - `scripts/product-rename/ProductRename.Mapping.psm1`: 199 of 199 = 100.00%.
  - `scripts/ci/Wait-PinnedMcpServerVersion.ps1`: 51 of 55 = 92.73%.
  - `scripts/dev-tools/Invoke-FullRelease.ps1`: 95 of 104 = 91.35%.
  - `scripts/dev-tools/Invoke-ReleaseVerification.ps1`: 32 of 32 = 100.00%.
- Summary helper: SCRATCH/issue-1286-pester-summary.ps1 (reads the two report files only).
