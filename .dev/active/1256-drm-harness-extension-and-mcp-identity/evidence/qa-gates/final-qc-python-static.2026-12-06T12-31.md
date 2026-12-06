# Final QC: Python static ([P4-T1])

Timestamp: 2026-12-06T12-31
Command: env -u VIRTUAL_ENV poetry run black --check .; env -u VIRTUAL_ENV poetry run ruff check .; env -u VIRTUAL_ENV poetry run pyright (through SCRATCH/exec/issue-1256-static.sh in pass 3)
EXIT_CODE: 0
Output Summary:
- Head: 1ad990ecf380e5f38d0d0f35b414be546260525b (clean tree).
- Black: exit 0, "1072 files would be left unchanged." (no file changed).
- Ruff: exit 0, "All checks passed!" (0 findings).
- Pyright: exit 0, "0 errors, 0 warnings, 0 informations".
- New static findings against the Phase 0 baseline: 0. No Python file is added by this branch.
