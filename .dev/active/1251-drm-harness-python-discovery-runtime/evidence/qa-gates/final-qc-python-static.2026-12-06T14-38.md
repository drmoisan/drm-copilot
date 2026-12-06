# Final QC: Python Static (remediation cycle 2, P3-T1)

Timestamp: 2026-12-06T14-38
Command: sh SCRATCH/issue-1251-static.sh final2 (env -u VIRTUAL_ENV poetry run black --check / ruff check --no-fix / pyright over packages/discovery-runtime/src scripts/dev_tools tests/discovery_runtime tests/scripts/dev_tools)
EXIT_CODE: 0
Output Summary: all three steps exit 0 on the synced head with no finding; the marker-caused baseline findings no longer exist.

| Step | Command | EXIT_CODE | Findings | P0-T2 baseline findings |
| --- | --- | --- | --- | --- |
| Format | env -u VIRTUAL_ENV poetry run black --check packages/discovery-runtime/src scripts/dev_tools tests/discovery_runtime tests/scripts/dev_tools | 0 | 0 (992 files would be left unchanged) | 1 (marker-caused) |
| Lint | env -u VIRTUAL_ENV poetry run ruff check --no-fix packages/discovery-runtime/src scripts/dev_tools tests/discovery_runtime tests/scripts/dev_tools | 0 | 0 (All checks passed!) | 13 (marker-caused) |
| Type check | env -u VIRTUAL_ENV poetry run pyright packages/discovery-runtime/src scripts/dev_tools tests/discovery_runtime tests/scripts/dev_tools | 0 | 0 (0 errors, 0 warnings, 0 informations) | 2 (marker-caused) |

No rewrite: black and ruff ran in check-only mode.
