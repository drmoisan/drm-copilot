# Phase 0 Baseline: pytest (P0-T4)

Timestamp: 2026-12-04T12-27
Command: env -u VIRTUAL_ENV sh <worktree>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch --cov-report=term --cov-report=json:artifacts/python/coverage.json (one pytest -n auto run through the launcher; figures read from the terminal summary and the totals of artifacts/python/coverage.json)
EXIT_CODE: 0
Output Summary:
- Duration seconds: 187 (pytest reported 182.80 s).
- Counts: 17146 passed, 0 failed, 6 skipped.
- Pre-existing failures: none.
- Repo-wide line coverage: 98.03% (35429 of 36140 statements).
- Repo-wide branch coverage: 95.52% (13124 of 13740 branches).
- Combined (terminal TOTAL column): 97%; JSON percent_covered 97.34%.
- No Python file is in scope; this run guards against collateral failures.
- Tier: CURRENT (full local run).
