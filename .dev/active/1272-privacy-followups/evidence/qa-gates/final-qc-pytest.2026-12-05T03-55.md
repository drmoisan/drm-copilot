# Final QC: pytest (P3-T4), loop pass 3

Timestamp: 2026-12-05T03-55
Command: env -u VIRTUAL_ENV sh <worktree>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch --cov-report=term --cov-report=json:artifacts/python/coverage.json (one pytest -n auto run through the launcher, re-run only on exit 75; figures read from the terminal summary and the totals of artifacts/python/coverage.json, rewritten by this run)
EXIT_CODE: 0
Output Summary:
- Pass type: full
- Tier: CURRENT
- Restart reason: the [P3-T5] pass 1 per-file branch drop of push-down-privacy-guard.ts, fixed in its Jest test; loop restarted from [P3-T1].
- Trigger files: none
- Queue: nine launcher attempts between 2026-12-05T03-36 and 2026-12-05T03-50 exited 75 (TEST_EXECUTION_QUEUE_TIMEOUT, lock held by Pester runs of other worktrees; one before the retry loop and eight inside it); recorded as queue timeouts, not failures.
- Duration seconds: 291 (final attempt, 2026-12-05T03-50-31 to 2026-12-05T03-55-22 from the clock; pytest reported 204.03 s)
- Counts: 17146 passed, 0 failed, 6 skipped. Baseline (pytest-baseline.2026-12-04T12-27.md): 17146 passed, 0 failed, 6 skipped.
- Repo-wide line coverage: 98.03% (35429 of 36140 statements); baseline 98.03% (35429 of 36140). No drop.
- Repo-wide branch coverage: 95.52% (13124 of 13740 branches); baseline 95.52% (13124 of 13740). No drop.
- Combined (terminal TOTAL column): 97%; JSON percent_covered 97.34%; baseline 97.34%.
- Result: PASS (zero failures, no repo-wide coverage drop).
