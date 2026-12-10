# Final QA Gate: pytest (P3-T3)

Timestamp: 2026-12-10T17-50
Command: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch --cov-report=term --cov-report=json:artifacts/python/coverage.json --junitxml=artifacts/python/junit.xml (one `pytest -n auto` run with coverage)
EXIT_CODE: 0
Pass type: full
Tier: CURRENT
Restart reason: none (first pass of the final QA loop)
Trigger files: none (not a restart)
Duration seconds: 158.34 (pytest session; started 2026-12-10T17-47-47, finished 2026-12-10T17-50-30)
Output Summary:
- `17147 passed, 6 skipped`. Failures: 0. Baseline (`pytest-baseline.2026-12-10T16-27.md`): `17147 passed, 6 skipped`, 0 failures. No new failure.
- Repository coverage (`artifacts/python/coverage.json` totals): lines 35429 of 36140 = 98.03%; branches 13124 of 13740 = 95.52%; combined 97.34%. Baseline: lines 35429 of 36140 = 98.03%; branches 13124 of 13740 = 95.52%. No line or branch drop.
- Terminal report line: `TOTAL 36140 711 13740 528 97%` (identical to the baseline).
