# Final QC: Python Static

Timestamp: 2026-12-06T09-18
Command: sh SCRATCH/issue-1251-static.sh final (black --check, ruff check --no-fix, pyright over packages/discovery-runtime/src scripts/dev_tools tests/discovery_runtime tests/scripts/dev_tools, each as env -u VIRTUAL_ENV poetry run <tool>)
EXIT_CODE: 0
Output Summary: one clean pass, no rewrite (git status --porcelain identical before and after). Finding counts equal the P0-T3 baselines (0 each), and the success-case lines match the P0-T3 lines.

| Step | Command | EXIT_CODE | Findings | Summary line |
| --- | --- | --- | --- | --- |
| Format | `env -u VIRTUAL_ENV poetry run black --check packages/discovery-runtime/src scripts/dev_tools tests/discovery_runtime tests/scripts/dev_tools` | 0 | 0 | "All done!", "992 files would be left unchanged." |
| Lint | `env -u VIRTUAL_ENV poetry run ruff check --no-fix packages/discovery-runtime/src scripts/dev_tools tests/discovery_runtime tests/scripts/dev_tools` | 0 | 0 | "All checks passed!" |
| Type check | `env -u VIRTUAL_ENV poetry run pyright packages/discovery-runtime/src scripts/dev_tools tests/discovery_runtime tests/scripts/dev_tools` | 0 | 0 | "0 errors, 0 warnings, 0 informations" |

The swept `tests/schemas/discovery` folder passed the same three tools at the P1 gate (18 files, 0 findings); no file changed since.
