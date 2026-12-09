# Local Final QC - Issue #1257

Timestamp: 2026-12-06T21-52
Command: final static loop (sh SCRATCH/issue-1257-static-ps.sh; poetry run black --check ., ruff check ., pyright; npm run format:check, lint, typecheck; sh SCRATCH/issue-1257-static-ext.sh) and final test gates through the launcher (pester; pytest --cov --cov-branch --cov-report=term-missing --cov-report=json; jest-extension --coverage; companion root jest --coverage)
EXIT_CODE: 1
Head: de41e5fb75de3b3ecab99c16f695c778a324c134
Output Summary: Aggregate result 1 (failing): the final Pester gate has 2 failures. Static: PowerShell, Python, and TypeScript all exit 0 with 0 findings (final-static-*.2026-12-06T21-38.md). pytest: 17146 passed, 0 failed, 6 skipped; line 98.03%, branch 95.52%; no per-file drop (final-gate-pytest.2026-12-06T21-49.md). Jest: extension 7375 passed, 0 failed, lines 97.73%, branches 95.25%, no per-file drop and no threshold failure; root 7392 passed (final-gate-jest.2026-12-06T21-49.md). Pester: 34003 tests, 33983 passed, 2 failed, 18 skipped; line 97.04% (baseline 96.92%); no per-file drop (final-gate-pester.2026-12-06T21-49.md). The 2 Pester failures are ProcessReductionChain.Ledger.Tests.ps1 PRC-LEDGER-CHAIN-HOLDS and PRC-LEDGER-SUBCHAIN-HOLDS (finding F-1257-2), both failing at the Phase 0 baseline too; no new failure against the baseline. Head is the commit holding every non-evidence change of this branch; this file is committed afterwards as an evidence-only commit.

| Gate | Exit code | Result |
| --- | --- | --- |
| PowerShell static (format, analyze) | 0 | 0 drift, 0 findings |
| Python static (Black, Ruff, Pyright) | 0 | 0 findings |
| TypeScript static (root and extension) | 0 | 0 findings |
| Pester (full) | 1 | 2 failed (F-1257-2), 97.04% line coverage |
| pytest (full, coverage) | 0 | 0 failed, line 98.03%, branch 95.52% |
| Jest extension (full, coverage) | 0 | 0 failed, lines 97.73%, branches 95.25% |
| Jest root (companion) | 0 | 0 failed |
