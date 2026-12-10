# Final Static Gate: Python (P3-T1)

Timestamp: 2026-12-10T17-33
Command: sh artifacts/issue-1286/final-static.sh (Python steps: env -u VIRTUAL_ENV poetry run black --check .; env -u VIRTUAL_ENV poetry run ruff check .; env -u VIRTUAL_ENV poetry run pyright)
EXIT_CODE: 0
Pass type: full
Tier: CURRENT
Output Summary:
- Step 1, Black `--check .`: EXIT_CODE 0, `1072 files would be left unchanged`, 0 files to reformat. Tree unchanged before and after the step (`git status --porcelain` digest `e69de29b`, the empty status).
- Step 2, Ruff `check .`: EXIT_CODE 0, `All checks passed!`, 0 findings.
- Step 3, Pyright: EXIT_CODE 0, `0 errors, 0 warnings, 0 informations`, 0 findings.
- Python file in scope: `tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py` (one literal). No new Python file.
