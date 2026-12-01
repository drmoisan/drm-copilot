# Task Check: AC-38 Fix Inside P4-T5 (issue #1248)

Timestamp: 2026-11-29T05-58
Command: artifacts/issue-1248-draft/issue-1248-taskcheck.sh fix38 @artifacts/issue-1248-draft/p2t2-regex.txt src/mcp-tools.ts test/mcp-handlers/additive-index-handlers.test.ts (format, lint, type check, then the jest-extension launcher suite over the 36 P2-T2 selection files)
EXIT_CODE: 0
Changed files: extensions/drm-copilot/src/mcp-tools.ts (inferWorkspaceRoot returns process.cwd() when normalizeWorkspaceRoot throws, so the tool's own input check fails inside the dispatcher's failure envelope), extensions/drm-copilot/test/mcp-handlers/additive-index-handlers.test.ts (the four AC-38 cases expect ok false with the input error as summary)
Reason: the self-review of P4-T5 (self-review.2026-11-29T05-55.md) had a FAIL row for AC-38; P4-T5 requires the FAIL to be fixed and Phase 4 re-run. src/mcp-tools.ts is in the P2-T2 file set, and the existing test "returns ok:false with the actionable message when workspace_root is omitted" (test/mcp-tools.workspace-root.test.ts) states the envelope contract the fix extends to empty and non-string values. No existing test asserted the earlier rejection. Supersedes the decision in evidence/other/deviation-ac-38.*.md.
Output Summary:
- prettier --check, eslint, tsc (src and tests): EXIT_CODE 0.
- Jest selection: EXIT_CODE 0; 36 suites, 429 passed, 0 failed, including the four AC-38 cases and test/mcp-tools.workspace-root.test.ts.
