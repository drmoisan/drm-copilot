Timestamp: 2026-12-06T18-02
Command: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch --cov-report=term --cov-report=json:artifacts/python/coverage-1253.json
EXIT_CODE: 1
Head: 70d7ec5ff
Pass type: full
Tier: CURRENT
Output Summary: Phase 0 baseline, one pytest -n auto run through the launcher (171.48s). 17144 passed, 2 failed, 6 skipped. Repo-wide coverage from the JSON report: lines 98.03% (35429/36140), branches 95.52% (13124/13740), combined 97.34%. Module scripts.dev_tools.push_down_claude_gitignore_merge: lines 100% (48/48), branches 100% (14/14).

## Baseline Failures (2)

- `tests/scripts/dev_tools/test_host_environment_contracts.py::test_local_workspace_uses_live_source_and_isolated_linux_dependencies`
- `tests/scripts/dev_tools/test_host_environment_contracts.py::test_development_node_workflow_matches_host_baseline[_drm-harness-extension-tests.yml]`

Neither file is in the push-down surface (python surface; the failures name the extension-folder rename that the residual child completes).
