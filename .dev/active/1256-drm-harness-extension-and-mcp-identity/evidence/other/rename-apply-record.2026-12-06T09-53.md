# Rename Apply Record ([P1-T3])

Timestamp: 2026-12-06T09-35
Command: pwsh -NoProfile -File scripts/product-rename/Invoke-ProductRename.ps1 -Surface extension -Apply -ReportPath .dev/active/1256-drm-harness-extension-and-mcp-identity/evidence/other/rename-apply.2026-12-06T09-35.md (run through sh SCRATCH/exec/issue-1256-rename.sh)
EXIT_CODE: 0
Output Summary:
- Clean-tree precondition: pre-apply commit 14af54f06 (`docs(extension-identity): record the resumed dry run and pre-apply contract check for #1256 [P1-T2]`); `git status --porcelain` printed nothing before the run (recorded observation: empty output).
- Report header: `- Mode: apply`, `- Surface: extension`, `- Scope: full-mapping`, `- Mapping version: 1`.
- `## Summary`: Files changed 115; Occurrences 726; Path renames 1 (`extensions/drm-copilot` to `extensions/drm-harness`, `applied`); .dev/active folders included 3; excluded 122; Skipped files 3.
- Comparison with the greatest dry run (rename-dry-run.2026-12-06T09-30.md), by pre-apply path: the paths of `## Files`, `## Path Renames`, and `## Cross-Surface References` are equal; the reports differ only in the header `Mode` line and the `## Path Renames` status (`planned` to `applied`). No difference, so the halting rule is not triggered.
- Git-ignored remainder (D-7, ED-8): the tool moved the whole directory, so the ignored `node_modules` and `coverage` folders moved with it to `extensions/drm-harness/`; no `out` folder existed. Nothing remains at `extensions/drm-copilot/`, and nothing tracked or configured resolves to it.
- Status after the run: 2626 entries (2027 renames under `extensions/`, 597 modified files, 1 untracked report), all committed in 6c5d51b5a with the regenerated ledger record.
- D-20 post-apply checks on 6c5d51b5a (ED-4 group titles): `(rule R7)` 36 cases executed, 0 failed, including the push-down rows `push-down-command-support.ts` and `jest.push-down-coverage.json` resolved in their tracked `extensions/drm-harness/` form; `(rule R8)` 1 executed, 0 failed; `(rule R10)` 4 executed, 0 failed. No file under `tests/scripts/product-rename/` changed (0 paths in the diff from the merge base).
- Acceptance reads: AC-6 `git ls-files extensions/drm-copilot` lists 0 paths; the diff from the merge base records 2027 renames under `extensions/`, and `extensions/drm-harness/package.json` pairs as a rename only at `-M30%` (R049; ED-9). AC-7 name `drm-harness`, publisher `DanMoisan`. AC-8 and AC-31: 40 commands, 0 without the `drmHarnessExtension.` prefix, 0 with `drmCopilotExtension.`. AC-9: 3 settings keys, all `drmHarnessExtension.`. AC-10 `@danmoisan/drm-harness-mcp` with bin `drm-harness-mcp` only. AC-11: no old-name token in `src/mcp-server.ts` (serverInfo name `drmHarnessExtension`) or `src/mcp-provider.ts`; provider id `drmHarnessMcpProvider`, label `drm-harness Repo Automation`. AC-13 root `name` and `displayName` `drm-harness`. AC-16: `.github/workflows/_drm-copilot-extension-tests.yml` is modified, not renamed; its `name:` line is unchanged (`drm-copilot Extension Tests (reusable)`); the job id `drm-copilot-extension-tests` is present in that file (1), `ci.yml` (3), and `CiRequiredGate.psm1` (1); its path lines name `extensions/drm-harness`; `config/test-execution-policy.json` `workingDirectory` is `extensions/drm-harness`; `.gitignore` holds no `extensions/drm-copilot` line and its coverage and bundle negation lines name `extensions/drm-harness`. X-12 scoping (D-16): the contract test still holds the three X-12 literals (2, 1, 1 occurrences); `DISCOVERY_WHEEL_FILE_NAME` is `drm_harness_discovery-2.0.0-py3-none-any.whl` and `DISCOVERY_GATEWAY_MODULE` is `drm_harness_discovery.gateway`.
- Ledger regeneration: ledger-regeneration.2026-12-06T09-53.md.

## Union Derivation

D-18 rule over P = every non-test path of `## Files` and `## Cross-Surface References` (524 paths with the directory pair `extensions/drm-copilot` and `extensions/drm-harness` of `## Path Renames` and the regenerated patch `.dev/engineering/process-reductions/patches/0010-early-dependent-starts.patch`), searched over the post-apply tracked test tree by SCRATCH/exec/issue-1256-readers2.ps1; the 361 test paths the report lists are included with disposition `rewritten by the tool`. Result: 1136 rows, 1038 test files.

| Test or support file | Form | Matched path P | Disposition |
|---|---|---|---|
| extensions/drm-harness/test/additive-index-command-registration.test.ts | package-relative | extensions/drm-copilot/package.json | rewritten by the tool |
| extensions/drm-harness/test/additive-index-scm-context.test.ts | listed in report | extensions/drm-harness/test/additive-index-scm-context.test.ts | rewritten by the tool |
| extensions/drm-harness/test/claude-worktree-session-command.test.ts | importer | extensions/drm-harness/test/extension-test-harness.ts | rewritten by the tool |
| extensions/drm-harness/test/claude-worktree-session.test.ts | listed in report | extensions/drm-harness/test/claude-worktree-session.test.ts | rewritten by the tool |
| extensions/drm-harness/test/codex-worktree-session-command.test.ts | importer | extensions/drm-harness/test/extension-test-harness.ts | rewritten by the tool |
| extensions/drm-harness/test/development-docs-migration-coverage-contracts.test.ts | joined | jest.config.cjs | unchanged: reads rewritten data |
| extensions/drm-harness/test/discovery-artifact-commands.test.ts | importer | extensions/drm-harness/test/extension-test-harness.ts | rewritten by the tool |
| extensions/drm-harness/test/discovery-authority-paths.test.ts | importer | tests/fixtures/discovery_authority/authority-vectors.json | rewritten by the tool |
| extensions/drm-harness/test/discovery-authority-record.test.ts | importer | tests/fixtures/discovery_authority/authority-vectors.json | unchanged: reads rewritten data |
| extensions/drm-harness/test/discovery-authority.test.ts | importer | tests/fixtures/discovery_authority/authority-vectors.json | rewritten by the tool |
| extensions/drm-harness/test/discovery-authorization-record.test.ts | importer | tests/fixtures/discovery_host/tool-authorizations.json | unchanged: reads rewritten data |
| extensions/drm-harness/test/discovery-coverage-contracts.test.ts | joined | jest.config.cjs | unchanged: reads rewritten data |
| extensions/drm-harness/test/discovery-host-workflow.test.ts | importer | tests/fixtures/discovery_host/host-workflow.json | unchanged: reads rewritten data |
| extensions/drm-harness/test/discovery-public-workflow.test.ts | listed in report | extensions/drm-harness/test/discovery-public-workflow.test.ts | rewritten by the tool |
| extensions/drm-harness/test/discovery-runtime.test.ts | listed in report | extensions/drm-harness/test/discovery-runtime.test.ts | rewritten by the tool |
| extensions/drm-harness/test/discovery-sentinel.contract.test.ts | importer | tests/fixtures/discovery_host/sentinel-consumption.json | unchanged: reads rewritten data |
| extensions/drm-harness/test/extension-test-harness.ts | joined | pyproject.toml | support module |
| extensions/drm-harness/test/extension.collect-commit-context-inprocess.test.ts | importer | extensions/drm-harness/test/extension-test-harness.ts | rewritten by the tool |
| extensions/drm-harness/test/extension.collect-commit-context.integration.test.ts | listed in report | extensions/drm-harness/test/extension.collect-commit-context.integration.test.ts | rewritten by the tool |
| extensions/drm-harness/test/extension.collect-pr-context-gh-resolution.test.ts | listed in report | extensions/drm-harness/test/extension.collect-pr-context-gh-resolution.test.ts | rewritten by the tool |
| extensions/drm-harness/test/extension.collect-pr-context.test.ts | listed in report | extensions/drm-harness/test/extension.collect-pr-context.test.ts | rewritten by the tool |
| extensions/drm-harness/test/extension.discovery-commands.test.ts | importer | extensions/drm-harness/test/extension-test-harness.ts | rewritten by the tool |
| extensions/drm-harness/test/extension.integration.test.ts | listed in report | extensions/drm-harness/test/extension.integration.test.ts | rewritten by the tool |
| extensions/drm-harness/test/extension.list-mcp-tools.test.ts | importer | extensions/drm-harness/test/extension-test-harness.ts | rewritten by the tool |
| extensions/drm-harness/test/extension.new-active-feature-folder-inprocess.test.ts | listed in report | extensions/drm-harness/test/extension.new-active-feature-folder-inprocess.test.ts | rewritten by the tool |
| extensions/drm-harness/test/extension.new-active-feature-folder.test.ts | listed in report | extensions/drm-harness/test/extension.new-active-feature-folder.test.ts | rewritten by the tool |
| extensions/drm-harness/test/extension.new-potential-bug-entry-inprocess.test.ts | importer | extensions/drm-harness/test/extension-test-harness.ts | rewritten by the tool |
| extensions/drm-harness/test/extension.potential-to-issue.test.ts | listed in report | extensions/drm-harness/test/extension.potential-to-issue.test.ts | rewritten by the tool |
| extensions/drm-harness/test/extension.push-down-claude-customizations.test.ts | importer | extensions/drm-harness/test/extension-test-harness.ts | unchanged: reads rewritten data |
| extensions/drm-harness/test/extension.resolve-atomic-plan-prompt.test.ts | listed in report | extensions/drm-harness/test/extension.resolve-atomic-plan-prompt.test.ts | rewritten by the tool |
| extensions/drm-harness/test/extension.resolve-hard-lock-prompt.test.ts | package-relative | extensions/drm-copilot/README.md | rewritten by the tool |
| extensions/drm-harness/test/extension.resolve-policy-audit-template.test.ts | joined | AGENTS.md | rewritten by the tool |
| extensions/drm-harness/test/extension.run-poshqc-commands.test.ts | importer | extensions/drm-harness/test/extension-test-harness.ts | rewritten by the tool |
| extensions/drm-harness/test/extension.run-poshqc-suite.test.ts | importer | extensions/drm-harness/test/extension-test-harness.ts | rewritten by the tool |
| extensions/drm-harness/test/extension.test.ts | importer | extensions/drm-harness/test/extension-test-harness.ts | rewritten by the tool |
| extensions/drm-harness/test/extension.workflow-commands.test.ts | importer | extensions/drm-harness/test/extension-test-harness.ts | rewritten by the tool |
| extensions/drm-harness/test/fixtures/collect_commit_context.no_staged.fixture.txt | package-relative | extensions/drm-copilot/README.md | support module |
| extensions/drm-harness/test/fixtures/collect_commit_context.staged.fixture.txt | package-relative | extensions/drm-copilot/README.md | support module |
| extensions/drm-harness/test/jest-config-resolution.test.ts | joined | extensions/drm-copilot | rewritten by the tool |
| extensions/drm-harness/test/lib/additive-index/additive-index-config.test.ts | joined | config/blast-radius.json | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/additive-index/additive-index-scm-context-key.test.ts | listed in report | extensions/drm-harness/test/lib/additive-index/additive-index-scm-context-key.test.ts | rewritten by the tool |
| extensions/drm-harness/test/lib/additive-index/resolve-additive-index-conflicts.test.ts | joined | config/blast-radius.json | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/codex-native-converter/classifier.test.ts | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/codex-native-converter/cli.test.ts | joined | AGENTS.md | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/codex-native-converter/codex-native-converter-service-call.test.ts | joined | AGENTS.md | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/codex-native-converter/engine.test.ts | joined | AGENTS.md | rewritten by the tool |
| extensions/drm-harness/test/lib/codex-native-converter/inventory.test.ts | ancestor | .claude/lib/discovery-validation/DiscoveryAuthority.psm1 | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/codex-native-converter/mapping.test.ts | joined | AGENTS.md | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/codex-native-converter/models.test.ts | joined | AGENTS.md | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/codex-native-converter/pipeline.test.ts | joined | AGENTS.md | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/codex-native-converter/reporting.test.ts | joined | AGENTS.md | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/codex-native-converter/rewrites.test.ts | joined | AGENTS.md | rewritten by the tool |
| extensions/drm-harness/test/lib/codex-native-converter/validation.test.ts | joined | AGENTS.md | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/collect-commit-context.test.ts | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/development-docs-migration/layout-map.test.ts | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/development-docs-migration/migrate-development-docs-service-call.test.ts | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/development-docs-migration/migration-apply.test.ts | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/development-docs-migration/migration-git.test.ts | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/development-docs-migration/migration-plan.test.ts | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/development-docs-migration/migration-report.test.ts | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/development-docs-migration/no-vscode-import.test.ts | split | extensions/drm-copilot/src/migrate-development-docs-cli.ts | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/development-docs-migration/reference-rewrite.test.ts | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/development-docs/no-vscode-import.test.ts | ancestor | extensions/drm-copilot/src/lib/additive-index/additive-index-scm-context-key.ts | rewritten by the tool |
| extensions/drm-harness/test/lib/json-config.test.ts | joined | .vscode/tasks.json | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/new-active-feature-folder/flow.test.ts | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/new-active-feature-folder/io.test.ts | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/new-potential-bug-entry.test.ts | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/potential-to-issue/repo-slug.test.ts | listed in report | extensions/drm-harness/test/lib/potential-to-issue/repo-slug.test.ts | rewritten by the tool |
| extensions/drm-harness/test/lib/pr-context/render-feature-excerpts.test.ts | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/pr-context/render-pr-helpers.test.ts | importer | tests/fixtures/worktree-resolution/README.md | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/push-down-integration/integration-detect.test.ts | joined | .github/workflows/README.md | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/push-down-integration/integration-ecosystems.test.ts | joined | AGENTS.md | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/push-down-integration/integration-end-to-end.test.ts | joined | AGENTS.md | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/push-down-integration/integration-items.test.ts | joined | AGENTS.md | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/push-down-integration/workflow-yaml-reader-templates.test.ts | importer | extensions/drm-harness/test/lib/push-down/ci-bundle-resource.test-helpers.ts | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/push-down/blast-radius-default-tolerance.test.ts | split | config/blast-radius.json | rewritten by the tool |
| extensions/drm-harness/test/lib/push-down/blast-radius-derive-core.test.ts | joined | config/blast-radius.json | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/push-down/blast-radius-derive-manifests.test.ts | joined | config/blast-radius.json | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/push-down/blast-radius-derive-mergeable.test.ts | joined | config/blast-radius.json | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/push-down/blast-radius-derive-tolerance-keys.test.ts | joined | config/blast-radius.json | rewritten by the tool |
| extensions/drm-harness/test/lib/push-down/blast-radius-derive.test.ts | joined | config/blast-radius.json | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/push-down/ci-bundle-resource.test-helpers.ts | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | support module |
| extensions/drm-harness/test/lib/push-down/claude-blast-radius-overlay-demote.test.ts | joined | config/blast-radius.json | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/push-down/claude-blast-radius-overlay.test.ts | joined | config/blast-radius.json | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/push-down/claude-config-carriage.test.ts | joined | config/blast-radius.json | rewritten by the tool |
| extensions/drm-harness/test/lib/push-down/claude-customizations-release-allowance.test.ts | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| extensions/drm-harness/test/lib/push-down/claude-customizations.test.ts | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| extensions/drm-harness/test/lib/push-down/claude-exclusion-filter.test.ts | joined | .claude/rules/parallel-orchestration.md | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/push-down/claude-exclusion-parity.test.ts | importer | tests/fixtures/push_down_exclusions/matcher-corpus.json | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/push-down/claude-filesystem-adapter.test.ts | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/push-down/claude-gitignore-delivery.test.ts | importer | extensions/drm-harness/test/lib/push-down/config-carriage.test-helpers.ts | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/push-down/claude-gitignore-merge-parity.test.ts | importer | extensions/drm-harness/test/lib/push-down/config-carriage.test-helpers.ts | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/push-down/claude-gitignore-merge.test.ts | joined | .gitignore | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/push-down/claude-layer.test.ts | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| extensions/drm-harness/test/lib/push-down/claude-pack-manifest-completeness.test.ts | joined | config/blast-radius.json | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/push-down/claude-routing-merge-parity.test.ts | importer | extensions/drm-harness/test/lib/push-down/config-carriage.test-helpers.ts | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/push-down/codex-agents-customizations.test.ts | importer | tests/fixtures/codex_native_converter/native_surfaces/.claude/lib/discovery-validation/DiscoveryValidation.psm1 | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/push-down/codex-bundle-publish.integration.test.ts | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| extensions/drm-harness/test/lib/push-down/config-carriage.test-helpers.ts | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | support module |
| extensions/drm-harness/test/lib/push-down/push-down-apply-hash-invariant.test.ts | importer | extensions/drm-harness/test/lib/push-down/push-down-pipeline.test-helpers.ts | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/push-down/push-down-apply.test.ts | joined | .gitignore | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/push-down/push-down-bundle-manifest-completeness.test.ts | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| extensions/drm-harness/test/lib/push-down/push-down-ci-bundle-sync.test.ts | split | extensions/drm-harness | rewritten by the tool |
| extensions/drm-harness/test/lib/push-down/push-down-ci-contract.test-helpers.ts | joined | extensions/drm-copilot | support module |
| extensions/drm-harness/test/lib/push-down/push-down-ci-contract.test.ts | joined | .claude/skills/execution-environment/SKILL.md | rewritten by the tool |
| extensions/drm-harness/test/lib/push-down/push-down-ci-harness-inputs.test.ts | joined | extensions/drm-copilot | rewritten by the tool |
| extensions/drm-harness/test/lib/push-down/push-down-ci-layer.test.ts | joined | AGENTS.md | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/push-down/push-down-ecosystem-registry.test.ts | importer | extensions/drm-harness/test/lib/push-down/push-down-pipeline.test-helpers.ts | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/push-down/push-down-harness.ci-workflows.test.ts | package-relative | extensions/drm-copilot/package.json | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/push-down/push-down-harness.real-bundle.test.ts | joined | AGENTS.md | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/push-down/push-down-harness.test.ts | joined | .gitignore | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/push-down/push-down-integration-needed.test.ts | joined | AGENTS.md | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/push-down/push-down-pack-resolver.test.ts | joined | AGENTS.md | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/push-down/push-down-pipeline.test-helpers.ts | joined | AGENTS.md | support module |
| extensions/drm-harness/test/lib/push-down/push-down-pipeline.test.ts | joined | .gitignore | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/push-down/push-down-privacy-guard.test.ts | joined | config/push-down-privacy-patterns.json | rewritten by the tool |
| extensions/drm-harness/test/lib/push-down/push-down-privacy-lowercase.test.ts | package-relative | extensions/drm-copilot/src/lib/push-down/push-down-privacy-lowercase.json | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/push-down/push-down-privacy-nfc-skip.test.ts | package-relative | extensions/drm-copilot/src/lib/push-down/push-down-privacy-nfc-skip.json | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/push-down/push-down-report.test.ts | joined | AGENTS.md | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/push-down/push-down-service-call.test.ts | joined | AGENTS.md | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/push-down/push-down-shared-layer.test.ts | ancestor | extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md | rewritten by the tool |
| extensions/drm-harness/test/lib/push-down/real-bundle-filesystem.test-helpers.test.ts | importer | extensions/drm-harness/test/lib/push-down/real-bundle-filesystem.test-helpers.ts | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/push-down/real-bundle-filesystem.test-helpers.ts | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | support module |
| extensions/drm-harness/test/lib/subagent-tree/session-transcript-resolver.test.ts | listed in report | extensions/drm-harness/test/lib/subagent-tree/session-transcript-resolver.test.ts | rewritten by the tool |
| extensions/drm-harness/test/lib/subagent-tree/workspace-encoding.test.ts | listed in report | extensions/drm-harness/test/lib/subagent-tree/workspace-encoding.test.ts | rewritten by the tool |
| extensions/drm-harness/test/lib/validate/development-docs-matchers.test.ts | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/validate/epic-orchestrator-state-early-start.test.ts | listed in report | extensions/drm-harness/test/lib/validate/epic-orchestrator-state-early-start.test.ts | rewritten by the tool |
| extensions/drm-harness/test/lib/validate/epic-orchestrator-state-wave-barrier.test.ts | listed in report | extensions/drm-harness/test/lib/validate/epic-orchestrator-state-wave-barrier.test.ts | rewritten by the tool |
| extensions/drm-harness/test/lib/validate/epic-planner-readiness-integrity.test.ts | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/validate/evidence-locations.test.ts | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/validate/orchestration-artifacts-parallel-dispatch.test.ts | ancestor | .dev/epics/parallel-orchestration/epic-status.md | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/validate/orchestration-artifacts-plan-gates.test.ts | joined | pyproject.toml | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/validate/orchestration-handoff-authority-service-binding.test.ts | listed in report | extensions/drm-harness/test/lib/validate/orchestration-handoff-authority-service-binding.test.ts | rewritten by the tool |
| extensions/drm-harness/test/lib/validate/orchestrator-state-blocked-reason-backcompat.test.ts | listed in report | extensions/drm-harness/test/lib/validate/orchestrator-state-blocked-reason-backcompat.test.ts | rewritten by the tool |
| extensions/drm-harness/test/lib/validate/orchestrator-state-blocked-reason-parity.test.ts | listed in report | extensions/drm-harness/test/lib/validate/orchestrator-state-blocked-reason-parity.test.ts | rewritten by the tool |
| extensions/drm-harness/test/lib/validate/orchestrator-state-blocked-reason.test.ts | listed in report | extensions/drm-harness/test/lib/validate/orchestrator-state-blocked-reason.test.ts | rewritten by the tool |
| extensions/drm-harness/test/lib/validate/orchestrator-state-promotion-type-parity.test.ts | listed in report | extensions/drm-harness/test/lib/validate/orchestrator-state-promotion-type-parity.test.ts | rewritten by the tool |
| extensions/drm-harness/test/lib/validate/orchestrator-state-remediation-backcompat.test.ts | listed in report | extensions/drm-harness/test/lib/validate/orchestrator-state-remediation-backcompat.test.ts | rewritten by the tool |
| extensions/drm-harness/test/lib/validate/orchestrator-state-remediation-loop-parity.test.ts | listed in report | extensions/drm-harness/test/lib/validate/orchestrator-state-remediation-loop-parity.test.ts | rewritten by the tool |
| extensions/drm-harness/test/lib/validate/orchestrator-state-stage-timing.test.ts | listed in report | extensions/drm-harness/test/lib/validate/orchestrator-state-stage-timing.test.ts | rewritten by the tool |
| extensions/drm-harness/test/lib/validate/parallel-cohort-barrier-parity.test.ts | joined | .claude/rules/parallel-orchestration.md | rewritten by the tool |
| extensions/drm-harness/test/lib/validate/parallel-kickoff-artifact-tables.test.ts | importer | extensions/drm-harness/test/lib/validate/parallel-kickoff-fixtures.ts | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/validate/parallel-kickoff-artifact.test.ts | importer | extensions/drm-harness/test/lib/validate/parallel-kickoff-fixtures.ts | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/validate/parallel-kickoff-fixtures.ts | joined | jest.config.cjs | support module |
| extensions/drm-harness/test/lib/validate/parallel-kickoff-template-seam.test.ts | ancestor | extensions/drm-copilot/src/lib/validate/parallel-orchestrator-state-cohort-barrier.ts | rewritten by the tool |
| extensions/drm-harness/test/lib/validate/parallel-orchestrator-state-cohort-barrier.test.ts | importer | extensions/drm-harness/test/lib/validate/parallel-state-test-support.ts | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/validate/parallel-orchestrator-state-completion.test.ts | importer | extensions/drm-harness/test/lib/validate/parallel-state-test-support.ts | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/validate/parallel-orchestrator-state-core.test.ts | joined | .claude/rules/parallel-orchestration.md | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/validate/parallel-orchestrator-state-structures.test.ts | importer | extensions/drm-harness/test/lib/validate/parallel-state-test-support.ts | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/validate/parallel-planner-state-core.test.ts | importer | extensions/drm-harness/test/lib/validate/parallel-state-test-support.ts | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/validate/parallel-planner-state-routing.test.ts | importer | extensions/drm-harness/test/lib/validate/parallel-state-test-support.ts | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/validate/parallel-state-scheduling-parity.test.ts | listed in report | extensions/drm-harness/test/lib/validate/parallel-state-scheduling-parity.test.ts | rewritten by the tool |
| extensions/drm-harness/test/lib/validate/parallel-state-test-support.ts | joined | jest.config.cjs | support module |
| extensions/drm-harness/test/lib/validate/parallel-state-tolerated-edge-fields.test.ts | importer | extensions/drm-harness/test/lib/validate/parallel-state-test-support.ts | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/validate/plan-gate-commands.test.ts | package-relative | extensions/drm-copilot/package.json | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/validate/plan-gate-document.test.ts | joined | .claude/rules/plan-acceptance-gates.md | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/validate/plan-gate-observability.test.ts | joined | pyproject.toml | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/validate/plan-gate-parity.test.ts | joined | pyproject.toml | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/validate/plan-gate-scratch.test.ts | joined | jest.config.cjs | unchanged: reads rewritten data |
| extensions/drm-harness/test/lib/validate/semantic-mcp-identity.test.ts | listed in report | extensions/drm-harness/test/lib/validate/semantic-mcp-identity.test.ts | rewritten by the tool |
| extensions/drm-harness/test/mcp-discovery-authorization-gate.test.ts | importer | tests/fixtures/discovery_host/controlled-operations.json | unchanged: reads rewritten data |
| extensions/drm-harness/test/mcp-parallel-validation-definitions.test.ts | ancestor | .dev/epics/parallel-orchestration/epic-status.md | unchanged: reads rewritten data |
| extensions/drm-harness/test/mcp-provider.test.ts | listed in report | extensions/drm-harness/test/mcp-provider.test.ts | rewritten by the tool |
| extensions/drm-harness/test/mcp-server-parallel-validation.test.ts | ancestor | .dev/epics/parallel-orchestration/epic-status.md | unchanged: reads rewritten data |
| extensions/drm-harness/test/mcp-tool-inputs-parallel-validation.test.ts | ancestor | .dev/epics/parallel-orchestration/epic-status.md | unchanged: reads rewritten data |
| extensions/drm-harness/test/mcp-tool-inputs.codex-native-converter.test.ts | joined | AGENTS.md | unchanged: reads rewritten data |
| extensions/drm-harness/test/mcp-tool-inputs.push-down-ci-workflows.test.ts | importer | extensions/drm-harness/test/lib/push-down/push-down-pipeline.test-helpers.ts | unchanged: reads rewritten data |
| extensions/drm-harness/test/mcp-tools.push-down-claude.test.ts | importer | tests/fixtures/push_down_exclusions/plan-corpus.json | unchanged: reads rewritten data |
| extensions/drm-harness/test/package-sync-ci-workflows-script.test.ts | package-relative | extensions/drm-copilot/package.json | rewritten by the tool |
| extensions/drm-harness/test/package-typecheck-script.test.ts | package-relative | extensions/drm-copilot/package.json | rewritten by the tool |
| extensions/drm-harness/test/packaging/additive-index-scm-menus.test.ts | joined | extensions/drm-copilot/package.json | rewritten by the tool |
| extensions/drm-harness/test/packaging/additive-index-wiring.test.ts | package-relative | extensions/drm-copilot/src/lib/additive-index/additive-index-scm-context-key.ts | rewritten by the tool |
| extensions/drm-harness/test/packaging/discovery-resources.test.ts | joined | packages/mcp-server/prepack.cjs | rewritten by the tool |
| extensions/drm-harness/test/packaging/mcp-server-prepack.test.ts | joined | packages/mcp-server/prepack.cjs | unchanged: reads rewritten data |
| extensions/drm-harness/test/packaging/push-down-integration-brief.test.ts | split | .agents/skills/execution-environment/SKILL.md | unchanged: reads rewritten data |
| extensions/drm-harness/test/packaging/push-down-integration-skill.test.ts | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| extensions/drm-harness/test/push-down-wrapper-compatibility.test.ts | importer | extensions/drm-harness/test/lib/push-down/push-down-pipeline.test-helpers.ts | unchanged: reads rewritten data |
| extensions/drm-harness/test/repo-automation-command-registration-admin.push-down.test.ts | joined | AGENTS.md | unchanged: reads rewritten data |
| extensions/drm-harness/test/repo-automation-command-registration-admin.test.ts | listed in report | extensions/drm-harness/test/repo-automation-command-registration-admin.test.ts | rewritten by the tool |
| extensions/drm-harness/test/repo-automation-dispatch.test.ts | joined | AGENTS.md | unchanged: reads rewritten data |
| extensions/drm-harness/test/repo-automation-execute-discovery.test.ts | listed in report | extensions/drm-harness/test/repo-automation-execute-discovery.test.ts | rewritten by the tool |
| extensions/drm-harness/test/repo-automation-execute-docs.test.ts | joined | .claude/lib/docs/Invoke-DocsCommand.ps1 | unchanged: reads rewritten data |
| extensions/drm-harness/test/repo-automation-service.new-potential-entry-root.test.ts | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| extensions/drm-harness/test/repo-automation-service.push-down-claude.test.ts | importer | extensions/drm-harness/test/lib/push-down/push-down-pipeline.test-helpers.ts | unchanged: reads rewritten data |
| extensions/drm-harness/test/repo-automation-service.push-down-codex.test.ts | importer | extensions/drm-harness/test/lib/push-down/push-down-pipeline.test-helpers.ts | unchanged: reads rewritten data |
| extensions/drm-harness/test/subagent-tree-command.quick-pick.test.ts | listed in report | extensions/drm-harness/test/subagent-tree-command.quick-pick.test.ts | rewritten by the tool |
| extensions/drm-harness/test/subagent-tree-command.test.ts | listed in report | extensions/drm-harness/test/subagent-tree-command.test.ts | rewritten by the tool |
| extensions/drm-harness/test/tools/generate-privacy-lowercase-data.test.ts | split | extensions/drm-copilot/src/lib/push-down/push-down-privacy-lowercase.json | rewritten by the tool |
| extensions/drm-harness/test/tools/sync-ci-workflow-bundle.test.ts | split | extensions/drm-harness | rewritten by the tool |
| extensions/drm-harness/test/workflow-command-arguments.test.ts | joined | AGENTS.md | unchanged: reads rewritten data |
| tests/discovery_runtime/analyzer/test_dependencies.py | package-relative | extensions/drm-copilot/package.json | unchanged: reads rewritten data |
| tests/discovery_runtime/analyzer/test_dependency_projection_limits.py | package-relative | extensions/drm-copilot/package.json | unchanged: reads rewritten data |
| tests/discovery_runtime/analyzer/test_repository.py | joined | pyproject.toml | unchanged: reads rewritten data |
| tests/discovery_runtime/test_activation_authority_fixture.py | importer | tests/fixtures/discovery_authority/authority-vectors.json | unchanged: reads rewritten data |
| tests/discovery_runtime/test_gateway_host_main.py | importer | tests/fixtures/discovery_host/controlled-operations.json | unchanged: reads rewritten data |
| tests/discovery_runtime/test_package_contract.py | joined | pyproject.toml | unchanged: reads rewritten data |
| tests/discovery_runtime/test_path_collisions.py | joined | AGENTS.md | unchanged: reads rewritten data |
| tests/discovery_runtime/test_public_host_workflow.py | importer | tests/fixtures/discovery_host/host-workflow.json | unchanged: reads rewritten data |
| tests/discovery_runtime/test_sentinel_consumption_fixture.py | importer | tests/fixtures/discovery_host/sentinel-consumption.json | unchanged: reads rewritten data |
| tests/discovery_runtime/test_tool_authorization_fixture.py | importer | tests/fixtures/discovery_host/tool-authorizations.json | unchanged: reads rewritten data |
| tests/fixtures/blast_radius_overlay/conflict-tolerance-recalibrated-override.json | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | support module |
| tests/fixtures/blast_radius_overlay/shared-surfaces-demote-already-append-only.json | joined | config/blast-radius.json | support module |
| tests/fixtures/blast_radius_overlay/shared-surfaces-demote-unknown-entry.json | joined | quality-tiers.yml | support module |
| tests/fixtures/blast_radius_overlay/shared-surfaces-demote.json | joined | quality-tiers.yml | support module |
| tests/fixtures/blast_radius/combination/combination-contract-only.json | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | support module |
| tests/fixtures/blast_radius/derivation-artifacts-segment-removed.json | joined | quality-tiers.yml | support module |
| tests/fixtures/blast_radius/derivation-basic.json | joined | config/blast-radius.json | support module |
| tests/fixtures/blast_radius/derivation-cr-only.json | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/lib/child-recovery/ChildWorktreeRecovery.psm1 | support module |
| tests/fixtures/blast_radius/derivation-cross-corpus-doc-glob-rejected.json | joined | quality-tiers.yml | support module |
| tests/fixtures/blast_radius/derivation-directory-shaped-rejected.json | joined | extensions/drm-copilot | support module |
| tests/fixtures/blast_radius/derivation-file-shaped-tokens.json | joined | extensions/drm-copilot | support module |
| tests/fixtures/blast_radius/derivation-letterless-contract-rejected.json | joined | quality-tiers.yml | support module |
| tests/fixtures/blast_radius/derivation-mandate-read-excluded.json | joined | quality-tiers.yml | support module |
| tests/fixtures/blast_radius/derivation-placeholder-marker-variants.json | joined | quality-tiers.yml | support module |
| tests/fixtures/blast_radius/derivation-placeholder-token-rejected.json | joined | quality-tiers.yml | support module |
| tests/fixtures/blast_radius/derivation-root-surface-not-configured.json | package-relative | extensions/drm-copilot/README.md | support module |
| tests/fixtures/blast_radius/historical-runs/backlog-2026-09-26.json | joined | config/blast-radius.json | support module |
| tests/fixtures/blast_radius/historical-runs/epic-655-followups.json | joined | .claude/hooks/enforce-orchestration-preimplementation-gate-epic-scope.ps1 | support module |
| tests/fixtures/blast_radius/historical-runs/followups-2026-09-27.json | joined | .claude/lib/worktree-resolution/WorktreeResolution.psm1 | support module |
| tests/fixtures/blast_radius/regression-452/under-reporting-corpus.json | joined | pyproject.toml | support module |
| tests/fixtures/blast_radius/scheduling/scheduling-1164-committed-minutes.json | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | support module |
| tests/fixtures/blast_radius/scheduling/scheduling-1164-separable-fallthrough.json | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | support module |
| tests/fixtures/blast_radius/validation-mandate-read-self-consistent.json | joined | quality-tiers.yml | support module |
| tests/fixtures/blast_radius/validation-placeholder-self-consistent.json | joined | quality-tiers.yml | support module |
| tests/fixtures/blast_radius/verification-integrity/verification-integrity-485-486-487.json | package-relative | extensions/drm-copilot/package.json | support module |
| tests/fixtures/blast_radius/write-intent/write-intent-command-span.json | joined | config/blast-radius.json | support module |
| tests/fixtures/blast_radius/write-intent/write-intent-flag-absent-matches-current.json | joined | config/blast-radius.json | support module |
| tests/fixtures/blast_radius/write-intent/write-intent-glob-mention.json | joined | config/blast-radius.json | support module |
| tests/fixtures/blast_radius/write-intent/write-intent-placeholder-stem.json | joined | config/blast-radius.json | support module |
| tests/fixtures/blast_radius/write-intent/write-intent-read-task.json | joined | config/blast-radius.json | support module |
| tests/fixtures/blast_radius/write-intent/write-intent-root-anchoring.json | joined | config/blast-radius.json | support module |
| tests/fixtures/blast_radius/write-intent/write-intent-shared-surface-read-citation.json | joined | config/blast-radius.json | support module |
| tests/fixtures/blast_radius/write-intent/write-intent-spec-contracts-only.json | joined | config/blast-radius.json | support module |
| tests/fixtures/claude-hooks/Invoke-SubagentStopBlock.Fixture.ps1 | joined | .claude/hooks/subagentstop-envelope.ps1 | support module |
| tests/fixtures/codex_native_converter/native_surfaces/.claude/lib/discovery-validation/DiscoveryValidation.psm1 | ancestor | .claude/lib/discovery-validation/DiscoveryAuthority.psm1 | support module |
| tests/fixtures/codex_native_converter/native_surfaces/.github/hooks/discovery-pre-tool.ps1 | ancestor | .claude/lib/discovery-validation/DiscoveryAuthority.psm1 | support module |
| tests/fixtures/discovery_authority/authority-vectors.json | joined | extensions/drm-copilot | support module |
| tests/fixtures/discovery_host/controlled-operations.json | ancestor | extensions/drm-copilot/src/additive-index-command-registration.ts | support module |
| tests/fixtures/discovery_host/host-workflow.json | joined | extensions/drm-copilot | support module |
| tests/fixtures/discovery_host/sentinel-consumption.json | joined | extensions/drm-copilot | support module |
| tests/fixtures/discovery_host/tool-authorizations.json | joined | extensions/drm-copilot | support module |
| tests/fixtures/orchestration-handoff/taskmaster-469/claude-to-codex/plan.2026-08-29T12-22.md | joined | .gitignore | support module |
| tests/fixtures/orchestration-handoff/taskmaster-469/codex-to-claude/plan.2026-08-29T12-22.md | joined | .gitignore | support module |
| tests/fixtures/push_down_exclusions/matcher-corpus.json | joined | config/blast-radius.json | support module |
| tests/fixtures/push_down_exclusions/plan-corpus.json | joined | config/blast-radius.json | support module |
| tests/fixtures/worktree-resolution/README.md | joined | .gitignore | support module |
| tests/scripts/ci/CiChangeScope.Tests.ps1 | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| tests/scripts/ci/HarnessSelfTest.Tests.ps1 | joined | pyproject.toml | unchanged: reads rewritten data |
| tests/scripts/ci/Invoke-HarnessSelfTest.Tests.ps1 | package-relative | extensions/drm-copilot/package.json | unchanged: reads rewritten data |
| tests/scripts/ci/New-FileSizeBaseline.Tests.ps1 | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| tests/scripts/ci/PushDownPrivacy.RepoGate.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/ci/PushDownPrivacyScan.Tests.ps1 | joined | scripts/ci/PushDownPrivacyScan.psm1 | rewritten by the tool |
| tests/scripts/ci/Wait-PinnedMcpServerVersion.Tests.ps1 | joined | scripts/ci/Wait-PinnedMcpServerVersion.ps1 | rewritten by the tool |
| tests/scripts/claude-hooks/cleanup-merged-worktrees-workflow.EndToEnd.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/cleanup-merged-worktrees.SkillText.Tests.ps1 | joined | .claude/skills/execution-environment/SKILL.md | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/CleanupWorktreeManifestGateMatrix.Tests.ps1 | joined | .claude/lib/cleanup-manifest/CleanupWorktreeManifest.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/discovery-capability.Tests.ps1 | importer | tests/scripts/claude-lib/discovery-validation/DiscoveryGate.TestSupport.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/discovery-entrypoints.Tests.ps1 | importer | tests/scripts/claude-lib/discovery-validation/DiscoveryGate.TestSupport.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/discovery-output.Tests.ps1 | importer | tests/scripts/claude-lib/discovery-validation/DiscoveryGate.TestSupport.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/discovery-planning-gate.Tests.ps1 | importer | tests/scripts/claude-lib/discovery-validation/DiscoveryGate.TestSupport.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/discovery-start.Tests.ps1 | importer | tests/scripts/claude-lib/discovery-validation/DiscoveryGate.TestSupport.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/docs-estate-workflow.EndToEnd.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/docs-role-contract.Tests.ps1 | joined | .claude/hooks/docs-role-contract.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-batch-budget.RouteImportFailure.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/hooks/docs-role-contract.ps1 | rewritten by the tool |
| tests/scripts/claude-hooks/enforce-completion-consistency-codex.Tests.ps1 | ancestor | extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/hooks/agent-target-worktree.ps1 | rewritten by the tool |
| tests/scripts/claude-hooks/enforce-completion-consistency.HelperImportFailure.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/hooks/docs-role-contract.ps1 | rewritten by the tool |
| tests/scripts/claude-hooks/enforce-completion-consistency.Payload.Tests.ps1 | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-completion-consistency.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-discovery-artifact-gate.HelperImportFailure.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/hooks/docs-role-contract.ps1 | rewritten by the tool |
| tests/scripts/claude-hooks/enforce-discovery-artifact-gate.Tests.ps1 | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-docs-role-write-scope.Tests.ps1 | joined | .claude/hooks/enforce-docs-role-write-scope.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.Parity.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-epic-merge-gate-release.Ci.Tests.ps1 | package-relative | extensions/drm-copilot/package.json | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-epic-merge-gate-release.Tests.ps1 | package-relative | extensions/drm-copilot/package.json | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-epic-merge-gate.Authorization.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-epic-merge-gate.ChildCi.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-epic-merge-gate.ChildCiOptOut.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-epic-merge-gate.Coverage.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-epic-merge-gate.DocsOnly.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-epic-merge-gate.EpicModeStrict.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-epic-merge-gate.GreenCi.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-epic-merge-gate.GreenCiDecision.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-epic-merge-gate.GreenCiRegression.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-epic-merge-gate.ItemResolution.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-epic-merge-gate.MergeQueue.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-epic-merge-gate.Regeneration.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-epic-merge-gate.Release.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-epic-merge-gate.ReviewGuard.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-epic-merge-gate.ReviewPaths.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-epic-merge-gate.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-epic-merge-gate.TriggerScoping.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-epic-merge-gate.WorktreeResolution.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-epic-wave-barrier.EarlyStart.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-epic-wave-barrier.FolderResolution.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-epic-wave-barrier.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-epic-wave-barrier.WorktreeResolution.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.Diagnostics.Tests.ps1 | joined | .claude/lib/cleanup-manifest/CleanupWorktreeManifest.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.Issue824.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.ManifestBranch.Tests.ps1 | joined | .claude/lib/cleanup-manifest/CleanupWorktreeManifest.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.PlannerWorktree.Tests.ps1 | joined | .claude/hooks/enforce-worktree-removal-gate-planner.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.RelativeRecord.Tests.ps1 | joined | .claude/lib/cleanup-manifest/CleanupWorktreeManifest.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.TriggerScoping.Tests.ps1 | joined | .claude/lib/cleanup-manifest/CleanupWorktreeManifest.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.WorktreeResolution.Tests.ps1 | joined | .claude/lib/cleanup-manifest/CleanupWorktreeManifest.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-file-size-limit.Tests.ps1 | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Discovery.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.HookReference.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Discovery.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Memo.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Discovery.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Probe.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Tests.ps1 | joined | .claude/lib/worktree-resolution/EpicScopeResolution.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-model-routing-receipt.AuthorAsserted.Tests.ps1 | joined | .claude/lib/worktree-resolution/EpicScopeResolution.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-model-routing-receipt.Cleanup.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-model-routing-receipt.DocsEstate.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-model-routing-receipt.EpicModeStrict.Tests.ps1 | joined | .claude/lib/worktree-resolution/EpicScopeResolution.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-model-routing-receipt.EpicScope.Tests.ps1 | joined | .claude/lib/worktree-resolution/EpicScopeResolution.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-model-routing-receipt.ParallelRecords.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-model-routing-receipt.Release.Tests.ps1 | package-relative | extensions/drm-copilot/package.json | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-model-routing-receipt.Tests.ps1 | joined | .claude/lib/worktree-resolution/EpicScopeResolution.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-model-routing-receipt.WorktreeResolution.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-absolute-paths.Tests.ps1 | joined | .claude/lib/worktree-resolution/EpicScopeResolution.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-bookkeeping.Parity.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/hooks/docs-role-contract.ps1 | rewritten by the tool |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-bookkeeping.Tests.ps1 | joined | .claude/lib/development-docs/DevelopmentDocsRoot.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-child-recovery.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-classifier.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-classify.Parity.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/hooks/docs-role-contract.ps1 | rewritten by the tool |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-classify.Tests.ps1 | joined | .claude/lib/worktree-resolution/EpicScopeResolution.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-commands.Parity.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/hooks/docs-role-contract.ps1 | rewritten by the tool |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-commands.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-helpers.ChainEscape.Tests.ps1 | joined | .claude/lib/development-docs/DevelopmentDocsRoot.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-helpers.OperandNormalization.Tests.ps1 | joined | .claude/lib/development-docs/DevelopmentDocsRoot.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-helpers.Parity.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/hooks/docs-role-contract.ps1 | rewritten by the tool |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-mode-resolution.TargetFolder.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-mode-resolution.Tests.ps1 | joined | .dev/parallel/critical-bug-fixes/parallel.md | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-operands.Cases.ps1 | ancestor | .claude/skills/test-execution-policy/SKILL.md | support module |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-operands.Parity.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/hooks/docs-role-contract.ps1 | rewritten by the tool |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-operands.Tests.ps1 | joined | .claude/lib/worktree-resolution/EpicScopeResolution.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-release-receipt.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-release.Tests.ps1 | joined | .claude/hooks/enforce-orchestration-preimplementation-gate-release.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-targets.Parity.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/hooks/docs-role-contract.ps1 | rewritten by the tool |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.AttributionTrailer.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.BookkeepingLeg.Tests.ps1 | joined | .claude/lib/worktree-resolution/EpicScopeResolution.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.BoundChild.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Classification.Cases.ps1 | joined | extensions/drm-copilot | support module |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Classification.Tests.ps1 | joined | .claude/lib/worktree-resolution/EpicScopeResolution.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Cleanup.Tests.ps1 | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.CleanupTargetUnresolved.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.CommandExemption.Tests.ps1 | joined | .claude/lib/worktree-resolution/EpicScopeResolution.psm1 | rewritten by the tool |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.DevRoot.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.DocsEstate.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.EpicFanIn.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.EpicScope.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.EpicScopeHelperParity.Tests.ps1 | split | .claude/hooks/enforce-orchestration-preimplementation-gate-epic-scope.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.EpicScopeTargets.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.MergedFollowUp.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.OperandBypass.Tests.ps1 | joined | .claude/lib/worktree-resolution/EpicScopeResolution.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.OperandResolution.Tests.ps1 | joined | .claude/lib/worktree-resolution/EpicScopeResolution.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.ParallelRecords.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Parity.Cases.ps1 | package-relative | extensions/drm-copilot/README.md | support module |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Parity.Tests.ps1 | importer | tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Parity.Cases.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.ReleaseAllowance.Cases.ps1 | package-relative | extensions/drm-copilot/package.json | support module |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.ReleaseAllowance.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TargetWorktree.Tests.ps1 | joined | .claude/lib/worktree-resolution/EpicScopeResolution.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Tests.ps1 | joined | .claude/lib/worktree-resolution/EpicScopeResolution.psm1 | rewritten by the tool |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TriggerScoping.Tests.ps1 | joined | .claude/lib/worktree-resolution/EpicScopeResolution.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.WorktreeResolution.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-owner-directive-pass-down.NonAscii.Tests.ps1 | joined | .claude/hooks/enforce-owner-directive-pass-down.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-owner-directive-pass-down.Tests.ps1 | joined | .claude/hooks/enforce-owner-directive-pass-down.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-parallel-cohort-barrier.FolderResolution.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-parallel-cohort-barrier.Payload.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-parallel-cohort-barrier.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-parallel-cohort-barrier.WorktreeResolution.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-parallel-drift-gate.DevelopmentDocsRoot.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-parallel-drift-gate.FolderResolution.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-parallel-drift-gate.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-parallel-drift-gate.WorktreeResolution.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate.EpicAuthorization.Tests.ps1 | joined | .claude/lib/cleanup-manifest/CleanupWorktreeManifest.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate.Issue824.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate.PlannerWorktree.Tests.ps1 | joined | .claude/hooks/enforce-worktree-removal-gate-planner.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate.RelativeRecord.Tests.ps1 | joined | .claude/lib/cleanup-manifest/CleanupWorktreeManifest.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate.Tests.ps1 | joined | .claude/lib/cleanup-manifest/CleanupWorktreeManifest.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate.TriggerScoping.Tests.ps1 | joined | .claude/lib/cleanup-manifest/CleanupWorktreeManifest.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate.WorktreeResolution.Tests.ps1 | joined | .claude/lib/cleanup-manifest/CleanupWorktreeManifest.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-powershell-batch-budget-routing.Tests.ps1 | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-powershell-batch-budget.Tests.ps1 | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-pr-author-skill.BodyNumber.Tests.ps1 | joined | .claude/lib/worktree-resolution/EpicScopeResolution.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-pr-author-skill.Cleanup.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-pr-author-skill.CurrentBranch.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-pr-author-skill.DocsOnly.Decision.Tests.ps1 | joined | .claude/lib/worktree-resolution/EpicScopeResolution.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-pr-author-skill.DocsOnly.Exemption.Tests.ps1 | joined | .claude/lib/worktree-resolution/EpicScopeResolution.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-pr-author-skill.DocsOnly.Tests.ps1 | joined | .claude/lib/worktree-resolution/EpicScopeResolution.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-pr-author-skill.epic-base-branch.EpicModeStrict.Tests.ps1 | joined | .claude/lib/worktree-resolution/EpicScopeResolution.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-pr-author-skill.epic-base-branch.Tests.ps1 | joined | .claude/lib/worktree-resolution/EpicScopeResolution.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-pr-author-skill.epic-base-branch.TriggerScoping.Tests.ps1 | joined | .claude/lib/worktree-resolution/EpicScopeResolution.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-pr-author-skill.EpicScope.Tests.ps1 | joined | .claude/lib/worktree-resolution/EpicScopeResolution.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-pr-author-skill.Issue824.Tests.ps1 | joined | .claude/lib/worktree-resolution/EpicScopeResolution.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-pr-author-skill.ItemArtifactRoot.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-pr-author-skill.OrchestratorStatePreflight.Tests.ps1 | joined | .claude/lib/worktree-resolution/EpicScopeResolution.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-pr-author-skill.Payload.Tests.ps1 | joined | .claude/lib/worktree-resolution/EpicScopeResolution.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-pr-author-skill.Release.Tests.ps1 | package-relative | extensions/drm-copilot/package.json | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-pr-author-skill.TargetResolution.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-pr-author-skill.Tests.ps1 | joined | .claude/lib/worktree-resolution/EpicScopeResolution.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-pr-author-skill.TriggerScoping.Tests.ps1 | joined | .claude/lib/worktree-resolution/EpicScopeResolution.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-pr-author-skill.WorktreeResolution.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-prd-feature-before-planner.CallTarget.Tests.ps1 | joined | .claude/lib/worktree-resolution/WorktreeResolution.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-prd-feature-before-planner.CheckpointFolder.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-prd-feature-before-planner.FolderResolution.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-prd-feature-before-planner.IdentityResolution.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-prd-feature-before-planner.TargetResolution.Tests.ps1 | joined | .claude/lib/worktree-resolution/WorktreeResolution.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-prd-feature-before-planner.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-python-batch-budget-routing.Tests.ps1 | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-python-batch-budget.Tests.ps1 | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/enforce-test-execution-policy.Tests.ps1 | joined | config/test-execution-policy.json | rewritten by the tool |
| tests/scripts/claude-hooks/enforce-worktree-removal-gate-planner.Tests.ps1 | joined | .claude/hooks/enforce-worktree-removal-gate-planner.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/EpicMergeGateReview.Cases.Helpers.ps1 | package-relative | extensions/drm-copilot/package.json | support module |
| tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | support module |
| tests/scripts/claude-hooks/EpicStateIsolation.Compliance.Helpers.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | support module |
| tests/scripts/claude-hooks/EpicStateIsolation.Discovery.Helpers.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | support module |
| tests/scripts/claude-hooks/EpicStateIsolation.HookReference.Helpers.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | support module |
| tests/scripts/claude-hooks/feature-folder-resolution.Tests.ps1 | joined | .claude/lib/development-docs/DevelopmentDocsRoot.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/hook-cleanup-context.Parity.Tests.ps1 | joined | .claude/hooks/hook-cleanup-context.ps1 | rewritten by the tool |
| tests/scripts/claude-hooks/hook-cleanup-context.Tests.ps1 | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/hook-command-consumers.Issue824.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/hook-command-invocation.Issue824.Tests.ps1 | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/hook-command-invocation.Issue824Regression.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/hook-dependency-failure.Claude.Tests.ps1 | joined | .claude/lib/hook-payload/HookPayload.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/hook-dependency-failure.SpecialCases.Tests.ps1 | joined | .claude/lib/hook-payload/HookPayload.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/hook-dependency-guard.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/hooks/docs-role-contract.ps1 | rewritten by the tool |
| tests/scripts/claude-hooks/hook-docs-estate-context.Parity.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/hooks/docs-role-contract.ps1 | rewritten by the tool |
| tests/scripts/claude-hooks/hook-docs-only-diff.InitWorkflowParity.Tests.ps1 | joined | .claude/lib/docs/DocsProfileCommands.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/hook-docs-only-diff.Tests.ps1 | package-relative | extensions/drm-copilot/README.md | rewritten by the tool |
| tests/scripts/claude-hooks/hook-epic-bound-child.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/hook-epic-fan-in.Tests.ps1 | joined | .claude/lib/development-docs/DevelopmentDocsRoot.psm1 | rewritten by the tool |
| tests/scripts/claude-hooks/hook-epic-regeneration.Tests.ps1 | joined | .claude/lib/development-docs/DevelopmentDocsRoot.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/hook-import-failure-exemptions.FailClosed.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/hook-parallel-records-context.Tests.ps1 | joined | .claude/hooks/hook-parallel-records-context.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/hook-release-allowance-context.Parity.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/hooks/docs-role-contract.ps1 | rewritten by the tool |
| tests/scripts/claude-hooks/hook-release-allowance-context.Tests.ps1 | joined | .claude/hooks/hook-release-allowance-context.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/hook-release-pull-request-context.Tests.ps1 | joined | .claude/hooks/hook-release-allowance-context.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/interrupted-child-scenario.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/owner-directive-pass-down-target.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/parallel-records-workflow.EndToEnd.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/PreToolUsePayload.Contract.Tests.ps1 | joined | .claude/lib/hook-payload/HookPayload.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/release-merge.Parity.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/claude-hooks/release-pull-request.Parity.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/claude-hooks/session-root-reads-850.Constraints.Tests.ps1 | joined | .claude/hooks/enforce-pr-author-skill.artifact-root.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/subagentstop-envelope.Tests.ps1 | joined | .claude/hooks/subagentstop-envelope.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/subagentstop-target-worktree.Tests.ps1 | joined | .claude/hooks/subagentstop-target-worktree.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/subagentstop-uncaught-error.Tests.ps1 | joined | .claude/hooks/validate-docs-role-output.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/test-execution-command-form.Tests.ps1 | joined | config/test-execution-policy.json | rewritten by the tool |
| tests/scripts/claude-hooks/test-execution-policy.Registration.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/hooks/docs-role-contract.ps1 | rewritten by the tool |
| tests/scripts/claude-hooks/test-execution-policy.RepoConfig.Tests.ps1 | joined | config/test-execution-policy.json | rewritten by the tool |
| tests/scripts/claude-hooks/test-execution-policy.Tests.ps1 | ancestor | .claude/skills/test-execution-policy/SKILL.md | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/validate-agent-memory-committed.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/claude-hooks/validate-bash.CdChainGuidance.Tests.ps1 | joined | extensions/drm-copilot | rewritten by the tool |
| tests/scripts/claude-hooks/validate-bash.Tests.ps1 | joined | extensions/drm-copilot | rewritten by the tool |
| tests/scripts/claude-hooks/validate-discovery-artifact-gate.Tests.ps1 | importer | tests/scripts/claude-lib/discovery-validation/DiscoveryGate.TestSupport.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/validate-docs-role-output.TargetWorktree.Tests.ps1 | joined | .claude/hooks/validate-docs-role-output.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/validate-docs-role-output.Tests.ps1 | joined | .claude/hooks/validate-docs-role-output.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/validate-executor-output.Envelope.Tests.ps1 | joined | .claude/hooks/subagentstop-envelope.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/validate-executor-output.LightRemediation.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/validate-executor-output.Preflight.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/validate-executor-output.Reentry.Tests.ps1 | joined | .claude/hooks/subagentstop-envelope.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/validate-executor-output.TargetWorktree.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/validate-executor-output.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/validate-feature-review-coverage-freshness.Tests.ps1 | joined | .claude/hooks/validate-feature-review-coverage-freshness.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/validate-feature-review-coverage.Coverage.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/validate-feature-review-coverage.Issue824.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/validate-feature-review-coverage.RunScope.Tests.ps1 | ancestor | .claude/skills/test-execution-policy/SKILL.md | rewritten by the tool |
| tests/scripts/claude-hooks/validate-feature-review-coverage.TargetWorktree.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/validate-feature-review-coverage.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/hooks/docs-role-contract.ps1 | rewritten by the tool |
| tests/scripts/claude-hooks/validate-feature-review-coverage.ThresholdsGuard.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/claude-hooks/validate-human-exception-runbook-output.TargetWorktree.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/validate-human-exception-runbook-output.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/validate-orchestrator-output-rejection.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/validate-orchestrator-output-resolution.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/validate-orchestrator-output-target.Tests.ps1 | joined | .claude/hooks/validate-orchestrator-output-target.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/validate-orchestrator-output.artifact-type-dispatch.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/validate-orchestrator-output.Envelope.Tests.ps1 | joined | .claude/hooks/subagentstop-envelope.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/validate-orchestrator-output.FeatureFolder.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/validate-orchestrator-output.human-interaction.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/validate-orchestrator-output.model-routing.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/validate-orchestrator-output.MutationRejection.Tests.ps1 | joined | .claude/rules/parallel-orchestration.md | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/validate-orchestrator-output.OwnerDirectivePassDown.Tests.ps1 | joined | .claude/lib/worktree-resolution/HookTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/validate-orchestrator-output.OwnerDirectives.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/validate-orchestrator-output.Reentry.Tests.ps1 | joined | .claude/hooks/subagentstop-envelope.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/validate-orchestrator-output.TargetWorktree.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/validate-orchestrator-output.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/validate-orchestrator-output.WaveBarrier.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/validate-orchestrator-output.WorktreeResolution.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/validate-planner-output.Coverage.Tests.ps1 | joined | .claude/hooks/subagentstop-envelope.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/validate-planner-output.PreMortem.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/validate-planner-output.Reentry.Tests.ps1 | joined | .claude/hooks/subagentstop-envelope.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/validate-planner-output.TargetWorktree.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/validate-planner-output.Tests.ps1 | joined | AGENTS.md | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/validate-prd-feature-output.Coverage.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/validate-prd-feature-output.TargetWorktree.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/validate-prd-feature-output.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/validate-required-artifact-output.Envelope.Tests.ps1 | joined | .claude/hooks/subagentstop-envelope.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/validate-required-artifact-output.Reentry.Tests.ps1 | joined | .claude/hooks/subagentstop-envelope.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/validate-required-artifact-output.TargetWorktree.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/validate-required-artifact-output.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/validate-task-researcher-output.Coverage.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/validate-task-researcher-output.PreMortem.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/validate-task-researcher-output.TargetWorktree.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-hooks/validate-task-researcher-output.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/agent-memory/AgentMemoryCommit.Tests.ps1 | joined | config/push-down-privacy-patterns.json | unchanged: reads rewritten data |
| tests/scripts/claude-lib/blast-radius/BlastRadius.Conflict.Tests.ps1 | joined | quality-tiers.yml | unchanged: reads rewritten data |
| tests/scripts/claude-lib/blast-radius/BlastRadius.HistoricalRuns.Tests.ps1 | importer | tests/fixtures/blast_radius/historical-runs/backlog-2026-09-26.json | unchanged: reads rewritten data |
| tests/scripts/claude-lib/blast-radius/BlastRadius.KeyPartition.Tests.ps1 | joined | config/blast-radius.json | rewritten by the tool |
| tests/scripts/claude-lib/blast-radius/BlastRadius.Manifest.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/claude-lib/blast-radius/BlastRadius.Parity.Tests.ps1 | joined | config/blast-radius.json | rewritten by the tool |
| tests/scripts/claude-lib/blast-radius/BlastRadius.Regression452.Tests.ps1 | joined | config/blast-radius.json | rewritten by the tool |
| tests/scripts/claude-lib/blast-radius/BlastRadius.Tests.ps1 | joined | config/blast-radius.json | unchanged: reads rewritten data |
| tests/scripts/claude-lib/blast-radius/BlastRadius.TruthTable.Tests.ps1 | joined | config/blast-radius.json | rewritten by the tool |
| tests/scripts/claude-lib/blast-radius/BlastRadiusCombination.Tests.ps1 | importer | tests/fixtures/blast_radius/combination/combination-contract-only.json | unchanged: reads rewritten data |
| tests/scripts/claude-lib/blast-radius/BlastRadiusConfig.Tests.ps1 | joined | config/blast-radius.json | unchanged: reads rewritten data |
| tests/scripts/claude-lib/blast-radius/BlastRadiusExtraction.Path.Tests.ps1 | joined | extensions/drm-copilot | rewritten by the tool |
| tests/scripts/claude-lib/blast-radius/BlastRadiusGenericContract.Tests.ps1 | joined | quality-tiers.yml | rewritten by the tool |
| tests/scripts/claude-lib/blast-radius/BlastRadiusGlob.Tests.ps1 | joined | config/blast-radius.json | unchanged: reads rewritten data |
| tests/scripts/claude-lib/blast-radius/BlastRadiusNormalization.Tests.ps1 | joined | quality-tiers.yml | unchanged: reads rewritten data |
| tests/scripts/claude-lib/blast-radius/BlastRadiusScheduling.Tests.ps1 | importer | tests/fixtures/blast_radius/scheduling/scheduling-1164-separable-fallthrough.json | unchanged: reads rewritten data |
| tests/scripts/claude-lib/blast-radius/BlastRadiusTokenShape.Tests.ps1 | joined | extensions/drm-copilot | rewritten by the tool |
| tests/scripts/claude-lib/blast-radius/BlastRadiusWriteIntent.Tests.ps1 | joined | config/blast-radius.json | unchanged: reads rewritten data |
| tests/scripts/claude-lib/child-recovery/ChildWorktreeRecovery.Tests.ps1 | joined | .claude/lib/child-recovery/ChildWorktreeRecovery.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/child-recovery/Invoke-ChildWorktreeRecovery.Tests.ps1 | joined | .claude/lib/child-recovery/Invoke-ChildWorktreeRecovery.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/ci-gate/CiGate.Manifest.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/claude-lib/ci-gate/MergeConfirmationParser.Manifest.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/claude-lib/cleanup-manifest/CleanupWorktreeManifest.Tests.ps1 | joined | .claude/lib/cleanup-manifest/CleanupWorktreeManifest.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/codex-routing/CodexRouting.Manifest.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/claude-lib/development-docs/DevelopmentDocsRoot.Tests.ps1 | joined | .claude/lib/development-docs/DevelopmentDocsRoot.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/discovery-validation/DiscoveryAuthority.Tests.ps1 | joined | .claude/lib/discovery-validation/DiscoveryAuthority.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/discovery-validation/DiscoveryAuthorization.Tests.ps1 | ancestor | .claude/lib/discovery-validation/DiscoveryAuthority.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/discovery-validation/DiscoveryCapability.Tests.ps1 | ancestor | .claude/lib/discovery-validation/DiscoveryAuthority.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/discovery-validation/DiscoveryGate.TestSupport.ps1 | ancestor | .claude/lib/discovery-validation/DiscoveryAuthority.psm1 | support module |
| tests/scripts/claude-lib/discovery-validation/DiscoveryManifest.Tests.ps1 | ancestor | .claude/lib/discovery-validation/DiscoveryAuthority.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/discovery-validation/DiscoveryObservation.Tests.ps1 | ancestor | .claude/lib/discovery-validation/DiscoveryAuthority.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/discovery-validation/DiscoveryPayload.Tests.ps1 | ancestor | .claude/lib/discovery-validation/DiscoveryAuthority.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/discovery-validation/DiscoveryPlanning.Tests.ps1 | ancestor | .claude/lib/discovery-validation/DiscoveryAuthority.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/discovery-validation/DiscoveryRootGrant.Tests.ps1 | ancestor | .claude/lib/discovery-validation/DiscoveryAuthority.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/discovery-validation/DiscoverySentinelConsumption.Contract.Tests.ps1 | ancestor | .claude/lib/discovery-validation/DiscoveryAuthority.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/discovery-validation/DiscoveryStart.Tests.ps1 | ancestor | .claude/lib/discovery-validation/DiscoveryAuthority.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/discovery-validation/DiscoveryStartRecord.Seams.Tests.ps1 | joined | .claude/lib/discovery-validation/DiscoveryEncoding.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/discovery-validation/DiscoveryStop.Tests.ps1 | ancestor | .claude/lib/discovery-validation/DiscoveryAuthority.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/discovery-validation/DiscoveryToolRouting.Tests.ps1 | ancestor | .claude/lib/discovery-validation/DiscoveryAuthority.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/discovery-validation/DiscoveryValidation.Manifest.Tests.ps1 | ancestor | .claude/lib/discovery-validation/DiscoveryAuthority.psm1 | rewritten by the tool |
| tests/scripts/claude-lib/discovery-validation/DiscoveryValidation.Tests.ps1 | ancestor | .claude/lib/discovery-validation/DiscoveryAuthority.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/discovery-validation/DiscoveryValidation.VersionFloor.Tests.ps1 | ancestor | .claude/lib/discovery-validation/DiscoveryAuthority.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/Docs.Manifest.Tests.ps1 | ancestor | .claude/lib/docs/DocsAnalyzerArchitecture.psm1 | rewritten by the tool |
| tests/scripts/claude-lib/docs/Docs.ScannerTestSupport.psm1 | joined | .claude/lib/docs/DocsJson.psm1 | support module |
| tests/scripts/claude-lib/docs/Docs.TestSupport.psm1 | ancestor | .claude/lib/docs/DocsAnalyzerArchitecture.psm1 | support module |
| tests/scripts/claude-lib/docs/DocsAnalyzerArchitecture.Tests.ps1 | joined | .claude/lib/docs/DocsAnalyzerArchitecture.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsAnalyzerConfigFiles.Tests.ps1 | joined | .claude/lib/docs/DocsAnalyzerConfigFiles.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsAnalyzerDotnetApi.Tests.ps1 | joined | .claude/lib/docs/DocsAnalyzerDotnetApi.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsAnalyzerDotnetConfig.Tests.ps1 | joined | .claude/lib/docs/DocsAnalyzerDotnetConfig.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsAnalyzerDotnetHttp.Tests.ps1 | joined | .claude/lib/docs/DocsAnalyzerDotnetHttp.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsAnalyzerExtensionImport.Tests.ps1 | joined | .claude/lib/docs/DocsAnalyzerExtensionImport.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsAnalyzerPythonApi.Tests.ps1 | joined | .claude/lib/docs/DocsAnalyzerPythonApi.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsAnalyzerPythonCli.Tests.ps1 | joined | .claude/lib/docs/DocsAnalyzerPythonCli.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsAnalyzerPythonHttp.Tests.ps1 | joined | .claude/lib/docs/DocsAnalyzerPythonHttp.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsAnalyzerPythonNative.Parity.Tests.ps1 | importer | tests/scripts/claude-lib/docs/fixtures/python-surface-corpus.json | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsAnalyzerPythonNative.Tests.ps1 | joined | .claude/lib/docs/DocsAnalyzerPythonNative.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsAnalyzerRegistry.Tests.ps1 | joined | .claude/lib/docs/DocsAnalyzerRegistry.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsAnalyzerRegistry.TypeScriptDotnet.Tests.ps1 | joined | .claude/lib/docs/DocsAnalyzerRegistry.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsAnalyzerTypeScriptCli.Tests.ps1 | joined | .claude/lib/docs/DocsAnalyzerTypeScriptCli.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsAnalyzerTypeScriptExports.Tests.ps1 | joined | .claude/lib/docs/DocsAnalyzerTypeScriptExports.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsAnalyzerTypeScriptHttp.Tests.ps1 | joined | .claude/lib/docs/DocsAnalyzerTypeScriptHttp.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsAuthorPageTemplates.Acceptance.Tests.ps1 | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsCompleteGate.Tests.ps1 | joined | .claude/lib/docs/DocsCompleteGate.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsCompleteIntegration.Tests.ps1 | importer | tests/scripts/claude-lib/docs/DocsLedger.TestSupport.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsCoverageReport.Families.Tests.ps1 | joined | .claude/lib/docs/DocsCoverageReport.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsCoverageReport.Properties.Tests.ps1 | joined | .claude/lib/docs/DocsCoverageReport.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsCoverageReport.Tests.ps1 | joined | .claude/lib/docs/DocsCoverageReport.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsCSharpMember.Tests.ps1 | joined | .claude/lib/docs/DocsCSharpMember.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsCSharpSyntax.Tests.ps1 | joined | .claude/lib/docs/DocsCSharpSyntax.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsCSharpTokens.Tests.ps1 | joined | .claude/lib/docs/DocsCSharpTokens.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsEvidencePins.Properties.Tests.ps1 | joined | .claude/lib/docs/DocsEvidencePins.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsEvidencePins.Tests.ps1 | joined | .claude/lib/docs/DocsEvidencePins.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsExtensionShape.Tests.ps1 | joined | .claude/lib/docs/DocsExtensionShape.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsFamilyCheck.Tests.ps1 | joined | .claude/lib/docs/DocsFamilyCheck.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsFinding.Tests.ps1 | joined | .claude/lib/docs/DocsFinding.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsHashLineEnding.Tests.ps1 | importer | tests/scripts/claude-lib/docs/DocsLedger.TestSupport.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsInitTemplate.DocsWorkflow.Tests.ps1 | ancestor | .claude/lib/docs/DocsAnalyzerArchitecture.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsInventory.PythonNative.Tests.ps1 | ancestor | .claude/lib/docs/DocsAnalyzerArchitecture.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsInventory.Tests.ps1 | joined | .claude/lib/docs/DocsInventory.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsInventoryProperties.Tests.ps1 | joined | pyproject.toml | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsInventorySnapshot.Tests.ps1 | joined | .claude/lib/docs/DocsInventorySnapshot.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsJson.Tests.ps1 | joined | .claude/lib/docs/DocsJson.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsJsonSchemaKeys.Tests.ps1 | joined | .claude/lib/docs/DocsJsonSchemaKeys.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsLedger.Properties.Tests.ps1 | joined | .claude/lib/docs/DocsLedger.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsLedger.Tests.ps1 | joined | .claude/lib/docs/DocsLedger.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsLedger.TestSupport.psm1 | joined | .claude/lib/docs/DocsJson.psm1 | support module |
| tests/scripts/claude-lib/docs/DocsLedger.TestSupport.Tests.ps1 | importer | tests/scripts/claude-lib/docs/DocsLedger.TestSupport.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsLedgerBatch.Properties.Tests.ps1 | joined | .claude/lib/docs/DocsLedgerBatch.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsLedgerBatch.Tests.ps1 | joined | .claude/lib/docs/DocsLedgerBatch.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsLedgerBatch.TestSupport.psm1 | ancestor | .claude/lib/docs/DocsAnalyzerArchitecture.psm1 | support module |
| tests/scripts/claude-lib/docs/DocsLedgerBindRefs.Tests.ps1 | joined | .claude/lib/docs/DocsLedgerBindRefs.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsLedgerCommands.Properties.Tests.ps1 | joined | .claude/lib/docs/DocsLedgerCommands.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsLedgerCommands.Tests.ps1 | joined | .claude/lib/docs/DocsLedgerCommands.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsLedgerCommands.UpdateLedger.Tests.ps1 | joined | .claude/lib/docs/DocsLedgerCommands.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsLedgerMutation.Properties.Tests.ps1 | joined | .claude/lib/docs/DocsLedgerMutation.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsLedgerMutation.Tests.ps1 | joined | .claude/lib/docs/DocsLedgerMutation.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsLedgerRules.Properties.Tests.ps1 | joined | .claude/lib/docs/DocsLedgerRules.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsLedgerRules.Tests.ps1 | joined | .claude/lib/docs/DocsLedgerRules.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsNeutrality.Tests.ps1 | ancestor | .claude/lib/docs/DocsAnalyzerArchitecture.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsPageCheck.LinkMap.Tests.ps1 | joined | .claude/lib/docs/DocsPageCheck.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsPageCheck.MalformedLink.Tests.ps1 | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsPageCheck.Tests.ps1 | joined | .claude/lib/docs/DocsPageCheck.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsPageDiataxis.Tests.ps1 | joined | .claude/lib/docs/DocsPageDiataxis.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsPageFrontMatter.Tests.ps1 | joined | .claude/lib/docs/DocsPageFrontMatter.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsPageImportIsolation.Tests.ps1 | ancestor | .claude/lib/docs/DocsAnalyzerArchitecture.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsPageLinks.Tests.ps1 | joined | .claude/lib/docs/DocsPageLinks.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsPageMarkdown.Tests.ps1 | joined | .claude/lib/docs/DocsPageMarkdown.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsPageMetadata.ReviewDate.Tests.ps1 | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsPageMetadata.Tests.ps1 | joined | .claude/lib/docs/DocsPageMetadata.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsPageMetadataSchema.Tests.ps1 | joined | .claude/lib/docs/DocsSchema.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsPageOrphans.Tests.ps1 | joined | .claude/lib/docs/DocsPageOrphans.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsPagePlaceholder.Tests.ps1 | joined | .claude/lib/docs/DocsPagePlaceholder.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsPageTemplates.Tests.ps1 | ancestor | .claude/lib/docs/DocsAnalyzerArchitecture.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsParity.Properties.Tests.ps1 | joined | .claude/lib/docs/DocsParity.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsParity.Tests.ps1 | joined | .claude/lib/docs/DocsParity.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsProfile.ReviewCadence.Tests.ps1 | importer | tests/scripts/claude-lib/docs/Docs.TestSupport.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsProfile.Tests.ps1 | joined | .claude/lib/docs/DocsProfile.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsProfileCommands.Tests.ps1 | joined | .claude/lib/docs/DocsProfileCommands.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsProfileFamilies.Schema.Tests.ps1 | importer | tests/scripts/claude-lib/docs/Docs.TestSupport.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsProfileFamilies.Tests.ps1 | joined | .claude/lib/docs/DocsProfileFamilies.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsProfileSourceRoot.Tests.ps1 | joined | .claude/lib/docs/DocsProfileSourceRoot.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsPythonBindings.Tests.ps1 | joined | .claude/lib/docs/DocsPythonBindings.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsPythonCliArgparse.Tests.ps1 | joined | .claude/lib/docs/DocsPythonCliArgparse.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsPythonCliClick.Tests.ps1 | joined | .claude/lib/docs/DocsPythonCliClick.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsPythonCliTyper.Tests.ps1 | joined | .claude/lib/docs/DocsPythonCliTyper.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsPythonHttpSites.Tests.ps1 | joined | .claude/lib/docs/DocsPythonHttpSites.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsPythonNativeProtocol.Tests.ps1 | joined | .claude/lib/docs/DocsPythonNativeProtocol.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsPythonSyntax.Tests.ps1 | joined | .claude/lib/docs/DocsPythonSyntax.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsPythonTokens.Tests.ps1 | joined | .claude/lib/docs/DocsPythonTokens.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsReceipt.Properties.Tests.ps1 | joined | .claude/lib/docs/DocsReceipt.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsReceipt.Tests.ps1 | joined | .claude/lib/docs/DocsReceipt.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsReceiptRevision.Properties.Tests.ps1 | joined | .claude/lib/docs/DocsReceiptRevision.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsReceiptRevision.Tests.ps1 | joined | .claude/lib/docs/DocsReceiptRevision.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsReference.TestSupport.psm1 | joined | .claude/lib/docs/DocsJson.psm1 | support module |
| tests/scripts/claude-lib/docs/DocsReferenceBoundary.Tests.ps1 | ancestor | .claude/lib/docs/DocsAnalyzerArchitecture.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsReferenceFrontMatter.Properties.Tests.ps1 | ancestor | .claude/lib/docs/DocsAnalyzerArchitecture.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsReferenceFrontMatter.Tests.ps1 | ancestor | .claude/lib/docs/DocsAnalyzerArchitecture.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsReferenceIntegration.Tests.ps1 | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsReferenceMarkers.Properties.Tests.ps1 | ancestor | .claude/lib/docs/DocsAnalyzerArchitecture.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsReferenceMarkers.Tests.ps1 | ancestor | .claude/lib/docs/DocsAnalyzerArchitecture.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsReferencePlan.Properties.Tests.ps1 | ancestor | .claude/lib/docs/DocsAnalyzerArchitecture.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsReferencePlan.Tests.ps1 | ancestor | .claude/lib/docs/DocsAnalyzerArchitecture.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsReferenceRender.Tests.ps1 | ancestor | .claude/lib/docs/DocsAnalyzerArchitecture.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsReferenceSplit.Properties.Tests.ps1 | joined | .claude/lib/docs/DocsReferenceSplit.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsReferenceSplit.Tests.ps1 | joined | .claude/lib/docs/DocsReferenceSplit.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsReferenceWriter.Errors.Tests.ps1 | ancestor | .claude/lib/docs/DocsAnalyzerArchitecture.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsReferenceWriter.PathPrefix.Tests.ps1 | ancestor | .claude/lib/docs/DocsAnalyzerArchitecture.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsReferenceWriter.Properties.Tests.ps1 | ancestor | .claude/lib/docs/DocsAnalyzerArchitecture.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsReferenceWriter.Split.Tests.ps1 | ancestor | .claude/lib/docs/DocsAnalyzerArchitecture.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsReferenceWriter.Tests.ps1 | ancestor | .claude/lib/docs/DocsAnalyzerArchitecture.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsReviewCadence.Tests.ps1 | joined | .claude/lib/docs/DocsReviewCadence.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsScannerCommon.Tests.ps1 | joined | .claude/lib/docs/DocsScannerCommon.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsScannerContract.Tests.ps1 | split | .claude/lib/docs/DocsAnalyzerDotnetApi.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsSchema.Tests.ps1 | joined | .claude/lib/docs/DocsSchema.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsSchemaContract.Tests.ps1 | ancestor | .claude/lib/docs/DocsAnalyzerArchitecture.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsSchemaWalk.Tests.ps1 | joined | .claude/lib/docs/DocsSchemaWalk.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsSourceText.Tests.ps1 | joined | .claude/lib/docs/DocsSourceText.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsStaleness.Properties.Tests.ps1 | joined | .claude/lib/docs/DocsStaleness.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsStaleness.Tests.ps1 | joined | .claude/lib/docs/DocsStaleness.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsSurface.Tests.ps1 | joined | .claude/lib/docs/DocsSurface.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsSurfaceDelta.Tests.ps1 | joined | .claude/lib/docs/DocsSurfaceDelta.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsSurfaceDeltaCommands.Tests.ps1 | joined | .claude/lib/docs/DocsSurfaceDeltaCommands.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsTomlKeys.Tests.ps1 | joined | .claude/lib/docs/DocsTomlKeys.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsTypeScriptCliSupport.Tests.ps1 | joined | .claude/lib/docs/DocsTypeScriptCliSupport.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsTypeScriptHttpDeclaration.Tests.ps1 | joined | .claude/lib/docs/DocsTypeScriptHttpDeclaration.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsTypeScriptHttpSupport.Tests.ps1 | joined | .claude/lib/docs/DocsTypeScriptHttpSupport.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsTypeScriptSyntax.Tests.ps1 | joined | .claude/lib/docs/DocsTypeScriptSyntax.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsTypeScriptTokens.Tests.ps1 | joined | .claude/lib/docs/DocsTypeScriptTokens.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsValidateCommands.Families.Tests.ps1 | joined | .claude/lib/docs/DocsValidateCommands.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsValidateCommands.ReviewCadence.Tests.ps1 | joined | .claude/lib/docs/DocsValidateCommands.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsValidateCommands.Tests.ps1 | joined | .claude/lib/docs/DocsValidateCommands.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsValidation.Families.Tests.ps1 | joined | .claude/lib/docs/DocsValidation.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsValidation.Properties.Tests.ps1 | joined | .claude/lib/docs/DocsValidation.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsValidation.ReviewCadence.Tests.ps1 | joined | .claude/lib/docs/DocsValidation.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsValidation.Tests.ps1 | joined | .claude/lib/docs/DocsValidation.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsWriteBoundary.Tests.ps1 | ancestor | .claude/lib/docs/DocsAnalyzerArchitecture.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocsYamlKeys.Tests.ps1 | joined | .claude/lib/docs/DocsYamlKeys.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/DocumentationEstateEpicTemplate.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/claude-lib/docs/DocumentationEstateOnboarding.Tests.ps1 | ancestor | .dev/engineering/documentation-estate/architecture.md | rewritten by the tool |
| tests/scripts/claude-lib/docs/EndToEndDocumentationEstate.Tests.ps1 | joined | .claude/lib/docs/Invoke-DocsCommand.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/fixtures/config-surface-corpus.json | joined | pyproject.toml | support module |
| tests/scripts/claude-lib/docs/fixtures/DocsAnalyzerFixture.psm1 | joined | .claude/lib/docs/DocsSurface.psm1 | support module |
| tests/scripts/claude-lib/docs/fixtures/python-native-corpus.json | joined | pyproject.toml | support module |
| tests/scripts/claude-lib/docs/fixtures/python-surface-corpus.json | joined | pyproject.toml | support module |
| tests/scripts/claude-lib/docs/Invoke-DocsCommand.InventoryParity.Tests.ps1 | importer | tests/scripts/claude-lib/docs/Docs.TestSupport.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/Invoke-DocsCommand.RevisionContext.Tests.ps1 | joined | .claude/lib/docs/Invoke-DocsCommand.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/Invoke-DocsCommand.Stdin.Tests.ps1 | importer | tests/scripts/claude-lib/docs/Docs.TestSupport.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/Invoke-DocsCommand.Tests.ps1 | joined | .claude/lib/docs/Invoke-DocsCommand.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/python/conftest.py | ancestor | .claude/lib/docs/DocsAnalyzerArchitecture.psm1 | support module |
| tests/scripts/claude-lib/docs/python/test_docs_python_native_cli.py | joined | pyproject.toml | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/python/test_docs_python_native_corpus.py | importer | tests/scripts/claude-lib/docs/fixtures/python-surface-corpus.json | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/python/test_docs_python_native_facts.py | joined | pyproject.toml | unchanged: reads rewritten data |
| tests/scripts/claude-lib/docs/python/test_docs_python_native_protocol.py | joined | pyproject.toml | unchanged: reads rewritten data |
| tests/scripts/claude-lib/epic-wave/EpicCrossDependency.Adapters.Tests.ps1 | joined | .claude/lib/epic-wave/EpicCrossDependency.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/epic-wave/EpicCrossDependency.Tests.ps1 | joined | .claude/lib/epic-wave/EpicCrossDependency.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/epic-wave/EpicWave.Parity.Tests.ps1 | joined | .claude/lib/epic-wave/EpicWave.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/epic-wave/EpicWave.Tests.ps1 | joined | .claude/lib/epic-wave/EpicWave.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/epic-wave/Invoke-EpicCrossReadiness.Tests.ps1 | joined | .claude/lib/epic-wave/EpicCrossDependency.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/file-size-policy/FileSizePolicy.Cases.ps1 | joined | jest.config.cjs | support module |
| tests/scripts/claude-lib/file-size-policy/FileSizePolicy.HookDecision.Tests.ps1 | importer | tests/scripts/claude-lib/file-size-policy/FileSizePolicy.Cases.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/file-size-policy/FileSizePolicy.Manifest.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/claude-lib/file-size-policy/FileSizePolicy.Tests.ps1 | importer | tests/scripts/claude-lib/file-size-policy/FileSizePolicy.Cases.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/hook-payload/HookPayload.Tests.ps1 | joined | .claude/lib/hook-payload/HookPayload.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/model-routing/ModelRouting.Manifest.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/claude-lib/orchestrator-state/OrchestratorState.Manifest.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/claude-lib/orchestrator-state/OrchestratorStateIssueAdoption.Parity.Tests.ps1 | joined | extensions/drm-copilot | rewritten by the tool |
| tests/scripts/claude-lib/orchestrator-state/OrchestratorStatePromotionType.Parity.Tests.ps1 | joined | extensions/drm-copilot | rewritten by the tool |
| tests/scripts/claude-lib/orchestrator-state/OrchestratorStateRemediationLoop.Parity.Tests.ps1 | joined | extensions/drm-copilot | rewritten by the tool |
| tests/scripts/claude-lib/parallel-admission/Invoke-ParallelAdmission.Integration.Tests.ps1 | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| tests/scripts/claude-lib/parallel-admission/Invoke-ParallelAdmission.Tests.ps1 | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| tests/scripts/claude-lib/parallel-admission/ParallelAdmission.Manifest.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/claude-lib/parallel-admission/ParallelAdmission.Tests.ps1 | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| tests/scripts/claude-lib/parallel-drift/Invoke-ParallelDriftDetection.Tests.ps1 | joined | config/blast-radius.json | unchanged: reads rewritten data |
| tests/scripts/claude-lib/parallel-drift/ParallelDrift.Manifest.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/claude-lib/project-file-merge/ProjectFileMerge.Manifest.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/claude-lib/project-file-merge/Resolve-MergeableConflict.Tests.ps1 | joined | config/blast-radius.json | unchanged: reads rewritten data |
| tests/scripts/claude-lib/review-verdict/ReviewVerdict.Manifest.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/claude-lib/review-verdict/ReviewVerdictEligibility.PullRequest.Tests.ps1 | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| tests/scripts/claude-lib/worktree-resolution/AgentTargetWorktree.Tests.ps1 | joined | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/worktree-resolution/EpicScopeReadiness.Tests.ps1 | joined | .claude/lib/worktree-resolution/EpicScopeReadiness.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/worktree-resolution/EpicScopeResolution.RunTarget.Tests.ps1 | joined | .claude/lib/worktree-resolution/EpicScopeResolution.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/worktree-resolution/EpicScopeResolution.Tests.ps1 | joined | .claude/lib/worktree-resolution/EpicScopeResolution.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/worktree-resolution/HookTargetWorktree.Tests.ps1 | joined | .claude/lib/worktree-resolution/HookTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/worktree-resolution/WorktreeItemResolution.PrNumber.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/worktree-resolution/WorktreeItemResolution.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/worktree-resolution/WorktreeResolution.Manifest.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | rewritten by the tool |
| tests/scripts/claude-lib/worktree-resolution/WorktreeResolution.Tests.ps1 | joined | .claude/lib/worktree-resolution/WorktreeResolution.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/worktree-resolution/WorktreeRunRecordPath.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/worktree-resolution/WorktreeRunResolution.Record.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/worktree-resolution/WorktreeRunResolution.RelativeRecord.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/worktree-resolution/WorktreeRunResolution.Signal.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/worktree-resolution/WorktreeRunResolution.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-lib/worktree-resolution/WorktreeTargetResolution.Tests.ps1 | joined | .claude/lib/worktree-resolution/WorktreeResolution.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-runtime/agent-memory-skill-contract.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/claude-runtime/child-ci-opt-out-skill-contract.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/claude-runtime/child-worktree-resume-recovery-skill-contract.Tests.ps1 | joined | config/push-down-privacy-patterns.json | rewritten by the tool |
| tests/scripts/claude-runtime/claude-architecture-doc.Tests.ps1 | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| tests/scripts/claude-runtime/claude-settings.Tests.ps1 | split | .claude/hooks/subagentstop-envelope.ps1 | rewritten by the tool |
| tests/scripts/claude-runtime/concurrent-review-skill-contract.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md | rewritten by the tool |
| tests/scripts/claude-runtime/copilot-layer-retirement.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/claude-runtime/cross-epic-skill-contract.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/claude-runtime/data/runtime-tier-ledger.json | joined | .dev/engineering/process-reductions/0016-runtime-tiered-test-cadence.md | support module |
| tests/scripts/claude-runtime/data/runtime-tier-wording.json | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md | support module |
| tests/scripts/claude-runtime/docs-authoring-roles.Allowlist.Tests.ps1 | importer | tests/scripts/claude-runtime/DocsAuthoringRoles.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-runtime/docs-authoring-roles.FamilyTemplates.Tests.ps1 | ancestor | .claude/lib/docs/DocsAnalyzerArchitecture.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-runtime/docs-authoring-roles.Mirrors.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/hooks/docs-role-contract.ps1 | rewritten by the tool |
| tests/scripts/claude-runtime/docs-authoring-roles.Registration.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/claude-runtime/docs-authoring-roles.Skills.Tests.ps1 | ancestor | extensions/drm-copilot/src/additive-index-command-registration.ts | rewritten by the tool |
| tests/scripts/claude-runtime/docs-authoring-roles.Templates.Tests.ps1 | ancestor | .claude/lib/docs/DocsAnalyzerArchitecture.psm1 | unchanged: reads rewritten data |
| tests/scripts/claude-runtime/docs-authoring-roles.WorkflowText.Tests.ps1 | joined | pyproject.toml | unchanged: reads rewritten data |
| tests/scripts/claude-runtime/DocsAuthoringRoles.Helpers.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | support module |
| tests/scripts/claude-runtime/documentation-workflow.CommitStage.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md | rewritten by the tool |
| tests/scripts/claude-runtime/documentation-workflow.EpicRouting.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md | rewritten by the tool |
| tests/scripts/claude-runtime/early-start-skill-contract.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/claude-runtime/enforcement-hooks-checkpoint-path-explicit.Tests.ps1 | joined | .claude/hooks/hook-parallel-records-context.ps1 | unchanged: reads rewritten data |
| tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1 | joined | .claude/lib/docs/DocsAnalyzerPythonNative.psm1 | rewritten by the tool |
| tests/scripts/claude-runtime/EnforcementHooksNoPythonInvocation.Allowlist.Helpers.ps1 | joined | .claude/lib/docs/DocsAnalyzerPythonNative.psm1 | support module |
| tests/scripts/claude-runtime/EnforcementHooksNoPythonInvocation.ScanRoots.Helpers.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | support module |
| tests/scripts/claude-runtime/fable-policy-authority-wording.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/claude-runtime/fast-mode-skill-contract.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/claude-runtime/hook-import-failure-exemptions.Guard.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/hooks/docs-role-contract.ps1 | rewritten by the tool |
| tests/scripts/claude-runtime/hook-imported-modules-no-stdout.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/claude-runtime/HookDependencyGraph.Helpers.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | support module |
| tests/scripts/claude-runtime/legacy-discovery-agent-roles.Tests.ps1 | split | extensions/drm-harness | rewritten by the tool |
| tests/scripts/claude-runtime/less-evidence-contract.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/claude-runtime/light-remediation-skill-contract.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/claude-runtime/NestingDepthContract.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/claude-runtime/owner-directive-pass-down.Registration.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/claude-runtime/owner-directives-skill-contract.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md | rewritten by the tool |
| tests/scripts/claude-runtime/parallel-gate-wording.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md | rewritten by the tool |
| tests/scripts/claude-runtime/parallel-orchestrate-run-closing.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/claude-runtime/parallel-scheduling-rule-wording.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/claude-runtime/planner-worktree-removal-contract.Tests.ps1 | joined | .claude/rules/parallel-orchestration.md | unchanged: reads rewritten data |
| tests/scripts/claude-runtime/planning-contract-wording.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/claude-runtime/policy-toolchain-naming.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/claude-runtime/pr-author-docs-estate-delegation-contract.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md | rewritten by the tool |
| tests/scripts/claude-runtime/push-down-privacy-wording.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/claude-runtime/regeneration-path-skill-contract.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/claude-runtime/review-verdict-skill-contract.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md | rewritten by the tool |
| tests/scripts/claude-runtime/runtime-tier-ledger.Tests.ps1 | ancestor | .dev/engineering/process-reductions/patches/0001-parallel-only-test-gates.patch | unchanged: reads rewritten data |
| tests/scripts/claude-runtime/runtime-tier-wording.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/claude-runtime/test-cadence-wording.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/claude-skills/epic-progress-report/EpicProgressReport.SkillContract.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/claude-skills/test-execution-policy/Invoke-PesterSuite.Tests.ps1 | ancestor | .claude/skills/test-execution-policy/SKILL.md | unchanged: reads rewritten data |
| tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 | ancestor | .claude/skills/test-execution-policy/SKILL.md | unchanged: reads rewritten data |
| tests/scripts/claude-skills/test-execution-policy/Invoke-TestSuite.RunScope.Tests.ps1 | ancestor | .claude/skills/test-execution-policy/SKILL.md | unchanged: reads rewritten data |
| tests/scripts/claude-skills/test-execution-policy/Invoke-TestSuite.Tests.ps1 | ancestor | .claude/skills/test-execution-policy/SKILL.md | rewritten by the tool |
| tests/scripts/claude-skills/test-execution-policy/TestCadenceCoverage.Tests.ps1 | ancestor | .claude/skills/test-execution-policy/SKILL.md | unchanged: reads rewritten data |
| tests/scripts/claude-skills/test-execution-policy/TestCadenceDiagnostic.Tests.ps1 | ancestor | .claude/skills/test-execution-policy/SKILL.md | unchanged: reads rewritten data |
| tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 | ancestor | .claude/skills/test-execution-policy/SKILL.md | rewritten by the tool |
| tests/scripts/codex-hooks/agent-target-worktree.Tests.ps1 | joined | .codex/hooks/agent-target-worktree.ps1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/codex-batch-budget.RouteImportFailure.Tests.ps1 | ancestor | extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/hooks/agent-target-worktree.ps1 | rewritten by the tool |
| tests/scripts/codex-hooks/codex-bundle-hook-probe.Tests.ps1 | ancestor | extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md | rewritten by the tool |
| tests/scripts/codex-hooks/codex-epic-child-launch-attestation.Coverage.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/codex-epic-runtime-contracts.Tests.ps1 | ancestor | extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md | rewritten by the tool |
| tests/scripts/codex-hooks/codex-powershell-batch-budget-routing.Tests.ps1 | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/codex-preimplementation-gate-absolute-paths.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/codex-pretooluse-integration.Tests.ps1 | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/codex-pretooluse-transport.Tests.ps1 | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/codex-python-batch-budget-routing.Tests.ps1 | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/codex-validate-pr-author-output.Tests.ps1 | ancestor | extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/hooks/agent-target-worktree.ps1 | rewritten by the tool |
| tests/scripts/codex-hooks/codex-worktree-binding-hook.Tests.ps1 | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/cross-tree-helper-identity.Tests.ps1 | joined | .claude/hooks/subagentstop-envelope.ps1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/development-docs-import-order.Tests.ps1 | ancestor | .claude/lib/development-docs/DevelopmentDocsRoot.psm1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/discovery-capability.Tests.ps1 | ancestor | .claude/lib/discovery-validation/DiscoveryAuthority.psm1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/discovery-entrypoints.Tests.ps1 | importer | tests/scripts/claude-lib/discovery-validation/DiscoveryGate.TestSupport.ps1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/discovery-output.Tests.ps1 | importer | tests/scripts/claude-lib/discovery-validation/DiscoveryGate.TestSupport.ps1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/discovery-planning-gate.Tests.ps1 | importer | tests/scripts/claude-lib/discovery-validation/DiscoveryGate.TestSupport.ps1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/discovery-pre-tool.Tests.ps1 | joined | .claude/lib/discovery-validation/DiscoveryAuthority.psm1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/discovery-start.Tests.ps1 | importer | tests/scripts/claude-lib/discovery-validation/DiscoveryGate.TestSupport.ps1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/enforce-completion-helpers.OrdinalKeys.Tests.ps1 | joined | .claude/lib/development-docs/DevelopmentDocsRoot.psm1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/enforce-completion-helpers.Tests.ps1 | joined | .claude/lib/development-docs/DevelopmentDocsRoot.psm1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/enforce-epic-merge-gate-authorization.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/enforce-epic-merge-gate-child-ci-opt-out.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/enforce-epic-merge-gate-child-ci.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/enforce-epic-merge-gate-command.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/enforce-epic-merge-gate-decision-surface.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/enforce-epic-merge-gate-direct.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/enforce-epic-merge-gate-docs-only.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/enforce-epic-merge-gate-merge-queue.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/enforce-epic-merge-gate-regeneration.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/enforce-epic-merge-gate-release.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/enforce-epic-merge-gate-review.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/enforce-epic-merge-gate-trigger-scoping.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/enforce-epic-wave-barrier.Coverage.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/enforce-epic-wave-barrier.EarlyStart.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/enforce-epic-worktree-removal-gate-decision-surface.Tests.ps1 | joined | .claude/lib/cleanup-manifest/CleanupWorktreeManifest.psm1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/enforce-epic-worktree-removal-gate-issue824.Tests.ps1 | joined | .claude/lib/cleanup-manifest/CleanupWorktreeManifest.psm1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/enforce-epic-worktree-removal-gate-planner-worktree.Tests.ps1 | joined | .codex/hooks/enforce-epic-worktree-removal-gate-planner.ps1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/enforce-epic-worktree-removal-gate-trigger-scoping.Tests.ps1 | joined | .claude/lib/cleanup-manifest/CleanupWorktreeManifest.psm1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/enforce-file-size-limit.Tests.ps1 | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-bookkeeping-leg.Tests.ps1 | importer | tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Classification.Cases.ps1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-classification.Tests.ps1 | importer | tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Classification.Cases.ps1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-classify.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-cleanup-target-unresolved.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-cleanup.Tests.ps1 | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-command-exemption.Selectors.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-command-exemption.Tests.ps1 | ancestor | extensions/drm-copilot/src/lib/additive-index/additive-index-scm-context-key.ts | rewritten by the tool |
| tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-dev-root.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-docs.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-epic-fan-in.Tests.ps1 | joined | .codex/hooks/enforce-orchestration-preimplementation-gate-epic-scope.ps1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-epic-resolution.Tests.ps1 | joined | .codex/hooks/enforce-orchestration-preimplementation-gate-epic-resolution.ps1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-epic-scope-targets.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-epic-scope.Decision.Tests.ps1 | joined | .codex/hooks/enforce-orchestration-preimplementation-gate-epic-scope.ps1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-epic-scope.Tests.ps1 | ancestor | extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/hooks/agent-target-worktree.ps1 | rewritten by the tool |
| tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-merged-follow-up.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-mode-resolution.TargetFolder.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-mode-resolution.Tests.ps1 | joined | .dev/parallel/critical-bug-fixes/parallel.md | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-mode-routing.Tests.ps1 | joined | .dev/parallel/critical-bug-fixes/parallel.md | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-operand-bypass.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-operands.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-release-allowance.Tests.ps1 | package-relative | extensions/drm-copilot/package.json | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-target-worktree.Tests.ps1 | joined | .codex/hooks/enforce-orchestration-preimplementation-gate-epic-scope.ps1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-trigger-scoping.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/enforce-promotion-mcp-only-decision-surface.Tests.ps1 | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/enforce-test-execution-policy.Tests.ps1 | joined | config/test-execution-policy.json | rewritten by the tool |
| tests/scripts/codex-hooks/epic-child-launch-hardening.Tests.ps1 | ancestor | extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md | rewritten by the tool |
| tests/scripts/codex-hooks/epic-child-launch-runtime.Tests.ps1 | joined | AGENTS.md | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/epic-wave-launch-binding.Tests.ps1 | ancestor | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/feature-folder-resolution.Tests.ps1 | joined | .claude/lib/development-docs/DevelopmentDocsRoot.psm1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/feature-review-coverage-floor-parity.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/feature-review-coverage-narrowing-parity.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/feature-review-coverage-target.Tests.ps1 | joined | .codex/hooks/feature-review-coverage-target.ps1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/feature-review-coverage-thresholds.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/hooks/docs-role-contract.ps1 | rewritten by the tool |
| tests/scripts/codex-hooks/file-size-policy.Tests.ps1 | importer | tests/scripts/claude-lib/file-size-policy/FileSizePolicy.Cases.ps1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/hook-dependency-failure.Codex.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/hook-dependency-guard.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/hook-import-failure-exemptions.FailClosed.Tests.ps1 | importer | tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/hook-target-worktree.Tests.ps1 | joined | .codex/hooks/hook-target-worktree.ps1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/legacy-codex-hook-contracts.Tests.ps1 | ancestor | extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/hooks/agent-target-worktree.ps1 | rewritten by the tool |
| tests/scripts/codex-hooks/validate-bash-decision-surface.Tests.ps1 | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/validate-feature-review-coverage-freshness.Tests.ps1 | joined | .codex/hooks/validate-feature-review-coverage-freshness.ps1 | unchanged: reads rewritten data |
| tests/scripts/codex-hooks/validate-feature-review-coverage.Coverage.Tests.ps1 | joined | .codex/hooks/hook-target-worktree.ps1 | unchanged: reads rewritten data |
| tests/scripts/codex-scripts/codex-routing-cli-common.Tests.ps1 | ancestor | extensions/drm-copilot/resources/lib/development-docs/DevelopmentDocsRoot.psm1 | rewritten by the tool |
| tests/scripts/copilot-hooks/discovery-capability.Tests.ps1 | importer | tests/scripts/claude-lib/discovery-validation/DiscoveryGate.TestSupport.ps1 | unchanged: reads rewritten data |
| tests/scripts/copilot-hooks/discovery-entrypoints.Tests.ps1 | importer | tests/scripts/claude-lib/discovery-validation/DiscoveryGate.TestSupport.ps1 | unchanged: reads rewritten data |
| tests/scripts/copilot-hooks/discovery-output.Tests.ps1 | importer | tests/scripts/claude-lib/discovery-validation/DiscoveryGate.TestSupport.ps1 | unchanged: reads rewritten data |
| tests/scripts/copilot-hooks/discovery-planning.Tests.ps1 | importer | tests/scripts/claude-lib/discovery-validation/DiscoveryGate.TestSupport.ps1 | unchanged: reads rewritten data |
| tests/scripts/copilot-hooks/discovery-pre-tool.Tests.ps1 | ancestor | .claude/lib/discovery-validation/DiscoveryAuthority.psm1 | unchanged: reads rewritten data |
| tests/scripts/copilot-hooks/discovery-start.Tests.ps1 | importer | tests/scripts/claude-lib/discovery-validation/DiscoveryGate.TestSupport.ps1 | unchanged: reads rewritten data |
| tests/scripts/dev_tools/atomic_executor/test_cli_part3.py | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| tests/scripts/dev_tools/atomic_executor/test_qc_runner_expectations.py | ancestor | .claude/skills/test-execution-policy/SKILL.md | unchanged: reads rewritten data |
| tests/scripts/dev_tools/atomic_executor/test_qc_runner.py | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| tests/scripts/dev_tools/atomic_executor/test_unicode_integration.py | joined | pyproject.toml | unchanged: reads rewritten data |
| tests/scripts/dev_tools/blast_radius_parity_test_support.py | joined | config/blast-radius.json | support module |
| tests/scripts/dev_tools/claude_payload_scope_test_support.py | joined | .gitignore | support module |
| tests/scripts/dev_tools/codex_native_converter/test_classifier.py | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| tests/scripts/dev_tools/codex_native_converter/test_cli_apply.py | joined | AGENTS.md | unchanged: reads rewritten data |
| tests/scripts/dev_tools/codex_native_converter/test_cli_entrypoints.py | joined | AGENTS.md | unchanged: reads rewritten data |
| tests/scripts/dev_tools/codex_native_converter/test_cli_review.py | joined | AGENTS.md | unchanged: reads rewritten data |
| tests/scripts/dev_tools/codex_native_converter/test_end_to_end.py | joined | AGENTS.md | unchanged: reads rewritten data |
| tests/scripts/dev_tools/codex_native_converter/test_inventory.py | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| tests/scripts/dev_tools/codex_native_converter/test_mapping.py | joined | AGENTS.md | unchanged: reads rewritten data |
| tests/scripts/dev_tools/codex_native_converter/test_reporting_topology_end_to_end.py | joined | AGENTS.md | unchanged: reads rewritten data |
| tests/scripts/dev_tools/codex_native_converter/test_reporting.py | joined | AGENTS.md | unchanged: reads rewritten data |
| tests/scripts/dev_tools/codex_native_converter/test_rewrites.py | joined | AGENTS.md | unchanged: reads rewritten data |
| tests/scripts/dev_tools/codex_native_converter/test_validation.py | joined | AGENTS.md | unchanged: reads rewritten data |
| tests/scripts/dev_tools/discovery/test_init_cli.py | joined | pyproject.toml | unchanged: reads rewritten data |
| tests/scripts/dev_tools/merge_queue_documentation_expectations.py | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | support module |
| tests/scripts/dev_tools/npm_token_guard_test_support.py | joined | .github/workflows/publish-mcp-npm.yml | support module |
| tests/scripts/dev_tools/parallel_drift_test_support.py | joined | config/blast-radius.json | support module |
| tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py | ancestor | .claude/lib/epic-wave/EpicCrossDependency.psm1 | support module |
| tests/scripts/dev_tools/pr_context/test_issue_reference_pattern.py | ancestor | extensions/drm-copilot/src/lib/additive-index/additive-index-scm-context-key.ts | rewritten by the tool |
| tests/scripts/dev_tools/pr_context/test_verification_evidence.py | joined | extensions/drm-copilot | rewritten by the tool |
| tests/scripts/dev_tools/push_down_customizations_test_support.py | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | support module |
| tests/scripts/dev_tools/push_down_handoff_test_support.py | split | extensions/drm-harness | support module |
| tests/scripts/dev_tools/test_bash_command_shape_surfaces.py | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/dev_tools/test_blast_radius_combination_threshold.py | split | config/blast-radius.json | rewritten by the tool |
| tests/scripts/dev_tools/test_blast_radius_combination.py | importer | tests/fixtures/blast_radius/combination/combination-contract-only.json | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_blast_radius_config_parity.py | joined | config/blast-radius.json | rewritten by the tool |
| tests/scripts/dev_tools/test_blast_radius_config_tolerance_keys.py | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/dev_tools/test_blast_radius_config.py | joined | config/blast-radius.json | rewritten by the tool |
| tests/scripts/dev_tools/test_blast_radius_contract_weight.py | split | config/blast-radius.json | rewritten by the tool |
| tests/scripts/dev_tools/test_blast_radius_extraction_rules.py | joined | extensions/drm-copilot | rewritten by the tool |
| tests/scripts/dev_tools/test_blast_radius_extraction.py | joined | quality-tiers.yml | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_blast_radius_generic_contracts.py | joined | quality-tiers.yml | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_blast_radius_historical_runs.py | importer | tests/fixtures/blast_radius/historical-runs/backlog-2026-09-26.json | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_blast_radius_invariants.py | joined | quality-tiers.yml | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_blast_radius_mandate_reads.py | joined | quality-tiers.yml | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_blast_radius_mergeable_paths.py | joined | quality-tiers.yml | rewritten by the tool |
| tests/scripts/dev_tools/test_blast_radius_normalization.py | joined | quality-tiers.yml | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_blast_radius_regression_452.py | split | config/blast-radius.json | rewritten by the tool |
| tests/scripts/dev_tools/test_blast_radius_scheduling.py | importer | tests/fixtures/blast_radius/scheduling/scheduling-1164-separable-fallthrough.json | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_blast_radius_token_shapes.py | joined | jest.config.cjs | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_blast_radius_validation.py | joined | config/blast-radius.json | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_blast_radius_verification_integrity.py | joined | config/blast-radius.json | rewritten by the tool |
| tests/scripts/dev_tools/test_blast_radius_write_intent.py | joined | config/blast-radius.json | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_build_discovery_runtime.py | joined | pyproject.toml | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_check_quality_tiers.py | package-relative | extensions/drm-copilot/package.json | rewritten by the tool |
| tests/scripts/dev_tools/test_ci_gate_all_checks_contracts.py | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/dev_tools/test_ci_gate_epic_child_contracts.py | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/dev_tools/test_claude_payload_scope_support.py | ancestor | .claude/lib/docs/DocsAnalyzerArchitecture.psm1 | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_claude_planning_integrity_contracts.py | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/dev_tools/test_claude_rules_frontmatter.py | ancestor | extensions/drm-copilot/src/lib/validate/parallel-orchestrator-state-cohort-barrier.ts | rewritten by the tool |
| tests/scripts/dev_tools/test_codex_agent_role_schema.py | split | extensions/drm-harness | rewritten by the tool |
| tests/scripts/dev_tools/test_codex_agent_wrapper_contracts.py | split | extensions/drm-harness | rewritten by the tool |
| tests/scripts/dev_tools/test_codex_core_manifest_closure.py | split | extensions/drm-harness | rewritten by the tool |
| tests/scripts/dev_tools/test_codex_full_migration_inventory.py | split | extensions/drm-harness | rewritten by the tool |
| tests/scripts/dev_tools/test_codex_handoff_contract_parity.py | split | extensions/drm-harness | rewritten by the tool |
| tests/scripts/dev_tools/test_codex_model_policy_config_parity.py | split | extensions/drm-harness | rewritten by the tool |
| tests/scripts/dev_tools/test_codex_model_routing_skill.py | split | extensions/drm-harness | rewritten by the tool |
| tests/scripts/dev_tools/test_codex_orchestration_contracts.py | split | extensions/drm-harness | rewritten by the tool |
| tests/scripts/dev_tools/test_codex_topology_policy_config_parity.py | split | extensions/drm-harness | rewritten by the tool |
| tests/scripts/dev_tools/test_collect_commit_context.py | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_completion_gate_documentation_contracts.py | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/dev_tools/test_compute_blast_radius.py | joined | config/blast-radius.json | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_csharp_orchestration_contracts.py | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/dev_tools/test_dependabot_config_contract.py | joined | .github/dependabot.yml | rewritten by the tool |
| tests/scripts/dev_tools/test_discovery_documentation_contracts.py | ancestor | .dev/engineering/legacy-discovery-and-parity/architecture.md | rewritten by the tool |
| tests/scripts/dev_tools/test_discovery_publication_contracts.py | ancestor | .claude/lib/discovery-validation/DiscoveryAuthority.psm1 | rewritten by the tool |
| tests/scripts/dev_tools/test_epic_bounded_child_return_contract.py | joined | .claude/rules/parallel-orchestration.md | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_epic_cross_dependency_parity_corpus.py | joined | extensions/drm-copilot | rewritten by the tool |
| tests/scripts/dev_tools/test_epic_orchestrate_main_sync_contract.py | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/dev_tools/test_epic_orchestrator_state_launch_binding_edges.py | importer | tests/scripts/dev_tools/typescript_twin_test_support.py | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_epic_planner_git_integrity_feature_indices.py | importer | tests/scripts/dev_tools/typescript_twin_test_support.py | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_epic_planner_readiness_edges.py | importer | tests/scripts/dev_tools/typescript_twin_test_support.py | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_epic_planner_readiness_relative_paths.py | importer | tests/scripts/dev_tools/typescript_twin_test_support.py | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_epic_run_kickoff_discovery_contract.py | split | extensions/drm-harness | rewritten by the tool |
| tests/scripts/dev_tools/test_epic_skill_script_citations_shipped.py | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/dev_tools/test_epic_wave_barrier_early_start.py | joined | extensions/drm-copilot | rewritten by the tool |
| tests/scripts/dev_tools/test_evidence_timestamp_contracts.py | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/dev_tools/test_execution_environment_brief_contracts.py | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/dev_tools/test_fix_all_branches.py | importer | tests/scripts/claude-lib/docs/python/conftest.py | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_host_environment_contracts.py | joined | .devcontainer/local/devcontainer.json | rewritten by the tool |
| tests/scripts/dev_tools/test_json_config.py | split | .vscode/tasks.json | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_legacy_discovery_skills_contracts.py | split | extensions/drm-harness | rewritten by the tool |
| tests/scripts/dev_tools/test_minor_audit_acceptance_criteria_contracts.py | ancestor | extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md | rewritten by the tool |
| tests/scripts/dev_tools/test_orchestration_guardrail_contracts.py | split | extensions/drm-harness | rewritten by the tool |
| tests/scripts/dev_tools/test_orchestration_routing_config_parity.py | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/dev_tools/test_orchestrator_direct_command_contracts.py | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/dev_tools/test_orchestrator_state_blocked_reason_parity.py | joined | extensions/drm-copilot | rewritten by the tool |
| tests/scripts/dev_tools/test_orchestrator_state_blocked_reason.py | split | .claude/rules/orchestrator-state.md | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_orchestrator_state_issue_adoption_parity.py | joined | extensions/drm-copilot | rewritten by the tool |
| tests/scripts/dev_tools/test_orchestrator_state_promotion_type_parity.py | joined | extensions/drm-copilot | rewritten by the tool |
| tests/scripts/dev_tools/test_orchestrator_state_remediation_docs.py | joined | .claude/rules/orchestrator-state.md | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_orchestrator_state_remediation_loop_parity.py | joined | extensions/drm-copilot | rewritten by the tool |
| tests/scripts/dev_tools/test_orchestrator_state_required_keys_docs.py | joined | .claude/rules/orchestrator-state.md | rewritten by the tool |
| tests/scripts/dev_tools/test_pack_manifest_dependency_scan.py | ancestor | .claude/lib/discovery-validation/DiscoveryAuthority.psm1 | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_parallel_cohort_barrier_parity.py | joined | extensions/drm-copilot | rewritten by the tool |
| tests/scripts/dev_tools/test_parallel_complexity_routing_contracts.py | joined | .claude/rules/parallel-orchestration.md | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_parallel_drift_detection_cli_halt.py | importer | tests/scripts/dev_tools/parallel_drift_test_support.py | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_parallel_drift_detection_cli.py | importer | tests/scripts/dev_tools/parallel_drift_test_support.py | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_parallel_drift_detection_conflicts.py | importer | tests/scripts/dev_tools/parallel_drift_test_support.py | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_parallel_drift_detection_quiesce.py | ancestor | extensions/drm-copilot/src/additive-index-command-registration.ts | rewritten by the tool |
| tests/scripts/dev_tools/test_parallel_drift_resolution.py | importer | tests/scripts/dev_tools/parallel_drift_test_support.py | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_parallel_drift_scheduling.py | importer | tests/scripts/dev_tools/parallel_drift_test_support.py | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_parallel_issue_adoption_skill_contracts.py | joined | .claude/rules/orchestrator-state.md | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_parallel_issue_combination_contracts.py | joined | .claude/rules/parallel-orchestration.md | rewritten by the tool |
| tests/scripts/dev_tools/test_parallel_lane_assertion.py | joined | pyproject.toml | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_parallel_mergeable_cohort.py | joined | config/blast-radius.json | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_parallel_mutation_protocol_properties.py | joined | pyproject.toml | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_parallel_mutation_rejection_signal_contracts.py | joined | .claude/rules/parallel-orchestration.md | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_parallel_orchestrator_surface_contracts.py | importer | tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_parallel_planner_no_scratch_worktree_contracts.py | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/dev_tools/test_parallel_planner_surface_contracts_landed.py | joined | config/blast-radius.json | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_parallel_state_scheduling_parity.py | joined | extensions/drm-copilot | rewritten by the tool |
| tests/scripts/dev_tools/test_plan_gate_commands.py | package-relative | extensions/drm-copilot/package.json | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_plan_gate_document_docs.py | split | .claude/rules/plan-acceptance-gates.md | rewritten by the tool |
| tests/scripts/dev_tools/test_plan_gate_document_parity.py | joined | extensions/drm-copilot | rewritten by the tool |
| tests/scripts/dev_tools/test_plan_gate_document.py | joined | extensions/drm-copilot | rewritten by the tool |
| tests/scripts/dev_tools/test_plan_gate_guideline_cutoff.py | joined | extensions/drm-copilot | rewritten by the tool |
| tests/scripts/dev_tools/test_plan_gate_observability.py | joined | pyproject.toml | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_plan_gate_parity.py | joined | extensions/drm-copilot | rewritten by the tool |
| tests/scripts/dev_tools/test_plan_gate_scratch_docs.py | ancestor | extensions/drm-copilot/src/lib/validate/parallel-orchestrator-state-cohort-barrier.ts | rewritten by the tool |
| tests/scripts/dev_tools/test_plan_gate_scratch_whitespace.py | joined | extensions/drm-copilot | rewritten by the tool |
| tests/scripts/dev_tools/test_plan_gate_scratch.py | joined | extensions/drm-copilot | rewritten by the tool |
| tests/scripts/dev_tools/test_poshqc_bundled_parity.py | package-relative | extensions/drm-copilot/README.md | rewritten by the tool |
| tests/scripts/dev_tools/test_pr_context_freshness.py | ancestor | extensions/drm-copilot/src/lib/additive-index/additive-index-scm-context-key.ts | rewritten by the tool |
| tests/scripts/dev_tools/test_push_down_claude_blast_radius_default_tolerance.py | split | config/blast-radius.json | rewritten by the tool |
| tests/scripts/dev_tools/test_push_down_claude_blast_radius_derive_core_guard.py | joined | extensions/drm-copilot | rewritten by the tool |
| tests/scripts/dev_tools/test_push_down_claude_blast_radius_derive_core.py | joined | extensions/drm-copilot | rewritten by the tool |
| tests/scripts/dev_tools/test_push_down_claude_blast_radius_derive_manifests.py | joined | extensions/drm-copilot | rewritten by the tool |
| tests/scripts/dev_tools/test_push_down_claude_blast_radius_derive.py | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_push_down_claude_blast_radius_overlay_demote.py | joined | extensions/drm-copilot/resources/claude-customizations/config/blast-radius.json | rewritten by the tool |
| tests/scripts/dev_tools/test_push_down_claude_blast_radius_overlay.py | joined | extensions/drm-copilot | rewritten by the tool |
| tests/scripts/dev_tools/test_push_down_claude_config_carriage.py | joined | extensions/drm-copilot | rewritten by the tool |
| tests/scripts/dev_tools/test_push_down_claude_customizations.py | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_push_down_claude_destination_writes.py | joined | scripts/dev_tools/push_down_claude_customizations.py | rewritten by the tool |
| tests/scripts/dev_tools/test_push_down_claude_exclusion_filter.py | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/dev_tools/test_push_down_claude_exclusion_parity.py | joined | extensions/drm-copilot | rewritten by the tool |
| tests/scripts/dev_tools/test_push_down_claude_gitignore_delivery.py | joined | .gitignore | rewritten by the tool |
| tests/scripts/dev_tools/test_push_down_claude_gitignore_merge.py | joined | .gitignore | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_push_down_claude_gitignore_parity.py | joined | .gitignore | rewritten by the tool |
| tests/scripts/dev_tools/test_push_down_claude_overlay_parity.py | ancestor | extensions/drm-copilot/src/lib/push-down/claude-customizations.ts | rewritten by the tool |
| tests/scripts/dev_tools/test_push_down_claude_pack_end_to_end.py | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/dev_tools/test_push_down_claude_pack_manifest_completeness.py | joined | extensions/drm-copilot | rewritten by the tool |
| tests/scripts/dev_tools/test_push_down_claude_pack_selection.py | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/dev_tools/test_push_down_claude_parity.py | joined | extensions/drm-copilot/src/lib/push-down/claude-customizations.ts | rewritten by the tool |
| tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/dev_tools/test_push_down_claude_routing_merge.py | importer | tests/scripts/dev_tools/push_down_customizations_test_support.py | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_push_down_codex_and_agents_customizations.py | joined | .agents/skills/orchestrator-state/SKILL.md | rewritten by the tool |
| tests/scripts/dev_tools/test_push_down_codex_and_agents_pack_manifest_completeness.py | joined | extensions/drm-copilot | rewritten by the tool |
| tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py | package-relative | extensions/drm-copilot/package.json | rewritten by the tool |
| tests/scripts/dev_tools/test_push_down_codex_and_agents_variant_packs.py | importer | tests/scripts/dev_tools/push_down_customizations_test_support.py | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_push_down_codex_and_agents_virtual_paths.py | joined | extensions/drm-copilot | rewritten by the tool |
| tests/scripts/dev_tools/test_push_down_codex_pack_selection.py | ancestor | extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md | rewritten by the tool |
| tests/scripts/dev_tools/test_push_down_copilot_customizations_helpers.py | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/dev_tools/test_push_down_issue_824_follow_ups.py | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/dev_tools/test_push_down_pack_manifest_dependency_closure.py | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/dev_tools/test_push_down_tier_rule_adoption_gate.py | joined | quality-tiers.yml | rewritten by the tool |
| tests/scripts/dev_tools/test_pyright_config_alignment.py | joined | pyproject.toml | rewritten by the tool |
| tests/scripts/dev_tools/test_quality_checks_workflow_contracts.py | joined | pyproject.toml | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_quality_tiers_contract_classification.py | joined | quality-tiers.yml | rewritten by the tool |
| tests/scripts/dev_tools/test_quality_tiers_contract.py | joined | quality-tiers.yml | rewritten by the tool |
| tests/scripts/dev_tools/test_render_helpers.py | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_render.py | importer | tests/fixtures/worktree-resolution/README.md | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_ruff_config_alignment.py | joined | pyproject.toml | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_scratch_location_contracts.py | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/dev_tools/test_single_pass_preflight_contracts.py | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/dev_tools/test_skill_bundle_contract_cli.py | joined | scripts/dev_tools/skill_bundle_contract_cli.py | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_skill_bundle_contract_evaluation.py | joined | scripts/dev_tools/skill_bundle_contract.py | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_skill_bundle_contract_repo.py | joined | extensions/drm-copilot/src/lib/push-down/claude-customizations.ts | rewritten by the tool |
| tests/scripts/dev_tools/test_skill_bundle_contract.py | joined | scripts/dev_tools/skill_bundle_contract.py | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_typescript_toolchain_instruction_contracts.py | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/dev_tools/test_typescript_twin_test_support.py | importer | tests/scripts/dev_tools/typescript_twin_test_support.py | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_validate_epic_orchestrator_state_wave_barrier.py | joined | extensions/drm-copilot | rewritten by the tool |
| tests/scripts/dev_tools/test_validate_epic_planner_state_feature_indices.py | importer | tests/scripts/dev_tools/typescript_twin_test_support.py | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_validate_epic_planner_state_feature_receipts.py | importer | tests/scripts/dev_tools/typescript_twin_test_support.py | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_validate_epic_planner_state_planner_worktrees.py | joined | extensions/drm-copilot | rewritten by the tool |
| tests/scripts/dev_tools/test_validate_epic_planner_state_shape_errors.py | importer | tests/scripts/dev_tools/typescript_twin_test_support.py | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_validate_json.py | split | .vscode/tasks.json | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_validate_orchestration_artifacts_parallel_dispatch.py | ancestor | .dev/epics/parallel-orchestration/epic-status.md | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_validate_parallel_orchestrator_state_drift.py | importer | tests/scripts/dev_tools/parallel_drift_test_support.py | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_validate_parallel_orchestrator_state_mergeable.py | joined | .claude/rules/parallel-orchestration.md | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_vscode_workspace_settings.py | split | .vscode/settings.json | unchanged: reads rewritten data |
| tests/scripts/dev_tools/test_workflow_npm_token_guard.py | joined | .github/workflows/publish-mcp-npm.yml | unchanged: reads rewritten data |
| tests/scripts/dev_tools/typescript_twin_test_support.py | joined | extensions/drm-copilot | support module |
| tests/scripts/dev-tools/bootstrap-host.Tests.ps1 | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| tests/scripts/dev-tools/Get-StageTimingReport.Tests.ps1 | joined | .claude/lib/development-docs/DevelopmentDocsRoot.psm1 | unchanged: reads rewritten data |
| tests/scripts/dev-tools/HostBootstrap.Invoke.Tests.ps1 | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| tests/scripts/dev-tools/HostBootstrapWorkspace.Tests.ps1 | joined | pyproject.toml | unchanged: reads rewritten data |
| tests/scripts/dev-tools/Invoke-FullRelease.Tests.ps1 | joined | scripts/dev-tools/Invoke-FullRelease.ps1 | rewritten by the tool |
| tests/scripts/dev-tools/Invoke-FullReleaseFlow.Tests.ps1 | joined | extensions/drm-copilot/package.json | rewritten by the tool |
| tests/scripts/dev-tools/Invoke-MarketplacePublish.Tests.ps1 | joined | scripts/dev-tools/Invoke-MarketplacePublish.ps1 | rewritten by the tool |
| tests/scripts/dev-tools/Invoke-ReleaseTagPush.Resume.Tests.ps1 | joined | scripts/dev-tools/Invoke-ReleaseTagPush.ps1 | unchanged: reads rewritten data |
| tests/scripts/dev-tools/Invoke-ReleaseTagPush.Tests.ps1 | joined | scripts/dev-tools/Invoke-ReleaseTagPush.ps1 | rewritten by the tool |
| tests/scripts/dev-tools/Invoke-ReleaseTagPushCallSiteBudgets.Tests.ps1 | joined | scripts/dev-tools/Invoke-ReleaseTagPush.ps1 | unchanged: reads rewritten data |
| tests/scripts/dev-tools/new-claude-worktree-session.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/dev-tools/new-potential-entry.CopyParity.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/dev-tools/new-potential-entry.TemplateRoot.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/dev-tools/new-potential-entry.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/dev-tools/post-codex-worktree-session.Tests.ps1 | ancestor | extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/hooks/agent-target-worktree.ps1 | rewritten by the tool |
| tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1 | joined | scripts/dev-tools/ProcessReductionChain.psm1 | unchanged: reads rewritten data |
| tests/scripts/dev-tools/ProcessReductionChain.Tests.ps1 | joined | scripts/dev-tools/ProcessReductionChain.psm1 | rewritten by the tool |
| tests/scripts/dev-tools/ProcessReductionLedger.Index.Tests.ps1 | ancestor | .dev/engineering/process-reductions/0001-parallel-only-test-gates.md | unchanged: reads rewritten data |
| tests/scripts/dev-tools/ProcessReductionLedger.Replay.Tests.ps1 | ancestor | .dev/engineering/process-reductions/0001-parallel-only-test-gates.md | unchanged: reads rewritten data |
| tests/scripts/dev-tools/ProcessReductionLedger.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md | rewritten by the tool |
| tests/scripts/dev-tools/publish-sideloaded-extension.Tests.ps1 | joined | scripts/dev-tools/SideloadedExtensionPublish.psm1 | rewritten by the tool |
| tests/scripts/dev-tools/SideloadedExtensionPublish.Invoke.Tests.ps1 | joined | scripts/dev-tools/SideloadedExtensionPublish.psm1 | rewritten by the tool |
| tests/scripts/dev-tools/SideloadedExtensionPublish.Tests.ps1 | joined | scripts/dev-tools/SideloadedExtensionPublish.psm1 | rewritten by the tool |
| tests/scripts/dev-tools/StageTimingDocumentation.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md | rewritten by the tool |
| tests/scripts/dev-tools/Test-DiscoveryHostCapability.Entry.Tests.ps1 | importer | tests/scripts/claude-lib/discovery-validation/DiscoveryGate.TestSupport.ps1 | unchanged: reads rewritten data |
| tests/scripts/harness-generation/HarnessAgentGeneration.Tests.ps1 | joined | scripts/harness-generation/HarnessGeneration.psm1 | rewritten by the tool |
| tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1 | joined | scripts/harness-generation/HarnessGeneration.psm1 | unchanged: reads rewritten data |
| tests/scripts/harness-generation/HarnessGeneration.Tests.ps1 | joined | scripts/harness-generation/HarnessGeneration.psm1 | rewritten by the tool |
| tests/scripts/harness-generation/HarnessInstructions.Tests.ps1 | joined | scripts/harness-generation/HarnessInstructions.psm1 | rewritten by the tool |
| tests/scripts/harness-generation/HarnessMcpConfig.Tests.ps1 | joined | scripts/harness-generation/HarnessGeneration.psm1 | rewritten by the tool |
| tests/scripts/harness-generation/HarnessRuleGeneration.Tests.ps1 | joined | scripts/harness-generation/HarnessGeneration.psm1 | rewritten by the tool |
| tests/scripts/harness-generation/HarnessSkillMirror.Tests.ps1 | joined | scripts/harness-generation/HarnessGeneration.psm1 | rewritten by the tool |
| tests/scripts/harness/HarnessHookParity.RepoGate.Tests.ps1 | joined | .claude/lib/development-docs/DevelopmentDocsRoot.psm1 | unchanged: reads rewritten data |
| tests/scripts/harness/HarnessInventory.Tests.ps1 | joined | scripts/harness/HarnessInventory.psm1 | rewritten by the tool |
| tests/scripts/harness/HarnessParityMatrix.RepoGate.Tests.ps1 | joined | scripts/harness/HarnessInventory.psm1 | unchanged: reads rewritten data |
| tests/scripts/harness/HarnessParityMatrix.Tests.ps1 | joined | scripts/harness/HarnessInventory.psm1 | unchanged: reads rewritten data |
| tests/scripts/powershell/PoshQC/PoshQC.McpTemplateLock.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/powershell/PoshQC/PoshQC.RunSettings.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/powershell/PoshQC/PoshQC.ScanFolders.Tests.ps1 | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | rewritten by the tool |
| tests/scripts/powershell/PoshQC/PoshQC.VendoredCoverage.RepoGate.Tests.ps1 | ancestor | scripts/harness-generation/sources/rules/orchestrator-state.json | rewritten by the tool |
| tests/scripts/powershell/Publish-DrmCopilotExtension.Tests.ps1 | joined | scripts/powershell/Publish-DrmCopilotExtension.ps1 | rewritten by the tool |
| tests/scripts/product-rename/Invoke-ProductRename.Apply.Tests.ps1 | ancestor | extensions/drm-copilot/src/additive-index-command-registration.ts | unchanged: reads rewritten data |
| tests/scripts/product-rename/Invoke-ProductRename.Tests.ps1 | joined | extensions/drm-copilot/package.json | unchanged: reads rewritten data |
| tests/scripts/product-rename/Invoke-ProductRenameGuard.Tests.ps1 | ancestor | extensions/drm-copilot/src/additive-index-command-registration.ts | unchanged: reads rewritten data |
| tests/scripts/product-rename/ProductRename.Mapping.Tests.ps1 | package-relative | extensions/drm-copilot/README.md | unchanged: reads rewritten data |
| tests/scripts/product-rename/ProductRename.RepoGate.Tests.ps1 | joined | .github/workflows/README.md | unchanged: reads rewritten data |
| tests/scripts/product-rename/ProductRename.Report.Tests.ps1 | joined | extensions/drm-copilot | unchanged: reads rewritten data |
| tests/scripts/product-rename/ProductRename.SpecTables.ps1 | package-relative | extensions/drm-copilot/README.md | support module |
| tests/scripts/product-rename/ProductRename.Surface.Tests.ps1 | joined | extensions/drm-copilot | unchanged: reads rewritten data |
| tests/scripts/workflows/HarnessSelfTestWorkflow.Tests.ps1 | joined | extensions/drm-copilot | rewritten by the tool |
| tests/scripts/workflows/NpmAuditGateWorkflow.Tests.ps1 | joined | .github/workflows/_npm-audit-gate.yml | rewritten by the tool |
| tests/scripts/workflows/PublishExtensionWorkflow.Tests.ps1 | joined | .github/workflows/publish-extension.yml | rewritten by the tool |
| tests/scripts/workflows/PublishMcpNpmWorkflow.Tests.ps1 | joined | .github/workflows/publish-mcp-npm.yml | unchanged: reads rewritten data |
| tests/scripts/workflows/VsCodeQualityTasks.Tests.ps1 | joined | .vscode/tasks.json | unchanged: reads rewritten data |
| tests/shell/parallel_bash_manifest_membership.bats | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/lib/child-recovery/ChildWorktreeRecovery.psm1 | support module |
| tests/shell/parallel_payload_only.bats | ancestor | extensions/drm-copilot/resources/claude-customizations/.claude/agent-memory/epic-orchestrator/feedback_commit_push_memory_before_pr.md | support module |
| tests/shell/test_devcontainer_verification.bats | joined | .devcontainer/local/devcontainer.json | support module |
| tests/shell/test_devcontainer_workspace.bats | joined | .devcontainer/lib/workspace.sh | support module |
| tests/shell/test_run_test_suite.bats | ancestor | .claude/skills/test-execution-policy/SKILL.md | support module |
| tests/test_pytest_collection.py | importer | tests/scripts/claude-lib/docs/python/conftest.py | unchanged: reads rewritten data |
| tests/unit/jest-config-resolution.test.ts | joined | jest.config.cjs | rewritten by the tool |
| tests/unit/vscode-test-removal.test.ts | package-relative | extensions/drm-copilot/package.json | unchanged: reads rewritten data |
