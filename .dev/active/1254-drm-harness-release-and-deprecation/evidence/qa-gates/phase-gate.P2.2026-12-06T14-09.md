# Phase Gate P2

Timestamp: 2026-12-06T14-09
Command: mcp run_poshqc_format; direct Invoke-ScriptAnalyzer and Invoke-Formatter on the changed PowerShell files; run-actionlint.ps1 over the three release workflows; one Pester launcher run over the union (run-test-suite.sh pester -TestPath <union>); one pytest launcher run (run-test-suite.sh pytest tests/scripts/dev_tools/test_workflow_npm_token_guard.py)
EXIT_CODE: 0
Output Summary:
- Format: MCP format made no further change; Invoke-Formatter on Invoke-ReleaseReconciliation.ps1 and the three changed test files: unchanged.
- Lint: Invoke-ScriptAnalyzer with the repository settings on the same four files: 0 findings each.
- actionlint: publish-extension.yml, publish-mcp-npm.yml, verify-published-releases.yml each exit 0 (the verify run includes the new floor step and the added pull_request path).
- Unit stage (Pester): 78 tests, 0 failed, 0 skipped, launcher exit 0.
- Unit stage (pytest, -n auto through the launcher): 70 passed, 0 failed; the token guard stays green, so no workflow references NPM_TOKEN or NODE_AUTH_TOKEN.
- A first pytest launcher call returned exit 75 (machine test-suite lock held by another worktree): recorded as a queue timeout, re-run after the holder finished.
- Selection-run coverage of scripts/dev-tools/Invoke-ReleaseReconciliation.ps1 (task check of P2-T3, 2-shard run of its suite and PublishExtensionWorkflow): 90.7% of lines, at least 85% and above the Phase 0 baseline figure of 89.66%.
- Task checks for P2-T1 to P2-T5 are folded into this gate and the P2-T1 actionlint and P2-T4 floor-source artifacts (executor-decisions item 9).

Union (rule: test files of each changed file and the files that name it): tests/scripts/workflows/PublishExtensionWorkflow.Tests.ps1, PublishMcpNpmWorkflow.Tests.ps1, VerifyPublishedReleasesWorkflow.Tests.ps1; tests/scripts/dev-tools/Invoke-ReleaseReconciliation.Tests.ps1, Invoke-ReleaseTagPush.Tests.ps1; pytest tests/scripts/dev_tools/test_workflow_npm_token_guard.py.
Pending-integration deselections: none.
