# Static Baseline: Ruff (remediation cycle 2)

Timestamp: 2026-12-06T13-30
Command: env -u VIRTUAL_ENV poetry run ruff check --no-fix packages/discovery-runtime/src scripts/dev_tools tests/discovery_runtime tests/scripts/dev_tools
EXIT_CODE: 1
Output Summary: Found 13 errors. All 13 are marker-caused syntax errors in tests/scripts/dev_tools/test_host_environment_contracts.py at the three conflict marker lines and the first line of the HEAD hunk. No other finding. No tracked file changed.
