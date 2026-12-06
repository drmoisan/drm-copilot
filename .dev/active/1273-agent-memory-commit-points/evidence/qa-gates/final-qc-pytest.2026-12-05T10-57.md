# final-qc-pytest

Timestamp: 2026-12-05T10-57
Command: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch --cov-report=json:artifacts/python/coverage.json --junitxml=artifacts/python/junit.xml
EXIT_CODE: 0
Output Summary:
- Pass type: full
- Tier: CURRENT
- Restart reason: none for pytest; this is its first final run (the final Pester restart changed only a Pester test file).
- Trigger files: none
- Duration seconds: 170 (pytest -n auto; 928 including the machine test-lock queue)
- Result: exit 0; 17146 passed, 6 skipped, 0 failed; junit tests=17152 failures=0 errors=0 skipped=6 (P0-T3: 17146 passed, 6 skipped, 0 failed); failures beyond the P0-T3 list: none.
- Repo-wide line coverage: covered 35429 of 36140 statements, 98.03% (P0-T3: 98.03%).
- Repo-wide branch coverage: covered 13124 of 13740, 95.52% (P0-T3: 95.52%); combined percent_covered 97.34 (P0-T3: 97.34).
- No production Python file changed on the branch; the one changed Python file is a test expectations module.
- Source: artifacts/python/coverage.json totals and artifacts/python/junit.xml of this run.
