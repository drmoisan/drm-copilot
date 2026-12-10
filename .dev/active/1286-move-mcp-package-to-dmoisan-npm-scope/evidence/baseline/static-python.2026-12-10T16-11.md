# Static Baseline: Python (P0-T1)

Timestamp: 2026-12-10T16-10
Command: sh SCRATCH/issue-1286-py-static2.sh (runs, from the worktree root, `env -u VIRTUAL_ENV poetry run black --check .`, `env -u VIRTUAL_ENV poetry run ruff check .`, `env -u VIRTUAL_ENV poetry run pyright`)
EXIT_CODE: 0
Output Summary:
- Step 1, Black check: EXIT_CODE: 0. Output: `1072 files would be left unchanged.` Finding count: 0.
- Step 2, Ruff: EXIT_CODE: 0. Output: `All checks passed!` Finding count: 0.
- Step 3, Pyright: EXIT_CODE: 0. Output: `0 errors, 0 warnings, 0 informations`. Finding count: 0.
