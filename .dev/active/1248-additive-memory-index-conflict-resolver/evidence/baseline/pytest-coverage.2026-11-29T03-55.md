# Pytest Coverage Baseline (Phase 0 baseline, issue #1248)

Timestamp: 2026-11-29T03-55
Command: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch --cov-report=term-missing --cov-report=json:artifacts/issue-1248-draft/coverage-p0.json (absolute launcher path in the sibling worktree, wrapped by the exit-75 retry script artifacts/issue-1248-draft/issue-1248-retry.sh; the launcher runs poetry run pytest -n auto with the integration and golden lanes excluded)
EXIT_CODE: 0
Output Summary:
- Queue: 1 launcher exit 75 (lock held by a sibling suite) recorded as a queue timeout; attempt 2 ran the suite.
- 17132 passed, 0 failed, 6 skipped in 162.70s. Skipped: 1 in tests/scripts/dev_tools/test_blast_radius_regression_452.py and 5 in tests/scripts/dev_tools/test_parallel_manifest_bash_parity.py (pre-existing skip conditions).
- Repo-wide totals from the JSON report: lines 98.02% (35411/36128 statements), branches 95.48% (13119/13740); terminal TOTAL column 97% (combined).
- tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py: collected in the run, no failure and no skip recorded for it (pass).
