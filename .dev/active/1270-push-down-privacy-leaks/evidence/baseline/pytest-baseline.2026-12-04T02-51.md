# Phase 0 Baseline: pytest

Timestamp: 2026-12-04T02-51
Command: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch --cov-report=term-missing --cov-report=json:artifacts/python/coverage-p0.json (poetry run pytest -n auto; integration and golden lanes excluded by the launcher)
EXIT_CODE: 0
Output Summary:
- Pass type: full; Tier: CURRENT; 17145 passed, 6 skipped, 0 failed in 178.49 seconds
- Repo-wide (JSON report totals): line 35436/36151 (98.02 percent); branch 13127/13746 (95.50 percent); combined 97.33 percent
- scripts/dev_tools/new_potential_bug_entry.py: line 104/113 (92.04 percent); branch 27/30 (90.00 percent)
- JSON report retained at artifacts/python/coverage-p0.json (gitignored) for the final comparison.
