# Final QC: pytest (P3-T4)

Timestamp: 2026-12-05T03-15
Command: env -u VIRTUAL_ENV sh <worktree>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch --cov-report=term --cov-report=json:artifacts/python/coverage.json (one pytest -n auto run through the launcher; figures read from the terminal summary and the totals of artifacts/python/coverage.json, rewritten by this run)
EXIT_CODE: 0
Output Summary:
- Pass type: full
- Tier: CURRENT
- Restart reason: none for this gate (it first ran after the [P3-T3] restart; the loop restart is recorded in final-qc-pester.2026-12-05T03-09.md)
- Trigger files: none
- Duration seconds: 279 (launcher start to end from the clock, including the lock wait; pytest reported 190.28 s)
- Counts: 17146 passed, 0 failed, 6 skipped. Baseline (pytest-baseline.2026-12-04T12-27.md): 17146 passed, 0 failed, 6 skipped.
- Repo-wide line coverage: 98.03% (35429 of 36140 statements); baseline 98.03% (35429 of 36140). No drop.
- Repo-wide branch coverage: 95.52% (13124 of 13740 branches); baseline 95.52% (13124 of 13740). No drop.
- Combined (terminal TOTAL column): 97%; JSON percent_covered 97.34%; baseline 97.34%.
- Result: PASS (zero failures, no repo-wide coverage drop).
