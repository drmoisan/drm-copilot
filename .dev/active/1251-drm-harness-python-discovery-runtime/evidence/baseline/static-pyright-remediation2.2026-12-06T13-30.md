# Static Baseline: Pyright (remediation cycle 2)

Timestamp: 2026-12-06T13-30
Command: env -u VIRTUAL_ENV poetry run pyright packages/discovery-runtime/src scripts/dev_tools tests/discovery_runtime tests/scripts/dev_tools
EXIT_CODE: 1
Output Summary: 2 errors, 0 warnings, 0 informations. Both marker-caused, in tests/scripts/dev_tools/test_host_environment_contracts.py ('[' was not closed; Expected expression). No other finding. No tracked file changed.
