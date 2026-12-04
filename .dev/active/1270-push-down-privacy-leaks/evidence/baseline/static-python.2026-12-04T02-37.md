# Static Baseline: Python

Timestamp: 2026-12-04T02-37
Command: env -u VIRTUAL_ENV poetry run black --check <files>; env -u VIRTUAL_ENV poetry run ruff check <files>; env -u VIRTUAL_ENV poetry run pyright <files> (SCRATCH/issue-1270-static-py.sh)
EXIT_CODE: 0
Output Summary:
- Files: scripts/dev_tools/new_potential_bug_entry.py, tests/scripts/dev_tools/test_new_potential_bug_entry.py, tests/scripts/dev_tools/test_new_active_feature_folder_part3.py, tests/scripts/dev_tools/test_single_pass_preflight_contracts.py, tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py
- black --check: EXIT_CODE 0; "5 files would be left unchanged."; findings 0
- ruff check: EXIT_CODE 0; "All checks passed!"; findings 0
- pyright: EXIT_CODE 0; "0 errors, 0 warnings, 0 informations"
