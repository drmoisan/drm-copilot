# Final QC Static: Python

Timestamp: 2026-12-04T05-10
Command: sh SCRATCH/issue-1270-final-static.sh (env -u VIRTUAL_ENV poetry run black --check, ruff check, and pyright on the changed Python files; black --check scripts tests; ruff check scripts tests)
EXIT_CODE: 0
Output Summary:
- Changed Python files: scripts/dev_tools/new_potential_bug_entry.py, tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py, test_new_active_feature_folder_part3.py, test_new_potential_bug_entry.py, test_single_pass_preflight_contracts.py
- format (black --check, changed files): EXIT_CODE 0; "5 files would be left unchanged."; findings 0
- format (black --check scripts tests): EXIT_CODE 0; findings 0
- lint (ruff check, changed files and scripts tests): EXIT_CODE 0; "All checks passed!"; findings 0
- type check (pyright, changed files): EXIT_CODE 0; "0 errors, 0 warnings, 0 informations"
