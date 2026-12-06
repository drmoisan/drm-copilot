# Task Check P1-T2 (remediation cycle 2)

Timestamp: 2026-12-06T13-53
Command: sh SCRATCH/issue-1251-tc-p1.sh; then env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest tests/scripts/dev_tools/test_host_environment_contracts.py::test_local_workspace_uses_live_source_and_isolated_linux_dependencies -p no:cacheprovider (re-run on exit 75 by SCRATCH/issue-1251-retry.sh; 11 queue timeouts, then one run)
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: conflict resolved to the ours side. Marker count 0; `/workspaces/drm-copilot` count in the file 0. black --check exit 0 (1 file unchanged); ruff check --no-fix exit 0 (All checks passed); pyright exit 0 (0 errors). The selected node failed as expected (1 failed in 3.32s): the assertion on `workspaceFolder` reads `/workspaces/drm-copilot` from `.devcontainer/local/devcontainer.json`, which `Get-ProductRenameSurfaceMap` assigns to the `residual` surface (not the python surface). The failure is a pre-rename token in another surface's data file; it is classified as pending integration in P1-T6.

- Changed files: tests/scripts/dev_tools/test_host_environment_contracts.py.
- Selection rule: the changed test file's own node (the conflict lies inside this test function); every other node in the file is unchanged.
- Selection: tests/scripts/dev_tools/test_host_environment_contracts.py::test_local_workspace_uses_live_source_and_isolated_linux_dependencies.
