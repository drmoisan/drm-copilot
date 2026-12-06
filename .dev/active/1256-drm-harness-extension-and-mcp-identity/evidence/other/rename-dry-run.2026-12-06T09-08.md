# Product Rename Report

- Mode: dry-run
- Surface: extension
- Scope: full-mapping
- Mapping version: 1

## Summary

| Metric | Value |
| --- | --- |
| Files changed | 115 |
| Occurrences | 726 |
| Path renames | 1 |
| .dev/active folders included | 3 |
| .dev/active folders excluded | 122 |
| Skipped files | 3 |

## Files

| Path | Surface | Occurrences | Detail |
| --- | --- | --- | --- |
| .dev/engineering/legacy-discovery-and-parity/cli-reference.md | extension | 6 | `drmCopilotExtension` x2; `drm-copilot` x2; `drm_copilot` x2 |
| .github/dependabot.yml | extension | 2 | `drm-copilot` x2 |
| .github/workflows/_npm-audit-gate.yml | extension | 1 | `drm-copilot` x1 |
| .gitignore | extension | 6 | `drm-copilot` x6 |
| .vscode/launch.json | extension | 1 | `drm-copilot` x1 |
| .vscode/settings.json | extension | 2 | `drm-copilot` x2 |
| .vscode/tasks.json | extension | 4 | `drm-copilot` x4 |
| extensions/drm-copilot/README.md | extension | 62 | `@danmoisan/drm-copilot-mcp` x1; `drmCopilotExtension` x39; `drm-copilot` x21; `drmCopilot` x1 |
| extensions/drm-copilot/package.json | extension | 94 | `drmCopilotExtension` x45; `drm-copilot` x46; `drmCopilot` x3 |
| extensions/drm-copilot/src/additive-index-command-registration.ts | extension | 2 | `drmCopilotExtension` x2 |
| extensions/drm-copilot/src/additive-index-scm-context.ts | extension | 1 | `drmCopilot` x1 |
| extensions/drm-copilot/src/command-runtime.ts | extension | 1 | `drm-copilot` x1 |
| extensions/drm-copilot/src/discovery-artifact-command-registration.ts | extension | 6 | `drmCopilotExtension` x3; `drm-copilot` x3 |
| extensions/drm-copilot/src/discovery-authority-record.ts | extension | 1 | `drm_copilot` x1 |
| extensions/drm-copilot/src/discovery-capabilities.ts | extension | 1 | `drm-copilot` x1 |
| extensions/drm-copilot/src/discovery-runtime.ts | extension | 4 | `drm_copilot` x4 |
| extensions/drm-copilot/src/discovery-workspace-command-registration.ts | extension | 16 | `drmCopilotExtension` x10; `drm-copilot` x6 |
| extensions/drm-copilot/src/document-workflow-commands.ts | extension | 7 | `drmCopilotExtension` x6; `drm-copilot` x1 |
| extensions/drm-copilot/src/extension-command-helpers.ts | extension | 2 | `drm-copilot` x2 |
| extensions/drm-copilot/src/extension.ts | extension | 17 | `drmCopilotExtension` x14; `drm-copilot` x3 |
| extensions/drm-copilot/src/lib/additive-index/additive-index-scm-context-key.ts | extension | 2 | `drmCopilot` x2 |
| extensions/drm-copilot/src/lib/codex-native-converter/rewrites-rules.ts | extension | 8 | `drmCopilotExtension` x8 |
| extensions/drm-copilot/src/lib/codex-native-converter/rewrites.ts | extension | 1 | `drmCopilotExtension` x1 |
| extensions/drm-copilot/src/lib/hello-message.ts | extension | 1 | `drmCopilotExtension` x1 |
| extensions/drm-copilot/src/lib/subagent-tree/quick-pick-labels.ts | extension | 1 | `drmCopilotExtension` x1 |
| extensions/drm-copilot/src/lib/validate/parallel-orchestrator-state-cohort-barrier.ts | extension | 1 | `drm-copilot` x1 |
| extensions/drm-copilot/src/lib/validate/semantic-mcp-identity.ts | extension | 6 | `drm-copilot` x5; `drm_copilot` x1 |
| extensions/drm-copilot/src/mcp-provider.ts | extension | 3 | `drmCopilotExtension` x1; `drm-copilot` x1; `drmCopilot` x1 |
| extensions/drm-copilot/src/mcp-server.ts | extension | 1 | `drmCopilotExtension` x1 |
| extensions/drm-copilot/src/migrate-development-docs-cli.ts | extension | 1 | `@danmoisan/drm-copilot-mcp` x1 |
| extensions/drm-copilot/src/poshqc-command-registration.ts | extension | 8 | `drmCopilotExtension` x4; `drm-copilot` x4 |
| extensions/drm-copilot/src/poshqc-folder-picker.ts | extension | 1 | `drm-copilot` x1 |
| extensions/drm-copilot/src/poshqc-terminal-output.ts | extension | 2 | `drm-copilot` x2 |
| extensions/drm-copilot/src/repo-automation-command-registration-admin.ts | extension | 25 | `drmCopilotExtension` x15; `drm-copilot` x10 |
| extensions/drm-copilot/src/repo-automation-command-registration-feature-workflows.ts | extension | 19 | `drmCopilotExtension` x10; `drm-copilot` x9 |
| extensions/drm-copilot/src/runtime-detection.ts | extension | 3 | `drmCopilotExtension` x3 |
| extensions/drm-copilot/src/subagent-tree-command.ts | extension | 3 | `drmCopilotExtension` x2; `drm-copilot` x1 |
| extensions/drm-copilot/src/terminal-writer.ts | extension | 2 | `drm-copilot` x2 |
| extensions/drm-copilot/test/additive-index-command-registration.test.ts | extension | 1 | `drm-copilot` x1 |
| extensions/drm-copilot/test/additive-index-scm-context.test.ts | extension | 2 | `drmCopilot` x2 |
| extensions/drm-copilot/test/claude-worktree-session-command.test.ts | extension | 8 | `drmCopilotExtension` x7; `drm-copilot` x1 |
| extensions/drm-copilot/test/claude-worktree-session.test.ts | extension | 2 | `drm-copilot` x2 |
| extensions/drm-copilot/test/codex-worktree-session-command.test.ts | extension | 18 | `drmCopilotExtension` x17; `drm-copilot` x1 |
| extensions/drm-copilot/test/discovery-artifact-commands.test.ts | extension | 12 | `drmCopilotExtension` x12 |
| extensions/drm-copilot/test/discovery-authority-paths.test.ts | extension | 1 | `drm-copilot` x1 |
| extensions/drm-copilot/test/discovery-authority.test.ts | extension | 1 | `drm-copilot` x1 |
| extensions/drm-copilot/test/discovery-grant-test-support.ts | extension | 1 | `mcp__drm-copilot__` x1 |
| extensions/drm-copilot/test/discovery-public-workflow.test.ts | extension | 1 | `drm_copilot` x1 |
| extensions/drm-copilot/test/discovery-runtime.test.ts | extension | 1 | `drm_copilot` x1 |
| extensions/drm-copilot/test/extension-test-harness.ts | extension | 6 | `drmCopilotExtension` x6 |
| extensions/drm-copilot/test/extension.collect-commit-context-inprocess.test.ts | extension | 6 | `drmCopilotExtension` x5; `drm-copilot` x1 |
| extensions/drm-copilot/test/extension.collect-commit-context.integration.test.ts | extension | 3 | `drmCopilotExtension` x3 |
| extensions/drm-copilot/test/extension.collect-pr-context-gh-resolution.test.ts | extension | 2 | `drmCopilotExtension` x1; `drm-copilot` x1 |
| extensions/drm-copilot/test/extension.collect-pr-context.test.ts | extension | 13 | `drmCopilotExtension` x12; `drm-copilot` x1 |
| extensions/drm-copilot/test/extension.discovery-commands.test.ts | extension | 2 | `drmCopilotExtension` x1; `drm_copilot` x1 |
| extensions/drm-copilot/test/extension.integration.test.ts | extension | 10 | `drmCopilotExtension` x9; `drm-copilot` x1 |
| extensions/drm-copilot/test/extension.list-mcp-tools.test.ts | extension | 5 | `drmCopilotExtension` x3; `drm-copilot` x2 |
| extensions/drm-copilot/test/extension.new-active-feature-folder-inprocess.test.ts | extension | 4 | `drmCopilotExtension` x3; `drm-copilot` x1 |
| extensions/drm-copilot/test/extension.new-active-feature-folder.test.ts | extension | 12 | `drmCopilotExtension` x11; `drm-copilot` x1 |
| extensions/drm-copilot/test/extension.new-potential-bug-entry-inprocess.test.ts | extension | 9 | `drmCopilotExtension` x8; `drm-copilot` x1 |
| extensions/drm-copilot/test/extension.potential-to-issue.test.ts | extension | 16 | `drmCopilotExtension` x15; `drm-copilot` x1 |
| extensions/drm-copilot/test/extension.resolve-atomic-plan-prompt.test.ts | extension | 8 | `drmCopilotExtension` x7; `drm-copilot` x1 |
| extensions/drm-copilot/test/extension.resolve-hard-lock-prompt.test.ts | extension | 8 | `drmCopilotExtension` x7; `drm-copilot` x1 |
| extensions/drm-copilot/test/extension.resolve-policy-audit-template.test.ts | extension | 6 | `drmCopilotExtension` x4; `drm-copilot` x2 |
| extensions/drm-copilot/test/extension.run-poshqc-commands.test.ts | extension | 9 | `drmCopilotExtension` x9 |
| extensions/drm-copilot/test/extension.run-poshqc-suite.test.ts | extension | 6 | `drmCopilotExtension` x5; `drm-copilot` x1 |
| extensions/drm-copilot/test/extension.test.ts | extension | 39 | `drmCopilotExtension` x38; `drm-copilot` x1 |
| extensions/drm-copilot/test/extension.workflow-commands.test.ts | extension | 29 | `drmCopilotExtension` x27; `drm-copilot` x1; `drmCopilot` x1 |
| extensions/drm-copilot/test/jest-config-resolution.test.ts | extension | 11 | `drm-copilot` x11 |
| extensions/drm-copilot/test/lib/additive-index/additive-index-scm-context-key.test.ts | extension | 2 | `drmCopilot` x2 |
| extensions/drm-copilot/test/lib/codex-native-converter/engine.test.ts | extension | 2 | `drmCopilotExtension` x2 |
| extensions/drm-copilot/test/lib/codex-native-converter/rewrites.test.ts | extension | 3 | `drmCopilotExtension` x3 |
| extensions/drm-copilot/test/lib/development-docs/no-vscode-import.test.ts | extension | 1 | `drm-copilot` x1 |
| extensions/drm-copilot/test/lib/potential-to-issue/repo-slug.test.ts | extension | 1 | `drm-copilot` x1 |
| extensions/drm-copilot/test/lib/subagent-tree/session-transcript-resolver.test.ts | extension | 1 | `drm-copilot` x1 |
| extensions/drm-copilot/test/lib/subagent-tree/workspace-encoding.test.ts | extension | 3 | `drm-copilot` x3 |
| extensions/drm-copilot/test/lib/validate/epic-orchestrator-state-early-start.test.ts | extension | 1 | `drm-copilot` x1 |
| extensions/drm-copilot/test/lib/validate/epic-orchestrator-state-wave-barrier.test.ts | extension | 1 | `drm-copilot` x1 |
| extensions/drm-copilot/test/lib/validate/orchestration-handoff-authority-service-binding.test.ts | extension | 1 | `drm-copilot` x1 |
| extensions/drm-copilot/test/lib/validate/orchestrator-state-blocked-reason-backcompat.test.ts | extension | 1 | `drm-copilot` x1 |
| extensions/drm-copilot/test/lib/validate/orchestrator-state-blocked-reason-parity.test.ts | extension | 1 | `drm-copilot` x1 |
| extensions/drm-copilot/test/lib/validate/orchestrator-state-blocked-reason.test.ts | extension | 1 | `drm-copilot` x1 |
| extensions/drm-copilot/test/lib/validate/orchestrator-state-promotion-type-parity.test.ts | extension | 1 | `drm-copilot` x1 |
| extensions/drm-copilot/test/lib/validate/orchestrator-state-remediation-backcompat.test.ts | extension | 1 | `drm-copilot` x1 |
| extensions/drm-copilot/test/lib/validate/orchestrator-state-remediation-loop-parity.test.ts | extension | 1 | `drm-copilot` x1 |
| extensions/drm-copilot/test/lib/validate/orchestrator-state-stage-timing.test.ts | extension | 1 | `drm-copilot` x1 |
| extensions/drm-copilot/test/lib/validate/parallel-cohort-barrier-parity.test.ts | extension | 1 | `drm-copilot` x1 |
| extensions/drm-copilot/test/lib/validate/parallel-kickoff-fixtures.ts | extension | 1 | `drm-copilot` x1 |
| extensions/drm-copilot/test/lib/validate/parallel-kickoff-template-seam.test.ts | extension | 2 | `drm-copilot` x2 |
| extensions/drm-copilot/test/lib/validate/parallel-state-scheduling-parity.test.ts | extension | 1 | `drm-copilot` x1 |
| extensions/drm-copilot/test/lib/validate/semantic-mcp-identity.test.ts | extension | 18 | `mcp__drm-copilot__` x8; `drm-copilot` x7; `drm_copilot` x3 |
| extensions/drm-copilot/test/mcp-provider.test.ts | extension | 2 | `drmCopilotExtension` x2 |
| extensions/drm-copilot/test/package-sync-ci-workflows-script.test.ts | extension | 3 | `drm-copilot` x3 |
| extensions/drm-copilot/test/packaging/additive-index-scm-menus.test.ts | extension | 5 | `drmCopilotExtension` x1; `drm-copilot` x2; `drmCopilot` x2 |
| extensions/drm-copilot/test/packaging/additive-index-wiring.test.ts | extension | 8 | `mcp__drm-copilot__` x2; `drm-copilot` x6 |
| extensions/drm-copilot/test/packaging/discovery-resources.test.ts | extension | 6 | `drm-copilot` x2; `drm_copilot` x2; `drmCopilot` x2 |
| extensions/drm-copilot/test/repo-automation-command-registration-admin.test.ts | extension | 10 | `drmCopilotExtension` x9; `drm-copilot` x1 |
| extensions/drm-copilot/test/repo-automation-execute-discovery.test.ts | extension | 1 | `drm_copilot` x1 |
| extensions/drm-copilot/test/subagent-tree-command-test-support.ts | extension | 2 | `drm-copilot` x2 |
| extensions/drm-copilot/test/subagent-tree-command.quick-pick.test.ts | extension | 3 | `drmCopilotExtension` x2; `drm-copilot` x1 |
| extensions/drm-copilot/test/subagent-tree-command.test.ts | extension | 6 | `drmCopilotExtension` x5; `drm-copilot` x1 |
| extensions/drm-copilot/test/tools/generate-privacy-lowercase-data.test.ts | extension | 1 | `drm-copilot` x1 |
| extensions/drm-copilot/test/tools/sync-ci-workflow-bundle.test.ts | extension | 2 | `drm-copilot` x2 |
| jest.config.cjs | extension | 1 | `drm-copilot` x1 |
| package.json | extension | 2 | `drm-copilot` x2 |
| packages/mcp-server/README.md | extension | 11 | `@danmoisan/drm-copilot-mcp` x5; `drm-copilot` x6 |
| packages/mcp-server/esbuild-mcp-server.cjs | extension | 4 | `drm-copilot` x4 |
| packages/mcp-server/package.json | extension | 3 | `@danmoisan/drm-copilot-mcp` x1; `drm-copilot` x2 |
| packages/mcp-server/prepack.cjs | extension | 1 | `drm-copilot` x1 |
| packages/mcp-server/tsconfig.json | extension | 2 | `drm-copilot` x2 |
| quality-tiers.yml | extension | 1 | `drm-copilot` x1 |
| run-node-tool.cjs | extension | 1 | `drm-copilot` x1 |
| tests/scripts/dev-tools/publish-sideloaded-extension.Tests.ps1 | extension | 8 | `drm-copilot` x8 |
| tests/scripts/dev_tools/test_discovery_documentation_contracts.py | extension | 9 | `drmCopilotExtension` x1; `drm-copilot` x7; `drm_copilot` x1 |
| tests/unit/jest-config-resolution.test.ts | extension | 12 | `drm-copilot` x12 |

## Path Renames

| Old | New | Unit | Status |
| --- | --- | --- | --- |
| extensions/drm-copilot | extensions/drm-harness | directory | planned |

## .dev/active Folders

| Folder | Issue | State | Decision | Reason |
| --- | --- | --- | --- | --- |
| 0004-epic-1019-main-sync | - | UNRESOLVED | exclude | unresolved |
| 0527-poshqc-coverage-denominator-not-reproducible | #527 | CLOSED | exclude | closed |
| 0723-release-npm-gate-in-ci | - | UNRESOLVED | exclude | unresolved |
| 0724-marketplace-trusted-publishing | #724 | CLOSED | exclude | closed |
| 0973-ci-docs-only-pr-runs-full-ci | #973 | CLOSED | exclude | closed |
| 0977-current-codex-model-routing | #977 | OPEN | include | open |
| 0980-legacy-discovery-and-parity | #980 | CLOSED | exclude | closed |
| 0984-completion-helpers-missing-from-core-pack-manifest | #984 | CLOSED | exclude | closed |
| 0989-pr-author-issue-link-target-derivation-and-view-allowlist | #989 | CLOSED | exclude | closed |
| 0990-tiered-file-size-policy-500-700-800 | #990 | CLOSED | exclude | closed |
| 0992-completion-gate-rejects-adopted-feature-folder | #992 | CLOSED | exclude | closed |
| 0995-parallel-run-leaves-uncommitted-records-and-worktrees | #995 | CLOSED | exclude | closed |
| 0996-npm-audit-gate-release-1-1-23 | #996 | CLOSED | exclude | closed |
| 0997-standalone-orchestration-merge-on-green | #997 | CLOSED | exclude | closed |
| 1001-merge-gate-epic-mode-string-false-treated-as-true | #1001 | CLOSED | exclude | closed |
| 1002-parallel-planner-leaves-scratch-worktrees | #1002 | CLOSED | exclude | closed |
| 1003-new-claude-worktree-session-commands-concatenated-in-container | #1003 | CLOSED | exclude | closed |
| 1006-parallel-scheduling-false-hard-edges-from-shared-surface-and-sheet1 | #1006 | CLOSED | exclude | closed |
| 1009-batch-budget-hooks-use-coordinator-root-not-target-worktree | #1009 | CLOSED | exclude | closed |
| 1010-preimplementation-gate-denies-item-worktree-with-valid-checkpoint | #1010 | CLOSED | exclude | closed |
| 1011-pr-author-impossible-from-session-not-rooted-in-item-worktree | #1011 | CLOSED | exclude | closed |
| 1012-completion-stop-hook-traps-session-after-rejected-parallel-mutation | #1012 | CLOSED | exclude | closed |
| 1013-parallel-scheduling-balance-speed-against-integration-cost | #1013 | CLOSED | exclude | closed |
| 1016-move-development-docs-to-dev-root-and-reserve-docs-for-production | #1016 | CLOSED | exclude | closed |
| 1020-docs-profile-and-artifact-schemas | #1020 | CLOSED | exclude | closed |
| 1021-docs-page-quality-checker | #1021 | CLOSED | exclude | closed |
| 1022-docs-surface-analyzers-python-config | #1022 | CLOSED | exclude | closed |
| 1023-docs-coverage-ledger-and-receipt | #1023 | CLOSED | exclude | closed |
| 1024-docs-reference-generator | #1024 | CLOSED | exclude | closed |
| 1025-harness-survey-gold-standard-contracts-parity-matrix | #1025 | CLOSED | exclude | closed |
| 1026-cleanup-worktrees-workflow-blocked-by-checkpoint-gates | #1026 | CLOSED | exclude | closed |
| 1027-cleanup-preserve-copies-older-snapshot-over-newer-main | #1027 | CLOSED | exclude | closed |
| 1028-shared-source-generators-skills-rules-mcp-agents | #1028 | CLOSED | exclude | closed |
| 1029-push-down-consolidation-and-ecosystem-packs | #1029 | CLOSED | exclude | closed |
| 1030-hook-parity-across-claude-codex-copilot | #1030 | CLOSED | exclude | closed |
| 1031-docs-surface-analyzer-python-native | #1031 | CLOSED | exclude | closed |
| 1032-retire-github-skills-and-thin-copilot-layer | #1032 | CLOSED | exclude | closed |
| 1033-docs-surface-analyzers-typescript-dotnet | #1033 | CLOSED | exclude | closed |
| 1034-docs-enforcement-and-ci | #1034 | CLOSED | exclude | closed |
| 1035-dev-docs-root-resolver-and-feature-folder-name-parser | #1035 | CLOSED | exclude | closed |
| 1036-docs-mcp-tools | #1036 | CLOSED | exclude | closed |
| 1037-docs-authoring-workflow | #1037 | CLOSED | exclude | closed |
| 1038-documentation-estate-template-and-onboarding | #1038 | CLOSED | exclude | closed |
| 1047-parallel-add-and-plan-resume-prepared-items-without-replanning | #1047 | CLOSED | exclude | closed |
| 1048-pytest-xdist-parallel-test-cycle | - | UNRESOLVED | exclude | unresolved |
| 1049-pushed-down-vendored-code-coverage-carve-out | #1049 | CLOSED | exclude | closed |
| 1050-push-down-ci-workflows-per-ecosystem-pack | #1050 | CLOSED | exclude | closed |
| 1051-push-down-integration-mcp-tools-and-skill | #1051 | CLOSED | exclude | closed |
| 1066-run-actionlint-test-path-env-leak | #1066 | CLOSED | exclude | closed |
| 1067-pester-fixtures-platform-independent | #1067 | CLOSED | exclude | closed |
| 1069-refresh-host-tooling | #1069 | OPEN | include | open |
| 1074-ci-single-required-gate-docs-only-skip | #1074 | CLOSED | exclude | closed |
| 1080-epic-progress-report-script | #1080 | CLOSED | exclude | closed |
| 1082-devcontainer-current-baseline | #1082 | OPEN | include | open |
| 1093-epic-progress-report-skill | #1093 | CLOSED | exclude | closed |
| 1094-parallel-only-test-gates-and-leak-scan | #1094 | CLOSED | exclude | closed |
| 1096-pester-static-leak-scan | #1096 | CLOSED | exclude | closed |
| 1097-reduce-feature-cycle-time-with-revertible-ledger | #1097 | CLOSED | exclude | closed |
| 1105-hooks-read-main-checkout-not-item-worktree | #1105 | CLOSED | exclude | closed |
| 1106-policy-file-consistency-mstest-pester6 | #1106 | CLOSED | exclude | closed |
| 1114-codex-review-coverage-hook-reads-stale-or-foreign-artifacts | #1114 | CLOSED | exclude | closed |
| 1117-epic-main-sync-plain-merge | #1117 | CLOSED | exclude | closed |
| 1118-progress-report-orchestration-step-model | #1118 | CLOSED | exclude | closed |
| 1127-worktree-agent-inherits-main-venv | #1127 | CLOSED | exclude | closed |
| 1128-runbook-commands-not-checked-against-pinned-tool-versions | #1128 | CLOSED | exclude | closed |
| 1129-epic-plan-cites-unshipped-wave-computation-script | #1129 | CLOSED | exclude | closed |
| 1130-epic-child-pr-merges-without-ci | #1130 | CLOSED | exclude | closed |
| 1136-preimpl-gate-blocks-post-fanin-integration-writes | #1136 | CLOSED | exclude | closed |
| 1138-epic-preparation-orchestrators-lack-agent-tool-at-depth | #1138 | CLOSED | exclude | closed |
| 1139-owner-directive-relay | #1139 | CLOSED | exclude | closed |
| 1141-preimpl-gate-demands-checkpoint-for-merged-feature-followup | #1141 | CLOSED | exclude | closed |
| 1145-orchestrator-stop-hook-validates-wrong-worktree-checkpoint | #1145 | CLOSED | exclude | closed |
| 1153-progress-report-critical-path-velocity | #1153 | CLOSED | exclude | closed |
| 1156-regenerate-after-integration-merge | #1156 | CLOSED | exclude | closed |
| 1157-owner-directive-pass-down | #1157 | CLOSED | exclude | closed |
| 1158-test-execution-policy-machine-lock | #1158 | CLOSED | exclude | closed |
| 1159-hook-dispatcher-process-cost | #1159 | CLOSED | exclude | closed |
| 1160-preimplementation-gate-false-positives | #1160 | CLOSED | exclude | closed |
| 1161-planner-worktree-removal-authorization | #1161 | CLOSED | exclude | closed |
| 1162-cross-epic-dependencies | #1162 | CLOSED | exclude | closed |
| 1163-hook-session-root-resolution | #1163 | CLOSED | exclude | closed |
| 1164-parallel-planner-time-based-edge-rule | #1164 | CLOSED | exclude | closed |
| 1165-cd-chained-command-recurring-deny | #1165 | CLOSED | exclude | closed |
| 1167-orchestration-test-cadence-targeted-per-task | #1167 | CLOSED | exclude | closed |
| 1169-documentation-workflow-end-to-end-runnable | #1169 | CLOSED | exclude | closed |
| 1173-documentation-workflow-tooling-defects-part-b | #1173 | CLOSED | exclude | closed |
| 1179-prettier-format-check-fails-on-docs-fixtures | #1179 | CLOSED | exclude | closed |
| 1182-parallel-close-records-pr-blocked-by-routing-receipt | #1182 | CLOSED | exclude | closed |
| 1187-owner-directive-pass-down-fails-on-non-ascii-text | #1187 | CLOSED | exclude | closed |
| 1188-preimplementation-gate-resolves-sibling-worktree-bash-to-session-root | #1188 | CLOSED | exclude | closed |
| 1190-ci-shard-powershell-and-python-coverage | #1190 | CLOSED | exclude | closed |
| 1192-test-launcher-drops-positional-jest-path | #1192 | CLOSED | exclude | closed |
| 1195-preimplementation-gate-wrapped-shell-commands-and-test-rows | #1195 | CLOSED | exclude | closed |
| 1201-release-commit-allowance-preimplementation-gate | #1201 | CLOSED | exclude | closed |
| 1204-npm-audit-gate-advisory-exception | #1204 | CLOSED | exclude | closed |
| 1218-docs-family-profile-model | #1218 | CLOSED | exclude | closed |
| 1219-docs-prose-markdown-lint | #1219 | CLOSED | exclude | closed |
| 1220-docs-review-cadence | #1220 | CLOSED | exclude | closed |
| 1221-docs-family-gate-and-ia | #1221 | CLOSED | exclude | closed |
| 1222-docs-family-page-templates | #1222 | CLOSED | exclude | closed |
| 1223-docs-epic-scale-routing | #1223 | CLOSED | exclude | closed |
| 1228-targeted-test-cadence | #1228 | CLOSED | exclude | closed |
| 1231-pr-author-release-exemption | #1231 | CLOSED | exclude | closed |
| 1233-epic-child-ci-opt-out | #1233 | CLOSED | exclude | closed |
| 1234-merge-gate-release-exemption | #1234 | CLOSED | exclude | closed |
| 1244-runtime-tiered-test-cadence | #1244 | CLOSED | exclude | closed |
| 1245-progress-report-eastern-timestamp-and-next-tasks | #1245 | CLOSED | exclude | closed |
| 1246-epic-fast-mode-direct-child-merge | #1246 | CLOSED | exclude | closed |
| 1247-bundled-ci-workflows-generated-and-exercised | #1247 | CLOSED | exclude | closed |
| 1248-additive-memory-index-conflict-resolver | #1248 | CLOSED | exclude | closed |
| 1250-drm-harness-rename-tool-and-guard | #1250 | OPEN | exclude | epic-child |
| 1251-drm-harness-python-discovery-runtime | #1251 | OPEN | exclude | epic-child |
| 1252-drm-harness-harness-sources-regeneration | #1252 | OPEN | exclude | epic-child |
| 1253-drm-harness-push-down-compatibility | #1253 | OPEN | exclude | epic-child |
| 1254-drm-harness-release-and-deprecation | #1254 | OPEN | exclude | epic-child |
| 1255-drm-harness-rename-runbook | #1255 | OPEN | exclude | epic-child |
| 1256-drm-harness-extension-and-mcp-identity | #1256 | OPEN | exclude | epic-child |
| 1257-drm-harness-residual-sweep-and-guard-enforcement | #1257 | OPEN | exclude | epic-child |
| 1262-docs-init-pyproject-blank-lines | #1262 | CLOSED | exclude | closed |
| 1270-push-down-privacy-leaks | #1270 | CLOSED | exclude | closed |
| 1272-privacy-followups | #1272 | CLOSED | exclude | closed |
| 1273-agent-memory-commit-points | #1273 | CLOSED | exclude | closed |
| 1274-epic-child-resume-after-abnormal-stop | #1274 | CLOSED | exclude | closed |
| 2026-11-06-docs-tokenizer-scaling-1019 | - | UNRESOLVED | exclude | unresolved |
| 2026-11-06-execution-env-test-worktree-filter-1019 | - | UNRESOLVED | exclude | unresolved |

## Skipped Files

| Path | Reason |
| --- | --- |
| .cache/schemas/538c1d0585cb30fb10429a9e7a8632e2e11f0cfeb3cabe13780e767e3b1e6658.json | NOT_UTF8 |
| extensions/drm-copilot/resources/icon.png | BINARY |
| tests/fixtures/project_file_merge/invalid-utf8.conflicted.csproj | NOT_UTF8 |

## Cross-Surface References

| Path | Owner Surface | Reference | Occurrences |
| --- | --- | --- | --- |
| .agents/skills/execution-environment/SKILL.md | harness | `extensions/drm-copilot` | 11 |
| .agents/skills/orchestrator-state/SKILL.md | harness | `extensions/drm-copilot` | 1 |
| .agents/skills/test-execution-policy/SKILL.md | harness | `extensions/drm-copilot` | 1 |
| .claude/hooks/docs-role-contract.ps1 | harness | `extensions/drm-copilot` | 1 |
| .claude/hooks/enforce-docs-role-write-scope.ps1 | harness | `extensions/drm-copilot` | 1 |
| .claude/hooks/enforce-epic-merge-gate-release.ps1 | harness | `extensions/drm-copilot` | 1 |
| .claude/hooks/enforce-epic-merge-gate-resolution.ps1 | harness | `extensions/drm-copilot` | 1 |
| .claude/hooks/enforce-epic-worktree-removal-gate-resolution.ps1 | harness | `extensions/drm-copilot` | 1 |
| .claude/hooks/enforce-model-routing-receipt-docs.ps1 | harness | `extensions/drm-copilot` | 1 |
| .claude/hooks/enforce-model-routing-receipt-parallel.ps1 | harness | `extensions/drm-copilot` | 1 |
| .claude/hooks/enforce-model-routing-receipt-release.ps1 | harness | `extensions/drm-copilot` | 1 |
| .claude/hooks/enforce-orchestration-preimplementation-gate-bookkeeping.ps1 | harness | `extensions/drm-copilot` | 1 |
| .claude/hooks/enforce-orchestration-preimplementation-gate-child-recovery.ps1 | harness | `extensions/drm-copilot` | 1 |
| .claude/hooks/enforce-orchestration-preimplementation-gate-commands.ps1 | harness | `extensions/drm-copilot` | 1 |
| .claude/hooks/enforce-orchestration-preimplementation-gate-epic-scope.ps1 | harness | `extensions/drm-copilot` | 1 |
| .claude/hooks/enforce-orchestration-preimplementation-gate-parallel-records.ps1 | harness | `extensions/drm-copilot` | 1 |
| .claude/hooks/enforce-orchestration-preimplementation-gate-release-receipt.ps1 | harness | `extensions/drm-copilot` | 1 |
| .claude/hooks/enforce-orchestration-preimplementation-gate-release.ps1 | harness | `extensions/drm-copilot` | 1 |
| .claude/hooks/enforce-owner-directive-pass-down.ps1 | harness | `extensions/drm-copilot` | 1 |
| .claude/hooks/enforce-pr-author-skill.artifact-root.ps1 | harness | `extensions/drm-copilot` | 1 |
| .claude/hooks/enforce-pr-author-skill.cleanup.ps1 | harness | `extensions/drm-copilot` | 1 |
| .claude/hooks/enforce-pr-author-skill.current-branch.ps1 | harness | `extensions/drm-copilot` | 1 |
| .claude/hooks/enforce-pr-author-skill.docs-only.ps1 | harness | `extensions/drm-copilot` | 1 |
| .claude/hooks/enforce-pr-author-skill.release.ps1 | harness | `extensions/drm-copilot` | 1 |
| .claude/hooks/enforce-worktree-removal-gate-planner.ps1 | harness | `extensions/drm-copilot` | 1 |
| .claude/hooks/hook-cleanup-context.ps1 | harness | `extensions/drm-copilot` | 1 |
| .claude/hooks/hook-epic-bound-child.ps1 | harness | `extensions/drm-copilot` | 1 |
| .claude/hooks/hook-epic-fan-in.ps1 | harness | `extensions/drm-copilot` | 1 |
| .claude/hooks/hook-parallel-records-context.ps1 | harness | `extensions/drm-copilot` | 1 |
| .claude/hooks/hook-release-allowance-context.ps1 | harness | `extensions/drm-copilot` | 1 |
| .claude/hooks/hook-release-pull-request-context.ps1 | harness | `extensions/drm-copilot` | 2 |
| .claude/hooks/owner-directive-pass-down-target.ps1 | harness | `extensions/drm-copilot` | 1 |
| .claude/hooks/subagentstop-envelope.ps1 | harness | `extensions/drm-copilot` | 1 |
| .claude/hooks/subagentstop-target-worktree.ps1 | harness | `extensions/drm-copilot` | 1 |
| .claude/hooks/validate-docs-role-output.ps1 | harness | `extensions/drm-copilot` | 1 |
| .claude/hooks/validate-feature-review-coverage-freshness.ps1 | harness | `extensions/drm-copilot` | 1 |
| .claude/hooks/validate-orchestrator-output-owner-pass-down.ps1 | harness | `extensions/drm-copilot` | 1 |
| .claude/hooks/validate-orchestrator-output-target.ps1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/child-recovery/ChildWorktreeRecovery.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/child-recovery/Invoke-ChildWorktreeRecovery.ps1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/cleanup-manifest/CleanupWorktreeManifest.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/development-docs/DevelopmentDocsRoot.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/discovery-validation/DiscoveryAuthority.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/discovery-validation/DiscoveryEncoding.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsAnalyzerArchitecture.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsAnalyzerConfigFiles.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsAnalyzerDotnetApi.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsAnalyzerDotnetConfig.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsAnalyzerDotnetHttp.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsAnalyzerExtensionImport.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsAnalyzerPythonApi.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsAnalyzerPythonCli.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsAnalyzerPythonHttp.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsAnalyzerPythonNative.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsAnalyzerRegistry.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsAnalyzerTypeScriptCli.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsAnalyzerTypeScriptExports.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsAnalyzerTypeScriptHttp.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsCSharpMember.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsCSharpSyntax.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsCSharpTokens.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsCompleteGate.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsCoverageReport.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsEvidencePins.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsExtensionShape.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsFamilyCheck.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsFinding.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsInventory.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsInventorySnapshot.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsJson.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsJsonSchemaKeys.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsLedger.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsLedgerBatch.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsLedgerBindRefs.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsLedgerCommands.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsLedgerMutation.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsLedgerRules.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsPageCheck.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsPageDiataxis.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsPageFrontMatter.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsPageLinks.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsPageMarkdown.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsPageMetadata.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsPageOrphans.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsPagePlaceholder.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsParity.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsProfile.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsProfileCommands.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsProfileFamilies.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsProfileSourceRoot.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsPythonBindings.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsPythonCliArgparse.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsPythonCliClick.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsPythonCliTyper.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsPythonHttpSites.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsPythonNativeProtocol.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsPythonSyntax.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsPythonTokens.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsReceipt.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsReceiptRevision.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsReferenceFrontMatter.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsReferenceMarkers.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsReferencePlan.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsReferenceRender.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsReferenceReport.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsReferenceSplit.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsReferenceWriter.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsReviewCadence.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsScannerCommon.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsSchema.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsSchemaWalk.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsSourceText.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsStaleness.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsSurface.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsSurfaceDelta.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsSurfaceDeltaCommands.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsTomlKeys.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsTypeScriptCliSupport.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsTypeScriptHttpDeclaration.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsTypeScriptHttpSupport.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsTypeScriptSyntax.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsTypeScriptTokens.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsValidateCommands.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsValidation.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/DocsYamlKeys.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/docs/Invoke-DocsCommand.ps1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/epic-wave/EpicCrossDependency.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/epic-wave/EpicWave.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/hook-payload/HookPayload.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/worktree-resolution/EpicScopeReadiness.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/worktree-resolution/EpicScopeResolution.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/worktree-resolution/HookTargetWorktree.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/worktree-resolution/WorktreeResolution.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/lib/worktree-resolution/WorktreeTargetResolution.psm1 | harness | `extensions/drm-copilot` | 1 |
| .claude/rules/orchestrator-state.md | harness | `extensions/drm-copilot` | 9 |
| .claude/rules/parallel-orchestration.md | harness | `extensions/drm-copilot` | 12 |
| .claude/rules/plan-acceptance-gates.md | harness | `extensions/drm-copilot` | 9 |
| .claude/skills/execution-environment/SKILL.md | harness | `extensions/drm-copilot` | 11 |
| .claude/skills/test-execution-policy/SKILL.md | harness | `extensions/drm-copilot` | 1 |
| .codex/hooks/agent-target-worktree.ps1 | harness | `extensions/drm-copilot` | 1 |
| .codex/hooks/enforce-epic-merge-gate-release.ps1 | harness | `extensions/drm-copilot` | 1 |
| .codex/hooks/enforce-epic-worktree-removal-gate-planner.ps1 | harness | `extensions/drm-copilot` | 1 |
| .codex/hooks/enforce-orchestration-preimplementation-gate-bookkeeping.ps1 | harness | `extensions/drm-copilot` | 1 |
| .codex/hooks/enforce-orchestration-preimplementation-gate-commands.ps1 | harness | `extensions/drm-copilot` | 1 |
| .codex/hooks/enforce-orchestration-preimplementation-gate-epic-resolution.ps1 | harness | `extensions/drm-copilot` | 1 |
| .codex/hooks/enforce-orchestration-preimplementation-gate-epic-scope.ps1 | harness | `extensions/drm-copilot` | 1 |
| .codex/hooks/enforce-orchestration-preimplementation-gate-release.ps1 | harness | `extensions/drm-copilot` | 1 |
| .codex/hooks/feature-review-coverage-target.ps1 | harness | `extensions/drm-copilot` | 1 |
| .codex/hooks/hook-cleanup-context.ps1 | harness | `extensions/drm-copilot` | 1 |
| .codex/hooks/hook-epic-fan-in.ps1 | harness | `extensions/drm-copilot` | 1 |
| .codex/hooks/hook-release-allowance-context.ps1 | harness | `extensions/drm-copilot` | 1 |
| .codex/hooks/hook-release-pull-request-context.ps1 | harness | `extensions/drm-copilot` | 2 |
| .codex/hooks/hook-target-worktree.ps1 | harness | `extensions/drm-copilot` | 1 |
| .codex/hooks/validate-feature-review-coverage-freshness.ps1 | harness | `extensions/drm-copilot` | 1 |
| .dev/active/0977-current-codex-model-routing/attestation-coverage-addendum.md | residual | `extensions/drm-copilot` | 3 |
| .dev/active/0977-current-codex-model-routing/plan.2026-10-17T13-21.md | residual | `extensions/drm-copilot` | 11 |
| .dev/active/0977-current-codex-model-routing/research/2026-10-17T17-22-current-codex-model-routing-research.md | residual | `extensions/drm-copilot` | 6 |
| .dev/active/0977-current-codex-model-routing/spec.md | residual | `extensions/drm-copilot` | 1 |
| .dev/active/1069-refresh-host-tooling/plan.2026-11-03T20-52.md | residual | `extensions/drm-copilot` | 2 |
| .dev/active/1082-devcontainer-current-baseline/plan.2026-11-04T21-35.md | residual | `extensions/drm-copilot` | 2 |
| .dev/active/1082-devcontainer-current-baseline/research/2026-11-05T02-42-devcontainer-current-baseline-research.md | residual | `extensions/drm-copilot` | 1 |
| .dev/engineering/documentation-estate/README.md | residual | `extensions/drm-copilot` | 3 |
| .dev/engineering/documentation-estate/architecture.md | residual | `extensions/drm-copilot` | 1 |
| .dev/engineering/documentation-estate/consumer-onboarding.md | residual | `extensions/drm-copilot` | 1 |
| .dev/engineering/legacy-discovery-and-parity/architecture.md | residual | `extensions/drm-copilot` | 2 |
| .dev/engineering/legacy-discovery-and-parity/maintainer-guide.md | residual | `extensions/drm-copilot` | 6 |
| .dev/engineering/legacy-discovery-and-parity/running-the-workflow.md | residual | `extensions/drm-copilot` | 1 |
| .dev/engineering/process-reductions/0001-parallel-only-test-gates.md | residual | `extensions/drm-copilot` | 127 |
| .dev/engineering/process-reductions/0002-concurrent-review.md | residual | `extensions/drm-copilot` | 24 |
| .dev/engineering/process-reductions/0003-light-remediation.md | residual | `extensions/drm-copilot` | 43 |
| .dev/engineering/process-reductions/0004-smaller-plans.md | residual | `extensions/drm-copilot` | 5 |
| .dev/engineering/process-reductions/0005-policy-read-removal.md | residual | `extensions/drm-copilot` | 16 |
| .dev/engineering/process-reductions/0006-test-suite-baseline-restored.md | residual | `extensions/drm-copilot` | 111 |
| .dev/engineering/process-reductions/0007-epic-main-sync-plain-merge.md | residual | `extensions/drm-copilot` | 4 |
| .dev/engineering/process-reductions/0008-g13-guideline-cutoff.md | residual | `extensions/drm-copilot` | 15 |
| .dev/engineering/process-reductions/0009-less-evidence.md | residual | `extensions/drm-copilot` | 28 |
| .dev/engineering/process-reductions/0010-early-dependent-starts.md | residual | `extensions/drm-copilot` | 19 |
| .dev/engineering/process-reductions/0011-task-check-cadence.md | residual | `extensions/drm-copilot` | 66 |
| .dev/engineering/process-reductions/0012-local-lane-exclusion.md | residual | `extensions/drm-copilot` | 87 |
| .dev/engineering/process-reductions/0013-npm-audit-advisory-exception.md | residual | `extensions/drm-copilot` | 2 |
| .dev/engineering/process-reductions/0014-targeted-test-cadence.md | residual | `extensions/drm-copilot` | 104 |
| .dev/engineering/process-reductions/0015-epic-child-ci-opt-out.md | residual | `extensions/drm-copilot` | 55 |
| .dev/engineering/process-reductions/0016-runtime-tiered-test-cadence.md | residual | `extensions/drm-copilot` | 49 |
| .dev/engineering/process-reductions/0017-epic-fast-mode.md | residual | `extensions/drm-copilot` | 47 |
| .dev/engineering/process-reductions/patches/0001-parallel-only-test-gates.patch | residual | `extensions/drm-copilot` | 529 |
| .dev/engineering/process-reductions/patches/0006-test-suite-baseline-restored.patch | residual | `extensions/drm-copilot` | 454 |
| .dev/engineering/process-reductions/patches/0008-g13-guideline-cutoff.patch | residual | `"extensions" / "drm-copilot"` | 1 |
| .dev/engineering/process-reductions/patches/0008-g13-guideline-cutoff.patch | residual | `/ "drm-copilot"` | 3 |
| .dev/engineering/process-reductions/patches/0008-g13-guideline-cutoff.patch | residual | `extensions/drm-copilot` | 56 |
| .dev/engineering/process-reductions/patches/0009-less-evidence.patch | residual | `extensions/drm-copilot` | 97 |
| .dev/engineering/process-reductions/patches/0010-early-dependent-starts.patch | residual | `extensions/drm-copilot` | 69 |
| .dev/engineering/process-reductions/patches/0014-targeted-test-cadence.patch | residual | `extensions/drm-copilot` | 393 |
| .dev/epics/claude-runtime-portability/epic.md | residual | `extensions/drm-copilot` | 5 |
| .dev/epics/cleanup-merged-worktrees-hardening/epic-kickoff.md | residual | `extensions/drm-copilot` | 1 |
| .dev/epics/cleanup-merged-worktrees-hardening/epic.md | residual | `extensions/drm-copilot` | 2 |
| .dev/epics/documentation-estate-families/epic.md | residual | `extensions/drm-copilot` | 1 |
| .dev/epics/documentation-estate-tooling/epic.md | residual | `extensions/drm-copilot` | 16 |
| .dev/epics/enforcement-hook-precision/epic.md | residual | `extensions/drm-copilot` | 2 |
| .dev/epics/orchestrator-state-contract-correctness/epic-kickoff.md | residual | `extensions/drm-copilot` | 1 |
| .dev/epics/orchestrator-state-contract-correctness/epic.md | residual | `extensions/drm-copilot` | 3 |
| .dev/epics/parallel-orchestration/epic-status.md | residual | `extensions/drm-copilot` | 2 |
| .dev/epics/push-down-payload-correctness/epic.md | residual | `extensions/drm-copilot` | 1 |
| .dev/epics/shared-agent-harness-layer/resume-note.md | residual | `extensions/drm-copilot` | 1 |
| .dev/epics/subagentstop-envelope/epic-kickoff.md | residual | `extensions/drm-copilot` | 1 |
| .dev/epics/subagentstop-envelope/epic.md | residual | `extensions/drm-copilot` | 1 |
| .dev/epics/worktree-scoped-state-resolution/epic-kickoff.md | residual | `extensions/drm-copilot` | 1 |
| .dev/epics/worktree-scoped-state-resolution/epic.md | residual | `extensions/drm-copilot` | 4 |
| .dev/parallel/backlog-2026-09-26/parallel.md | residual | `extensions/drm-copilot` | 53 |
| .dev/parallel/blast-radius-tolerance-2026-09-27/parallel.md | residual | `extensions/drm-copilot` | 17 |
| .dev/parallel/bug-burndown-2026-09-29/parallel.md | residual | `extensions/drm-copilot` | 205 |
| .dev/parallel/bug-burndown-2026-10-08/evidence/other/edge-tolerance.2026-10-10T12-10.md | residual | `extensions/drm-copilot` | 1 |
| .dev/parallel/bug-burndown-2026-10-08/parallel.md | residual | `extensions/drm-copilot` | 189 |
| .dev/parallel/bug-burndown-2026-10-11/parallel.md | residual | `extensions/drm-copilot` | 98 |
| .dev/parallel/critical-bug-fixes/parallel.md | residual | `extensions/drm-copilot` | 44 |
| .dev/parallel/critical-bug-followups/parallel.md | residual | `extensions/drm-copilot` | 30 |
| .dev/parallel/epic-655-followups/parallel.md | residual | `extensions/drm-copilot` | 9 |
| .dev/parallel/followups-2026-09-27/parallel.md | residual | `extensions/drm-copilot` | 44 |
| .dev/parallel/harness-learnings-2026-11-09/parallel.md | residual | `extensions/drm-copilot` | 82 |
| .dev/parallel/owner-directives-2026-11-28/parallel.md | residual | `extensions/drm-copilot` | 75 |
| .dev/parallel/pr-author-and-file-size/parallel.md | residual | `extensions/drm-copilot` | 18 |
| .dev/parallel/verification-integrity/parallel.md | residual | `extensions/drm-copilot` | 50 |
| .dev/potential/2026-08-07-python-repr-quote-selection-divergence.md | residual | `extensions/drm-copilot` | 5 |
| .dev/potential/2026-08-09-parallel-drift-gate-typescript-parity-divergence.md | residual | `extensions/drm-copilot` | 3 |
| .dev/potential/2026-08-09-parallel-f6-typescript-parity-gap.md | residual | `extensions/drm-copilot` | 6 |
| .dev/potential/2026-08-13-codex-default-csharp-slot-carries-legacy-content.md | residual | `extensions/drm-copilot` | 1 |
| .dev/potential/2026-08-15-mcp-pr-creation-ready-parity-divergence.md | residual | `extensions/drm-copilot` | 1 |
| .dev/potential/2026-08-20-plan-gate-nonzero-exit-seam-semantics.md | residual | `extensions/drm-copilot` | 1 |
| .dev/potential/2026-08-20-pr-context-duplicate-required-key-precedence-divergence.md | residual | `extensions/drm-copilot` | 3 |
| .dev/potential/2026-09-02-mcp-validator-missing-bug-promotion-substitution.md | residual | `extensions/drm-copilot` | 1 |
| .dev/potential/2026-09-07-codex-preimplementation-gate-modes-module-unregistered.md | residual | `extensions/drm-copilot` | 2 |
| .dev/potential/2026-09-25-codex-pushdown-live-verification.md | residual | `extensions/drm-copilot` | 1 |
| .dev/potential/2026-09-29-codex-routing-resolver-powershell-budget-two.md | residual | `extensions/drm-copilot` | 1 |
| .dev/potential/2026-09-29-csharp-budget-text-per-batch-cap.md | residual | `extensions/drm-copilot` | 2 |
| .dev/potential/2026-09-29-generic-orchestrator-test-file-routing-clause.md | residual | `extensions/drm-copilot` | 1 |
| .dev/potential/2026-09-29-issue-734-quality-tiers-follow-ups.md | residual | `extensions/drm-copilot` | 2 |
| .dev/potential/2026-09-29-python-execution-only-typed-per-batch-cap.md | residual | `extensions/drm-copilot` | 2 |
| .dev/potential/2026-09-30-github-promotion-lifecycle-issue-adoption-path.md | residual | `extensions/drm-copilot` | 2 |
| .dev/potential/2026-10-01-ts-blocking-count-false-divergence.md | residual | `extensions/drm-copilot` | 1 |
| .dev/research/2026-05-04-publish-mcp-server-to-npm-research.md | residual | `extensions/drm-copilot` | 13 |
| .dev/research/2026-06-17-194-remove-worktrees-research.md | residual | `extensions/drm-copilot` | 9 |
| .dev/research/2026-06-17-196-bundled-validator-resync-research.md | residual | `"extensions" / "drm-copilot"` | 1 |
| .dev/research/2026-06-17-196-bundled-validator-resync-research.md | residual | `extensions/drm-copilot` | 17 |
| .dev/research/2026-07-09-active-features-delivery-status-audit.md | residual | `extensions/drm-copilot` | 2 |
| .dev/research/2026-07-09-potential-entries-duplicate-audit.md | residual | `extensions/drm-copilot` | 4 |
| .dev/research/2026-07-09-remaining-technical-debt-audit.md | residual | `extensions/drm-copilot` | 5 |
| .dev/research/20260309-push-down-copilot-customizations-implementation-research.md | residual | `extensions/drm-copilot` | 16 |
| .dev/research/20260311-expose-placeholder-commands-implementation-research.md | residual | `extensions/drm-copilot` | 14 |
| .dev/research/20260313-new-potential-entry-missing-directory-bug-research.md | residual | `extensions/drm-copilot` | 4 |
| .dev/research/20260314-bundle-hard-lock-resolver-into-extension-implementation-research.md | residual | `extensions/drm-copilot` | 18 |
| .dev/research/20260314-bundle-hard-lock-resolver-into-extension-implementation-research.md | residual | `extensions&#92;drm-copilot` | 12 |
| .dev/research/20260314-csharp-orchestrator-small-path-lifecycle-research.md | residual | `extensions/drm-copilot` | 8 |
| .dev/research/20260321-bundle-sync-agents-implementation-research.md | residual | `extensions/drm-copilot` | 26 |
| .dev/research/20260412-codex-github-skills-agents-migration-implementation-research.md | residual | `extensions/drm-copilot` | 1 |
| .dev/research/20260412-codex-github-skills-agents-migration-implementation-research.md | residual | `extensions&#92;drm-copilot` | 2 |
| .dev/research/20260417-github-bundled-customization-divergence-audit-research.md | residual | `extensions/drm-copilot` | 6 |
| .dev/research/20260417-github-instructions-not-migrated-to-claude-151-research.md | residual | `extensions/drm-copilot` | 6 |
| .dev/research/20260429-harden-feature-promotion-lifecycle-mcp-only-implementation-research.md | residual | `extensions/drm-copilot` | 1 |
| .dev/research/20260616-tocompare-claude-ecosystem-hardening-audit-research.md | residual | `"extensions" / "drm-copilot"` | 1 |
| .dev/research/20260616-tocompare-claude-ecosystem-hardening-audit-research.md | residual | `extensions/drm-copilot` | 6 |
| .dev/research/20260626-orchestration-enforcement-hardening-research.md | residual | `extensions/drm-copilot` | 4 |
| .dev/research/claude-ecosystem.md | residual | `extensions/drm-copilot` | 1 |
| .dev/research/push-down-claude-dir-149.md | residual | `extensions/drm-copilot` | 16 |
| .devcontainer/lib/workspace.sh | residual | `extensions/drm-copilot` | 1 |
| .devcontainer/local/devcontainer.json | residual | `extensions/drm-copilot` | 1 |
| .devcontainer/post-create.sh | residual | `extensions/drm-copilot` | 1 |
| .github/workflows/README.md | residual | `extensions/drm-copilot` | 2 |
| .github/workflows/_drm-copilot-extension-tests.yml | residual | `extensions/drm-copilot` | 6 |
| .github/workflows/publish-extension.yml | release | `extensions/drm-copilot` | 7 |
| .github/workflows/publish-mcp-npm.yml | release | `extensions/drm-copilot` | 2 |
| AGENTS.md | harness | `extensions/drm-copilot` | 2 |
| README.md | residual | `extensions/drm-copilot` | 23 |
| config/blast-radius.json | residual | `extensions/drm-copilot` | 4 |
| config/push-down-privacy-patterns.json | residual | `extensions/drm-copilot` | 2 |
| config/test-execution-policy.json | residual | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/PUBLISHING.md | release | `extensions/drm-copilot` | 7 |
| extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | harness | `extensions/drm-copilot` | 3 |
| extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/orchestrator/feedback_commit_push_memory_before_pr.md | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/docs-role-contract.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/enforce-docs-role-write-scope.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/enforce-epic-merge-gate-release.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/enforce-epic-merge-gate-resolution.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/enforce-epic-worktree-removal-gate-resolution.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/enforce-model-routing-receipt-docs.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/enforce-model-routing-receipt-parallel.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/enforce-model-routing-receipt-release.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/enforce-orchestration-preimplementation-gate-bookkeeping.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/enforce-orchestration-preimplementation-gate-child-recovery.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/enforce-orchestration-preimplementation-gate-commands.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/enforce-orchestration-preimplementation-gate-epic-scope.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/enforce-orchestration-preimplementation-gate-parallel-records.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/enforce-orchestration-preimplementation-gate-release-receipt.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/enforce-orchestration-preimplementation-gate-release.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/enforce-owner-directive-pass-down.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/enforce-pr-author-skill.artifact-root.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/enforce-pr-author-skill.cleanup.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/enforce-pr-author-skill.current-branch.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/enforce-pr-author-skill.docs-only.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/enforce-pr-author-skill.release.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/enforce-worktree-removal-gate-planner.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/hook-cleanup-context.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/hook-epic-bound-child.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/hook-epic-fan-in.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/hook-parallel-records-context.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/hook-release-allowance-context.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/hook-release-pull-request-context.ps1 | harness | `extensions/drm-copilot` | 2 |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/owner-directive-pass-down-target.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/subagentstop-envelope.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/subagentstop-target-worktree.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/validate-docs-role-output.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/validate-feature-review-coverage-freshness.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/validate-orchestrator-output-owner-pass-down.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/hooks/validate-orchestrator-output-target.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/child-recovery/ChildWorktreeRecovery.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/child-recovery/Invoke-ChildWorktreeRecovery.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/cleanup-manifest/CleanupWorktreeManifest.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/development-docs/DevelopmentDocsRoot.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/discovery-validation/DiscoveryAuthority.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/discovery-validation/DiscoveryEncoding.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsAnalyzerArchitecture.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsAnalyzerConfigFiles.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsAnalyzerDotnetApi.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsAnalyzerDotnetConfig.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsAnalyzerDotnetHttp.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsAnalyzerExtensionImport.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsAnalyzerPythonApi.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsAnalyzerPythonCli.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsAnalyzerPythonHttp.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsAnalyzerPythonNative.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsAnalyzerRegistry.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsAnalyzerTypeScriptCli.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsAnalyzerTypeScriptExports.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsAnalyzerTypeScriptHttp.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsCSharpMember.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsCSharpSyntax.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsCSharpTokens.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsCompleteGate.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsCoverageReport.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsEvidencePins.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsExtensionShape.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsFamilyCheck.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsFinding.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsInventory.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsInventorySnapshot.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsJson.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsJsonSchemaKeys.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsLedger.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsLedgerBatch.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsLedgerBindRefs.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsLedgerCommands.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsLedgerMutation.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsLedgerRules.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsPageCheck.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsPageDiataxis.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsPageFrontMatter.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsPageLinks.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsPageMarkdown.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsPageMetadata.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsPageOrphans.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsPagePlaceholder.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsParity.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsProfile.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsProfileCommands.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsProfileFamilies.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsProfileSourceRoot.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsPythonBindings.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsPythonCliArgparse.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsPythonCliClick.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsPythonCliTyper.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsPythonHttpSites.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsPythonNativeProtocol.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsPythonSyntax.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsPythonTokens.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsReceipt.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsReceiptRevision.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsReferenceFrontMatter.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsReferenceMarkers.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsReferencePlan.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsReferenceRender.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsReferenceReport.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsReferenceSplit.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsReferenceWriter.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsReviewCadence.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsScannerCommon.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsSchema.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsSchemaWalk.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsSourceText.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsStaleness.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsSurface.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsSurfaceDelta.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsSurfaceDeltaCommands.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsTomlKeys.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsTypeScriptCliSupport.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsTypeScriptHttpDeclaration.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsTypeScriptHttpSupport.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsTypeScriptSyntax.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsTypeScriptTokens.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsValidateCommands.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsValidation.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/DocsYamlKeys.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/docs/Invoke-DocsCommand.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/epic-wave/EpicCrossDependency.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/epic-wave/EpicWave.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/hook-payload/HookPayload.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/worktree-resolution/EpicScopeReadiness.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/worktree-resolution/EpicScopeResolution.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/worktree-resolution/HookTargetWorktree.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/worktree-resolution/WorktreeResolution.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/lib/worktree-resolution/WorktreeTargetResolution.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/.claude/rules/orchestrator-state.md | harness | `extensions/drm-copilot` | 9 |
| extensions/drm-copilot/resources/claude-customizations/.claude/rules/parallel-orchestration.md | harness | `extensions/drm-copilot` | 12 |
| extensions/drm-copilot/resources/claude-customizations/.claude/rules/plan-acceptance-gates.md | harness | `extensions/drm-copilot` | 9 |
| extensions/drm-copilot/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md | harness | `extensions/drm-copilot` | 11 |
| extensions/drm-copilot/resources/claude-customizations/.claude/skills/test-execution-policy/SKILL.md | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/claude-customizations/config/blast-radius.json | harness | `extensions/drm-copilot` | 2 |
| extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md | harness | `extensions/drm-copilot` | 11 |
| extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/orchestrator-state/SKILL.md | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/test-execution-policy/SKILL.md | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/hooks/agent-target-worktree.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/hooks/enforce-epic-merge-gate-release.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/hooks/enforce-epic-worktree-removal-gate-planner.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/hooks/enforce-orchestration-preimplementation-gate-bookkeeping.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/hooks/enforce-orchestration-preimplementation-gate-commands.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/hooks/enforce-orchestration-preimplementation-gate-epic-resolution.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/hooks/enforce-orchestration-preimplementation-gate-epic-scope.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/hooks/enforce-orchestration-preimplementation-gate-release.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/hooks/feature-review-coverage-target.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/hooks/hook-cleanup-context.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/hooks/hook-epic-fan-in.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/hooks/hook-release-allowance-context.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/hooks/hook-release-pull-request-context.ps1 | harness | `extensions/drm-copilot` | 2 |
| extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/hooks/hook-target-worktree.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/hooks/validate-feature-review-coverage-freshness.ps1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/codex-and-agents-customizations/AGENTS.md | harness | `extensions/drm-copilot` | 2 |
| extensions/drm-copilot/resources/lib/development-docs/DevelopmentDocsRoot.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/lib/discovery-validation/DiscoveryAuthority.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/lib/discovery-validation/DiscoveryEncoding.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/lib/epic-wave/EpicCrossDependency.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/resources/lib/epic-wave/EpicWave.psm1 | harness | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/src/lib/push-down/claude-customizations.ts | push-down | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/src/lib/push-down/push-down-privacy-lowercase.json | push-down | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/src/lib/push-down/push-down-privacy-lowercase.ts | push-down | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/src/lib/push-down/push-down-privacy-nfc-skip.json | push-down | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/src/lib/push-down/push-down-privacy-nfc-skip.ts | push-down | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/test/lib/push-down/blast-radius-default-tolerance.test.ts | push-down | `  "drm-copilot",` | 1 |
| extensions/drm-copilot/test/lib/push-down/blast-radius-derive-tolerance-keys.test.ts | push-down | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/test/lib/push-down/ci-bundle-resource.test-helpers.ts | push-down | `  "drm-copilot",` | 1 |
| extensions/drm-copilot/test/lib/push-down/ci-bundle-resource.test-helpers.ts | push-down | `extensions/drm-copilot` | 2 |
| extensions/drm-copilot/test/lib/push-down/claude-config-carriage.test.ts | push-down | `  "drm-copilot",` | 2 |
| extensions/drm-copilot/test/lib/push-down/claude-customizations-release-allowance.test.ts | push-down | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/test/lib/push-down/claude-customizations.test.ts | push-down | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/test/lib/push-down/claude-layer.test.ts | push-down | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/test/lib/push-down/codex-bundle-publish.integration.test.ts | push-down | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/test/lib/push-down/config-carriage.test-helpers.ts | push-down | `extensions/drm-copilot` | 4 |
| extensions/drm-copilot/test/lib/push-down/push-down-bundle-manifest-completeness.test.ts | push-down | `extensions/drm-copilot` | 2 |
| extensions/drm-copilot/test/lib/push-down/push-down-ci-bundle-sync.test.ts | push-down | `  "drm-copilot",` | 1 |
| extensions/drm-copilot/test/lib/push-down/push-down-ci-contract.test-helpers.ts | push-down | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/test/lib/push-down/push-down-ci-contract.test.ts | push-down | `"extensions", "drm-copilot"` | 1 |
| extensions/drm-copilot/test/lib/push-down/push-down-ci-contract.test.ts | push-down | `extensions/drm-copilot` | 2 |
| extensions/drm-copilot/test/lib/push-down/push-down-ci-harness-inputs.test.ts | push-down | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/test/lib/push-down/push-down-privacy-guard.test.ts | push-down | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/test/lib/push-down/push-down-shared-layer.test.ts | push-down | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/test/lib/push-down/real-bundle-filesystem.test-helpers.ts | push-down | `extensions/drm-copilot` | 1 |
| extensions/drm-copilot/test/package-typecheck-script.test.ts | residual | `extensions/drm-copilot` | 3 |
| extensions/drm-copilot/test/packaging/push-down-integration-skill.test.ts | push-down | `extensions/drm-copilot` | 1 |
| pyproject.toml | python | `  "drm-copilot",` | 1 |
| scripts/ci/PushDownPrivacyScan.psm1 | residual | `extensions/drm-copilot` | 2 |
| scripts/ci/Wait-PinnedMcpServerVersion.ps1 | residual | `extensions/drm-copilot` | 2 |
| scripts/dev-tools/Invoke-FullRelease.ps1 | release | `extensions/drm-copilot` | 5 |
| scripts/dev-tools/Invoke-MarketplacePublish.ps1 | release | `extensions/drm-copilot` | 3 |
| scripts/dev-tools/Invoke-ReleaseTagPush.ps1 | release | `extensions/drm-copilot` | 2 |
| scripts/dev-tools/ProcessReductionChain.psm1 | residual | `extensions/drm-copilot` | 3 |
| scripts/dev-tools/SideloadedExtensionPublish.psm1 | release | `extensions&#92;drm-copilot` | 1 |
| scripts/dev_tools/_epic_orchestrator_state_wave_barrier.py | python | `extensions/drm-copilot` | 1 |
| scripts/dev_tools/_orchestrator_state_light_cycle.py | python | `extensions/drm-copilot` | 1 |
| scripts/dev_tools/_orchestrator_state_promotion_tools.py | python | `extensions/drm-copilot` | 1 |
| scripts/dev_tools/codex_native_converter/README.md | python | `extensions/drm-copilot` | 2 |
| scripts/dev_tools/generate_codex_agent_variants.py | python | `/ "drm-copilot"` | 1 |
| scripts/dev_tools/push_down_claude_blast_radius_derive.py | python | `extensions/drm-copilot` | 1 |
| scripts/dev_tools/push_down_claude_blast_radius_derive_core.py | python | `extensions/drm-copilot` | 1 |
| scripts/dev_tools/push_down_claude_blast_radius_derive_manifests.py | python | `extensions/drm-copilot` | 1 |
| scripts/dev_tools/push_down_claude_blast_radius_overlay.py | python | `extensions/drm-copilot` | 1 |
| scripts/dev_tools/push_down_claude_customizations.py | python | `extensions/drm-copilot` | 1 |
| scripts/dev_tools/push_down_claude_destination_writes.py | python | `extensions/drm-copilot` | 1 |
| scripts/dev_tools/push_down_claude_gitignore_merge.py | push-down | `extensions/drm-copilot` | 1 |
| scripts/dev_tools/push_down_claude_routing_merge.py | python | `extensions/drm-copilot` | 1 |
| scripts/dev_tools/push_down_codex_and_agents_customizations.py | python | `extensions/drm-copilot` | 1 |
| scripts/dev_tools/quality_tiers_contract.py | python | `extensions/drm-copilot` | 1 |
| scripts/dev_tools/skill_bundle_contract.py | python | `extensions/drm-copilot` | 1 |
| scripts/dev_tools/skill_bundle_contract_cli.py | python | `extensions/drm-copilot` | 1 |
| scripts/harness-generation/HarnessGeneration.psm1 | harness | `extensions/drm-copilot` | 2 |
| scripts/harness-generation/HarnessInstructions.psm1 | harness | `extensions/drm-copilot` | 1 |
| scripts/harness-generation/sources/rules/orchestrator-state.json | harness | `extensions/drm-copilot` | 1 |
| scripts/harness-generation/sources/rules/orchestrator-state.md | harness | `extensions/drm-copilot` | 8 |
| scripts/harness-generation/sources/rules/parallel-orchestration.json | harness | `extensions/drm-copilot` | 3 |
| scripts/harness-generation/sources/rules/parallel-orchestration.md | harness | `extensions/drm-copilot` | 9 |
| scripts/harness-generation/sources/rules/plan-acceptance-gates.json | harness | `extensions/drm-copilot` | 2 |
| scripts/harness-generation/sources/rules/plan-acceptance-gates.md | harness | `extensions/drm-copilot` | 7 |
| scripts/harness/HarnessInventory.psm1 | harness | `extensions/drm-copilot` | 1 |
| scripts/powershell/Publish-DrmCopilotExtension.ps1 | release | `extensions/drm-copilot` | 1 |
| scripts/powershell/Publish-DrmCopilotExtension.ps1 | release | `extensions&#92;drm-copilot` | 1 |
| tests/fixtures/blast_radius/combination/combination-contract-only.json | residual | `extensions/drm-copilot` | 1 |
| tests/fixtures/blast_radius/derivation-cr-only.json | residual | `extensions/drm-copilot` | 3 |
| tests/fixtures/blast_radius/derivation-directory-shaped-rejected.json | residual | `extensions/drm-copilot` | 1 |
| tests/fixtures/blast_radius/derivation-file-shaped-tokens.json | residual | `extensions/drm-copilot` | 3 |
| tests/fixtures/blast_radius/historical-runs/backlog-2026-09-26.json | residual | `extensions/drm-copilot` | 58 |
| tests/fixtures/blast_radius/historical-runs/epic-655-followups.json | residual | `extensions/drm-copilot` | 14 |
| tests/fixtures/blast_radius/historical-runs/followups-2026-09-27.json | residual | `extensions/drm-copilot` | 49 |
| tests/fixtures/blast_radius/scheduling/scheduling-1164-committed-minutes.json | residual | `extensions/drm-copilot` | 1 |
| tests/fixtures/blast_radius/scheduling/scheduling-1164-separable-fallthrough.json | residual | `extensions/drm-copilot` | 1 |
| tests/fixtures/blast_radius/verification-integrity/verification-integrity-485-486-487.json | residual | `extensions/drm-copilot` | 78 |
| tests/fixtures/blast_radius/write-intent/write-intent-shared-surface-read-citation.json | residual | `extensions/drm-copilot` | 1 |
| tests/fixtures/blast_radius_overlay/conflict-tolerance-recalibrated-override.json | residual | `extensions/drm-copilot` | 2 |
| tests/fixtures/blast_radius_overlay/shared-surfaces-demote-already-append-only.json | residual | `extensions/drm-copilot` | 2 |
| tests/fixtures/discovery_authority/authority-vectors.json | residual | `extensions/drm-copilot` | 1 |
| tests/fixtures/discovery_host/controlled-operations.json | residual | `extensions/drm-copilot` | 1 |
| tests/fixtures/discovery_host/host-workflow.json | residual | `extensions/drm-copilot` | 1 |
| tests/fixtures/discovery_host/sentinel-consumption.json | harness | `extensions/drm-copilot` | 1 |
| tests/fixtures/discovery_host/tool-authorizations.json | residual | `extensions/drm-copilot` | 1 |
| tests/scripts/ci/PushDownPrivacy.RepoGate.Tests.ps1 | residual | `extensions/drm-copilot` | 8 |
| tests/scripts/ci/PushDownPrivacyScan.Tests.ps1 | residual | `extensions/drm-copilot` | 2 |
| tests/scripts/ci/Wait-PinnedMcpServerVersion.Tests.ps1 | residual | `extensions/drm-copilot` | 1 |
| tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | harness | `extensions/drm-copilot` | 1 |
| tests/scripts/claude-hooks/EpicStateIsolation.Compliance.Helpers.ps1 | harness | `extensions/drm-copilot` | 1 |
| tests/scripts/claude-hooks/EpicStateIsolation.Discovery.Helpers.ps1 | harness | `extensions/drm-copilot` | 1 |
| tests/scripts/claude-hooks/EpicStateIsolation.HookReference.Helpers.ps1 | harness | `extensions/drm-copilot` | 1 |
| tests/scripts/claude-hooks/enforce-batch-budget.RouteImportFailure.Tests.ps1 | harness | `extensions/drm-copilot` | 1 |
| tests/scripts/claude-hooks/enforce-completion-consistency-codex.Tests.ps1 | harness | `extensions/drm-copilot` | 2 |
| tests/scripts/claude-hooks/enforce-completion-consistency.HelperImportFailure.Tests.ps1 | harness | `extensions/drm-copilot` | 1 |
| tests/scripts/claude-hooks/enforce-discovery-artifact-gate.HelperImportFailure.Tests.ps1 | harness | `extensions/drm-copilot` | 1 |
| tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.Parity.Tests.ps1 | harness | `extensions/drm-copilot` | 5 |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-bookkeeping.Parity.Tests.ps1 | harness | `extensions/drm-copilot` | 2 |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-classify.Parity.Tests.ps1 | harness | `extensions/drm-copilot` | 4 |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-commands.Parity.Tests.ps1 | harness | `extensions/drm-copilot` | 2 |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-helpers.Parity.Tests.ps1 | harness | `extensions/drm-copilot` | 2 |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-operands.Cases.ps1 | harness | `extensions/drm-copilot` | 2 |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-operands.Parity.Tests.ps1 | harness | `extensions/drm-copilot` | 4 |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-targets.Parity.Tests.ps1 | harness | `extensions/drm-copilot` | 2 |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Classification.Cases.ps1 | harness | `extensions/drm-copilot` | 1 |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.CommandExemption.Tests.ps1 | harness | `extensions/drm-copilot` | 1 |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Tests.ps1 | harness | `'extensions', 'drm-copilot'` | 1 |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Tests.ps1 | harness | `extensions/drm-copilot` | 1 |
| tests/scripts/claude-hooks/enforce-test-execution-policy.Tests.ps1 | harness | `extensions/drm-copilot` | 2 |
| tests/scripts/claude-hooks/hook-cleanup-context.Parity.Tests.ps1 | harness | `extensions/drm-copilot` | 2 |
| tests/scripts/claude-hooks/hook-dependency-guard.Tests.ps1 | harness | `extensions/drm-copilot` | 2 |
| tests/scripts/claude-hooks/hook-docs-estate-context.Parity.Tests.ps1 | harness | `extensions/drm-copilot` | 2 |
| tests/scripts/claude-hooks/hook-docs-only-diff.Tests.ps1 | harness | `extensions/drm-copilot` | 2 |
| tests/scripts/claude-hooks/hook-epic-fan-in.Tests.ps1 | harness | `extensions/drm-copilot` | 2 |
| tests/scripts/claude-hooks/hook-release-allowance-context.Parity.Tests.ps1 | harness | `extensions/drm-copilot` | 15 |
| tests/scripts/claude-hooks/release-merge.Parity.Tests.ps1 | harness | `extensions/drm-copilot` | 9 |
| tests/scripts/claude-hooks/release-pull-request.Parity.Tests.ps1 | harness | `extensions/drm-copilot` | 3 |
| tests/scripts/claude-hooks/test-execution-command-form.Tests.ps1 | harness | `extensions/drm-copilot` | 4 |
| tests/scripts/claude-hooks/test-execution-policy.Registration.Tests.ps1 | harness | `extensions/drm-copilot` | 6 |
| tests/scripts/claude-hooks/test-execution-policy.RepoConfig.Tests.ps1 | harness | `extensions/drm-copilot` | 2 |
| tests/scripts/claude-hooks/validate-agent-memory-committed.Tests.ps1 | harness | `extensions/drm-copilot` | 1 |
| tests/scripts/claude-hooks/validate-bash.CdChainGuidance.Tests.ps1 | harness | `extensions/drm-copilot` | 3 |
| tests/scripts/claude-hooks/validate-bash.Tests.ps1 | harness | `extensions/drm-copilot` | 3 |
| tests/scripts/claude-hooks/validate-feature-review-coverage.RunScope.Tests.ps1 | harness | `extensions/drm-copilot` | 5 |
| tests/scripts/claude-hooks/validate-feature-review-coverage.Tests.ps1 | harness | `extensions/drm-copilot` | 8 |
| tests/scripts/claude-hooks/validate-feature-review-coverage.ThresholdsGuard.Tests.ps1 | harness | `extensions/drm-copilot` | 5 |
| tests/scripts/claude-lib/blast-radius/BlastRadius.KeyPartition.Tests.ps1 | harness | `extensions/drm-copilot` | 1 |
| tests/scripts/claude-lib/blast-radius/BlastRadius.Manifest.Tests.ps1 | harness | `extensions/drm-copilot` | 3 |
| tests/scripts/claude-lib/blast-radius/BlastRadius.Parity.Tests.ps1 | harness | `extensions/drm-copilot` | 1 |
| tests/scripts/claude-lib/blast-radius/BlastRadius.Regression452.Tests.ps1 | harness | `extensions/drm-copilot` | 1 |
| tests/scripts/claude-lib/blast-radius/BlastRadius.TruthTable.Tests.ps1 | harness | `extensions/drm-copilot` | 4 |
| tests/scripts/claude-lib/blast-radius/BlastRadiusExtraction.Path.Tests.ps1 | harness | `extensions/drm-copilot` | 1 |
| tests/scripts/claude-lib/blast-radius/BlastRadiusGenericContract.Tests.ps1 | harness | `extensions/drm-copilot` | 2 |
| tests/scripts/claude-lib/blast-radius/BlastRadiusTokenShape.Tests.ps1 | harness | `extensions/drm-copilot` | 3 |
| tests/scripts/claude-lib/ci-gate/CiGate.Manifest.Tests.ps1 | harness | `extensions/drm-copilot` | 2 |
| tests/scripts/claude-lib/ci-gate/MergeConfirmationParser.Manifest.Tests.ps1 | harness | `extensions/drm-copilot` | 2 |
| tests/scripts/claude-lib/codex-routing/CodexRouting.Manifest.Tests.ps1 | harness | `extensions/drm-copilot` | 4 |
| tests/scripts/claude-lib/discovery-validation/DiscoveryValidation.Manifest.Tests.ps1 | harness | `extensions/drm-copilot` | 6 |
| tests/scripts/claude-lib/docs/Docs.Manifest.Tests.ps1 | harness | `extensions/drm-copilot` | 3 |
| tests/scripts/claude-lib/docs/DocumentationEstateEpicTemplate.Tests.ps1 | harness | `extensions/drm-copilot` | 2 |
| tests/scripts/claude-lib/docs/DocumentationEstateOnboarding.Tests.ps1 | harness | `extensions/drm-copilot` | 3 |
| tests/scripts/claude-lib/file-size-policy/FileSizePolicy.Manifest.Tests.ps1 | harness | `extensions/drm-copilot` | 3 |
| tests/scripts/claude-lib/model-routing/ModelRouting.Manifest.Tests.ps1 | harness | `extensions/drm-copilot` | 2 |
| tests/scripts/claude-lib/orchestrator-state/OrchestratorState.Manifest.Tests.ps1 | harness | `extensions/drm-copilot` | 4 |
| tests/scripts/claude-lib/orchestrator-state/OrchestratorStateIssueAdoption.Parity.Tests.ps1 | harness | `extensions/drm-copilot` | 1 |
| tests/scripts/claude-lib/orchestrator-state/OrchestratorStatePromotionType.Parity.Tests.ps1 | harness | `extensions/drm-copilot` | 1 |
| tests/scripts/claude-lib/orchestrator-state/OrchestratorStateRemediationLoop.Parity.Tests.ps1 | harness | `extensions/drm-copilot` | 1 |
| tests/scripts/claude-lib/parallel-admission/ParallelAdmission.Manifest.Tests.ps1 | harness | `extensions/drm-copilot` | 3 |
| tests/scripts/claude-lib/parallel-drift/ParallelDrift.Manifest.Tests.ps1 | harness | `extensions/drm-copilot` | 3 |
| tests/scripts/claude-lib/project-file-merge/ProjectFileMerge.Manifest.Tests.ps1 | harness | `extensions/drm-copilot` | 2 |
| tests/scripts/claude-lib/review-verdict/ReviewVerdict.Manifest.Tests.ps1 | harness | `extensions/drm-copilot` | 3 |
| tests/scripts/claude-lib/worktree-resolution/WorktreeResolution.Manifest.Tests.ps1 | harness | `extensions/drm-copilot` | 4 |
| tests/scripts/claude-runtime/DocsAuthoringRoles.Helpers.ps1 | harness | `extensions/drm-copilot` | 5 |
| tests/scripts/claude-runtime/EnforcementHooksNoPythonInvocation.ScanRoots.Helpers.ps1 | harness | `extensions/drm-copilot` | 2 |
| tests/scripts/claude-runtime/HookDependencyGraph.Helpers.ps1 | harness | `extensions/drm-copilot` | 1 |
| tests/scripts/claude-runtime/NestingDepthContract.Tests.ps1 | harness | `extensions/drm-copilot` | 3 |
| tests/scripts/claude-runtime/agent-memory-skill-contract.Tests.ps1 | harness | `extensions/drm-copilot` | 3 |
| tests/scripts/claude-runtime/child-ci-opt-out-skill-contract.Tests.ps1 | harness | `extensions/drm-copilot` | 3 |
| tests/scripts/claude-runtime/child-worktree-resume-recovery-skill-contract.Tests.ps1 | harness | `extensions/drm-copilot` | 4 |
| tests/scripts/claude-runtime/claude-settings.Tests.ps1 | harness | `'extensions', 'drm-copilot'` | 1 |
| tests/scripts/claude-runtime/claude-settings.Tests.ps1 | harness | `-AdditionalChildPath 'drm-copilot'` | 1 |
| tests/scripts/claude-runtime/concurrent-review-skill-contract.Tests.ps1 | harness | `extensions/drm-copilot` | 6 |
| tests/scripts/claude-runtime/copilot-layer-retirement.Tests.ps1 | harness | `extensions/drm-copilot` | 5 |
| tests/scripts/claude-runtime/cross-epic-skill-contract.Tests.ps1 | harness | `extensions/drm-copilot` | 1 |
| tests/scripts/claude-runtime/data/runtime-tier-ledger.json | harness | `extensions/drm-copilot` | 48 |
| tests/scripts/claude-runtime/data/runtime-tier-wording.json | harness | `extensions/drm-copilot` | 31 |
| tests/scripts/claude-runtime/docs-authoring-roles.Mirrors.Tests.ps1 | harness | `extensions/drm-copilot` | 1 |
| tests/scripts/claude-runtime/docs-authoring-roles.Registration.Tests.ps1 | harness | `extensions/drm-copilot` | 7 |
| tests/scripts/claude-runtime/docs-authoring-roles.Skills.Tests.ps1 | harness | `extensions/drm-copilot` | 1 |
| tests/scripts/claude-runtime/documentation-workflow.CommitStage.Tests.ps1 | harness | `extensions/drm-copilot` | 4 |
| tests/scripts/claude-runtime/documentation-workflow.EpicRouting.Tests.ps1 | harness | `extensions/drm-copilot` | 5 |
| tests/scripts/claude-runtime/early-start-skill-contract.Tests.ps1 | harness | `extensions/drm-copilot` | 2 |
| tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1 | harness | `extensions/drm-copilot` | 2 |
| tests/scripts/claude-runtime/fable-policy-authority-wording.Tests.ps1 | harness | `extensions/drm-copilot` | 1 |
| tests/scripts/claude-runtime/fast-mode-skill-contract.Tests.ps1 | harness | `extensions/drm-copilot` | 6 |
| tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1 | harness | `extensions/drm-copilot` | 4 |
| tests/scripts/claude-runtime/hook-import-failure-exemptions.Guard.Tests.ps1 | harness | `extensions/drm-copilot` | 2 |
| tests/scripts/claude-runtime/hook-imported-modules-no-stdout.Tests.ps1 | harness | `extensions/drm-copilot` | 2 |
| tests/scripts/claude-runtime/legacy-discovery-agent-roles.Tests.ps1 | harness | `'drm-copilot', 'resources'` | 1 |
| tests/scripts/claude-runtime/less-evidence-contract.Tests.ps1 | harness | `extensions/drm-copilot` | 1 |
| tests/scripts/claude-runtime/light-remediation-skill-contract.Tests.ps1 | harness | `extensions/drm-copilot` | 1 |
| tests/scripts/claude-runtime/owner-directive-pass-down.Registration.Tests.ps1 | harness | `extensions/drm-copilot` | 3 |
| tests/scripts/claude-runtime/owner-directives-skill-contract.Tests.ps1 | harness | `extensions/drm-copilot` | 2 |
| tests/scripts/claude-runtime/parallel-gate-wording.Tests.ps1 | harness | `extensions/drm-copilot` | 48 |
| tests/scripts/claude-runtime/parallel-orchestrate-run-closing.Tests.ps1 | harness | `extensions/drm-copilot` | 1 |
| tests/scripts/claude-runtime/parallel-scheduling-rule-wording.Tests.ps1 | harness | `extensions/drm-copilot` | 1 |
| tests/scripts/claude-runtime/planning-contract-wording.Tests.ps1 | harness | `extensions/drm-copilot` | 1 |
| tests/scripts/claude-runtime/policy-toolchain-naming.Tests.ps1 | harness | `extensions/drm-copilot` | 1 |
| tests/scripts/claude-runtime/pr-author-docs-estate-delegation-contract.Tests.ps1 | harness | `extensions/drm-copilot` | 2 |
| tests/scripts/claude-runtime/push-down-privacy-wording.Tests.ps1 | harness | `extensions/drm-copilot` | 2 |
| tests/scripts/claude-runtime/regeneration-path-skill-contract.Tests.ps1 | harness | `extensions/drm-copilot` | 3 |
| tests/scripts/claude-runtime/review-verdict-skill-contract.Tests.ps1 | harness | `extensions/drm-copilot` | 2 |
| tests/scripts/claude-runtime/runtime-tier-wording.Tests.ps1 | harness | `extensions/drm-copilot` | 3 |
| tests/scripts/claude-runtime/test-cadence-wording.Tests.ps1 | harness | `extensions/drm-copilot` | 2 |
| tests/scripts/claude-skills/epic-progress-report/EpicProgressReport.SkillContract.Tests.ps1 | harness | `extensions/drm-copilot` | 1 |
| tests/scripts/claude-skills/test-execution-policy/Invoke-TestSuite.Tests.ps1 | harness | `extensions/drm-copilot` | 3 |
| tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 | harness | `extensions/drm-copilot` | 6 |
| tests/scripts/codex-hooks/codex-batch-budget.RouteImportFailure.Tests.ps1 | harness | `extensions/drm-copilot` | 1 |
| tests/scripts/codex-hooks/codex-bundle-hook-probe.Tests.ps1 | harness | `extensions/drm-copilot` | 1 |
| tests/scripts/codex-hooks/codex-epic-runtime-contracts.Tests.ps1 | harness | `extensions/drm-copilot` | 1 |
| tests/scripts/codex-hooks/codex-validate-pr-author-output.Tests.ps1 | harness | `extensions/drm-copilot` | 2 |
| tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-command-exemption.Tests.ps1 | harness | `extensions/drm-copilot` | 1 |
| tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-epic-scope.Tests.ps1 | harness | `extensions/drm-copilot` | 1 |
| tests/scripts/codex-hooks/enforce-test-execution-policy.Tests.ps1 | harness | `extensions/drm-copilot` | 2 |
| tests/scripts/codex-hooks/epic-child-launch-hardening.Tests.ps1 | harness | `extensions/drm-copilot` | 1 |
| tests/scripts/codex-hooks/feature-review-coverage-thresholds.Tests.ps1 | harness | `extensions/drm-copilot` | 2 |
| tests/scripts/codex-hooks/legacy-codex-hook-contracts.Tests.ps1 | harness | `extensions/drm-copilot` | 4 |
| tests/scripts/codex-scripts/codex-routing-cli-common.Tests.ps1 | harness | `extensions/drm-copilot` | 1 |
| tests/scripts/dev-tools/Invoke-FullRelease.Tests.ps1 | release | `extensions/drm-copilot` | 3 |
| tests/scripts/dev-tools/Invoke-FullReleaseFlow.Tests.ps1 | release | `extensions/drm-copilot` | 1 |
| tests/scripts/dev-tools/Invoke-MarketplacePublish.Tests.ps1 | release | `extensions/drm-copilot` | 3 |
| tests/scripts/dev-tools/Invoke-ReleaseTagPush.Tests.ps1 | release | `extensions/drm-copilot` | 2 |
| tests/scripts/dev-tools/ProcessReductionChain.Tests.ps1 | residual | `extensions/drm-copilot` | 10 |
| tests/scripts/dev-tools/ProcessReductionLedger.Tests.ps1 | residual | `extensions/drm-copilot` | 3 |
| tests/scripts/dev-tools/SideloadedExtensionPublish.Invoke.Tests.ps1 | release | `-AdditionalChildPath 'drm-copilot'` | 1 |
| tests/scripts/dev-tools/SideloadedExtensionPublish.Tests.ps1 | release | `extensions/drm-copilot` | 7 |
| tests/scripts/dev-tools/StageTimingDocumentation.Tests.ps1 | residual | `extensions/drm-copilot` | 4 |
| tests/scripts/dev-tools/new-claude-worktree-session.Tests.ps1 | residual | `extensions/drm-copilot` | 1 |
| tests/scripts/dev-tools/new-potential-entry.CopyParity.Tests.ps1 | residual | `extensions/drm-copilot` | 2 |
| tests/scripts/dev-tools/new-potential-entry.TemplateRoot.Tests.ps1 | residual | `extensions/drm-copilot` | 1 |
| tests/scripts/dev-tools/new-potential-entry.Tests.ps1 | residual | `extensions/drm-copilot` | 2 |
| tests/scripts/dev-tools/post-codex-worktree-session.Tests.ps1 | residual | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/blast_radius_parity_test_support.py | python | `extensions/drm-copilot` | 2 |
| tests/scripts/dev_tools/merge_queue_documentation_expectations.py | python | `extensions/drm-copilot` | 2 |
| tests/scripts/dev_tools/pr_context/test_issue_reference_pattern.py | python | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/pr_context/test_verification_evidence.py | python | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/push_down_customizations_test_support.py | python | `/ "drm-copilot"` | 1 |
| tests/scripts/dev_tools/push_down_customizations_test_support.py | python | `extensions/drm-copilot` | 2 |
| tests/scripts/dev_tools/push_down_handoff_test_support.py | python | `/ "drm-copilot"` | 1 |
| tests/scripts/dev_tools/test_bash_command_shape_surfaces.py | python | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/test_blast_radius_combination_threshold.py | python | `/ "drm-copilot"` | 1 |
| tests/scripts/dev_tools/test_blast_radius_config.py | python | `/ "drm-copilot"` | 1 |
| tests/scripts/dev_tools/test_blast_radius_config.py | python | `extensions/drm-copilot` | 2 |
| tests/scripts/dev_tools/test_blast_radius_config_parity.py | python | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/test_blast_radius_config_tolerance_keys.py | python | `extensions/drm-copilot` | 2 |
| tests/scripts/dev_tools/test_blast_radius_contract_weight.py | python | `/ "drm-copilot"` | 1 |
| tests/scripts/dev_tools/test_blast_radius_extraction_rules.py | python | `extensions/drm-copilot` | 4 |
| tests/scripts/dev_tools/test_blast_radius_mergeable_paths.py | python | `/ "drm-copilot"` | 1 |
| tests/scripts/dev_tools/test_blast_radius_regression_452.py | python | `"extensions" / "drm-copilot"` | 1 |
| tests/scripts/dev_tools/test_blast_radius_verification_integrity.py | python | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/test_check_quality_tiers.py | python | `extensions/drm-copilot` | 2 |
| tests/scripts/dev_tools/test_ci_gate_all_checks_contracts.py | python | `extensions/drm-copilot` | 2 |
| tests/scripts/dev_tools/test_ci_gate_epic_child_contracts.py | python | `extensions/drm-copilot` | 2 |
| tests/scripts/dev_tools/test_claude_planning_integrity_contracts.py | python | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/test_claude_rules_frontmatter.py | python | `extensions/drm-copilot` | 2 |
| tests/scripts/dev_tools/test_codex_agent_role_schema.py | python | `/ "drm-copilot"` | 1 |
| tests/scripts/dev_tools/test_codex_agent_wrapper_contracts.py | python | `/ "drm-copilot"` | 1 |
| tests/scripts/dev_tools/test_codex_core_manifest_closure.py | python | `/ "drm-copilot"` | 1 |
| tests/scripts/dev_tools/test_codex_full_migration_inventory.py | python | `/ "drm-copilot"` | 1 |
| tests/scripts/dev_tools/test_codex_handoff_contract_parity.py | python | `/ "drm-copilot"` | 1 |
| tests/scripts/dev_tools/test_codex_model_policy_config_parity.py | python | `/ "drm-copilot"` | 1 |
| tests/scripts/dev_tools/test_codex_model_routing_skill.py | python | `/ "drm-copilot"` | 1 |
| tests/scripts/dev_tools/test_codex_orchestration_contracts.py | python | `/ "drm-copilot"` | 1 |
| tests/scripts/dev_tools/test_codex_topology_policy_config_parity.py | python | `/ "drm-copilot"` | 1 |
| tests/scripts/dev_tools/test_completion_gate_documentation_contracts.py | python | `extensions/drm-copilot` | 2 |
| tests/scripts/dev_tools/test_csharp_orchestration_contracts.py | python | `extensions/drm-copilot` | 5 |
| tests/scripts/dev_tools/test_dependabot_config_contract.py | python | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/test_discovery_publication_contracts.py | python | `"extensions" / "drm-copilot"` | 2 |
| tests/scripts/dev_tools/test_epic_cross_dependency_parity_corpus.py | python | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/test_epic_orchestrate_main_sync_contract.py | python | `extensions/drm-copilot` | 2 |
| tests/scripts/dev_tools/test_epic_run_kickoff_discovery_contract.py | python | `"extensions" / "drm-copilot"` | 1 |
| tests/scripts/dev_tools/test_epic_skill_script_citations_shipped.py | python | `extensions/drm-copilot` | 2 |
| tests/scripts/dev_tools/test_epic_wave_barrier_early_start.py | python | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/test_evidence_timestamp_contracts.py | python | `extensions/drm-copilot` | 2 |
| tests/scripts/dev_tools/test_execution_environment_brief_contracts.py | python | `extensions/drm-copilot` | 2 |
| tests/scripts/dev_tools/test_host_environment_contracts.py | python | `extensions/drm-copilot` | 2 |
| tests/scripts/dev_tools/test_legacy_discovery_skills_contracts.py | python | `"extensions" / "drm-copilot"` | 1 |
| tests/scripts/dev_tools/test_legacy_discovery_skills_contracts.py | python | `/ "drm-copilot"` | 1 |
| tests/scripts/dev_tools/test_minor_audit_acceptance_criteria_contracts.py | python | `extensions/drm-copilot` | 6 |
| tests/scripts/dev_tools/test_orchestration_guardrail_contracts.py | python | `/ "drm-copilot"` | 1 |
| tests/scripts/dev_tools/test_orchestration_routing_config_parity.py | python | `/ "drm-copilot"` | 1 |
| tests/scripts/dev_tools/test_orchestration_routing_config_parity.py | python | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/test_orchestrator_direct_command_contracts.py | python | `extensions/drm-copilot` | 4 |
| tests/scripts/dev_tools/test_orchestrator_state_blocked_reason_parity.py | python | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/test_orchestrator_state_issue_adoption_parity.py | python | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/test_orchestrator_state_promotion_type_parity.py | python | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/test_orchestrator_state_remediation_loop_parity.py | python | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/test_orchestrator_state_required_keys_docs.py | python | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/test_parallel_cohort_barrier_parity.py | python | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/test_parallel_drift_detection_quiesce.py | python | `extensions/drm-copilot` | 5 |
| tests/scripts/dev_tools/test_parallel_issue_combination_contracts.py | python | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/test_parallel_planner_no_scratch_worktree_contracts.py | python | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/test_parallel_state_scheduling_parity.py | python | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/test_plan_gate_document.py | python | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/test_plan_gate_document_docs.py | python | `"extensions" / "drm-copilot"` | 1 |
| tests/scripts/dev_tools/test_plan_gate_document_docs.py | python | `/ "drm-copilot"` | 1 |
| tests/scripts/dev_tools/test_plan_gate_document_parity.py | python | `"extensions" / "drm-copilot"` | 1 |
| tests/scripts/dev_tools/test_plan_gate_document_parity.py | python | `/ "drm-copilot"` | 1 |
| tests/scripts/dev_tools/test_plan_gate_document_parity.py | python | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/test_plan_gate_guideline_cutoff.py | python | `/ "drm-copilot"` | 2 |
| tests/scripts/dev_tools/test_plan_gate_guideline_cutoff.py | python | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/test_plan_gate_parity.py | python | `/ "drm-copilot"` | 2 |
| tests/scripts/dev_tools/test_plan_gate_parity.py | python | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/test_plan_gate_scratch.py | python | `/ "drm-copilot"` | 1 |
| tests/scripts/dev_tools/test_plan_gate_scratch.py | python | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/test_plan_gate_scratch_docs.py | python | `"extensions" / "drm-copilot"` | 1 |
| tests/scripts/dev_tools/test_plan_gate_scratch_docs.py | python | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/test_plan_gate_scratch_whitespace.py | python | `/ "drm-copilot"` | 1 |
| tests/scripts/dev_tools/test_plan_gate_scratch_whitespace.py | python | `extensions/drm-copilot` | 5 |
| tests/scripts/dev_tools/test_poshqc_bundled_parity.py | python | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/test_pr_context_freshness.py | python | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/test_push_down_claude_blast_radius_default_tolerance.py | python | `/ "drm-copilot"` | 1 |
| tests/scripts/dev_tools/test_push_down_claude_blast_radius_derive_core.py | python | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/test_push_down_claude_blast_radius_derive_core_guard.py | python | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/test_push_down_claude_blast_radius_derive_manifests.py | python | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/test_push_down_claude_blast_radius_overlay.py | python | `extensions/drm-copilot` | 2 |
| tests/scripts/dev_tools/test_push_down_claude_blast_radius_overlay_demote.py | python | `extensions/drm-copilot` | 2 |
| tests/scripts/dev_tools/test_push_down_claude_config_carriage.py | python | `extensions/drm-copilot` | 2 |
| tests/scripts/dev_tools/test_push_down_claude_destination_writes.py | python | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/test_push_down_claude_exclusion_filter.py | python | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/test_push_down_claude_exclusion_parity.py | python | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/test_push_down_claude_gitignore_delivery.py | push-down | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/test_push_down_claude_gitignore_parity.py | push-down | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/test_push_down_claude_overlay_parity.py | python | `extensions/drm-copilot` | 2 |
| tests/scripts/dev_tools/test_push_down_claude_pack_end_to_end.py | python | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/test_push_down_claude_pack_manifest_completeness.py | python | `/ "drm-copilot"` | 2 |
| tests/scripts/dev_tools/test_push_down_claude_pack_manifest_completeness.py | python | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/test_push_down_claude_pack_selection.py | python | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/test_push_down_claude_parity.py | python | `extensions/drm-copilot` | 3 |
| tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py | python | `"extensions" / "drm-copilot"` | 1 |
| tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py | python | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/test_push_down_codex_and_agents_customizations.py | python | `"extensions" / "drm-copilot"` | 3 |
| tests/scripts/dev_tools/test_push_down_codex_and_agents_customizations.py | python | `/ "drm-copilot"` | 1 |
| tests/scripts/dev_tools/test_push_down_codex_and_agents_pack_manifest_completeness.py | python | `/ "drm-copilot"` | 1 |
| tests/scripts/dev_tools/test_push_down_codex_and_agents_pack_manifest_completeness.py | python | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py | python | `/ "drm-copilot"` | 2 |
| tests/scripts/dev_tools/test_push_down_codex_and_agents_virtual_paths.py | python | `extensions/drm-copilot` | 2 |
| tests/scripts/dev_tools/test_push_down_codex_pack_selection.py | python | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/test_push_down_copilot_customizations_helpers.py | python | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/test_push_down_issue_824_follow_ups.py | python | `extensions/drm-copilot` | 5 |
| tests/scripts/dev_tools/test_push_down_pack_manifest_dependency_closure.py | python | `"extensions" / "drm-copilot"` | 1 |
| tests/scripts/dev_tools/test_push_down_pack_manifest_dependency_closure.py | python | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/test_push_down_tier_rule_adoption_gate.py | python | `extensions/drm-copilot` | 3 |
| tests/scripts/dev_tools/test_pyright_config_alignment.py | python | `  "drm-copilot",` | 1 |
| tests/scripts/dev_tools/test_quality_tiers_contract.py | python | `extensions/drm-copilot` | 5 |
| tests/scripts/dev_tools/test_quality_tiers_contract_classification.py | python | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/test_scratch_location_contracts.py | python | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/test_single_pass_preflight_contracts.py | python | `extensions/drm-copilot` | 3 |
| tests/scripts/dev_tools/test_skill_bundle_contract_repo.py | python | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/test_typescript_toolchain_instruction_contracts.py | python | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/test_validate_epic_orchestrator_state_wave_barrier.py | python | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/test_validate_epic_planner_state_planner_worktrees.py | python | `extensions/drm-copilot` | 1 |
| tests/scripts/dev_tools/typescript_twin_test_support.py | python | `"extensions" / "drm-copilot"` | 1 |
| tests/scripts/dev_tools/typescript_twin_test_support.py | python | `extensions/drm-copilot` | 1 |
| tests/scripts/harness-generation/HarnessAgentGeneration.Tests.ps1 | harness | `extensions/drm-copilot` | 2 |
| tests/scripts/harness-generation/HarnessGeneration.Tests.ps1 | harness | `extensions/drm-copilot` | 6 |
| tests/scripts/harness-generation/HarnessInstructions.Tests.ps1 | harness | `extensions/drm-copilot` | 3 |
| tests/scripts/harness-generation/HarnessMcpConfig.Tests.ps1 | harness | `extensions/drm-copilot` | 5 |
| tests/scripts/harness-generation/HarnessRuleGeneration.Tests.ps1 | harness | `extensions/drm-copilot` | 4 |
| tests/scripts/harness-generation/HarnessSkillMirror.Tests.ps1 | harness | `extensions/drm-copilot` | 1 |
| tests/scripts/harness/HarnessInventory.Tests.ps1 | harness | `extensions/drm-copilot` | 1 |
| tests/scripts/powershell/PoshQC/PoshQC.McpTemplateLock.Tests.ps1 | residual | `extensions/drm-copilot` | 2 |
| tests/scripts/powershell/PoshQC/PoshQC.RunSettings.Tests.ps1 | residual | `extensions/drm-copilot` | 1 |
| tests/scripts/powershell/PoshQC/PoshQC.ScanFolders.Tests.ps1 | residual | `extensions/drm-copilot` | 3 |
| tests/scripts/powershell/PoshQC/PoshQC.VendoredCoverage.RepoGate.Tests.ps1 | residual | `extensions/drm-copilot` | 8 |
| tests/scripts/powershell/Publish-DrmCopilotExtension.Tests.ps1 | release | `extensions/drm-copilot` | 4 |
| tests/scripts/workflows/HarnessSelfTestWorkflow.Tests.ps1 | residual | `extensions/drm-copilot` | 2 |
| tests/scripts/workflows/NpmAuditGateWorkflow.Tests.ps1 | residual | `extensions/drm-copilot` | 1 |
| tests/scripts/workflows/PublishExtensionWorkflow.Tests.ps1 | residual | `extensions/drm-copilot` | 1 |
| tests/shell/parallel_bash_manifest_membership.bats | residual | `extensions/drm-copilot` | 2 |
| tests/shell/parallel_payload_only.bats | residual | `extensions/drm-copilot` | 2 |

## Hash-Coupled Advisories

| Path Glob | Owner Surface | Note |
| --- | --- | --- |
| examples/discovery/v2/**/scn-*.feature | residual | named by content hash |
| packages/discovery-runtime/src/*/_build_manifest.json | python | records sha256 of package files |
| tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py | harness | pins byte hashes of harness files |

## .dev Areas Outside D1a

| Area | Files With Tokens |
| --- | --- |
| .dev/engineering/ | 36 |
| .dev/epics/ | 22 |
| .dev/parallel/ | 14 |
| .dev/potential/ | 19 |
| .dev/research/ | 23 |
