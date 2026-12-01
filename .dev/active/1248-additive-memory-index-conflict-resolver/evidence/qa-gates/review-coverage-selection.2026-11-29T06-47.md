# Review Coverage Selection Re-run (feature review, issue #1248)

Timestamp: 2026-11-29T06-47
Command: the same two launcher commands as `review-coverage-selection.2026-11-29T06-39.md` (root `jest --coverage` over the branch test-path selection; `pytest --cov --cov-branch tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py`), run from the worktree root through a scratch `sh` script.
EXIT_CODE: 0
Output Summary:
- Reason: the light remediation executor's selection runs (06:42:52Z to 06:44:51Z, `evidence/other/task-check.remediation-1-P0-T1.2026-11-29T06-45.md`) rewrote `artifacts/test-execution/run-scope.jest.json`, `run-scope.pester.json`, and `run-scope.pytest.json`, so the reviewer's 06:36 reports no longer fell inside a recorded selection window. The executor's three records were copied to the session scratch directory before this run.
- Jest 06:46:50Z to 06:46:54Z: 18 suites, 290 tests, 0 failures; `coverage/lcov.info` written 06:46:54Z inside the `selection` window of `run-scope.jest.json`. The worktree held the executor's uncommitted F1 edits (cleanup skill, its bundle copy, wiring test); no production source file differs from head.
- pytest 06:46:54Z to 06:47:07Z: 9 passed; `artifacts/python/lcov.info` written 06:47:04Z inside the `selection` window of `run-scope.pytest.json`.
- Both reports are selection-scoped; repo-wide figures remain those of the final full gates (`final-qc-jest-coverage.2026-11-29T06-08.md`, `final-qc-pytest-coverage.2026-11-29T06-08.md`). `run-scope.pester.json` is the executor's record and was not changed.
