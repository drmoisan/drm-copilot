# Final QA: pytest

Timestamp: 2026-12-04T05-24
Command: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch --cov-report=term-missing --cov-report=json:artifacts/python/coverage-final.json (poetry run pytest -n auto; integration and golden lanes excluded by the launcher)
EXIT_CODE: 0
Pass type: full
Tier: CURRENT
Restart reason: none
Trigger files: none
Duration seconds: 159
Output Summary:
- 17146 passed, 6 skipped, 0 failed in 155.99 seconds (Phase 0 baseline: 17145 passed, 6 skipped)
- Repo-wide (JSON report totals): line 35429/36140 (98.03 percent; Phase 0 98.02); branch 13124/13740 (95.52 percent; Phase 0 95.50); combined 97.34 percent (Phase 0 97.33)
- scripts/dev_tools/new_potential_bug_entry.py: line 97/102 (95.10 percent; Phase 0 92.04); branch 24/24 (100.00 percent; Phase 0 90.00)
