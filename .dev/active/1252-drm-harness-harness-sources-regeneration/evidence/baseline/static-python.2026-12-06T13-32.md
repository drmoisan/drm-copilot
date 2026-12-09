# Phase 0 Static Baseline: Python

Timestamp: 2026-12-06T13-24
Command: env -u VIRTUAL_ENV poetry run black --check . ; env -u VIRTUAL_ENV poetry run ruff check . ; env -u VIRTUAL_ENV poetry run pyright (run through sh SCRATCH/issue-1252-static.sh p0)
EXIT_CODE: 0
Head: f1fd45a0877b48b035f22f6ef6063551f65e08d6
Output Summary: Black check exit 0, "1072 files would be left unchanged." (0 findings); Ruff exit 0, "All checks passed!" (0 findings); Pyright exit 0, "0 errors, 0 warnings, 0 informations" (0 findings).

| Step | Exit code | Findings |
| --- | --- | --- |
| black --check . | 0 | 0 |
| ruff check . | 0 | 0 |
| pyright | 0 | 0 |

