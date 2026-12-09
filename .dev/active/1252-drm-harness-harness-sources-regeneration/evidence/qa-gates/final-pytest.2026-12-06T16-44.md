# Final QA: pytest Gate

Timestamp: 2026-12-06T16-42
Command: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch --cov-report=term-missing --cov-report=json:artifacts/python/coverage.json --junitxml=artifacts/python/junit.xml --deselect=<each of the 20 pending-integration node ids> (the launcher runs poetry run pytest -n auto; run through sh SCRATCH/issue-1252-pytest-final.sh)
EXIT_CODE: 0
Head: 7a2e16b34
Pass type: full
Tier: CURRENT
Restart reason: none
Trigger files: none
Duration seconds: 152
Output Summary: one full pytest -n auto run with coverage, exit 0: 17132 collected after deselection, 17126 passed, 0 failed, 6 skipped. Deselected: the 20 pending-integration nodes of evidence/other/pending-integration.2026-12-06T15-12.md groups A and B (19 python-surface, 1 extension-surface that also failed at the Phase 0 baseline). Coverage from artifacts/python/coverage.json: repo-wide line 98.03% (35429/36140) and branch 95.52% (13124/13740), equal to the Phase 0 baseline (98.03% line, 95.52% branch), so no drop. scripts/dev_tools/orchestration_handoff_contract_support.py: line 92.13% (82/89), branch 81.58% (31/38), equal to its Phase 0 baseline values (92.13% line, 81.58% branch) and above the 85% line and 75% branch thresholds, branch figures read from the JSON report. No file was below a threshold at baseline among the changed Python files.

## Summary (SCRATCH/issue-1252-pytest-cov.ps1 over artifacts/python/junit.xml and coverage.json)


JUNIT_WRITTEN_UTC=2026-12-06T16:44:33Z
TESTS_TOTAL=17132 PASSED=17126 FAILED=0 SKIPPED=6
COVERAGE_WRITTEN_UTC=2026-12-06T16:44:23Z
REPO_LINE_COVERAGE=98.03% (35429/36140) REPO_BRANCH_COVERAGE=95.52% (13124/13740) REPO_COMBINED=97.34%
FILE scripts/dev_tools/orchestration_handoff_contract_support.py : line 92.13% (82/89) branch 81.58% (31/38)

