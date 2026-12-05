# Task check: P2-T2

Timestamp: 2026-12-05T03-18
Changed files:
- .github/workflows/publish-mcp-npm.yml (edited: new step `Check whether the version is already published`, `Publish to npm` condition extended, poll step mismatch error and warning-only timeout)
- tests/scripts/workflows/PublishMcpNpmWorkflow.Tests.ps1 (micro-fix inside this task: the R4.2 It reads the last non-blank line of the step block; the block also holds the comment lines that precede the next step, so comment lines are now skipped when reading the last statement; the assertion is unchanged)

Selection rule: the contract tests that read the changed workflow path: tests/scripts/workflows/PublishMcpNpmWorkflow.Tests.ps1 (Pester) and tests/scripts/dev_tools/test_workflow_npm_token_guard.py (pytest, reads every workflow file).

Commands:
1. Lint (workflow): sh SCRATCH/issue-723-actionlint.sh (scripts/dev-tools/run-actionlint.ps1 on publish-extension.yml and publish-mcp-npm.yml)
   EXIT_CODE: 0 (no findings)
2. Format and lint (test file): sh SCRATCH/issue-723-static-run.sh tests/scripts/workflows/PublishMcpNpmWorkflow.Tests.ps1
   EXIT_CODE: 0 (Formatted: 0; PSSA findings: 0; git status --porcelain unchanged)
3. Pester: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/workflows/PublishMcpNpmWorkflow.Tests.ps1
   First run EXIT_CODE: 1 (13 passed, 1 failed: the R4.2 It read a comment line of the next step as the last line; fixed as described above). Two later attempts exited 75 (TEST_EXECUTION_QUEUE_TIMEOUT, lock held by another worktree's suite run) and were re-run after the holder finished.
   Final EXIT_CODE: 0 (14 tests, 14 passed, 0 failed; every [P2-T1] expected failure now passes)
4. pytest: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest tests/scripts/dev_tools/test_workflow_npm_token_guard.py
   EXIT_CODE: 0 (70 passed, 0 failed). A first attempt exited 4 because the worktree virtual environment lacked pytest-xdist; `env -u VIRTUAL_ENV poetry -C <worktree> install` was run once and the selection re-run.

Output Summary: actionlint, format, lint, the Pester selection, and the token-guard pytest file pass. Not a gate; no coverage is claimed.
