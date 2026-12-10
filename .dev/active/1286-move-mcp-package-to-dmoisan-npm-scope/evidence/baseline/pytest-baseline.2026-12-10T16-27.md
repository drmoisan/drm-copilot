# Phase 0 Baseline: pytest Gate (P0-T3)

Timestamp: 2026-12-10T16-24
Command: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch --cov-report=term --cov-report=json:artifacts/python/coverage.json --junitxml=artifacts/python/junit.xml (one `pytest -n auto` run with coverage through the launcher; integration and golden lanes excluded by the launcher)
EXIT_CODE: 0
Pass type: full
Tier: CURRENT
Output Summary:
- Run finished at 2026-12-10T16-27: `17147 passed, 6 skipped in 164.99s`. Failures: 0. Pre-existing failures: none.
- Repo-wide coverage from `artifacts/python/coverage.json` (totals): lines 35429 of 36140 = 98.03%; branches 13124 of 13740 = 95.52%; combined `percent_covered` 97.34%.
- Terminal report line: `TOTAL 36140 711 13740 528 97%`.
- No production Python file is in this item's scope; only the test `tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py` changes.
