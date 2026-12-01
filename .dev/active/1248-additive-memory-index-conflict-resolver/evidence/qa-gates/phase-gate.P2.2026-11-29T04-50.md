# Phase Gate P2 (issue #1248)

Timestamp: 2026-11-29T04-50
Command: artifacts/issue-1248-draft/issue-1248-gate.sh gate-p2 @artifacts/issue-1248-draft/gate-p2-regex.txt (extensions/drm-copilot: npx prettier --check "src/**/*.ts" "test/**/*.ts" "*.json" "*.cjs"; npx eslint src test; npx tsc -p ./ --noEmit; npx tsc -p tsconfig.jest.json --noEmit; repository root: env -u VIRTUAL_ENV poetry run black --check .; ruff check .; pyright; python -m scripts.dev_tools.generate_codex_agent_variants --check; Jest union through sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension "--testPathPatterns=<union regex>" --json); env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest tests/scripts/dev_tools/test_discovery_documentation_contracts.py tests/scripts/dev_tools/test_host_environment_contracts.py; sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-runtime/copilot-layer-retirement.Tests.ps1 tests/scripts/dev-tools/publish-sideloaded-extension.Tests.ps1 tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1
EXIT_CODE: 0
Rule: the union of the P2-T1 to P2-T6 task selections, each derived by the task-selection rule of the Test Cadence section (the mirrored tests of each changed production file plus every test file that imports or names a changed module or path, found by searching extensions/drm-copilot/test and tests/), with the P2-T7 Pester contract file included.
Union (Jest, 83 files):
- test/additive-index-command-registration.test.ts
- test/additive-index-scm-context.test.ts
- test/claude-worktree-session-command.test.ts
- test/codex-native-converter-handlers.test.ts
- test/codex-worktree-session-command.test.ts
- test/development-docs-migration-coverage-contracts.test.ts
- test/discovery-artifact-commands.test.ts
- test/discovery-coverage-contracts.test.ts
- test/extension.collect-commit-context-inprocess.test.ts
- test/extension.collect-pr-context.test.ts
- test/extension.collect-pr-context-gh-resolution.test.ts
- test/extension.discovery-commands.test.ts
- test/extension.list-mcp-tools.test.ts
- test/extension.new-active-feature-folder.test.ts
- test/extension.new-active-feature-folder-inprocess.test.ts
- test/extension.new-potential-bug-entry-inprocess.test.ts
- test/extension.potential-to-issue.test.ts
- test/extension.push-down-claude-customizations.test.ts
- test/extension.resolve-atomic-plan-prompt.test.ts
- test/extension.resolve-hard-lock-prompt.test.ts
- test/extension.resolve-policy-audit-template.test.ts
- test/extension.run-poshqc-commands.test.ts
- test/extension.run-poshqc-suite.test.ts
- test/extension.test.ts
- test/extension.workflow-commands.test.ts
- test/jest-config-resolution.test.ts
- test/lib/validate/plan-gate-scratch.test.ts
- test/mcp-additive-index-tool-definitions.test.ts
- test/mcp-development-docs-tool-definitions.test.ts
- test/mcp-discovery-authority-tool-definitions.test.ts
- test/mcp-discovery-authority-tools.gate.test.ts
- test/mcp-discovery-authority-tools.test.ts
- test/mcp-discovery-authorization-gate.test.ts
- test/mcp-discovery-tool-definitions.test.ts
- test/mcp-docs-tool-definitions.test.ts
- test/mcp-epic-validation-definitions.test.ts
- test/mcp-handlers/additive-index-handlers.test.ts
- test/mcp-handlers/development-docs-migration-handler.test.ts
- test/mcp-handlers/docs-handlers.test.ts
- test/mcp-handlers/orchestration-handoff-handlers.test.ts
- test/mcp-handlers/push-down-integration-handlers.test.ts
- test/mcp-parallel-validation-definitions.test.ts
- test/mcp-plan-gate-warning-projection.test.ts
- test/mcp-provider.test.ts
- test/mcp-push-down-integration-tool-definitions.test.ts
- test/mcp-repo-automation-tool-definitions.test.ts
- test/mcp-server.discovery.test.ts
- test/mcp-server.docs.test.ts
- test/mcp-server.push-down-integration-tools.test.ts
- test/mcp-server.test.ts
- test/mcp-server-epic-validation.test.ts
- test/mcp-server-parallel-validation.test.ts
- test/mcp-tool-inputs.push-down-ci-workflows.test.ts
- test/mcp-tool-inputs.push-down-planning.test.ts
- test/mcp-tools.codex-native-converter.test.ts
- test/mcp-tools.development-docs.test.ts
- test/mcp-tools.discovery.test.ts
- test/mcp-tools.potential-to-issue-target-repository.test.ts
- test/mcp-tools.push-down-claude.test.ts
- test/mcp-tools.workspace-root.test.ts
- test/package-typecheck-script.test.ts
- test/packaging/additive-index-scm-menus.test.ts
- test/packaging/discovery-resources.test.ts
- test/push-down-claude-handler.test.ts
- test/push-down-wrapper-compatibility.test.ts
- test/repo-automation-dispatch.test.ts
- test/repo-automation-dispatch-pr-context-verification.test.ts
- test/repo-automation-execute-docs.test.ts
- test/repo-automation-hard-lock-prompt.test.ts
- test/repo-automation-orchestration-validation.test.ts
- test/repo-automation-render-subagent-tree.test.ts
- test/repo-automation-service.codex-native-converter.test.ts
- test/repo-automation-service.development-docs.test.ts
- test/repo-automation-service.discovery.test.ts
- test/repo-automation-service.new-potential-entry-root.test.ts
- test/repo-automation-service.push-down-claude.test.ts
- test/repo-automation-service.push-down-codex.test.ts
- test/repo-automation-service.resolve-atomic-plan-prompt.test.ts
- test/repo-automation-service.test.ts
- test/repo-automation-service-additive-index.test.ts
- test/repo-automation-service-discovery.test.ts
- test/repo-automation-service-discovery-agent.finalize.test.ts
- test/repo-automation-service-push-down-integration-tools.test.ts
Union (pytest): tests/scripts/dev_tools/test_discovery_documentation_contracts.py, tests/scripts/dev_tools/test_host_environment_contracts.py.
Union (Pester): tests/scripts/claude-runtime/copilot-layer-retirement.Tests.ps1, tests/scripts/dev-tools/publish-sideloaded-extension.Tests.ps1, tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1.
Output Summary:
- Stage 1 format: prettier --check EXIT_CODE 0; black --check EXIT_CODE 0.
- Stage 2 lint: eslint src test EXIT_CODE 0, 0 findings; ruff EXIT_CODE 0.
- Stage 3 type check: tsc (src) EXIT_CODE 0; tsc (tests) EXIT_CODE 0; pyright EXIT_CODE 0, 0 errors.
- Stage 4 architecture boundaries: no boundary tool is configured for extensions/drm-copilot.
- Stage 5 unit: Jest EXIT_CODE 0, 83 suites, 816 passed, 0 failed; pytest EXIT_CODE 0, 68 passed; Pester EXIT_CODE 0, merged JUnit tests=47, failures=0.
- Stage 6 contract: Codex generator --check EXIT_CODE 0.
- One clean pass; no step failed or rewrote a file.
