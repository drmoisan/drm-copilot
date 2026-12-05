# Task check: P2-T3

Timestamp: 2026-12-05T03-21
Changed files:
- .github/workflows/publish-extension.yml (edited: step `Wait for the pinned MCP server version on npm` before `Publish to Marketplace`; job `publish` `timeout-minutes: 330`)
- tests/scripts/workflows/PublishExtensionWorkflow.Tests.ps1 (edited: eight new Its for R3.1-R3.5 and the two boundary invariants; the ten existing Its unchanged)

Selection rule: the contract tests that read the changed workflow path: tests/scripts/workflows/PublishExtensionWorkflow.Tests.ps1 (Pester) and tests/scripts/dev_tools/test_workflow_npm_token_guard.py (pytest, reads every workflow file).

Commands:
1. Lint (workflow): sh SCRATCH/issue-723-actionlint.sh (scripts/dev-tools/run-actionlint.ps1 on both publish workflows)
   EXIT_CODE: 0 (no findings)
2. Format and lint (test file): sh SCRATCH/issue-723-static-run.sh tests/scripts/workflows/PublishExtensionWorkflow.Tests.ps1
   EXIT_CODE: 0 (Formatted: 0; PSSA findings: 0; git status --porcelain unchanged)
3. Pester: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/workflows/PublishExtensionWorkflow.Tests.ps1
   EXIT_CODE: 0 (18 tests, 18 passed, 0 failed)
4. pytest: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest tests/scripts/dev_tools/test_workflow_npm_token_guard.py
   EXIT_CODE: 0 (70 passed, 0 failed)

Output Summary: actionlint, format, lint, the Pester selection, and the token-guard pytest file pass. Not a gate; no coverage is claimed.
