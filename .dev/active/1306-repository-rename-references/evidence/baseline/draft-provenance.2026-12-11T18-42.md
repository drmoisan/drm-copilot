# Draft provenance

Timestamp: 2026-12-11T18-42
Command: git diff --binary HEAD > SCRATCH/issue-1306-draft.patch
EXIT_CODE: 0
Output Summary: Patch written to SCRATCH/issue-1306-draft.patch, 56558 bytes, SHA-256 3975969b2087145cb382cb72a3552da705e62f3267349290450d69c112ab6bad (equal to the earlier backup hash). 26 tracked paths changed.

The draft predates the plan: the implementation was drafted in the working tree before promotion and before this plan existed. The tracked paths are restored to HEAD so the Phase 0 baseline describes the tree without the draft; Phase 1 re-applies the patch.

## Tracked paths (26)

- .agents/skills/execution-environment/SKILL.md
- .claude/skills/execution-environment/SKILL.md
- .devcontainer/CODESPACES-SETUP.md
- .devcontainer/RECREATE-CODESPACE.md
- .devcontainer/codespaces/devcontainer.json
- extensions/drm-harness/CHANGELOG.md
- extensions/drm-harness/README.md
- extensions/drm-harness/package.json
- extensions/drm-harness/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md
- extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md
- extensions/drm-harness/src/lib/push-down-integration/integration-validate-artifacts.ts
- extensions/drm-harness/src/lib/push-down/legacy-name-mapping.ts
- extensions/drm-harness/src/lib/push-down/push-down-ci-workflows.ts
- extensions/drm-harness/test/lib/push-down-integration/integration-legacy-names.test.ts
- extensions/drm-harness/test/lib/push-down-integration/integration-test-helpers.ts
- extensions/drm-harness/test/lib/push-down-integration/integration-validate-artifacts.test.ts
- extensions/drm-harness/test/lib/push-down/legacy-name-mapping.test.ts
- extensions/drm-harness/test/lib/push-down/push-down-ci-contract.test.ts
- extensions/drm-harness/test/lib/push-down/push-down-ci-workflows.test.ts
- extensions/drm-harness/test/lib/push-down/push-down-harness.ci-workflows.test.ts
- packages/mcp-server/package.json
- scripts/product-rename/rename-mapping.json
- tests/scripts/product-rename/Invoke-ProductRename.Apply.Tests.ps1
- tests/scripts/product-rename/Invoke-ProductRenameGuard.Tests.ps1
- tests/scripts/product-rename/ProductRename.Mapping.Tests.ps1
- tests/scripts/product-rename/ProductRename.SpecTables.ps1

Untracked paths left untouched: .dev/potential/promoted/2026-12-11-repository-rename-references.md and .dev/active/1306-repository-rename-references/
