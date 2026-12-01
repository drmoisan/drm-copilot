# Python Static Baseline (Phase 0, issue #1248)

Timestamp: 2026-11-29T03-18
Command: env -u VIRTUAL_ENV poetry run black --check .; env -u VIRTUAL_ENV poetry run ruff check .; env -u VIRTUAL_ENV poetry run pyright (working directory repository root, run from SCRATCH/issue-1248-static.sh)
EXIT_CODE: 0
Output Summary:
- Format check (black --check .): EXIT_CODE 0; findings 0 ("1071 files would be left unchanged.").
- Lint (ruff check .): EXIT_CODE 0; findings 0 ("All checks passed!").
- Type check (pyright): EXIT_CODE 0; findings 0 ("0 errors, 0 warnings, 0 informations").
- Porcelain status before and after the run is identical.
