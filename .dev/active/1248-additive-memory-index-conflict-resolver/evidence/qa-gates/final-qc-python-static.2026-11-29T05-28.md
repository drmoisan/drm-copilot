# Final QC Python Static (issue #1248)

Timestamp: 2026-11-29T05-28
Command: SCRATCH/issue-1248-static.sh (repository root): env -u VIRTUAL_ENV poetry run black --check .; env -u VIRTUAL_ENV poetry run ruff check .; env -u VIRTUAL_ENV poetry run pyright
EXIT_CODE: 0
Output Summary:
- Format (black --check .): EXIT_CODE 0; findings 0 ("1071 files would be left unchanged.").
- Lint (ruff check .): EXIT_CODE 0; findings 0 ("All checks passed!").
- Type check (pyright): EXIT_CODE 0; findings 0 ("0 errors, 0 warnings, 0 informations").
- Porcelain status before and after the run is identical. Baseline evidence/baseline/python-static.2026-11-29T03-18.md also recorded 0 findings for every step.
