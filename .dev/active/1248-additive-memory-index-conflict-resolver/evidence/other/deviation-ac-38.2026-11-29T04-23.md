# Deviation: AC-38 empty and non-string workspace_root (issue #1248)

Timestamp: 2026-11-29T04-23
Task: P2-T2
Criterion: AC-38 states that a missing, empty, or non-string workspace_root and any extra property each produce an ok false result in test/mcp-handlers/additive-index-handlers.test.ts.
Observed: through dispatchRepoAutomationTool, a missing workspace_root and an extra property produce ok false. An empty workspace_root and a non-string workspace_root reject the dispatch with "Field 'workspace_root' is required." and "Field 'workspace_root' must be a string.". The cause is existing shared code: dispatchRepoAutomationTool in extensions/drm-copilot/src/mcp-tools.ts calls inferWorkspaceRoot, which calls normalizeWorkspaceRoot, before its try block, so the failure envelope does not apply. This holds for every repo-automation tool, including the push-down integration tools, whose tests cover only the missing and extra-property cases. In the MCP server the rejection becomes a protocol error, not a tool result.
Decision: the plan does not include a change to the shared dispatcher, and that change would alter the behavior of all 53 tools. The executor did not make it. The handler test asserts the observed behavior for the two inputs: the dispatch and the handler's own input check both reject, and the service is never called.
Status: AC-38 is left unchecked in spec.md. Required follow-up for the orchestrator: decide whether to move the inferWorkspaceRoot call inside the try block of dispatchRepoAutomationTool (a shared behavior change with its own tests) or to amend AC-38.
