# Final Static QC: Python

Timestamp: 2026-12-06T16-19
Command: env -u VIRTUAL_ENV poetry run black --check . ; env -u VIRTUAL_ENV poetry run ruff check . ; env -u VIRTUAL_ENV poetry run pyright (run through sh SCRATCH/issue-1252-static.sh p3)
EXIT_CODE: 0
Head: 7a2e16b34
Output Summary: Black check exit 0, no-change output "1072 files would be left unchanged."; Ruff exit 0, "All checks passed!"; Pyright exit 0, "0 errors, 0 warnings, 0 informations".

| Step | Exit code | Findings |
| --- | --- | --- |
| black --check . | 0 | 0 |
| ruff check . | 0 | 0 |
| pyright | 0 | 0 |

