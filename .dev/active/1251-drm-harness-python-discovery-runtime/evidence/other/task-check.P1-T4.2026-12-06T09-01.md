# Task Check P1-T4

Timestamp: 2026-12-06T09-01
Command: sh SCRATCH/issue-1251-static.sh p1t4; sh SCRATCH/issue-1251-selection-s.sh p1t4
EXIT_CODE: 0
Output Summary: static: black --check exit 0 ("All done!", "992 files would be left unchanged."), ruff check --no-fix exit 0 ("All checks passed!"), pyright exit 0 ("0 errors, 0 warnings, 0 informations"); git status --porcelain unchanged across the static run (no rewrite). Selection S: one parallel pytest -n auto run through the launcher, 8171 passed, 0 failed, 48.12 s. Three earlier launcher attempts exited 75 (TEST_EXECUTION_QUEUE_TIMEOUT, machine lock held by another worktree's Pester suite) and were re-run; they are queue timeouts, not failures.

Changed files: the 493 files and one directory rename listed in evidence/other/rename-apply.2026-12-06T08-54.md (python surface only); no hand edit.

Selection and rule: selection S of the plan conventions, adjusted by ED-3 (whole `tests/scripts/dev_tools/test_discovery_documentation_contracts.py` deselected; extension-owned) and ED-7 (`tests/schemas/discovery` added; python-owned and swept). Paths: `tests/discovery_runtime`, `tests/scripts/dev_tools/discovery`, `tests/schemas/discovery`, and under `tests/scripts/dev_tools/` the files `test_build_discovery_runtime.py`, `test_build_discovery_runtime_io.py`, `test_discovery_build_identity.py`, `test_validate_discovery_artifacts_dispatch.py`, `test_validate_discovery_schema_artifacts.py`, `test_acceptance_generation_projection.py`, `test_pyright_config_alignment.py`.

Changed-behavior tests named by the plan: `test_build_discovery_runtime.py::test_project_metadata_matches_runtime_contract`, `discovery/test_init_cli.py::test_console_script_registered_in_pyproject`, `test_pyright_config_alignment.py::test_pyright_excludes_nested_mirror_workspace_folder`, and the dotted-string patches in `tests/discovery_runtime` were updated by the tool together with the code they assert, and pass in S.
