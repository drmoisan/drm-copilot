# Task Check [P1-T5]

Timestamp: 2026-12-07T17-02
Command: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest tests/scripts/dev_tools/test_host_environment_contracts.py
EXIT_CODE: 0
Output Summary: 37 passed, 0 failed (24 xdist workers; the launcher supplies `-n auto`). Before the script change the same command gave 1 failed and 36 passed; the failure was test_post_create_profile_uses_resolved_workspace_directory, on the literal `/workspaces/` path.

Changed files: .devcontainer/post-create.sh, tests/scripts/dev_tools/test_host_environment_contracts.py.

Selection rule: the contract module that reads post-create.sh.

| Step | Command (from the worktree root, through sh SCRATCH/issue-1257-cycle1-t5-static.sh) | Exit code | Result |
| --- | --- | --- | --- |
| Shell format | shfmt -d .devcontainer/post-create.sh | 0 | no diff |
| Shell lint | shellcheck -x .devcontainer/post-create.sh | 0 | 0 findings |
| Shell syntax | bash -n .devcontainer/post-create.sh | 0 | no error |
| Python format | poetry run black --check (the test module) | 0 | 1 file would be left unchanged |
| Python lint | poetry run ruff check (the test module) | 0 | 0 findings |
| Python types | poetry run pyright (the test module) | 0 | 0 errors |

Shellcheck note: the baseline ran without `-x` and reported SC1091, because the sourced file was not an input. `-x` follows the `# shellcheck source=.devcontainer/lib/workspace.sh` directive that the script already had, so the sourced file is read and the run has zero findings. No check is disabled and no directive was added. A run without `-x` would still report SC1091.
