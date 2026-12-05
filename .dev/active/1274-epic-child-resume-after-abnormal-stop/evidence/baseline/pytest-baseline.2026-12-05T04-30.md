# Pytest Baseline (Phase 0) — Issue #1274

Task: [P0-T4]
Timestamp (UTC, read from the clock at write): 2026-12-05T04-30

## Command

`sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch --cov-report=term-missing` with `VIRTUAL_ENV` unset (launcher suite `pytest`, which runs `poetry run pytest -n auto`), run through the SCRATCH wrappers `issue-1274-pytest.sh` and `issue-1274-retry.sh`.

- The worktree virtual environment was installed first with `env -u VIRTUAL_ENV poetry -C <worktree> install`.
- First attempt (2026-12-05T04:14:02Z): launcher exit 75 (`TEST_EXECUTION_QUEUE_TIMEOUT`, the machine lock was held by another worktree's suite). Re-run after the holder finished, as the queue rule requires.
- Started: 2026-12-05T04:24:09Z
- Ended: 2026-12-05T04:27:36Z
- Summary line: `17146 passed, 6 skipped in 196.90s`
- EXIT_CODE: 0

## Results

| Field | Value |
|---|---|
| Passed | 17146 |
| Failed | 0 |
| Skipped | 6 |

Pre-existing failures by name: none (empty list).

## Coverage (`--cov-report=term-missing` TOTAL row)

| Field | Value |
|---|---|
| Statements | 36140 |
| Missed statements | 711 |
| Branches | 13740 |
| Partial branches | 528 |
| Combined (reported) | 97% |
| Line coverage | 98.03% |
| Branch coverage | 96.16% |

No Python file is in scope for issue #1274, so no per-file figure is recorded.

EXIT_CODE: 0
