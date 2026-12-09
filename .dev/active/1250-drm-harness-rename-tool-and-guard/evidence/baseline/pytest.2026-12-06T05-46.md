# pytest Phase 0 Baseline ([P0-T3])

Timestamp: 2026-12-06T05-46
Command: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch --cov-report=term --cov-report=json:artifacts/python/coverage.json (one `poetry run pytest -n auto` run, 24 workers, integration and golden lanes excluded by the launcher)
EXIT_CODE: 0
Pass type: full
Tier: CURRENT
Duration seconds: 173
Output Summary:
- 17146 passed, 6 skipped, 0 failed.
- Repo-wide line coverage: 35429/36140 = 98.03%; branch coverage: 13124/13740 = 95.52%; combined (terminal TOTAL) 97.34%, from artifacts/python/coverage.json totals.
- No Python production file is in scope for this child; pytest is in scope only for the `tests/scripts/dev_tools/` contract tests that the task selections include.
- Deviation (non-blocking): a first launcher run without coverage arguments (17146 passed, 6 skipped, exit 0) recorded no coverage, because the launcher's built-in pytest suite passes no `--cov`; this coverage run is the recorded baseline.
