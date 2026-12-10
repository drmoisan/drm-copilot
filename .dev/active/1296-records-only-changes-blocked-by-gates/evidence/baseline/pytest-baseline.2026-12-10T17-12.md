# Phase 0 Baseline: pytest (full pytest -n auto with coverage)

Timestamp: 2026-12-10T17-12
Command: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest -n auto --cov --cov-branch --cov-report=term --cov-report=json:artifacts/python/issue-1296-coverage.json --junitxml=artifacts/python/issue-1296-junit.xml (run from the worktree root through a SCRATCH sh script)
EXIT_CODE: 0
Output Summary:
- Counts: 17147 passed, 0 failed, 6 skipped, wall-clock 162.55 s.
- Pre-existing failing tests: none.
- Repo-wide totals from the JSON report: lines 35429 of 36140 covered (98.03%); branches 13124 of 13740 covered (95.52%); combined percent_covered 97.34%.
- Push-down contract files (from the JUnit report):
  - test_push_down_claude_resource_contracts.py: 14 tests, 0 failed, 0 skipped.
  - test_push_down_codex_and_agents_resource_contracts.py: 9 tests, 0 failed, 0 skipped.
  - test_push_down_claude_pack_manifest_completeness.py: 2 tests, 0 failed, 0 skipped.
  - test_push_down_codex_and_agents_pack_manifest_completeness.py: 2 tests, 0 failed, 0 skipped.
  - test_push_down_pack_manifest_dependency_closure.py: 18 tests, 0 failed, 0 skipped.
- Tier: CURRENT (local Phase 0 baseline run).
