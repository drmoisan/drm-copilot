# Phase 0 Baseline: pytest Gate

Timestamp: 2026-12-06T13-54
Command: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch --cov-report=term-missing --cov-report=json:artifacts/python/coverage.json --junitxml=artifacts/python/junit.xml (the launcher runs poetry run pytest -n auto; run through sh SCRATCH/issue-1252-pytest.sh p0)
EXIT_CODE: 1
Head: f1fd45a0877b48b035f22f6ef6063551f65e08d6
Pass type: full
Tier: CURRENT
Output Summary: one full pytest -n auto run, completed 2026-12-06T13-58 (200.70 s), exit 1. Counts: 17152 test cases, 17145 passed, 1 failed, 6 skipped. The failure is pre-existing on the unchanged head: tests/scripts/dev_tools/test_discovery_documentation_contracts.py::test_gateway_operations_and_modes_match_the_service_contract (a file owned by the extension rename surface). Repo-wide coverage from artifacts/python/coverage.json: line 98.03% (35429/36140), branch 95.52% (13124/13740), combined 97.34%. Per file, scripts/dev_tools/orchestration_handoff_contract_support.py: line 92.13% (82/89), branch 81.58% (31/38), branch figures read from the JSON report.

## Summary (SCRATCH/issue-1252-pytest-cov.ps1 over artifacts/python/junit.xml and coverage.json)


JUNIT_WRITTEN_UTC=2026-12-06T13:58:39Z
TESTS_TOTAL=17152 PASSED=17145 FAILED=1 SKIPPED=6
FAILED_CASE: tests.scripts.dev_tools.test_discovery_documentation_contracts::test_gateway_operations_and_modes_match_the_service_contract
COVERAGE_WRITTEN_UTC=2026-12-06T13:58:28Z
REPO_LINE_COVERAGE=98.03% (35429/36140) REPO_BRANCH_COVERAGE=95.52% (13124/13740) REPO_COMBINED=97.34%
FILE scripts/dev_tools/orchestration_handoff_contract_support.py : line 92.13% (82/89) branch 81.58% (31/38)

