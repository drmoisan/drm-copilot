# Static Baseline - Pyright (Remediation Cycle 1) [P0-T2]

Timestamp: 2026-12-06T09-54
Command: env -u VIRTUAL_ENV poetry run pyright packages/discovery-runtime/src scripts/dev_tools tests/discovery_runtime tests/scripts/dev_tools
EXIT_CODE: 0
Output Summary:
- `0 errors, 0 warnings, 0 informations`; findings: 0. The run also printed the pyright-python new-version notice, which is informational.
- `git status --porcelain` was empty before and after the run (no tracked file changed).
