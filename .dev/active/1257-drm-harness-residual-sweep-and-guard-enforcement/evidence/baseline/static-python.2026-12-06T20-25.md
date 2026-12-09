# Static Baseline - Python [P0-T2]

Timestamp: 2026-12-06T20-25
Command: env -u VIRTUAL_ENV poetry run black --check .; env -u VIRTUAL_ENV poetry run ruff check .; env -u VIRTUAL_ENV poetry run pyright
EXIT_CODE: 0
Output Summary: Black check exit 0 (1072 files would be left unchanged). Ruff exit 0 (All checks passed!). Pyright exit 0 (0 errors, 0 warnings, 0 informations). Observed on the child branch at the integration tip.

| Step | Command | Exit code | Finding count |
| --- | --- | --- | --- |
| Format check | poetry run black --check . | 0 | 0 files would be reformatted (1072 unchanged) |
| Lint | poetry run ruff check . | 0 | 0 |
| Type check | poetry run pyright | 0 | 0 errors, 0 warnings |
