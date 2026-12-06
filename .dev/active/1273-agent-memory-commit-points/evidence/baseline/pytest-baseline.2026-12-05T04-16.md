# pytest-baseline

Timestamp: 2026-12-05T04-16
Command: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch --cov-report=json:artifacts/python/coverage.json --junitxml=artifacts/python/junit.xml
EXIT_CODE: 0
Output Summary:
- pytest summary: 17146 passed, 6 skipped, 0 failed in 193.01s (pytest -n auto through the launcher)
- junit: tests=17152 failures=0 errors=0 skipped=6
- pre-existing failures: none
- repo-wide line coverage: covered=35429 statements=36140 pct=98.03 (artifacts/python/coverage.json totals)
- repo-wide branch coverage: covered=13124 total=13740 pct=95.52
- combined percent_covered=97.34
