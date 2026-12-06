# Coverage Comparison ([P4-T2])

Timestamp: 2026-12-06T13-04
Command: git diff --name-status -M e866c466fe6eab1524b2ce60a8773a327213a9ba HEAD (the merge base of origin/epic/drm-harness-rename-integration and HEAD; HEAD 2d2e7c6531e571143bba475517bbce624a0af6ba); node SCRATCH/exec/issue-1256-compare.cjs over the per-file tables of the Phase 0 baseline artifacts (evidence/baseline/jest-extension.2026-12-06T08-48.md, jest-root.2026-12-06T08-48.md, pytest.2026-12-06T08-48.md, pester.2026-12-06T09-01.md) and of the greatest final-qc artifacts (final-qc-jest-extension, final-qc-jest-root, final-qc-pytest, final-qc-pester, all 2026-12-06T13-04); node SCRATCH/exec/issue-1256-dispose.cjs for the recorded dispositions
EXIT_CODE: 0
Output Summary:
- Pass 4 (head after the [P4-T3] README fix); the per-file results equal those of coverage-comparison.2026-12-06T12-32.md.
- Changed-file set: 2699 entries from the merge base (2027 renames, 604 modifications, 67 additions, 1 deletion; `extensions/drm-harness/package.json` pairs as a delete and an add at the default rename threshold, ED-9). A renamed file is compared with the baseline figures of its pre-rename path.
- Rows: 846 compared measured files (per gate) and 11 new measured files; every compared row shows no line or branch drop except the five rows with recorded dispositions below; every new production file is at or above 85% lines and 75% branches (all five `src/legacy-identity/` modules: 100% lines; branches 100%, `settings-migration.ts` 96%), and new-code line coverage is 100% (at or above 90%).
- Rows with a recorded disposition (no row reads FAIL):
  - `extensions/drm-harness/src/repo-automation-command-registration-admin.ts` (jest-extension and root): 98.17/90 to 91.11/81.66. The uncovered region is the push-down command handlers, which only the push-down tests drive; those tests are pending nodes 5 to 16 (excluded by file, or failing at the old-id handler lookup). PENDING-INTEGRATION (ED-21); integration CI on the epic pull request is the gate.
  - `extensions/drm-harness/src/lib/push-down/push-down-apply.ts` (jest-extension and root): branches 98.30 to 98.27, lines 100 to 100. The file is a pure rename with unchanged content, so the change comes only from the test set, and the only tests removed are pending nodes 5 to 16. PENDING-INTEGRATION (ED-21).
  - `extensions/drm-harness/test/extension-test-harness.ts` (root): a test support file, not production; N/A.
- Repo-wide: jest-extension lines 97.70% to 97.68%, branches 95.20% to 95.18%; root jest lines 98.52% to 98.48%, branches 94.82% to 94.85%; both line changes come from the pending-integration exclusions above. pytest lines 98.03% and branches 95.52%, identical to the baseline totals (36140 statements, 711 missed). Pester repo-wide line coverage 97.04%, identical to the baseline.
- Thresholds: every `coverageThreshold` entry of the extension passed in the final run, including `./src/extension.ts` (97.17% lines, 88.46% branches) and every entry of `jest.legacy-identity-coverage.json`.

Compared files: 846; new files: 11; FAIL rows: 5

| Gate | File (post-change) | Baseline path | Baseline line / branch % | Final line / branch % | Change | Result |
|---|---|---|---|---|---|---|
| ext | extensions/drm-harness/src/additive-index-command-registration.ts | extensions/drm-copilot/src/additive-index-command-registration.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/additive-index-scm-context.ts | extensions/drm-copilot/src/additive-index-scm-context.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/claude-worktree-session.ts | extensions/drm-copilot/src/claude-worktree-session.ts | 100 / 95 | 100 / 95 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/codex-worktree-session.ts | extensions/drm-copilot/src/codex-worktree-session.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/command-runtime.ts | extensions/drm-copilot/src/command-runtime.ts | 98.64 / 93.33 | 98.64 / 93.33 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/discovery-artifact-command-registration.ts | extensions/drm-copilot/src/discovery-artifact-command-registration.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/discovery-authority-paths.ts | extensions/drm-copilot/src/discovery-authority-paths.ts | 98.11 / 97.4 | 98.11 / 97.4 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/discovery-authority-provider.ts | extensions/drm-copilot/src/discovery-authority-provider.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/discovery-authority-record.ts | extensions/drm-copilot/src/discovery-authority-record.ts | 99.23 / 98.5 | 99.23 / 98.5 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/discovery-authority.ts | extensions/drm-copilot/src/discovery-authority.ts | 98.22 / 96.15 | 98.22 / 96.15 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/discovery-authorization-binding.ts | extensions/drm-copilot/src/discovery-authorization-binding.ts | 97.26 / 95.55 | 97.26 / 95.55 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/discovery-authorization-record.ts | extensions/drm-copilot/src/discovery-authorization-record.ts | 99.14 / 97.46 | 99.14 / 97.46 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/discovery-authorization.ts | extensions/drm-copilot/src/discovery-authorization.ts | 96.66 / 96.66 | 96.66 / 96.66 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/discovery-capabilities.ts | extensions/drm-copilot/src/discovery-capabilities.ts | 100 / 98.05 | 100 / 98.05 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/discovery-capability-record.ts | extensions/drm-copilot/src/discovery-capability-record.ts | 99.37 / 98.21 | 99.37 / 98.21 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/discovery-command-registration.ts | extensions/drm-copilot/src/discovery-command-registration.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/discovery-finalization.ts | extensions/drm-copilot/src/discovery-finalization.ts | 99.29 / 98.59 | 99.29 / 98.59 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/discovery-input-manifest.ts | extensions/drm-copilot/src/discovery-input-manifest.ts | 99.47 / 98.79 | 99.47 / 98.79 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/discovery-invocation-record.ts | extensions/drm-copilot/src/discovery-invocation-record.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/discovery-invocation.ts | extensions/drm-copilot/src/discovery-invocation.ts | 99.33 / 96 | 99.33 / 96 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/discovery-result.ts | extensions/drm-copilot/src/discovery-result.ts | 100 / 97.05 | 100 / 97.05 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/discovery-root-grant.ts | extensions/drm-copilot/src/discovery-root-grant.ts | 99.35 / 98.48 | 99.35 / 98.48 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/discovery-routing.ts | extensions/drm-copilot/src/discovery-routing.ts | 98.48 / 97.5 | 98.48 / 97.5 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/discovery-runtime.ts | extensions/drm-copilot/src/discovery-runtime.ts | 97.13 / 95.38 | 97.13 / 95.38 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/discovery-sentinel.ts | extensions/drm-copilot/src/discovery-sentinel.ts | 98.64 / 96.61 | 98.64 / 96.61 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/discovery-service-types.ts | extensions/drm-copilot/src/discovery-service-types.ts | 0 / 0 | 0 / 0 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/discovery-workspace-command-registration.ts | extensions/drm-copilot/src/discovery-workspace-command-registration.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/docs-command-envelope.ts | extensions/drm-copilot/src/docs-command-envelope.ts | 100 / 98.41 | 100 / 98.41 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/document-workflow-commands.ts | extensions/drm-copilot/src/document-workflow-commands.ts | 92.7 / 78.26 | 92.7 / 78.26 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/extension-command-helpers.ts | extensions/drm-copilot/src/extension-command-helpers.ts | 99.51 / 94.11 | 99.51 / 94.11 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/extension.ts | extensions/drm-copilot/src/extension.ts | 97.09 / 88.46 | 97.17 / 88.46 | line 0.08, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/legacy-identity/command-aliases.ts | (new) | - | 100 / 100 | new file, judged against 85 line / 75 branch | PASS |
| ext | extensions/drm-harness/src/legacy-identity/legacy-identity-activation.ts | (new) | - | 100 / 100 | new file, judged against 85 line / 75 branch | PASS |
| ext | extensions/drm-harness/src/legacy-identity/legacy-identity-map.ts | (new) | - | 100 / 100 | new file, judged against 85 line / 75 branch | PASS |
| ext | extensions/drm-harness/src/legacy-identity/settings-migration-plan.ts | (new) | - | 100 / 100 | new file, judged against 85 line / 75 branch | PASS |
| ext | extensions/drm-harness/src/legacy-identity/settings-migration.ts | (new) | - | 100 / 96 | new file, judged against 85 line / 75 branch | PASS |
| ext | extensions/drm-harness/src/lib/additive-index/additive-index-command-target.ts | extensions/drm-copilot/src/lib/additive-index/additive-index-command-target.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/additive-index/additive-index-config.ts | extensions/drm-copilot/src/lib/additive-index/additive-index-config.ts | 100 / 97.05 | 100 / 97.05 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/additive-index/additive-index-git.ts | extensions/drm-copilot/src/lib/additive-index/additive-index-git.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/additive-index/additive-index-lines.ts | extensions/drm-copilot/src/lib/additive-index/additive-index-lines.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/additive-index/additive-index-scm-context-key.ts | extensions/drm-copilot/src/lib/additive-index/additive-index-scm-context-key.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/additive-index/additive-index-union.ts | extensions/drm-copilot/src/lib/additive-index/additive-index-union.ts | 99.42 / 96.1 | 99.42 / 96.1 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/additive-index/resolve-additive-index-conflicts.ts | extensions/drm-copilot/src/lib/additive-index/resolve-additive-index-conflicts.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/codex-native-converter/classifier-claude.ts | extensions/drm-copilot/src/lib/codex-native-converter/classifier-claude.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/codex-native-converter/classifier.ts | extensions/drm-copilot/src/lib/codex-native-converter/classifier.ts | 98.87 / 95.34 | 98.87 / 95.34 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/codex-native-converter/cli.ts | extensions/drm-copilot/src/lib/codex-native-converter/cli.ts | 100 / 94.44 | 100 / 94.44 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/codex-native-converter/codex-native-converter-service-call.ts | extensions/drm-copilot/src/lib/codex-native-converter/codex-native-converter-service-call.ts | 100 / 94.44 | 100 / 94.44 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/codex-native-converter/engine-pipeline.ts | extensions/drm-copilot/src/lib/codex-native-converter/engine-pipeline.ts | 99.29 / 90.24 | 99.29 / 90.24 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/codex-native-converter/engine.ts | extensions/drm-copilot/src/lib/codex-native-converter/engine.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/codex-native-converter/index.ts | extensions/drm-copilot/src/lib/codex-native-converter/index.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/codex-native-converter/intermediate-state.ts | extensions/drm-copilot/src/lib/codex-native-converter/intermediate-state.ts | 100 / 93.75 | 100 / 93.75 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/codex-native-converter/inventory.ts | extensions/drm-copilot/src/lib/codex-native-converter/inventory.ts | 98.1 / 87.71 | 98.1 / 87.71 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/codex-native-converter/mapping.ts | extensions/drm-copilot/src/lib/codex-native-converter/mapping.ts | 99.23 / 95.12 | 99.23 / 95.12 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/codex-native-converter/models-intermediate.ts | extensions/drm-copilot/src/lib/codex-native-converter/models-intermediate.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/codex-native-converter/models.ts | extensions/drm-copilot/src/lib/codex-native-converter/models.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/codex-native-converter/parser.ts | extensions/drm-copilot/src/lib/codex-native-converter/parser.ts | 100 / 83.67 | 100 / 83.67 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/codex-native-converter/pipeline-render.ts | extensions/drm-copilot/src/lib/codex-native-converter/pipeline-render.ts | 100 / 96 | 100 / 96 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/codex-native-converter/pipeline-traces.ts | extensions/drm-copilot/src/lib/codex-native-converter/pipeline-traces.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/codex-native-converter/pipeline.ts | extensions/drm-copilot/src/lib/codex-native-converter/pipeline.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/codex-native-converter/reporting-render.ts | extensions/drm-copilot/src/lib/codex-native-converter/reporting-render.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/codex-native-converter/reporting-topology.ts | extensions/drm-copilot/src/lib/codex-native-converter/reporting-topology.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/codex-native-converter/reporting.ts | extensions/drm-copilot/src/lib/codex-native-converter/reporting.ts | 100 / 94 | 100 / 94 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/codex-native-converter/rewrites-rules.ts | extensions/drm-copilot/src/lib/codex-native-converter/rewrites-rules.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/codex-native-converter/rewrites.ts | extensions/drm-copilot/src/lib/codex-native-converter/rewrites.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/codex-native-converter/section-intent.ts | extensions/drm-copilot/src/lib/codex-native-converter/section-intent.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/codex-native-converter/validation.ts | extensions/drm-copilot/src/lib/codex-native-converter/validation.ts | 100 / 94.23 | 100 / 94.23 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/collect-commit-context.ts | extensions/drm-copilot/src/lib/collect-commit-context.ts | 100 / 96.96 | 100 / 96.96 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/development-docs-migration/folder-rename-plan.ts | extensions/drm-copilot/src/lib/development-docs-migration/folder-rename-plan.ts | 100 / 85.71 | 100 / 85.71 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/development-docs-migration/layout-map.ts | extensions/drm-copilot/src/lib/development-docs-migration/layout-map.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/development-docs-migration/migrate-development-docs-service-call.ts | extensions/drm-copilot/src/lib/development-docs-migration/migrate-development-docs-service-call.ts | 100 / 97.05 | 100 / 97.05 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/development-docs-migration/migration-apply.ts | extensions/drm-copilot/src/lib/development-docs-migration/migration-apply.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/development-docs-migration/migration-decisions.ts | extensions/drm-copilot/src/lib/development-docs-migration/migration-decisions.ts | 100 / 98.68 | 100 / 98.68 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/development-docs-migration/migration-git.ts | extensions/drm-copilot/src/lib/development-docs-migration/migration-git.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/development-docs-migration/migration-plan.ts | extensions/drm-copilot/src/lib/development-docs-migration/migration-plan.ts | 100 / 98.63 | 100 / 98.63 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/development-docs-migration/migration-report.ts | extensions/drm-copilot/src/lib/development-docs-migration/migration-report.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/development-docs-migration/reference-rewrite.ts | extensions/drm-copilot/src/lib/development-docs-migration/reference-rewrite.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/development-docs/feature-folder-name.ts | extensions/drm-copilot/src/lib/development-docs/feature-folder-name.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/development-docs/root.ts | extensions/drm-copilot/src/lib/development-docs/root.ts | 100 / 95.74 | 100 / 95.74 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/development-docs/write-scopes.ts | extensions/drm-copilot/src/lib/development-docs/write-scopes.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/executable-resolver.ts | extensions/drm-copilot/src/lib/executable-resolver.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/file-system.ts | extensions/drm-copilot/src/lib/file-system.ts | 95.72 / 85.29 | 95.72 / 85.29 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/hello-message.ts | extensions/drm-copilot/src/lib/hello-message.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/json-config.ts | extensions/drm-copilot/src/lib/json-config.ts | 96.22 / 83.33 | 96.22 / 83.33 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/markdown-label-formatter.ts | extensions/drm-copilot/src/lib/markdown-label-formatter.ts | 95.85 / 87.87 | 95.85 / 87.87 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/new-active-feature-folder/docs.ts | extensions/drm-copilot/src/lib/new-active-feature-folder/docs.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/new-active-feature-folder/flow.ts | extensions/drm-copilot/src/lib/new-active-feature-folder/flow.ts | 99.6 / 94.73 | 99.6 / 94.73 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/new-active-feature-folder/index.ts | extensions/drm-copilot/src/lib/new-active-feature-folder/index.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/new-active-feature-folder/io-launcher.ts | extensions/drm-copilot/src/lib/new-active-feature-folder/io-launcher.ts | 100 / 93.75 | 100 / 93.75 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/new-active-feature-folder/io.ts | extensions/drm-copilot/src/lib/new-active-feature-folder/io.ts | 99.5 / 91.78 | 99.5 / 91.78 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/new-active-feature-folder/markdown.ts | extensions/drm-copilot/src/lib/new-active-feature-folder/markdown.ts | 100 / 93.1 | 100 / 93.1 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/new-active-feature-folder/models.ts | extensions/drm-copilot/src/lib/new-active-feature-folder/models.ts | 97.36 / 83.33 | 97.36 / 83.33 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/new-active-feature-folder/new-active-feature-folder-service-call.ts | extensions/drm-copilot/src/lib/new-active-feature-folder/new-active-feature-folder-service-call.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/new-potential-bug-entry-service-call.ts | extensions/drm-copilot/src/lib/new-potential-bug-entry-service-call.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/new-potential-bug-entry.ts | extensions/drm-copilot/src/lib/new-potential-bug-entry.ts | 98.57 / 90.19 | 98.57 / 90.19 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/potential-to-issue/content.ts | extensions/drm-copilot/src/lib/potential-to-issue/content.ts | 99.23 / 89.23 | 99.23 / 89.23 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/potential-to-issue/gh-client.ts | extensions/drm-copilot/src/lib/potential-to-issue/gh-client.ts | 100 / 81.81 | 100 / 81.81 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/potential-to-issue/potential-to-issue-service-call.ts | extensions/drm-copilot/src/lib/potential-to-issue/potential-to-issue-service-call.ts | 100 / 85 | 100 / 85 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/potential-to-issue/promotion-filesystem.ts | extensions/drm-copilot/src/lib/potential-to-issue/promotion-filesystem.ts | 100 / 85.71 | 100 / 85.71 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/potential-to-issue/promotion.ts | extensions/drm-copilot/src/lib/potential-to-issue/promotion.ts | 99 / 84 | 99 / 84 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/potential-to-issue/repo-slug.ts | extensions/drm-copilot/src/lib/potential-to-issue/repo-slug.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/pr-context/autoclose.ts | extensions/drm-copilot/src/lib/pr-context/autoclose.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/pr-context/collector-core.ts | extensions/drm-copilot/src/lib/pr-context/collector-core.ts | 97.91 / 90.38 | 97.91 / 90.38 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/pr-context/collector-output.ts | extensions/drm-copilot/src/lib/pr-context/collector-output.ts | 97.96 / 90.54 | 97.96 / 90.54 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/pr-context/diff-emptiness.ts | extensions/drm-copilot/src/lib/pr-context/diff-emptiness.ts | 100 / 81.81 | 100 / 81.81 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/pr-context/feature-docs-parsers.ts | extensions/drm-copilot/src/lib/pr-context/feature-docs-parsers.ts | 99.35 / 98.3 | 99.35 / 98.3 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/pr-context/feature-docs.ts | extensions/drm-copilot/src/lib/pr-context/feature-docs.ts | 94.86 / 88.33 | 94.86 / 88.33 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/pr-context/gh-client-core.ts | extensions/drm-copilot/src/lib/pr-context/gh-client-core.ts | 96.33 / 80.72 | 96.33 / 80.72 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/pr-context/gh-client-details.ts | extensions/drm-copilot/src/lib/pr-context/gh-client-details.ts | 96.04 / 91.56 | 96.04 / 91.56 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/pr-context/git-client.ts | extensions/drm-copilot/src/lib/pr-context/git-client.ts | 99.06 / 100 | 99.06 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/pr-context/index.ts | extensions/drm-copilot/src/lib/pr-context/index.ts | 0 / 0 | 0 / 0 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/pr-context/models.ts | extensions/drm-copilot/src/lib/pr-context/models.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/pr-context/pr-context-service-call.ts | extensions/drm-copilot/src/lib/pr-context/pr-context-service-call.ts | 100 / 93.75 | 100 / 93.75 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/pr-context/render-feature-excerpts.ts | extensions/drm-copilot/src/lib/pr-context/render-feature-excerpts.ts | 98.01 / 90.21 | 98.01 / 90.21 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/pr-context/render-pr-helpers.ts | extensions/drm-copilot/src/lib/pr-context/render-pr-helpers.ts | 87.08 / 94.28 | 87.08 / 94.28 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/pr-context/render.ts | extensions/drm-copilot/src/lib/pr-context/render.ts | 99.73 / 92.3 | 99.73 / 92.3 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/pr-context/summary-digests.ts | extensions/drm-copilot/src/lib/pr-context/summary-digests.ts | 100 / 97.95 | 100 / 97.95 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/pr-context/summary-helpers.ts | extensions/drm-copilot/src/lib/pr-context/summary-helpers.ts | 94.6 / 89.36 | 94.6 / 89.36 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/pr-context/verification-evidence.ts | extensions/drm-copilot/src/lib/pr-context/verification-evidence.ts | 100 / 97.05 | 100 / 97.05 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/prompt-mode-contract.ts | extensions/drm-copilot/src/lib/prompt-mode-contract.ts | 100 / 97.82 | 100 / 97.82 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/push-down-integration/integration-detect.ts | extensions/drm-copilot/src/lib/push-down-integration/integration-detect.ts | 100 / 99.25 | 100 / 99.25 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/push-down-integration/integration-ecosystems.ts | extensions/drm-copilot/src/lib/push-down-integration/integration-ecosystems.ts | 100 / 95.45 | 100 / 95.45 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/push-down-integration/integration-items.ts | extensions/drm-copilot/src/lib/push-down-integration/integration-items.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/push-down-integration/integration-validate-artifacts.ts | extensions/drm-copilot/src/lib/push-down-integration/integration-validate-artifacts.ts | 100 / 91.89 | 100 / 91.89 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/push-down-integration/integration-validate.ts | extensions/drm-copilot/src/lib/push-down-integration/integration-validate.ts | 100 / 96.36 | 100 / 96.36 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/push-down-integration/workflow-yaml-reader.ts | extensions/drm-copilot/src/lib/push-down-integration/workflow-yaml-reader.ts | 98.45 / 97.67 | 98.45 / 97.67 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/push-down/claude-blast-radius-derive-core.ts | extensions/drm-copilot/src/lib/push-down/claude-blast-radius-derive-core.ts | 100 / 97.5 | 100 / 97.5 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/push-down/claude-blast-radius-derive-manifests.ts | extensions/drm-copilot/src/lib/push-down/claude-blast-radius-derive-manifests.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/push-down/claude-blast-radius-derive.ts | extensions/drm-copilot/src/lib/push-down/claude-blast-radius-derive.ts | 99.34 / 97.29 | 99.34 / 97.29 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/push-down/claude-blast-radius-overlay-demote.ts | extensions/drm-copilot/src/lib/push-down/claude-blast-radius-overlay-demote.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/push-down/claude-blast-radius-overlay.ts | extensions/drm-copilot/src/lib/push-down/claude-blast-radius-overlay.ts | 99.54 / 96 | 99.54 / 96 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/push-down/claude-customizations.ts | extensions/drm-copilot/src/lib/push-down/claude-customizations.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/push-down/claude-exclusion-filter.ts | extensions/drm-copilot/src/lib/push-down/claude-exclusion-filter.ts | 98.81 / 95.55 | 98.81 / 95.55 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/push-down/claude-exclusion-manifest.ts | extensions/drm-copilot/src/lib/push-down/claude-exclusion-manifest.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/push-down/claude-filesystem-adapter.ts | extensions/drm-copilot/src/lib/push-down/claude-filesystem-adapter.ts | 97.59 / 91.54 | 97.59 / 91.54 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/push-down/claude-gitignore-merge.ts | extensions/drm-copilot/src/lib/push-down/claude-gitignore-merge.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/push-down/claude-layer.ts | extensions/drm-copilot/src/lib/push-down/claude-layer.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/push-down/claude-memory-scope.ts | extensions/drm-copilot/src/lib/push-down/claude-memory-scope.ts | 100 / 86.36 | 100 / 86.36 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/push-down/claude-pack-name-translation.ts | extensions/drm-copilot/src/lib/push-down/claude-pack-name-translation.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/push-down/claude-pack-selection.ts | extensions/drm-copilot/src/lib/push-down/claude-pack-selection.ts | 100 / 97.91 | 100 / 97.91 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/push-down/claude-routing-merge.ts | extensions/drm-copilot/src/lib/push-down/claude-routing-merge.ts | 99.35 / 94.44 | 99.35 / 94.44 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/push-down/codex-agents-customizations.ts | extensions/drm-copilot/src/lib/push-down/codex-agents-customizations.ts | 98.56 / 95.83 | 98.56 / 95.83 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/push-down/codex-pack-selection.ts | extensions/drm-copilot/src/lib/push-down/codex-pack-selection.ts | 98.36 / 93.84 | 98.36 / 93.84 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/push-down/copilot-customizations-engine.ts | extensions/drm-copilot/src/lib/push-down/copilot-customizations-engine.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/push-down/copilot-customizations.ts | extensions/drm-copilot/src/lib/push-down/copilot-customizations.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/push-down/filesystem-adapter.ts | extensions/drm-copilot/src/lib/push-down/filesystem-adapter.ts | 98.02 / 90.47 | 98.02 / 90.47 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/push-down/push-down-apply.ts | extensions/drm-copilot/src/lib/push-down/push-down-apply.ts | 100 / 98.3 | 100 / 98.27 | line 0.00, branch -0.03 | PENDING-INTEGRATION (content unchanged, pure rename; drop from the push-down tests of nodes 5 to 16; ED-21) |
| ext | extensions/drm-harness/src/lib/push-down/push-down-ci-bundle-sync.ts | extensions/drm-copilot/src/lib/push-down/push-down-ci-bundle-sync.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/push-down/push-down-ci-layer.ts | extensions/drm-copilot/src/lib/push-down/push-down-ci-layer.ts | 100 / 96.66 | 100 / 96.66 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/push-down/push-down-ci-workflows.ts | extensions/drm-copilot/src/lib/push-down/push-down-ci-workflows.ts | 100 / 97.18 | 100 / 97.18 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/push-down/push-down-destination-manifest.ts | extensions/drm-copilot/src/lib/push-down/push-down-destination-manifest.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/push-down/push-down-ecosystem-registry.ts | extensions/drm-copilot/src/lib/push-down/push-down-ecosystem-registry.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/push-down/push-down-harness.ts | extensions/drm-copilot/src/lib/push-down/push-down-harness.ts | 100 / 98.5 | 100 / 98.5 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/push-down/push-down-integration-needed.ts | extensions/drm-copilot/src/lib/push-down/push-down-integration-needed.ts | 100 / 95.55 | 100 / 95.55 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/push-down/push-down-layer.ts | extensions/drm-copilot/src/lib/push-down/push-down-layer.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/push-down/push-down-pack-resolver.ts | extensions/drm-copilot/src/lib/push-down/push-down-pack-resolver.ts | 100 / 96.87 | 100 / 96.87 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/push-down/push-down-pipeline.ts | extensions/drm-copilot/src/lib/push-down/push-down-pipeline.ts | 99.21 / 97.75 | 99.21 / 97.75 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/push-down/push-down-plan-comparator.ts | extensions/drm-copilot/src/lib/push-down/push-down-plan-comparator.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/push-down/push-down-privacy-guard.ts | extensions/drm-copilot/src/lib/push-down/push-down-privacy-guard.ts | 100 / 96.07 | 100 / 96.07 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/push-down/push-down-privacy-lowercase.ts | extensions/drm-copilot/src/lib/push-down/push-down-privacy-lowercase.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/push-down/push-down-privacy-nfc-skip.ts | extensions/drm-copilot/src/lib/push-down/push-down-privacy-nfc-skip.ts | 99.58 / 99 | 99.58 / 99 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/push-down/push-down-report.ts | extensions/drm-copilot/src/lib/push-down/push-down-report.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/push-down/push-down-service-call.ts | extensions/drm-copilot/src/lib/push-down/push-down-service-call.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/push-down/push-down-shared-layer.ts | extensions/drm-copilot/src/lib/push-down/push-down-shared-layer.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/push-down/push-down-write-if-changed.ts | extensions/drm-copilot/src/lib/push-down/push-down-write-if-changed.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/push-down/reference-rewrites.ts | extensions/drm-copilot/src/lib/push-down/reference-rewrites.ts | 99.15 / 94.11 | 99.15 / 94.11 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/resolve/file-prompt-core.ts | extensions/drm-copilot/src/lib/resolve/file-prompt-core.ts | 98.67 / 84 | 98.67 / 84 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/resolve/file-prompt-transforms.ts | extensions/drm-copilot/src/lib/resolve/file-prompt-transforms.ts | 100 / 87.09 | 100 / 87.09 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/resolve/file-prompt-variables.ts | extensions/drm-copilot/src/lib/resolve/file-prompt-variables.ts | 97.35 / 88.88 | 97.35 / 88.88 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/resolve/hard-lock-prompt.ts | extensions/drm-copilot/src/lib/resolve/hard-lock-prompt.ts | 94.33 / 83.58 | 94.33 / 83.58 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/resolve/resolve-prompts-service-call.ts | extensions/drm-copilot/src/lib/resolve/resolve-prompts-service-call.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/string-ordering.ts | extensions/drm-copilot/src/lib/string-ordering.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/subagent-tree/index.ts | extensions/drm-copilot/src/lib/subagent-tree/index.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/subagent-tree/quick-pick-labels.ts | extensions/drm-copilot/src/lib/subagent-tree/quick-pick-labels.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/subagent-tree/session-transcript-resolver.ts | extensions/drm-copilot/src/lib/subagent-tree/session-transcript-resolver.ts | 100 / 85.71 | 100 / 85.71 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/subagent-tree/transcript-parser.ts | extensions/drm-copilot/src/lib/subagent-tree/transcript-parser.ts | 98.44 / 96.42 | 98.44 / 96.42 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/subagent-tree/transcript-scanner.ts | extensions/drm-copilot/src/lib/subagent-tree/transcript-scanner.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/subagent-tree/tree-assembler.ts | extensions/drm-copilot/src/lib/subagent-tree/tree-assembler.ts | 99.45 / 90 | 99.45 / 90 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/subagent-tree/tree-formatter.ts | extensions/drm-copilot/src/lib/subagent-tree/tree-formatter.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/subagent-tree/types.ts | extensions/drm-copilot/src/lib/subagent-tree/types.ts | 0 / 0 | 0 / 0 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/subagent-tree/workspace-encoding.ts | extensions/drm-copilot/src/lib/subagent-tree/workspace-encoding.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/subprocess-runner.ts | extensions/drm-copilot/src/lib/subprocess-runner.ts | 98.65 / 95.45 | 98.65 / 95.45 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/build-validate-orchestration-service-call-input.ts | extensions/drm-copilot/src/lib/validate/build-validate-orchestration-service-call-input.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/codex-discovery-routing.ts | extensions/drm-copilot/src/lib/validate/codex-discovery-routing.ts | 99.2 / 96.66 | 99.2 / 96.66 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/codex-topology-resolver.ts | extensions/drm-copilot/src/lib/validate/codex-topology-resolver.ts | 97.87 / 95.16 | 97.87 / 95.16 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/epic-kickoff-artifact.ts | extensions/drm-copilot/src/lib/validate/epic-kickoff-artifact.ts | 96.35 / 83.16 | 96.35 / 83.16 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/epic-orchestrator-state-core.ts | extensions/drm-copilot/src/lib/validate/epic-orchestrator-state-core.ts | 100 / 96.15 | 100 / 96.15 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/epic-orchestrator-state-launch-binding.ts | extensions/drm-copilot/src/lib/validate/epic-orchestrator-state-launch-binding.ts | 100 / 96.92 | 100 / 96.92 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/epic-orchestrator-state-resolution.ts | extensions/drm-copilot/src/lib/validate/epic-orchestrator-state-resolution.ts | 98.85 / 96.99 | 98.85 / 96.99 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/epic-orchestrator-state-wave-barrier.ts | extensions/drm-copilot/src/lib/validate/epic-orchestrator-state-wave-barrier.ts | 100 / 98.55 | 100 / 98.55 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/epic-planner-git-integrity.ts | extensions/drm-copilot/src/lib/validate/epic-planner-git-integrity.ts | 100 / 97.39 | 100 / 97.39 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/epic-planner-launch-evidence.ts | extensions/drm-copilot/src/lib/validate/epic-planner-launch-evidence.ts | 93.17 / 85.71 | 93.17 / 85.71 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/epic-planner-readiness-integrity.ts | extensions/drm-copilot/src/lib/validate/epic-planner-readiness-integrity.ts | 100 / 97.46 | 100 / 97.46 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/epic-planner-state-core.ts | extensions/drm-copilot/src/lib/validate/epic-planner-state-core.ts | 100 / 96.96 | 100 / 96.96 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/epic-planner-state-planner-worktrees.ts | extensions/drm-copilot/src/lib/validate/epic-planner-state-planner-worktrees.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/epic-wave-computation.ts | extensions/drm-copilot/src/lib/validate/epic-wave-computation.ts | 100 / 94.11 | 100 / 94.11 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/evidence-locations.ts | extensions/drm-copilot/src/lib/validate/evidence-locations.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/json-validator.ts | extensions/drm-copilot/src/lib/validate/json-validator.ts | 89.13 / 84.74 | 89.13 / 84.74 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/orchestration-artifacts.ts | extensions/drm-copilot/src/lib/validate/orchestration-artifacts.ts | 100 / 97.61 | 100 / 97.61 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/orchestration-handoff-authority-service.ts | extensions/drm-copilot/src/lib/validate/orchestration-handoff-authority-service.ts | 98.97 / 91.54 | 98.97 / 91.54 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/orchestration-handoff-checkout-context.ts | extensions/drm-copilot/src/lib/validate/orchestration-handoff-checkout-context.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/orchestration-handoff-contract-support.ts | extensions/drm-copilot/src/lib/validate/orchestration-handoff-contract-support.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/orchestration-handoff-contract.ts | extensions/drm-copilot/src/lib/validate/orchestration-handoff-contract.ts | 98.79 / 90.78 | 98.79 / 90.78 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/orchestration-handoff-materializer-production.ts | extensions/drm-copilot/src/lib/validate/orchestration-handoff-materializer-production.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/orchestration-handoff-materializer-request.ts | extensions/drm-copilot/src/lib/validate/orchestration-handoff-materializer-request.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/orchestration-handoff-materializer-support.ts | extensions/drm-copilot/src/lib/validate/orchestration-handoff-materializer-support.ts | 100 / 95.23 | 100 / 95.23 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/orchestration-handoff-materializer.ts | extensions/drm-copilot/src/lib/validate/orchestration-handoff-materializer.ts | 98.98 / 97.72 | 98.98 / 97.72 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/orchestration-handoff-path-boundary.ts | extensions/drm-copilot/src/lib/validate/orchestration-handoff-path-boundary.ts | 98.64 / 84.74 | 98.64 / 84.74 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/orchestration-handoff-provider-adapters.ts | extensions/drm-copilot/src/lib/validate/orchestration-handoff-provider-adapters.ts | 99.26 / 95.83 | 99.26 / 95.83 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/orchestration-handoff-validation.ts | extensions/drm-copilot/src/lib/validate/orchestration-handoff-validation.ts | 99.19 / 92.59 | 99.19 / 92.59 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/orchestrator-state-blocked-reason.ts | extensions/drm-copilot/src/lib/validate/orchestrator-state-blocked-reason.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/orchestrator-state-child-ci.ts | extensions/drm-copilot/src/lib/validate/orchestrator-state-child-ci.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/orchestrator-state-codex-model-routing.ts | extensions/drm-copilot/src/lib/validate/orchestrator-state-codex-model-routing.ts | 95.7 / 94.35 | 95.7 / 94.35 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/orchestrator-state-codex-topology.ts | extensions/drm-copilot/src/lib/validate/orchestrator-state-codex-topology.ts | 96.28 / 95.09 | 96.28 / 95.09 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/orchestrator-state-completion.ts | extensions/drm-copilot/src/lib/validate/orchestrator-state-completion.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/orchestrator-state-concurrent-review.ts | extensions/drm-copilot/src/lib/validate/orchestrator-state-concurrent-review.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/orchestrator-state-core.ts | extensions/drm-copilot/src/lib/validate/orchestrator-state-core.ts | 98.98 / 96.34 | 98.98 / 96.34 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/orchestrator-state-fast-mode.ts | extensions/drm-copilot/src/lib/validate/orchestrator-state-fast-mode.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/orchestrator-state-feature-folder-record.ts | extensions/drm-copilot/src/lib/validate/orchestrator-state-feature-folder-record.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/orchestrator-state-human-interaction.ts | extensions/drm-copilot/src/lib/validate/orchestrator-state-human-interaction.ts | 96.99 / 91.3 | 96.99 / 91.3 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/orchestrator-state-issue-adoption.ts | extensions/drm-copilot/src/lib/validate/orchestrator-state-issue-adoption.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/orchestrator-state-light-cycle.ts | extensions/drm-copilot/src/lib/validate/orchestrator-state-light-cycle.ts | 100 / 94.44 | 100 / 94.44 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/orchestrator-state-model-routing-existence.ts | extensions/drm-copilot/src/lib/validate/orchestrator-state-model-routing-existence.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/orchestrator-state-preparation-terminal.ts | extensions/drm-copilot/src/lib/validate/orchestrator-state-preparation-terminal.ts | 97.67 / 92 | 97.67 / 92 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/orchestrator-state-promotion-tools.ts | extensions/drm-copilot/src/lib/validate/orchestrator-state-promotion-tools.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/orchestrator-state-remediation-accounting.ts | extensions/drm-copilot/src/lib/validate/orchestrator-state-remediation-accounting.ts | 98.19 / 95.45 | 98.19 / 95.45 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/orchestrator-state-remediation.ts | extensions/drm-copilot/src/lib/validate/orchestrator-state-remediation.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/orchestrator-state-routing.ts | extensions/drm-copilot/src/lib/validate/orchestrator-state-routing.ts | 96.43 / 93.75 | 96.43 / 93.75 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/parallel-kickoff-artifact.ts | extensions/drm-copilot/src/lib/validate/parallel-kickoff-artifact.ts | 100 / 88.79 | 100 / 88.79 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/parallel-orchestrator-state-cohort-barrier.ts | extensions/drm-copilot/src/lib/validate/parallel-orchestrator-state-cohort-barrier.ts | 99.51 / 98.91 | 99.51 / 98.91 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/parallel-orchestrator-state-core.ts | extensions/drm-copilot/src/lib/validate/parallel-orchestrator-state-core.ts | 99.38 / 92.1 | 99.38 / 92.1 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/parallel-planner-state-core.ts | extensions/drm-copilot/src/lib/validate/parallel-planner-state-core.ts | 100 / 97.95 | 100 / 97.95 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/parallel-planner-state-routing.ts | extensions/drm-copilot/src/lib/validate/parallel-planner-state-routing.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/parallel-state-records.ts | extensions/drm-copilot/src/lib/validate/parallel-state-records.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/parallel-state-shared.ts | extensions/drm-copilot/src/lib/validate/parallel-state-shared.ts | 97.58 / 97.47 | 97.58 / 97.47 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/parallel-state-structures.ts | extensions/drm-copilot/src/lib/validate/parallel-state-structures.ts | 100 / 98.29 | 100 / 98.29 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/plan-gate-commands.ts | extensions/drm-copilot/src/lib/validate/plan-gate-commands.ts | 96.2 / 85.86 | 96.2 / 85.86 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/plan-gate-discrimination.ts | extensions/drm-copilot/src/lib/validate/plan-gate-discrimination.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/plan-gate-document.ts | extensions/drm-copilot/src/lib/validate/plan-gate-document.ts | 100 / 95.83 | 100 / 95.83 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/plan-gate-observability.ts | extensions/drm-copilot/src/lib/validate/plan-gate-observability.ts | 98.38 / 91.91 | 98.38 / 91.91 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/plan-gate-rules.ts | extensions/drm-copilot/src/lib/validate/plan-gate-rules.ts | 98.63 / 92.53 | 98.63 / 92.53 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/plan-gate-scratch.ts | extensions/drm-copilot/src/lib/validate/plan-gate-scratch.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/policy-audit-artifact.ts | extensions/drm-copilot/src/lib/validate/policy-audit-artifact.ts | 94.91 / 83.69 | 94.91 / 83.69 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/review-artifacts.ts | extensions/drm-copilot/src/lib/validate/review-artifacts.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/semantic-mcp-identity.ts | extensions/drm-copilot/src/lib/validate/semantic-mcp-identity.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/lib/validate/validate-orchestration-service-call.ts | extensions/drm-copilot/src/lib/validate/validate-orchestration-service-call.ts | 100 / 95 | 100 / 95 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/mcp-additive-index-tool-definitions.ts | extensions/drm-copilot/src/mcp-additive-index-tool-definitions.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/mcp-development-docs-tool-definitions.ts | extensions/drm-copilot/src/mcp-development-docs-tool-definitions.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/mcp-discovery-authority-tool-definitions.ts | extensions/drm-copilot/src/mcp-discovery-authority-tool-definitions.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/mcp-discovery-authorization-gate.ts | extensions/drm-copilot/src/mcp-discovery-authorization-gate.ts | 99.56 / 96.22 | 99.56 / 96.22 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/mcp-discovery-tool-definitions.ts | extensions/drm-copilot/src/mcp-discovery-tool-definitions.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/mcp-docs-tool-definitions.ts | extensions/drm-copilot/src/mcp-docs-tool-definitions.ts | 100 / 93.33 | 100 / 93.33 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/mcp-handlers/additive-index-handlers.ts | extensions/drm-copilot/src/mcp-handlers/additive-index-handlers.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/mcp-handlers/codex-native-converter-handlers.ts | extensions/drm-copilot/src/mcp-handlers/codex-native-converter-handlers.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/mcp-handlers/collect-context-handlers.ts | extensions/drm-copilot/src/mcp-handlers/collect-context-handlers.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/mcp-handlers/development-docs-migration-handler.ts | extensions/drm-copilot/src/mcp-handlers/development-docs-migration-handler.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/mcp-handlers/discovery-handlers.ts | extensions/drm-copilot/src/mcp-handlers/discovery-handlers.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/mcp-handlers/docs-handlers.ts | extensions/drm-copilot/src/mcp-handlers/docs-handlers.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/mcp-handlers/feature-entry-handlers.ts | extensions/drm-copilot/src/mcp-handlers/feature-entry-handlers.ts | 85.71 / 100 | 85.71 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/mcp-handlers/orchestration-handoff-handlers.ts | extensions/drm-copilot/src/mcp-handlers/orchestration-handoff-handlers.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/mcp-handlers/poshqc-handlers.ts | extensions/drm-copilot/src/mcp-handlers/poshqc-handlers.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/mcp-handlers/push-down-handlers.ts | extensions/drm-copilot/src/mcp-handlers/push-down-handlers.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/mcp-handlers/push-down-integration-handlers.ts | extensions/drm-copilot/src/mcp-handlers/push-down-integration-handlers.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/mcp-handlers/render-subagent-tree-handler.ts | extensions/drm-copilot/src/mcp-handlers/render-subagent-tree-handler.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/mcp-handlers/resolve-execute-hard-lock-prompt-handler.ts | extensions/drm-copilot/src/mcp-handlers/resolve-execute-hard-lock-prompt-handler.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/mcp-handlers/template-validation-handlers.ts | extensions/drm-copilot/src/mcp-handlers/template-validation-handlers.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/mcp-provider.ts | extensions/drm-copilot/src/mcp-provider.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/mcp-push-down-integration-tool-definitions.ts | extensions/drm-copilot/src/mcp-push-down-integration-tool-definitions.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/mcp-push-down-schema-properties.ts | extensions/drm-copilot/src/mcp-push-down-schema-properties.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/mcp-repo-automation-tool-definitions-handoff.ts | extensions/drm-copilot/src/mcp-repo-automation-tool-definitions-handoff.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/mcp-repo-automation-tool-definitions-poshqc.ts | extensions/drm-copilot/src/mcp-repo-automation-tool-definitions-poshqc.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/mcp-repo-automation-tool-definitions.ts | extensions/drm-copilot/src/mcp-repo-automation-tool-definitions.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/mcp-server.ts | extensions/drm-copilot/src/mcp-server.ts | 88.37 / 82.35 | 88.37 / 82.35 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/mcp-tool-definitions.ts | extensions/drm-copilot/src/mcp-tool-definitions.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/mcp-tool-inputs-development-docs.ts | extensions/drm-copilot/src/mcp-tool-inputs-development-docs.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/mcp-tool-inputs-discovery-authority.ts | extensions/drm-copilot/src/mcp-tool-inputs-discovery-authority.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/mcp-tool-inputs-discovery-shared.ts | extensions/drm-copilot/src/mcp-tool-inputs-discovery-shared.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/mcp-tool-inputs-discovery.ts | extensions/drm-copilot/src/mcp-tool-inputs-discovery.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/mcp-tool-inputs-docs-grammar.ts | extensions/drm-copilot/src/mcp-tool-inputs-docs-grammar.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/mcp-tool-inputs-docs-ledger-batch.ts | extensions/drm-copilot/src/mcp-tool-inputs-docs-ledger-batch.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/mcp-tool-inputs-docs.ts | extensions/drm-copilot/src/mcp-tool-inputs-docs.ts | 99.5 / 99.02 | 99.5 / 99.02 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/mcp-tool-inputs-potential-to-issue.ts | extensions/drm-copilot/src/mcp-tool-inputs-potential-to-issue.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/mcp-tool-inputs-push-down-integration.ts | extensions/drm-copilot/src/mcp-tool-inputs-push-down-integration.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/mcp-tool-inputs-push-down.ts | extensions/drm-copilot/src/mcp-tool-inputs-push-down.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/mcp-tool-inputs-subagent-tree.ts | extensions/drm-copilot/src/mcp-tool-inputs-subagent-tree.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/mcp-tool-inputs.ts | extensions/drm-copilot/src/mcp-tool-inputs.ts | 94.98 / 95 | 94.98 / 95 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/mcp-tools.ts | extensions/drm-copilot/src/mcp-tools.ts | 97.44 / 93.63 | 97.44 / 93.63 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/migrate-development-docs-cli.ts | extensions/drm-copilot/src/migrate-development-docs-cli.ts | 96.5 / 95.12 | 96.5 / 95.12 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/policy-audit-template-assets.ts | extensions/drm-copilot/src/policy-audit-template-assets.ts | 97.29 / 75 | 97.29 / 75 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/poshqc-command-registration.ts | extensions/drm-copilot/src/poshqc-command-registration.ts | 94.27 / 85.71 | 94.27 / 85.71 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/poshqc-folder-picker.ts | extensions/drm-copilot/src/poshqc-folder-picker.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/poshqc-scan-config.ts | extensions/drm-copilot/src/poshqc-scan-config.ts | 96.49 / 88.57 | 96.49 / 88.57 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/poshqc-terminal-output.ts | extensions/drm-copilot/src/poshqc-terminal-output.ts | 99.29 / 100 | 99.29 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/pr-context-branches.ts | extensions/drm-copilot/src/pr-context-branches.ts | 81.49 / 70.58 | 81.49 / 70.58 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/push-down-command-support.ts | extensions/drm-copilot/src/push-down-command-support.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/remove-worktrees-runner.ts | extensions/drm-copilot/src/remove-worktrees-runner.ts | 96.03 / 84.37 | 96.03 / 84.37 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/remove-worktrees.ts | extensions/drm-copilot/src/remove-worktrees.ts | 99 / 90 | 99 / 90 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/repo-automation-args.ts | extensions/drm-copilot/src/repo-automation-args.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/repo-automation-command-registration-admin.ts | extensions/drm-copilot/src/repo-automation-command-registration-admin.ts | 98.17 / 90 | 91.11 / 81.66 | line -7.06, branch -8.34 | PENDING-INTEGRATION (drop from the push-down handler tests excluded or failing as nodes 5 to 16; ED-21) |
| ext | extensions/drm-harness/src/repo-automation-command-registration-feature-workflows.ts | extensions/drm-copilot/src/repo-automation-command-registration-feature-workflows.ts | 100 / 98.14 | 100 / 98.14 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/repo-automation-command-registration-types.ts | extensions/drm-copilot/src/repo-automation-command-registration-types.ts | 0 / 0 | 0 / 0 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/repo-automation-command-registration.ts | extensions/drm-copilot/src/repo-automation-command-registration.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/repo-automation-execute-discovery.ts | extensions/drm-copilot/src/repo-automation-execute-discovery.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/repo-automation-execute-docs.ts | extensions/drm-copilot/src/repo-automation-execute-docs.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/repo-automation-execute-script.ts | extensions/drm-copilot/src/repo-automation-execute-script.ts | 100 / 77.77 | 100 / 77.77 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/repo-automation-service-contract.ts | extensions/drm-copilot/src/repo-automation-service-contract.ts | 0 / 0 | 0 / 0 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/repo-automation-service-discovery-agent.ts | extensions/drm-copilot/src/repo-automation-service-discovery-agent.ts | 92.85 / 91.66 | 92.85 / 91.66 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/repo-automation-service-discovery-identity.ts | extensions/drm-copilot/src/repo-automation-service-discovery-identity.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/repo-automation-service-discovery-types.ts | extensions/drm-copilot/src/repo-automation-service-discovery-types.ts | 0 / 0 | 0 / 0 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/repo-automation-service-discovery.ts | extensions/drm-copilot/src/repo-automation-service-discovery.ts | 99.17 / 94.64 | 99.17 / 94.64 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/repo-automation-service-push-down-integration.ts | extensions/drm-copilot/src/repo-automation-service-push-down-integration.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/repo-automation-service-push-down.ts | extensions/drm-copilot/src/repo-automation-service-push-down.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/repo-automation-service-subagent-tree.ts | extensions/drm-copilot/src/repo-automation-service-subagent-tree.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/repo-automation-service-support.ts | extensions/drm-copilot/src/repo-automation-service-support.ts | 100 / 50 | 100 / 50 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/repo-automation-service-workflows.ts | extensions/drm-copilot/src/repo-automation-service-workflows.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/repo-automation-service.ts | extensions/drm-copilot/src/repo-automation-service.ts | 100 / 96.36 | 100 / 96.36 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/repo-automation-tool-names.ts | extensions/drm-copilot/src/repo-automation-tool-names.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/runtime-detection.ts | extensions/drm-copilot/src/runtime-detection.ts | 95.05 / 84.74 | 95.05 / 84.74 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/subagent-tree-command.ts | extensions/drm-copilot/src/subagent-tree-command.ts | 100 / 95.65 | 100 / 95.65 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/terminal-writer.ts | extensions/drm-copilot/src/terminal-writer.ts | 99 / 100 | 99 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/tools/generate-privacy-lowercase-data.ts | extensions/drm-copilot/src/tools/generate-privacy-lowercase-data.ts | 98.98 / 95.23 | 98.98 / 95.23 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/tools/sync-ci-workflow-bundle.ts | extensions/drm-copilot/src/tools/sync-ci-workflow-bundle.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/workflow-command-arguments.ts | extensions/drm-copilot/src/workflow-command-arguments.ts | 92.11 / 90 | 92.11 / 90 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/workflow-command-invocations.ts | extensions/drm-copilot/src/workflow-command-invocations.ts | 99.28 / 95.74 | 99.28 / 95.74 | line 0.00, branch 0.00 | PASS |
| ext | extensions/drm-harness/src/worktree-session-launch.ts | extensions/drm-copilot/src/worktree-session-launch.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/jest.config.cjs | extensions/drm-copilot/jest.config.cjs | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/additive-index-command-registration.ts | extensions/drm-copilot/src/additive-index-command-registration.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/additive-index-scm-context.ts | extensions/drm-copilot/src/additive-index-scm-context.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/claude-worktree-session.ts | extensions/drm-copilot/src/claude-worktree-session.ts | 100 / 95 | 100 / 95 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/codex-worktree-session.ts | extensions/drm-copilot/src/codex-worktree-session.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/command-runtime.ts | extensions/drm-copilot/src/command-runtime.ts | 98.64 / 93.33 | 98.64 / 93.33 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/discovery-artifact-command-registration.ts | extensions/drm-copilot/src/discovery-artifact-command-registration.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/discovery-authority-paths.ts | extensions/drm-copilot/src/discovery-authority-paths.ts | 98.11 / 97.4 | 98.11 / 97.4 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/discovery-authority-provider.ts | extensions/drm-copilot/src/discovery-authority-provider.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/discovery-authority-record.ts | extensions/drm-copilot/src/discovery-authority-record.ts | 99.23 / 98.5 | 99.23 / 98.5 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/discovery-authority.ts | extensions/drm-copilot/src/discovery-authority.ts | 98.22 / 96.15 | 98.22 / 96.15 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/discovery-authorization-binding.ts | extensions/drm-copilot/src/discovery-authorization-binding.ts | 97.26 / 95.55 | 97.26 / 95.55 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/discovery-authorization-record.ts | extensions/drm-copilot/src/discovery-authorization-record.ts | 99.14 / 97.46 | 99.14 / 97.46 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/discovery-authorization.ts | extensions/drm-copilot/src/discovery-authorization.ts | 96.66 / 96.66 | 96.66 / 96.66 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/discovery-capabilities.ts | extensions/drm-copilot/src/discovery-capabilities.ts | 100 / 98.05 | 100 / 98.05 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/discovery-capability-record.ts | extensions/drm-copilot/src/discovery-capability-record.ts | 99.37 / 98.21 | 99.37 / 98.21 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/discovery-command-registration.ts | extensions/drm-copilot/src/discovery-command-registration.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/discovery-finalization.ts | extensions/drm-copilot/src/discovery-finalization.ts | 99.29 / 98.59 | 99.29 / 98.59 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/discovery-input-manifest.ts | extensions/drm-copilot/src/discovery-input-manifest.ts | 99.47 / 98.79 | 99.47 / 98.79 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/discovery-invocation-record.ts | extensions/drm-copilot/src/discovery-invocation-record.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/discovery-invocation.ts | extensions/drm-copilot/src/discovery-invocation.ts | 99.33 / 96 | 99.33 / 96 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/discovery-result.ts | extensions/drm-copilot/src/discovery-result.ts | 100 / 97.05 | 100 / 97.05 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/discovery-root-grant.ts | extensions/drm-copilot/src/discovery-root-grant.ts | 99.35 / 98.48 | 99.35 / 98.48 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/discovery-routing.ts | extensions/drm-copilot/src/discovery-routing.ts | 98.48 / 97.5 | 98.48 / 97.5 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/discovery-runtime.ts | extensions/drm-copilot/src/discovery-runtime.ts | 97.13 / 95.38 | 97.13 / 95.38 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/discovery-sentinel.ts | extensions/drm-copilot/src/discovery-sentinel.ts | 98.64 / 96.61 | 98.64 / 96.61 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/discovery-workspace-command-registration.ts | extensions/drm-copilot/src/discovery-workspace-command-registration.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/docs-command-envelope.ts | extensions/drm-copilot/src/docs-command-envelope.ts | 100 / 98.41 | 100 / 98.41 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/document-workflow-commands.ts | extensions/drm-copilot/src/document-workflow-commands.ts | 92.7 / 78.26 | 92.7 / 78.26 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/extension-command-helpers.ts | extensions/drm-copilot/src/extension-command-helpers.ts | 99.51 / 94.11 | 99.51 / 94.11 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/extension.ts | extensions/drm-copilot/src/extension.ts | 97.09 / 88.46 | 97.17 / 88.46 | line 0.08, branch 0.00 | PASS |
| root | extensions/drm-harness/src/legacy-identity/command-aliases.ts | (new) | - | 100 / 100 | new file, judged against 85 line / 75 branch | PASS |
| root | extensions/drm-harness/src/legacy-identity/legacy-identity-activation.ts | (new) | - | 100 / 100 | new file, judged against 85 line / 75 branch | PASS |
| root | extensions/drm-harness/src/legacy-identity/legacy-identity-map.ts | (new) | - | 100 / 100 | new file, judged against 85 line / 75 branch | PASS |
| root | extensions/drm-harness/src/legacy-identity/settings-migration-plan.ts | (new) | - | 100 / 100 | new file, judged against 85 line / 75 branch | PASS |
| root | extensions/drm-harness/src/legacy-identity/settings-migration.ts | (new) | - | 100 / 96 | new file, judged against 85 line / 75 branch | PASS |
| root | extensions/drm-harness/src/lib/additive-index/additive-index-command-target.ts | extensions/drm-copilot/src/lib/additive-index/additive-index-command-target.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/additive-index/additive-index-config.ts | extensions/drm-copilot/src/lib/additive-index/additive-index-config.ts | 100 / 97.05 | 100 / 97.05 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/additive-index/additive-index-git.ts | extensions/drm-copilot/src/lib/additive-index/additive-index-git.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/additive-index/additive-index-lines.ts | extensions/drm-copilot/src/lib/additive-index/additive-index-lines.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/additive-index/additive-index-scm-context-key.ts | extensions/drm-copilot/src/lib/additive-index/additive-index-scm-context-key.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/additive-index/additive-index-union.ts | extensions/drm-copilot/src/lib/additive-index/additive-index-union.ts | 99.42 / 96.1 | 99.42 / 96.1 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/additive-index/resolve-additive-index-conflicts.ts | extensions/drm-copilot/src/lib/additive-index/resolve-additive-index-conflicts.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/codex-native-converter/classifier-claude.ts | extensions/drm-copilot/src/lib/codex-native-converter/classifier-claude.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/codex-native-converter/classifier.ts | extensions/drm-copilot/src/lib/codex-native-converter/classifier.ts | 98.87 / 95.34 | 98.87 / 95.34 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/codex-native-converter/cli.ts | extensions/drm-copilot/src/lib/codex-native-converter/cli.ts | 100 / 94.44 | 100 / 94.44 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/codex-native-converter/codex-native-converter-service-call.ts | extensions/drm-copilot/src/lib/codex-native-converter/codex-native-converter-service-call.ts | 100 / 94.44 | 100 / 94.44 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/codex-native-converter/engine-pipeline.ts | extensions/drm-copilot/src/lib/codex-native-converter/engine-pipeline.ts | 99.29 / 90.24 | 99.29 / 90.24 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/codex-native-converter/engine.ts | extensions/drm-copilot/src/lib/codex-native-converter/engine.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/codex-native-converter/index.ts | extensions/drm-copilot/src/lib/codex-native-converter/index.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/codex-native-converter/intermediate-state.ts | extensions/drm-copilot/src/lib/codex-native-converter/intermediate-state.ts | 100 / 93.75 | 100 / 93.75 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/codex-native-converter/inventory.ts | extensions/drm-copilot/src/lib/codex-native-converter/inventory.ts | 98.1 / 87.71 | 98.1 / 87.71 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/codex-native-converter/mapping.ts | extensions/drm-copilot/src/lib/codex-native-converter/mapping.ts | 99.23 / 95.12 | 99.23 / 95.12 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/codex-native-converter/models-intermediate.ts | extensions/drm-copilot/src/lib/codex-native-converter/models-intermediate.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/codex-native-converter/models.ts | extensions/drm-copilot/src/lib/codex-native-converter/models.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/codex-native-converter/parser.ts | extensions/drm-copilot/src/lib/codex-native-converter/parser.ts | 100 / 83.67 | 100 / 83.67 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/codex-native-converter/pipeline-render.ts | extensions/drm-copilot/src/lib/codex-native-converter/pipeline-render.ts | 100 / 96 | 100 / 96 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/codex-native-converter/pipeline-traces.ts | extensions/drm-copilot/src/lib/codex-native-converter/pipeline-traces.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/codex-native-converter/pipeline.ts | extensions/drm-copilot/src/lib/codex-native-converter/pipeline.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/codex-native-converter/reporting-render.ts | extensions/drm-copilot/src/lib/codex-native-converter/reporting-render.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/codex-native-converter/reporting-topology.ts | extensions/drm-copilot/src/lib/codex-native-converter/reporting-topology.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/codex-native-converter/reporting.ts | extensions/drm-copilot/src/lib/codex-native-converter/reporting.ts | 100 / 94 | 100 / 94 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/codex-native-converter/rewrites-rules.ts | extensions/drm-copilot/src/lib/codex-native-converter/rewrites-rules.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/codex-native-converter/rewrites.ts | extensions/drm-copilot/src/lib/codex-native-converter/rewrites.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/codex-native-converter/section-intent.ts | extensions/drm-copilot/src/lib/codex-native-converter/section-intent.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/codex-native-converter/validation.ts | extensions/drm-copilot/src/lib/codex-native-converter/validation.ts | 100 / 94.23 | 100 / 94.23 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/collect-commit-context.ts | extensions/drm-copilot/src/lib/collect-commit-context.ts | 100 / 96.96 | 100 / 96.96 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/development-docs-migration/folder-rename-plan.ts | extensions/drm-copilot/src/lib/development-docs-migration/folder-rename-plan.ts | 100 / 85.71 | 100 / 85.71 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/development-docs-migration/layout-map.ts | extensions/drm-copilot/src/lib/development-docs-migration/layout-map.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/development-docs-migration/migrate-development-docs-service-call.ts | extensions/drm-copilot/src/lib/development-docs-migration/migrate-development-docs-service-call.ts | 100 / 97.05 | 100 / 97.05 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/development-docs-migration/migration-apply.ts | extensions/drm-copilot/src/lib/development-docs-migration/migration-apply.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/development-docs-migration/migration-decisions.ts | extensions/drm-copilot/src/lib/development-docs-migration/migration-decisions.ts | 100 / 98.68 | 100 / 98.68 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/development-docs-migration/migration-git.ts | extensions/drm-copilot/src/lib/development-docs-migration/migration-git.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/development-docs-migration/migration-plan.ts | extensions/drm-copilot/src/lib/development-docs-migration/migration-plan.ts | 100 / 98.63 | 100 / 98.63 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/development-docs-migration/migration-report.ts | extensions/drm-copilot/src/lib/development-docs-migration/migration-report.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/development-docs-migration/reference-rewrite.ts | extensions/drm-copilot/src/lib/development-docs-migration/reference-rewrite.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/development-docs/feature-folder-name.ts | extensions/drm-copilot/src/lib/development-docs/feature-folder-name.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/development-docs/root.ts | extensions/drm-copilot/src/lib/development-docs/root.ts | 100 / 95.74 | 100 / 95.74 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/development-docs/write-scopes.ts | extensions/drm-copilot/src/lib/development-docs/write-scopes.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/executable-resolver.ts | extensions/drm-copilot/src/lib/executable-resolver.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/file-system.ts | extensions/drm-copilot/src/lib/file-system.ts | 95.72 / 85.29 | 95.72 / 85.29 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/hello-message.ts | extensions/drm-copilot/src/lib/hello-message.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/json-config.ts | extensions/drm-copilot/src/lib/json-config.ts | 96.22 / 83.33 | 96.22 / 83.33 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/markdown-label-formatter.ts | extensions/drm-copilot/src/lib/markdown-label-formatter.ts | 95.85 / 87.87 | 95.85 / 87.87 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/new-active-feature-folder/docs.ts | extensions/drm-copilot/src/lib/new-active-feature-folder/docs.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/new-active-feature-folder/flow.ts | extensions/drm-copilot/src/lib/new-active-feature-folder/flow.ts | 99.6 / 94.73 | 99.6 / 94.73 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/new-active-feature-folder/index.ts | extensions/drm-copilot/src/lib/new-active-feature-folder/index.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/new-active-feature-folder/io-launcher.ts | extensions/drm-copilot/src/lib/new-active-feature-folder/io-launcher.ts | 100 / 93.75 | 100 / 93.75 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/new-active-feature-folder/io.ts | extensions/drm-copilot/src/lib/new-active-feature-folder/io.ts | 99.5 / 91.78 | 99.5 / 91.78 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/new-active-feature-folder/markdown.ts | extensions/drm-copilot/src/lib/new-active-feature-folder/markdown.ts | 100 / 93.1 | 100 / 93.1 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/new-active-feature-folder/models.ts | extensions/drm-copilot/src/lib/new-active-feature-folder/models.ts | 97.36 / 83.33 | 97.36 / 83.33 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/new-active-feature-folder/new-active-feature-folder-service-call.ts | extensions/drm-copilot/src/lib/new-active-feature-folder/new-active-feature-folder-service-call.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/new-potential-bug-entry-service-call.ts | extensions/drm-copilot/src/lib/new-potential-bug-entry-service-call.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/new-potential-bug-entry.ts | extensions/drm-copilot/src/lib/new-potential-bug-entry.ts | 98.57 / 90.19 | 98.57 / 90.19 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/potential-to-issue/content.ts | extensions/drm-copilot/src/lib/potential-to-issue/content.ts | 99.23 / 89.23 | 99.23 / 89.23 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/potential-to-issue/gh-client.ts | extensions/drm-copilot/src/lib/potential-to-issue/gh-client.ts | 100 / 81.81 | 100 / 81.81 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/potential-to-issue/potential-to-issue-service-call.ts | extensions/drm-copilot/src/lib/potential-to-issue/potential-to-issue-service-call.ts | 100 / 85 | 100 / 85 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/potential-to-issue/promotion-filesystem.ts | extensions/drm-copilot/src/lib/potential-to-issue/promotion-filesystem.ts | 100 / 85.71 | 100 / 85.71 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/potential-to-issue/promotion.ts | extensions/drm-copilot/src/lib/potential-to-issue/promotion.ts | 99 / 84 | 99 / 84 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/potential-to-issue/repo-slug.ts | extensions/drm-copilot/src/lib/potential-to-issue/repo-slug.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/pr-context/autoclose.ts | extensions/drm-copilot/src/lib/pr-context/autoclose.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/pr-context/collector-core.ts | extensions/drm-copilot/src/lib/pr-context/collector-core.ts | 97.91 / 90.38 | 97.91 / 90.38 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/pr-context/collector-output.ts | extensions/drm-copilot/src/lib/pr-context/collector-output.ts | 97.96 / 90.54 | 97.96 / 90.54 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/pr-context/diff-emptiness.ts | extensions/drm-copilot/src/lib/pr-context/diff-emptiness.ts | 100 / 81.81 | 100 / 81.81 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/pr-context/feature-docs-parsers.ts | extensions/drm-copilot/src/lib/pr-context/feature-docs-parsers.ts | 99.35 / 98.3 | 99.35 / 98.3 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/pr-context/feature-docs.ts | extensions/drm-copilot/src/lib/pr-context/feature-docs.ts | 94.86 / 88.33 | 94.86 / 88.33 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/pr-context/gh-client-core.ts | extensions/drm-copilot/src/lib/pr-context/gh-client-core.ts | 96.33 / 80.72 | 96.33 / 80.72 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/pr-context/gh-client-details.ts | extensions/drm-copilot/src/lib/pr-context/gh-client-details.ts | 96.04 / 91.56 | 96.04 / 91.56 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/pr-context/git-client.ts | extensions/drm-copilot/src/lib/pr-context/git-client.ts | 99.06 / 100 | 99.06 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/pr-context/models.ts | extensions/drm-copilot/src/lib/pr-context/models.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/pr-context/pr-context-service-call.ts | extensions/drm-copilot/src/lib/pr-context/pr-context-service-call.ts | 100 / 93.75 | 100 / 93.75 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/pr-context/render-feature-excerpts.ts | extensions/drm-copilot/src/lib/pr-context/render-feature-excerpts.ts | 98.01 / 90.21 | 98.01 / 90.21 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/pr-context/render-pr-helpers.ts | extensions/drm-copilot/src/lib/pr-context/render-pr-helpers.ts | 87.08 / 94.28 | 87.08 / 94.28 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/pr-context/render.ts | extensions/drm-copilot/src/lib/pr-context/render.ts | 99.73 / 92.3 | 99.73 / 92.3 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/pr-context/summary-digests.ts | extensions/drm-copilot/src/lib/pr-context/summary-digests.ts | 100 / 97.95 | 100 / 97.95 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/pr-context/summary-helpers.ts | extensions/drm-copilot/src/lib/pr-context/summary-helpers.ts | 94.6 / 89.36 | 94.6 / 89.36 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/pr-context/verification-evidence.ts | extensions/drm-copilot/src/lib/pr-context/verification-evidence.ts | 100 / 97.05 | 100 / 97.05 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/prompt-mode-contract.ts | extensions/drm-copilot/src/lib/prompt-mode-contract.ts | 100 / 97.82 | 100 / 97.82 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/push-down-integration/integration-detect.ts | extensions/drm-copilot/src/lib/push-down-integration/integration-detect.ts | 100 / 99.25 | 100 / 99.25 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/push-down-integration/integration-ecosystems.ts | extensions/drm-copilot/src/lib/push-down-integration/integration-ecosystems.ts | 100 / 95.45 | 100 / 95.45 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/push-down-integration/integration-items.ts | extensions/drm-copilot/src/lib/push-down-integration/integration-items.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/push-down-integration/integration-validate-artifacts.ts | extensions/drm-copilot/src/lib/push-down-integration/integration-validate-artifacts.ts | 100 / 91.89 | 100 / 91.89 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/push-down-integration/integration-validate.ts | extensions/drm-copilot/src/lib/push-down-integration/integration-validate.ts | 100 / 96.36 | 100 / 96.36 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/push-down-integration/workflow-yaml-reader.ts | extensions/drm-copilot/src/lib/push-down-integration/workflow-yaml-reader.ts | 98.45 / 97.67 | 98.45 / 97.67 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/push-down/claude-blast-radius-derive-core.ts | extensions/drm-copilot/src/lib/push-down/claude-blast-radius-derive-core.ts | 100 / 97.5 | 100 / 97.5 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/push-down/claude-blast-radius-derive-manifests.ts | extensions/drm-copilot/src/lib/push-down/claude-blast-radius-derive-manifests.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/push-down/claude-blast-radius-derive.ts | extensions/drm-copilot/src/lib/push-down/claude-blast-radius-derive.ts | 99.34 / 97.29 | 99.34 / 97.29 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/push-down/claude-blast-radius-overlay-demote.ts | extensions/drm-copilot/src/lib/push-down/claude-blast-radius-overlay-demote.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/push-down/claude-blast-radius-overlay.ts | extensions/drm-copilot/src/lib/push-down/claude-blast-radius-overlay.ts | 99.54 / 96 | 99.54 / 96 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/push-down/claude-customizations.ts | extensions/drm-copilot/src/lib/push-down/claude-customizations.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/push-down/claude-exclusion-filter.ts | extensions/drm-copilot/src/lib/push-down/claude-exclusion-filter.ts | 98.81 / 95.55 | 98.81 / 95.55 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/push-down/claude-exclusion-manifest.ts | extensions/drm-copilot/src/lib/push-down/claude-exclusion-manifest.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/push-down/claude-filesystem-adapter.ts | extensions/drm-copilot/src/lib/push-down/claude-filesystem-adapter.ts | 97.59 / 91.54 | 97.59 / 91.54 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/push-down/claude-gitignore-merge.ts | extensions/drm-copilot/src/lib/push-down/claude-gitignore-merge.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/push-down/claude-layer.ts | extensions/drm-copilot/src/lib/push-down/claude-layer.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/push-down/claude-memory-scope.ts | extensions/drm-copilot/src/lib/push-down/claude-memory-scope.ts | 100 / 86.36 | 100 / 86.36 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/push-down/claude-pack-name-translation.ts | extensions/drm-copilot/src/lib/push-down/claude-pack-name-translation.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/push-down/claude-pack-selection.ts | extensions/drm-copilot/src/lib/push-down/claude-pack-selection.ts | 100 / 97.91 | 100 / 97.91 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/push-down/claude-routing-merge.ts | extensions/drm-copilot/src/lib/push-down/claude-routing-merge.ts | 99.35 / 94.44 | 99.35 / 94.44 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/push-down/codex-agents-customizations.ts | extensions/drm-copilot/src/lib/push-down/codex-agents-customizations.ts | 98.56 / 95.83 | 98.56 / 95.83 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/push-down/codex-pack-selection.ts | extensions/drm-copilot/src/lib/push-down/codex-pack-selection.ts | 98.36 / 93.84 | 98.36 / 93.84 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/push-down/copilot-customizations-engine.ts | extensions/drm-copilot/src/lib/push-down/copilot-customizations-engine.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/push-down/copilot-customizations.ts | extensions/drm-copilot/src/lib/push-down/copilot-customizations.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/push-down/filesystem-adapter.ts | extensions/drm-copilot/src/lib/push-down/filesystem-adapter.ts | 98.02 / 90.47 | 98.02 / 90.47 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/push-down/push-down-apply.ts | extensions/drm-copilot/src/lib/push-down/push-down-apply.ts | 100 / 98.3 | 100 / 98.27 | line 0.00, branch -0.03 | PENDING-INTEGRATION (content unchanged, pure rename; drop from the push-down tests of nodes 5 to 16; ED-21) |
| root | extensions/drm-harness/src/lib/push-down/push-down-ci-bundle-sync.ts | extensions/drm-copilot/src/lib/push-down/push-down-ci-bundle-sync.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/push-down/push-down-ci-layer.ts | extensions/drm-copilot/src/lib/push-down/push-down-ci-layer.ts | 100 / 96.66 | 100 / 96.66 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/push-down/push-down-ci-workflows.ts | extensions/drm-copilot/src/lib/push-down/push-down-ci-workflows.ts | 100 / 97.18 | 100 / 97.18 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/push-down/push-down-destination-manifest.ts | extensions/drm-copilot/src/lib/push-down/push-down-destination-manifest.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/push-down/push-down-ecosystem-registry.ts | extensions/drm-copilot/src/lib/push-down/push-down-ecosystem-registry.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/push-down/push-down-harness.ts | extensions/drm-copilot/src/lib/push-down/push-down-harness.ts | 100 / 98.5 | 100 / 98.5 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/push-down/push-down-integration-needed.ts | extensions/drm-copilot/src/lib/push-down/push-down-integration-needed.ts | 100 / 95.55 | 100 / 95.55 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/push-down/push-down-layer.ts | extensions/drm-copilot/src/lib/push-down/push-down-layer.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/push-down/push-down-pack-resolver.ts | extensions/drm-copilot/src/lib/push-down/push-down-pack-resolver.ts | 100 / 96.87 | 100 / 96.87 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/push-down/push-down-pipeline.ts | extensions/drm-copilot/src/lib/push-down/push-down-pipeline.ts | 99.21 / 97.75 | 99.21 / 97.75 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/push-down/push-down-plan-comparator.ts | extensions/drm-copilot/src/lib/push-down/push-down-plan-comparator.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/push-down/push-down-privacy-guard.ts | extensions/drm-copilot/src/lib/push-down/push-down-privacy-guard.ts | 100 / 96.07 | 100 / 96.07 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/push-down/push-down-privacy-lowercase.ts | extensions/drm-copilot/src/lib/push-down/push-down-privacy-lowercase.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/push-down/push-down-privacy-nfc-skip.ts | extensions/drm-copilot/src/lib/push-down/push-down-privacy-nfc-skip.ts | 99.58 / 99 | 99.58 / 99 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/push-down/push-down-report.ts | extensions/drm-copilot/src/lib/push-down/push-down-report.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/push-down/push-down-service-call.ts | extensions/drm-copilot/src/lib/push-down/push-down-service-call.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/push-down/push-down-shared-layer.ts | extensions/drm-copilot/src/lib/push-down/push-down-shared-layer.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/push-down/push-down-write-if-changed.ts | extensions/drm-copilot/src/lib/push-down/push-down-write-if-changed.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/push-down/reference-rewrites.ts | extensions/drm-copilot/src/lib/push-down/reference-rewrites.ts | 99.15 / 94.11 | 99.15 / 94.11 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/resolve/file-prompt-core.ts | extensions/drm-copilot/src/lib/resolve/file-prompt-core.ts | 98.67 / 84 | 98.67 / 84 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/resolve/file-prompt-transforms.ts | extensions/drm-copilot/src/lib/resolve/file-prompt-transforms.ts | 100 / 87.09 | 100 / 87.09 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/resolve/file-prompt-variables.ts | extensions/drm-copilot/src/lib/resolve/file-prompt-variables.ts | 97.35 / 88.88 | 97.35 / 88.88 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/resolve/hard-lock-prompt.ts | extensions/drm-copilot/src/lib/resolve/hard-lock-prompt.ts | 94.33 / 83.58 | 94.33 / 83.58 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/resolve/resolve-prompts-service-call.ts | extensions/drm-copilot/src/lib/resolve/resolve-prompts-service-call.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/string-ordering.ts | extensions/drm-copilot/src/lib/string-ordering.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/subagent-tree/index.ts | extensions/drm-copilot/src/lib/subagent-tree/index.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/subagent-tree/quick-pick-labels.ts | extensions/drm-copilot/src/lib/subagent-tree/quick-pick-labels.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/subagent-tree/session-transcript-resolver.ts | extensions/drm-copilot/src/lib/subagent-tree/session-transcript-resolver.ts | 100 / 85.71 | 100 / 85.71 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/subagent-tree/transcript-parser.ts | extensions/drm-copilot/src/lib/subagent-tree/transcript-parser.ts | 98.44 / 96.42 | 98.44 / 96.42 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/subagent-tree/transcript-scanner.ts | extensions/drm-copilot/src/lib/subagent-tree/transcript-scanner.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/subagent-tree/tree-assembler.ts | extensions/drm-copilot/src/lib/subagent-tree/tree-assembler.ts | 99.45 / 90 | 99.45 / 90 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/subagent-tree/tree-formatter.ts | extensions/drm-copilot/src/lib/subagent-tree/tree-formatter.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/subagent-tree/workspace-encoding.ts | extensions/drm-copilot/src/lib/subagent-tree/workspace-encoding.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/subprocess-runner.ts | extensions/drm-copilot/src/lib/subprocess-runner.ts | 98.65 / 95.45 | 98.65 / 95.45 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/build-validate-orchestration-service-call-input.ts | extensions/drm-copilot/src/lib/validate/build-validate-orchestration-service-call-input.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/codex-discovery-routing.ts | extensions/drm-copilot/src/lib/validate/codex-discovery-routing.ts | 99.2 / 96.66 | 99.2 / 96.66 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/codex-topology-resolver.ts | extensions/drm-copilot/src/lib/validate/codex-topology-resolver.ts | 97.87 / 95.16 | 97.87 / 95.16 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/epic-kickoff-artifact.ts | extensions/drm-copilot/src/lib/validate/epic-kickoff-artifact.ts | 96.35 / 83.16 | 96.35 / 83.16 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/epic-orchestrator-state-core.ts | extensions/drm-copilot/src/lib/validate/epic-orchestrator-state-core.ts | 100 / 96.15 | 100 / 96.15 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/epic-orchestrator-state-launch-binding.ts | extensions/drm-copilot/src/lib/validate/epic-orchestrator-state-launch-binding.ts | 100 / 96.92 | 100 / 96.92 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/epic-orchestrator-state-resolution.ts | extensions/drm-copilot/src/lib/validate/epic-orchestrator-state-resolution.ts | 98.85 / 96.99 | 98.85 / 96.99 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/epic-orchestrator-state-wave-barrier.ts | extensions/drm-copilot/src/lib/validate/epic-orchestrator-state-wave-barrier.ts | 100 / 98.55 | 100 / 98.55 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/epic-planner-git-integrity.ts | extensions/drm-copilot/src/lib/validate/epic-planner-git-integrity.ts | 100 / 97.39 | 100 / 97.39 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/epic-planner-launch-evidence.ts | extensions/drm-copilot/src/lib/validate/epic-planner-launch-evidence.ts | 93.17 / 85.71 | 93.17 / 85.71 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/epic-planner-readiness-integrity.ts | extensions/drm-copilot/src/lib/validate/epic-planner-readiness-integrity.ts | 100 / 97.46 | 100 / 97.46 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/epic-planner-state-core.ts | extensions/drm-copilot/src/lib/validate/epic-planner-state-core.ts | 100 / 96.96 | 100 / 96.96 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/epic-planner-state-planner-worktrees.ts | extensions/drm-copilot/src/lib/validate/epic-planner-state-planner-worktrees.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/epic-wave-computation.ts | extensions/drm-copilot/src/lib/validate/epic-wave-computation.ts | 100 / 94.11 | 100 / 94.11 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/evidence-locations.ts | extensions/drm-copilot/src/lib/validate/evidence-locations.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/json-validator.ts | extensions/drm-copilot/src/lib/validate/json-validator.ts | 89.13 / 84.74 | 89.13 / 84.74 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/orchestration-artifacts.ts | extensions/drm-copilot/src/lib/validate/orchestration-artifacts.ts | 100 / 97.61 | 100 / 97.61 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/orchestration-handoff-authority-service.ts | extensions/drm-copilot/src/lib/validate/orchestration-handoff-authority-service.ts | 98.97 / 91.54 | 98.97 / 91.54 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/orchestration-handoff-checkout-context.ts | extensions/drm-copilot/src/lib/validate/orchestration-handoff-checkout-context.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/orchestration-handoff-contract-support.ts | extensions/drm-copilot/src/lib/validate/orchestration-handoff-contract-support.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/orchestration-handoff-contract.ts | extensions/drm-copilot/src/lib/validate/orchestration-handoff-contract.ts | 98.79 / 90.78 | 98.79 / 90.78 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/orchestration-handoff-materializer-production.ts | extensions/drm-copilot/src/lib/validate/orchestration-handoff-materializer-production.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/orchestration-handoff-materializer-request.ts | extensions/drm-copilot/src/lib/validate/orchestration-handoff-materializer-request.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/orchestration-handoff-materializer-support.ts | extensions/drm-copilot/src/lib/validate/orchestration-handoff-materializer-support.ts | 100 / 95.23 | 100 / 95.23 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/orchestration-handoff-materializer.ts | extensions/drm-copilot/src/lib/validate/orchestration-handoff-materializer.ts | 98.98 / 97.72 | 98.98 / 97.72 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/orchestration-handoff-path-boundary.ts | extensions/drm-copilot/src/lib/validate/orchestration-handoff-path-boundary.ts | 98.64 / 84.74 | 98.64 / 84.74 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/orchestration-handoff-provider-adapters.ts | extensions/drm-copilot/src/lib/validate/orchestration-handoff-provider-adapters.ts | 99.26 / 95.83 | 99.26 / 95.83 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/orchestration-handoff-validation.ts | extensions/drm-copilot/src/lib/validate/orchestration-handoff-validation.ts | 99.19 / 92.59 | 99.19 / 92.59 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/orchestrator-state-blocked-reason.ts | extensions/drm-copilot/src/lib/validate/orchestrator-state-blocked-reason.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/orchestrator-state-child-ci.ts | extensions/drm-copilot/src/lib/validate/orchestrator-state-child-ci.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/orchestrator-state-codex-model-routing.ts | extensions/drm-copilot/src/lib/validate/orchestrator-state-codex-model-routing.ts | 95.7 / 94.35 | 95.7 / 94.35 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/orchestrator-state-codex-topology.ts | extensions/drm-copilot/src/lib/validate/orchestrator-state-codex-topology.ts | 96.28 / 95.09 | 96.28 / 95.09 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/orchestrator-state-completion.ts | extensions/drm-copilot/src/lib/validate/orchestrator-state-completion.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/orchestrator-state-concurrent-review.ts | extensions/drm-copilot/src/lib/validate/orchestrator-state-concurrent-review.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/orchestrator-state-core.ts | extensions/drm-copilot/src/lib/validate/orchestrator-state-core.ts | 98.98 / 96.34 | 98.98 / 96.34 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/orchestrator-state-fast-mode.ts | extensions/drm-copilot/src/lib/validate/orchestrator-state-fast-mode.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/orchestrator-state-feature-folder-record.ts | extensions/drm-copilot/src/lib/validate/orchestrator-state-feature-folder-record.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/orchestrator-state-human-interaction.ts | extensions/drm-copilot/src/lib/validate/orchestrator-state-human-interaction.ts | 96.99 / 91.3 | 96.99 / 91.3 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/orchestrator-state-issue-adoption.ts | extensions/drm-copilot/src/lib/validate/orchestrator-state-issue-adoption.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/orchestrator-state-light-cycle.ts | extensions/drm-copilot/src/lib/validate/orchestrator-state-light-cycle.ts | 100 / 94.44 | 100 / 94.44 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/orchestrator-state-model-routing-existence.ts | extensions/drm-copilot/src/lib/validate/orchestrator-state-model-routing-existence.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/orchestrator-state-preparation-terminal.ts | extensions/drm-copilot/src/lib/validate/orchestrator-state-preparation-terminal.ts | 97.67 / 92 | 97.67 / 92 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/orchestrator-state-promotion-tools.ts | extensions/drm-copilot/src/lib/validate/orchestrator-state-promotion-tools.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/orchestrator-state-remediation-accounting.ts | extensions/drm-copilot/src/lib/validate/orchestrator-state-remediation-accounting.ts | 98.19 / 95.45 | 98.19 / 95.45 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/orchestrator-state-remediation.ts | extensions/drm-copilot/src/lib/validate/orchestrator-state-remediation.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/orchestrator-state-routing.ts | extensions/drm-copilot/src/lib/validate/orchestrator-state-routing.ts | 96.43 / 93.75 | 96.43 / 93.75 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/parallel-kickoff-artifact.ts | extensions/drm-copilot/src/lib/validate/parallel-kickoff-artifact.ts | 100 / 88.79 | 100 / 88.79 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/parallel-orchestrator-state-cohort-barrier.ts | extensions/drm-copilot/src/lib/validate/parallel-orchestrator-state-cohort-barrier.ts | 99.51 / 98.91 | 99.51 / 98.91 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/parallel-orchestrator-state-core.ts | extensions/drm-copilot/src/lib/validate/parallel-orchestrator-state-core.ts | 99.38 / 92.1 | 99.38 / 92.1 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/parallel-planner-state-core.ts | extensions/drm-copilot/src/lib/validate/parallel-planner-state-core.ts | 100 / 97.95 | 100 / 97.95 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/parallel-planner-state-routing.ts | extensions/drm-copilot/src/lib/validate/parallel-planner-state-routing.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/parallel-state-records.ts | extensions/drm-copilot/src/lib/validate/parallel-state-records.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/parallel-state-shared.ts | extensions/drm-copilot/src/lib/validate/parallel-state-shared.ts | 97.58 / 97.47 | 97.58 / 97.47 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/parallel-state-structures.ts | extensions/drm-copilot/src/lib/validate/parallel-state-structures.ts | 100 / 98.29 | 100 / 98.29 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/plan-gate-commands.ts | extensions/drm-copilot/src/lib/validate/plan-gate-commands.ts | 96.2 / 85.86 | 96.2 / 85.86 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/plan-gate-discrimination.ts | extensions/drm-copilot/src/lib/validate/plan-gate-discrimination.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/plan-gate-document.ts | extensions/drm-copilot/src/lib/validate/plan-gate-document.ts | 100 / 95.83 | 100 / 95.83 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/plan-gate-observability.ts | extensions/drm-copilot/src/lib/validate/plan-gate-observability.ts | 98.38 / 91.91 | 98.38 / 91.91 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/plan-gate-rules.ts | extensions/drm-copilot/src/lib/validate/plan-gate-rules.ts | 98.63 / 92.53 | 98.63 / 92.53 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/plan-gate-scratch.ts | extensions/drm-copilot/src/lib/validate/plan-gate-scratch.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/policy-audit-artifact.ts | extensions/drm-copilot/src/lib/validate/policy-audit-artifact.ts | 94.91 / 83.69 | 94.91 / 83.69 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/review-artifacts.ts | extensions/drm-copilot/src/lib/validate/review-artifacts.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/semantic-mcp-identity.ts | extensions/drm-copilot/src/lib/validate/semantic-mcp-identity.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/lib/validate/validate-orchestration-service-call.ts | extensions/drm-copilot/src/lib/validate/validate-orchestration-service-call.ts | 100 / 95 | 100 / 95 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/mcp-additive-index-tool-definitions.ts | extensions/drm-copilot/src/mcp-additive-index-tool-definitions.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/mcp-development-docs-tool-definitions.ts | extensions/drm-copilot/src/mcp-development-docs-tool-definitions.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/mcp-discovery-authority-tool-definitions.ts | extensions/drm-copilot/src/mcp-discovery-authority-tool-definitions.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/mcp-discovery-authorization-gate.ts | extensions/drm-copilot/src/mcp-discovery-authorization-gate.ts | 99.56 / 96.22 | 99.56 / 96.22 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/mcp-discovery-tool-definitions.ts | extensions/drm-copilot/src/mcp-discovery-tool-definitions.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/mcp-docs-tool-definitions.ts | extensions/drm-copilot/src/mcp-docs-tool-definitions.ts | 100 / 93.33 | 100 / 93.33 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/mcp-handlers/additive-index-handlers.ts | extensions/drm-copilot/src/mcp-handlers/additive-index-handlers.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/mcp-handlers/codex-native-converter-handlers.ts | extensions/drm-copilot/src/mcp-handlers/codex-native-converter-handlers.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/mcp-handlers/collect-context-handlers.ts | extensions/drm-copilot/src/mcp-handlers/collect-context-handlers.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/mcp-handlers/development-docs-migration-handler.ts | extensions/drm-copilot/src/mcp-handlers/development-docs-migration-handler.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/mcp-handlers/discovery-handlers.ts | extensions/drm-copilot/src/mcp-handlers/discovery-handlers.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/mcp-handlers/docs-handlers.ts | extensions/drm-copilot/src/mcp-handlers/docs-handlers.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/mcp-handlers/feature-entry-handlers.ts | extensions/drm-copilot/src/mcp-handlers/feature-entry-handlers.ts | 85.71 / 100 | 85.71 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/mcp-handlers/orchestration-handoff-handlers.ts | extensions/drm-copilot/src/mcp-handlers/orchestration-handoff-handlers.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/mcp-handlers/poshqc-handlers.ts | extensions/drm-copilot/src/mcp-handlers/poshqc-handlers.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/mcp-handlers/push-down-handlers.ts | extensions/drm-copilot/src/mcp-handlers/push-down-handlers.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/mcp-handlers/push-down-integration-handlers.ts | extensions/drm-copilot/src/mcp-handlers/push-down-integration-handlers.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/mcp-handlers/render-subagent-tree-handler.ts | extensions/drm-copilot/src/mcp-handlers/render-subagent-tree-handler.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/mcp-handlers/resolve-execute-hard-lock-prompt-handler.ts | extensions/drm-copilot/src/mcp-handlers/resolve-execute-hard-lock-prompt-handler.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/mcp-handlers/template-validation-handlers.ts | extensions/drm-copilot/src/mcp-handlers/template-validation-handlers.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/mcp-provider.ts | extensions/drm-copilot/src/mcp-provider.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/mcp-push-down-integration-tool-definitions.ts | extensions/drm-copilot/src/mcp-push-down-integration-tool-definitions.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/mcp-push-down-schema-properties.ts | extensions/drm-copilot/src/mcp-push-down-schema-properties.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/mcp-repo-automation-tool-definitions-handoff.ts | extensions/drm-copilot/src/mcp-repo-automation-tool-definitions-handoff.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/mcp-repo-automation-tool-definitions-poshqc.ts | extensions/drm-copilot/src/mcp-repo-automation-tool-definitions-poshqc.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/mcp-repo-automation-tool-definitions.ts | extensions/drm-copilot/src/mcp-repo-automation-tool-definitions.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/mcp-server.ts | extensions/drm-copilot/src/mcp-server.ts | 88.37 / 82.35 | 88.37 / 82.35 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/mcp-tool-definitions.ts | extensions/drm-copilot/src/mcp-tool-definitions.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/mcp-tool-inputs-development-docs.ts | extensions/drm-copilot/src/mcp-tool-inputs-development-docs.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/mcp-tool-inputs-discovery-authority.ts | extensions/drm-copilot/src/mcp-tool-inputs-discovery-authority.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/mcp-tool-inputs-discovery-shared.ts | extensions/drm-copilot/src/mcp-tool-inputs-discovery-shared.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/mcp-tool-inputs-discovery.ts | extensions/drm-copilot/src/mcp-tool-inputs-discovery.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/mcp-tool-inputs-docs-grammar.ts | extensions/drm-copilot/src/mcp-tool-inputs-docs-grammar.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/mcp-tool-inputs-docs-ledger-batch.ts | extensions/drm-copilot/src/mcp-tool-inputs-docs-ledger-batch.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/mcp-tool-inputs-docs.ts | extensions/drm-copilot/src/mcp-tool-inputs-docs.ts | 99.5 / 99.02 | 99.5 / 99.02 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/mcp-tool-inputs-potential-to-issue.ts | extensions/drm-copilot/src/mcp-tool-inputs-potential-to-issue.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/mcp-tool-inputs-push-down-integration.ts | extensions/drm-copilot/src/mcp-tool-inputs-push-down-integration.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/mcp-tool-inputs-push-down.ts | extensions/drm-copilot/src/mcp-tool-inputs-push-down.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/mcp-tool-inputs-subagent-tree.ts | extensions/drm-copilot/src/mcp-tool-inputs-subagent-tree.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/mcp-tool-inputs.ts | extensions/drm-copilot/src/mcp-tool-inputs.ts | 94.98 / 95 | 94.98 / 95 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/mcp-tools.ts | extensions/drm-copilot/src/mcp-tools.ts | 97.44 / 93.63 | 97.44 / 93.63 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/migrate-development-docs-cli.ts | extensions/drm-copilot/src/migrate-development-docs-cli.ts | 96.5 / 95.12 | 96.5 / 95.12 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/policy-audit-template-assets.ts | extensions/drm-copilot/src/policy-audit-template-assets.ts | 97.29 / 75 | 97.29 / 75 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/poshqc-command-registration.ts | extensions/drm-copilot/src/poshqc-command-registration.ts | 94.27 / 85.71 | 94.27 / 85.71 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/poshqc-folder-picker.ts | extensions/drm-copilot/src/poshqc-folder-picker.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/poshqc-scan-config.ts | extensions/drm-copilot/src/poshqc-scan-config.ts | 96.49 / 88.57 | 96.49 / 88.57 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/poshqc-terminal-output.ts | extensions/drm-copilot/src/poshqc-terminal-output.ts | 99.29 / 100 | 99.29 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/pr-context-branches.ts | extensions/drm-copilot/src/pr-context-branches.ts | 81.49 / 70.58 | 81.49 / 70.58 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/push-down-command-support.ts | extensions/drm-copilot/src/push-down-command-support.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/remove-worktrees-runner.ts | extensions/drm-copilot/src/remove-worktrees-runner.ts | 96.03 / 84.37 | 96.03 / 84.37 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/remove-worktrees.ts | extensions/drm-copilot/src/remove-worktrees.ts | 99 / 90 | 99 / 90 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/repo-automation-args.ts | extensions/drm-copilot/src/repo-automation-args.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/repo-automation-command-registration-admin.ts | extensions/drm-copilot/src/repo-automation-command-registration-admin.ts | 98.17 / 90 | 91.11 / 81.66 | line -7.06, branch -8.34 | PENDING-INTEGRATION (drop from the push-down handler tests excluded or failing as nodes 5 to 16; ED-21) |
| root | extensions/drm-harness/src/repo-automation-command-registration-feature-workflows.ts | extensions/drm-copilot/src/repo-automation-command-registration-feature-workflows.ts | 100 / 98.14 | 100 / 98.14 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/repo-automation-command-registration.ts | extensions/drm-copilot/src/repo-automation-command-registration.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/repo-automation-execute-discovery.ts | extensions/drm-copilot/src/repo-automation-execute-discovery.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/repo-automation-execute-docs.ts | extensions/drm-copilot/src/repo-automation-execute-docs.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/repo-automation-execute-script.ts | extensions/drm-copilot/src/repo-automation-execute-script.ts | 100 / 77.77 | 100 / 77.77 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/repo-automation-service-discovery-agent.ts | extensions/drm-copilot/src/repo-automation-service-discovery-agent.ts | 92.85 / 91.66 | 92.85 / 91.66 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/repo-automation-service-discovery-identity.ts | extensions/drm-copilot/src/repo-automation-service-discovery-identity.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/repo-automation-service-discovery.ts | extensions/drm-copilot/src/repo-automation-service-discovery.ts | 99.17 / 94.64 | 99.17 / 94.64 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/repo-automation-service-push-down-integration.ts | extensions/drm-copilot/src/repo-automation-service-push-down-integration.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/repo-automation-service-push-down.ts | extensions/drm-copilot/src/repo-automation-service-push-down.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/repo-automation-service-subagent-tree.ts | extensions/drm-copilot/src/repo-automation-service-subagent-tree.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/repo-automation-service-support.ts | extensions/drm-copilot/src/repo-automation-service-support.ts | 100 / 50 | 100 / 50 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/repo-automation-service-workflows.ts | extensions/drm-copilot/src/repo-automation-service-workflows.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/repo-automation-service.ts | extensions/drm-copilot/src/repo-automation-service.ts | 100 / 96.36 | 100 / 96.36 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/repo-automation-tool-names.ts | extensions/drm-copilot/src/repo-automation-tool-names.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/runtime-detection.ts | extensions/drm-copilot/src/runtime-detection.ts | 95.05 / 84.74 | 95.05 / 84.74 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/subagent-tree-command.ts | extensions/drm-copilot/src/subagent-tree-command.ts | 100 / 95.65 | 100 / 95.65 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/terminal-writer.ts | extensions/drm-copilot/src/terminal-writer.ts | 99 / 100 | 99 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/tools/generate-privacy-lowercase-data.ts | extensions/drm-copilot/src/tools/generate-privacy-lowercase-data.ts | 98.98 / 95.23 | 98.98 / 95.23 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/tools/sync-ci-workflow-bundle.ts | extensions/drm-copilot/src/tools/sync-ci-workflow-bundle.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/workflow-command-arguments.ts | extensions/drm-copilot/src/workflow-command-arguments.ts | 92.11 / 90 | 92.11 / 90 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/workflow-command-invocations.ts | extensions/drm-copilot/src/workflow-command-invocations.ts | 99.28 / 95.74 | 99.28 / 95.74 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/src/worktree-session-launch.ts | extensions/drm-copilot/src/worktree-session-launch.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/test/collect-commit-context-test-support.ts | extensions/drm-copilot/test/collect-commit-context-test-support.ts | 97.36 / 89.18 | 97.36 / 89.18 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/test/discovery-authorization-test-support.ts | extensions/drm-copilot/test/discovery-authorization-test-support.ts | 97.93 / 96.87 | 97.93 / 96.87 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/test/discovery-capabilities-test-support.ts | extensions/drm-copilot/test/discovery-capabilities-test-support.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/test/discovery-finalization-test-support.ts | extensions/drm-copilot/test/discovery-finalization-test-support.ts | 98.41 / 84.61 | 98.41 / 84.61 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/test/discovery-grant-test-support.ts | extensions/drm-copilot/test/discovery-grant-test-support.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/test/discovery-invocation-test-support.ts | extensions/drm-copilot/test/discovery-invocation-test-support.ts | 98.31 / 93.75 | 98.31 / 93.75 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/test/discovery-store-test-helpers.ts | extensions/drm-copilot/test/discovery-store-test-helpers.ts | 98 / 95.65 | 98 / 95.65 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/test/discovery-test-helpers.ts | extensions/drm-copilot/test/discovery-test-helpers.ts | 97.12 / 87.5 | 97.12 / 87.5 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/test/extension-potential-to-issue-test-support.ts | extensions/drm-copilot/test/extension-potential-to-issue-test-support.ts | 99.29 / 87.5 | 99.29 / 87.5 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/test/extension-test-harness.ts | extensions/drm-copilot/test/extension-test-harness.ts | 94.14 / 76.05 | 92.01 / 85.71 | line -2.13, branch 9.66 | N/A (test support file, not production; measured only because the root config has no collectCoverageFrom) |
| root | extensions/drm-harness/test/legacy-identity/activation-test-doubles.ts | (new) | - | 100 / 100 | new file, judged against 85 line / 75 branch | PASS |
| root | extensions/drm-harness/test/lib/additive-index/additive-index-fakes.ts | extensions/drm-copilot/test/lib/additive-index/additive-index-fakes.ts | 90.71 / 90.32 | 90.71 / 90.32 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/test/lib/codex-native-converter/in-memory-file-system.ts | extensions/drm-copilot/test/lib/codex-native-converter/in-memory-file-system.ts | 71.91 / 90.9 | 71.91 / 90.9 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/test/lib/collect-commit-context.test-helpers.ts | extensions/drm-copilot/test/lib/collect-commit-context.test-helpers.ts | 90.83 / 84.61 | 90.83 / 84.61 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/test/lib/development-docs-migration/migration-test-fakes.ts | extensions/drm-copilot/test/lib/development-docs-migration/migration-test-fakes.ts | 84.69 / 86.2 | 84.69 / 86.2 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/test/lib/new-active-feature-folder/fakes.ts | extensions/drm-copilot/test/lib/new-active-feature-folder/fakes.ts | 97.75 / 90.32 | 97.75 / 90.32 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/test/lib/potential-to-issue/potential-to-issue-service-call-test-support.ts | extensions/drm-copilot/test/lib/potential-to-issue/potential-to-issue-service-call-test-support.ts | 99.37 / 90.9 | 99.37 / 90.9 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/test/lib/potential-to-issue/promotion-test-support.ts | extensions/drm-copilot/test/lib/potential-to-issue/promotion-test-support.ts | 96.9 / 79.31 | 96.9 / 79.31 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/test/lib/pr-context/tree-file-system.ts | extensions/drm-copilot/test/lib/pr-context/tree-file-system.ts | 98.03 / 94.28 | 98.03 / 94.28 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/test/lib/push-down-integration/integration-test-helpers.ts | extensions/drm-copilot/test/lib/push-down-integration/integration-test-helpers.ts | 97.91 / 100 | 97.91 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/test/lib/push-down/ci-bundle-resource.test-helpers.ts | extensions/drm-copilot/test/lib/push-down/ci-bundle-resource.test-helpers.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/test/lib/push-down/config-carriage.test-helpers.ts | extensions/drm-copilot/test/lib/push-down/config-carriage.test-helpers.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/test/lib/push-down/push-down-ci-contract.test-helpers.ts | extensions/drm-copilot/test/lib/push-down/push-down-ci-contract.test-helpers.ts | 94.6 / 85.71 | 94.6 / 85.71 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/test/lib/push-down/push-down-pipeline.test-helpers.ts | extensions/drm-copilot/test/lib/push-down/push-down-pipeline.test-helpers.ts | 96.78 / 94.44 | 96.78 / 94.44 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/test/lib/push-down/push-down.test-helpers.ts | extensions/drm-copilot/test/lib/push-down/push-down.test-helpers.ts | 97.72 / 90 | 97.72 / 90 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/test/lib/push-down/real-bundle-filesystem.test-helpers.ts | extensions/drm-copilot/test/lib/push-down/real-bundle-filesystem.test-helpers.ts | 71.37 / 96.87 | 71.37 / 96.87 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/test/lib/push-down/seeded-random.test-helpers.ts | extensions/drm-copilot/test/lib/push-down/seeded-random.test-helpers.ts | 93.75 / 81.81 | 93.75 / 81.81 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/test/lib/subagent-tree/in-memory-file-system.ts | extensions/drm-copilot/test/lib/subagent-tree/in-memory-file-system.ts | 88.72 / 85.18 | 88.72 / 85.18 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/test/lib/validate/epic-planner-launch-evidence-test-support.ts | extensions/drm-copilot/test/lib/validate/epic-planner-launch-evidence-test-support.ts | 92.92 / 81.25 | 92.92 / 81.25 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/test/lib/validate/orchestration-handoff-authority-service-test-support.ts | extensions/drm-copilot/test/lib/validate/orchestration-handoff-authority-service-test-support.ts | 98.88 / 94.11 | 98.88 / 94.11 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/test/lib/validate/orchestration-handoff-materializer-test-support.ts | extensions/drm-copilot/test/lib/validate/orchestration-handoff-materializer-test-support.ts | 98.76 / 95.45 | 98.76 / 95.45 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/test/lib/validate/parallel-kickoff-fixtures.ts | extensions/drm-copilot/test/lib/validate/parallel-kickoff-fixtures.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/test/lib/validate/parallel-state-test-support.ts | extensions/drm-copilot/test/lib/validate/parallel-state-test-support.ts | 97.51 / 78.57 | 97.51 / 78.57 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/test/mcp-server-test-service.ts | extensions/drm-copilot/test/mcp-server-test-service.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/test/new-active-feature-folder-fs-harness.ts | extensions/drm-copilot/test/new-active-feature-folder-fs-harness.ts | 89.84 / 78.12 | 89.84 / 78.12 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/test/repo-automation-service-discovery-test-support.ts | extensions/drm-copilot/test/repo-automation-service-discovery-test-support.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/test/runtime-test-helpers.ts | extensions/drm-copilot/test/runtime-test-helpers.ts | 100 / 83.78 | 100 / 83.78 | line 0.00, branch 0.00 | PASS |
| root | extensions/drm-harness/test/subagent-tree-command-test-support.ts | extensions/drm-copilot/test/subagent-tree-command-test-support.ts | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | jest.config.cjs | jest.config.cjs | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| root | packages/mcp-server/prepack.cjs | packages/mcp-server/prepack.cjs | 91.94 / 94.73 | 91.94 / 94.73 | line 0.00, branch 0.00 | PASS |
| py | scripts/dev_tools/_epic_orchestrator_state_wave_barrier.py | scripts/dev_tools/_epic_orchestrator_state_wave_barrier.py | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| py | scripts/dev_tools/_orchestrator_state_light_cycle.py | scripts/dev_tools/_orchestrator_state_light_cycle.py | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| py | scripts/dev_tools/_orchestrator_state_promotion_tools.py | scripts/dev_tools/_orchestrator_state_promotion_tools.py | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| py | scripts/dev_tools/generate_codex_agent_variants.py | scripts/dev_tools/generate_codex_agent_variants.py | 95.28 / 90.91 | 95.28 / 90.91 | line 0.00, branch 0.00 | PASS |
| py | scripts/dev_tools/push_down_claude_blast_radius_derive.py | scripts/dev_tools/push_down_claude_blast_radius_derive.py | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| py | scripts/dev_tools/push_down_claude_blast_radius_derive_core.py | scripts/dev_tools/push_down_claude_blast_radius_derive_core.py | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| py | scripts/dev_tools/push_down_claude_blast_radius_derive_manifests.py | scripts/dev_tools/push_down_claude_blast_radius_derive_manifests.py | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| py | scripts/dev_tools/push_down_claude_blast_radius_overlay.py | scripts/dev_tools/push_down_claude_blast_radius_overlay.py | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| py | scripts/dev_tools/push_down_claude_customizations.py | scripts/dev_tools/push_down_claude_customizations.py | 93.67 / 87.5 | 93.67 / 87.5 | line 0.00, branch 0.00 | PASS |
| py | scripts/dev_tools/push_down_claude_destination_writes.py | scripts/dev_tools/push_down_claude_destination_writes.py | 99.01 / 92.86 | 99.01 / 92.86 | line 0.00, branch 0.00 | PASS |
| py | scripts/dev_tools/push_down_claude_gitignore_merge.py | scripts/dev_tools/push_down_claude_gitignore_merge.py | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| py | scripts/dev_tools/push_down_claude_routing_merge.py | scripts/dev_tools/push_down_claude_routing_merge.py | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| py | scripts/dev_tools/push_down_codex_and_agents_customizations.py | scripts/dev_tools/push_down_codex_and_agents_customizations.py | 98.2 / 88.89 | 98.2 / 88.89 | line 0.00, branch 0.00 | PASS |
| py | scripts/dev_tools/quality_tiers_contract.py | scripts/dev_tools/quality_tiers_contract.py | 100 / 100 | 100 / 100 | line 0.00, branch 0.00 | PASS |
| py | scripts/dev_tools/skill_bundle_contract.py | scripts/dev_tools/skill_bundle_contract.py | 96.45 / 95 | 96.45 / 95 | line 0.00, branch 0.00 | PASS |
| py | scripts/dev_tools/skill_bundle_contract_cli.py | scripts/dev_tools/skill_bundle_contract_cli.py | 93.1 / 77.27 | 93.1 / 77.27 | line 0.00, branch 0.00 | PASS |
| ps | .claude/hooks/docs-role-contract.ps1 | .claude/hooks/docs-role-contract.ps1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/hooks/enforce-docs-role-write-scope.ps1 | .claude/hooks/enforce-docs-role-write-scope.ps1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/hooks/enforce-epic-merge-gate-release.ps1 | .claude/hooks/enforce-epic-merge-gate-release.ps1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/hooks/enforce-epic-merge-gate-resolution.ps1 | .claude/hooks/enforce-epic-merge-gate-resolution.ps1 | 93.62 | 93.62 | line 0.00, branch n/a | PASS |
| ps | .claude/hooks/enforce-epic-worktree-removal-gate-resolution.ps1 | .claude/hooks/enforce-epic-worktree-removal-gate-resolution.ps1 | 96.55 | 96.55 | line 0.00, branch n/a | PASS |
| ps | .claude/hooks/enforce-model-routing-receipt-docs.ps1 | .claude/hooks/enforce-model-routing-receipt-docs.ps1 | 95.06 | 95.06 | line 0.00, branch n/a | PASS |
| ps | .claude/hooks/enforce-model-routing-receipt-parallel.ps1 | .claude/hooks/enforce-model-routing-receipt-parallel.ps1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/hooks/enforce-model-routing-receipt-release.ps1 | .claude/hooks/enforce-model-routing-receipt-release.ps1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/hooks/enforce-orchestration-preimplementation-gate-bookkeeping.ps1 | .claude/hooks/enforce-orchestration-preimplementation-gate-bookkeeping.ps1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/hooks/enforce-orchestration-preimplementation-gate-child-recovery.ps1 | .claude/hooks/enforce-orchestration-preimplementation-gate-child-recovery.ps1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/hooks/enforce-orchestration-preimplementation-gate-commands.ps1 | .claude/hooks/enforce-orchestration-preimplementation-gate-commands.ps1 | 99 | 99 | line 0.00, branch n/a | PASS |
| ps | .claude/hooks/enforce-orchestration-preimplementation-gate-epic-scope.ps1 | .claude/hooks/enforce-orchestration-preimplementation-gate-epic-scope.ps1 | 98.01 | 98.01 | line 0.00, branch n/a | PASS |
| ps | .claude/hooks/enforce-orchestration-preimplementation-gate-parallel-records.ps1 | .claude/hooks/enforce-orchestration-preimplementation-gate-parallel-records.ps1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/hooks/enforce-orchestration-preimplementation-gate-release-receipt.ps1 | .claude/hooks/enforce-orchestration-preimplementation-gate-release-receipt.ps1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/hooks/enforce-orchestration-preimplementation-gate-release.ps1 | .claude/hooks/enforce-orchestration-preimplementation-gate-release.ps1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/hooks/enforce-owner-directive-pass-down.ps1 | .claude/hooks/enforce-owner-directive-pass-down.ps1 | 91.41 | 91.41 | line 0.00, branch n/a | PASS |
| ps | .claude/hooks/enforce-pr-author-skill.artifact-root.ps1 | .claude/hooks/enforce-pr-author-skill.artifact-root.ps1 | 96.97 | 96.97 | line 0.00, branch n/a | PASS |
| ps | .claude/hooks/enforce-pr-author-skill.cleanup.ps1 | .claude/hooks/enforce-pr-author-skill.cleanup.ps1 | 98.63 | 98.63 | line 0.00, branch n/a | PASS |
| ps | .claude/hooks/enforce-pr-author-skill.current-branch.ps1 | .claude/hooks/enforce-pr-author-skill.current-branch.ps1 | 95.45 | 95.45 | line 0.00, branch n/a | PASS |
| ps | .claude/hooks/enforce-pr-author-skill.docs-only.ps1 | .claude/hooks/enforce-pr-author-skill.docs-only.ps1 | 98.18 | 98.18 | line 0.00, branch n/a | PASS |
| ps | .claude/hooks/enforce-pr-author-skill.release.ps1 | .claude/hooks/enforce-pr-author-skill.release.ps1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/hooks/enforce-worktree-removal-gate-planner.ps1 | .claude/hooks/enforce-worktree-removal-gate-planner.ps1 | 93.88 | 93.88 | line 0.00, branch n/a | PASS |
| ps | .claude/hooks/hook-cleanup-context.ps1 | .claude/hooks/hook-cleanup-context.ps1 | 97.96 | 97.96 | line 0.00, branch n/a | PASS |
| ps | .claude/hooks/hook-epic-bound-child.ps1 | .claude/hooks/hook-epic-bound-child.ps1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/hooks/hook-epic-fan-in.ps1 | .claude/hooks/hook-epic-fan-in.ps1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/hooks/hook-parallel-records-context.ps1 | .claude/hooks/hook-parallel-records-context.ps1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/hooks/hook-release-allowance-context.ps1 | .claude/hooks/hook-release-allowance-context.ps1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/hooks/hook-release-pull-request-context.ps1 | .claude/hooks/hook-release-pull-request-context.ps1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/hooks/owner-directive-pass-down-target.ps1 | .claude/hooks/owner-directive-pass-down-target.ps1 | 92.5 | 92.5 | line 0.00, branch n/a | PASS |
| ps | .claude/hooks/subagentstop-envelope.ps1 | .claude/hooks/subagentstop-envelope.ps1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/hooks/subagentstop-target-worktree.ps1 | .claude/hooks/subagentstop-target-worktree.ps1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/hooks/validate-docs-role-output.ps1 | .claude/hooks/validate-docs-role-output.ps1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/hooks/validate-feature-review-coverage-freshness.ps1 | .claude/hooks/validate-feature-review-coverage-freshness.ps1 | 98.73 | 98.73 | line 0.00, branch n/a | PASS |
| ps | .claude/hooks/validate-orchestrator-output-owner-pass-down.ps1 | .claude/hooks/validate-orchestrator-output-owner-pass-down.ps1 | 94.7 | 94.7 | line 0.00, branch n/a | PASS |
| ps | .claude/hooks/validate-orchestrator-output-target.ps1 | .claude/hooks/validate-orchestrator-output-target.ps1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/child-recovery/ChildWorktreeRecovery.psm1 | .claude/lib/child-recovery/ChildWorktreeRecovery.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/child-recovery/Invoke-ChildWorktreeRecovery.ps1 | .claude/lib/child-recovery/Invoke-ChildWorktreeRecovery.ps1 | 94.12 | 94.12 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/cleanup-manifest/CleanupWorktreeManifest.psm1 | .claude/lib/cleanup-manifest/CleanupWorktreeManifest.psm1 | 91.3 | 91.3 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/development-docs/DevelopmentDocsRoot.psm1 | .claude/lib/development-docs/DevelopmentDocsRoot.psm1 | 97.09 | 97.09 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/discovery-validation/DiscoveryAuthority.psm1 | .claude/lib/discovery-validation/DiscoveryAuthority.psm1 | 94.56 | 94.56 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/discovery-validation/DiscoveryEncoding.psm1 | .claude/lib/discovery-validation/DiscoveryEncoding.psm1 | 95.65 | 95.65 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsAnalyzerArchitecture.psm1 | .claude/lib/docs/DocsAnalyzerArchitecture.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsAnalyzerConfigFiles.psm1 | .claude/lib/docs/DocsAnalyzerConfigFiles.psm1 | 99.25 | 99.25 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsAnalyzerDotnetApi.psm1 | .claude/lib/docs/DocsAnalyzerDotnetApi.psm1 | 98.2 | 98.2 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsAnalyzerDotnetConfig.psm1 | .claude/lib/docs/DocsAnalyzerDotnetConfig.psm1 | 99.06 | 99.06 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsAnalyzerDotnetHttp.psm1 | .claude/lib/docs/DocsAnalyzerDotnetHttp.psm1 | 99.45 | 99.45 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsAnalyzerExtensionImport.psm1 | .claude/lib/docs/DocsAnalyzerExtensionImport.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsAnalyzerPythonApi.psm1 | .claude/lib/docs/DocsAnalyzerPythonApi.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsAnalyzerPythonCli.psm1 | .claude/lib/docs/DocsAnalyzerPythonCli.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsAnalyzerPythonHttp.psm1 | .claude/lib/docs/DocsAnalyzerPythonHttp.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsAnalyzerPythonNative.psm1 | .claude/lib/docs/DocsAnalyzerPythonNative.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsAnalyzerRegistry.psm1 | .claude/lib/docs/DocsAnalyzerRegistry.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsAnalyzerTypeScriptCli.psm1 | .claude/lib/docs/DocsAnalyzerTypeScriptCli.psm1 | 95.09 | 95.09 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsAnalyzerTypeScriptExports.psm1 | .claude/lib/docs/DocsAnalyzerTypeScriptExports.psm1 | 96.58 | 96.58 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsAnalyzerTypeScriptHttp.psm1 | .claude/lib/docs/DocsAnalyzerTypeScriptHttp.psm1 | 95.12 | 95.12 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsCSharpMember.psm1 | .claude/lib/docs/DocsCSharpMember.psm1 | 99.13 | 99.13 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsCSharpSyntax.psm1 | .claude/lib/docs/DocsCSharpSyntax.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsCSharpTokens.psm1 | .claude/lib/docs/DocsCSharpTokens.psm1 | 92.71 | 92.71 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsCompleteGate.psm1 | .claude/lib/docs/DocsCompleteGate.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsCoverageReport.psm1 | .claude/lib/docs/DocsCoverageReport.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsEvidencePins.psm1 | .claude/lib/docs/DocsEvidencePins.psm1 | 96.84 | 96.84 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsExtensionShape.psm1 | .claude/lib/docs/DocsExtensionShape.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsFamilyCheck.psm1 | .claude/lib/docs/DocsFamilyCheck.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsFinding.psm1 | .claude/lib/docs/DocsFinding.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsInventory.psm1 | .claude/lib/docs/DocsInventory.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsInventorySnapshot.psm1 | .claude/lib/docs/DocsInventorySnapshot.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsJson.psm1 | .claude/lib/docs/DocsJson.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsJsonSchemaKeys.psm1 | .claude/lib/docs/DocsJsonSchemaKeys.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsLedger.psm1 | .claude/lib/docs/DocsLedger.psm1 | 98.27 | 98.27 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsLedgerBatch.psm1 | .claude/lib/docs/DocsLedgerBatch.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsLedgerBindRefs.psm1 | .claude/lib/docs/DocsLedgerBindRefs.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsLedgerCommands.psm1 | .claude/lib/docs/DocsLedgerCommands.psm1 | 99.7 | 99.7 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsLedgerMutation.psm1 | .claude/lib/docs/DocsLedgerMutation.psm1 | 98.39 | 98.39 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsLedgerRules.psm1 | .claude/lib/docs/DocsLedgerRules.psm1 | 98.95 | 98.95 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsPageCheck.psm1 | .claude/lib/docs/DocsPageCheck.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsPageDiataxis.psm1 | .claude/lib/docs/DocsPageDiataxis.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsPageFrontMatter.psm1 | .claude/lib/docs/DocsPageFrontMatter.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsPageLinks.psm1 | .claude/lib/docs/DocsPageLinks.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsPageMarkdown.psm1 | .claude/lib/docs/DocsPageMarkdown.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsPageMetadata.psm1 | .claude/lib/docs/DocsPageMetadata.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsPageOrphans.psm1 | .claude/lib/docs/DocsPageOrphans.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsPagePlaceholder.psm1 | .claude/lib/docs/DocsPagePlaceholder.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsParity.psm1 | .claude/lib/docs/DocsParity.psm1 | 98.92 | 98.92 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsProfile.psm1 | .claude/lib/docs/DocsProfile.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsProfileCommands.psm1 | .claude/lib/docs/DocsProfileCommands.psm1 | 97.87 | 97.87 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsProfileFamilies.psm1 | .claude/lib/docs/DocsProfileFamilies.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsProfileSourceRoot.psm1 | .claude/lib/docs/DocsProfileSourceRoot.psm1 | 97.83 | 97.83 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsPythonBindings.psm1 | .claude/lib/docs/DocsPythonBindings.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsPythonCliArgparse.psm1 | .claude/lib/docs/DocsPythonCliArgparse.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsPythonCliClick.psm1 | .claude/lib/docs/DocsPythonCliClick.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsPythonCliTyper.psm1 | .claude/lib/docs/DocsPythonCliTyper.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsPythonHttpSites.psm1 | .claude/lib/docs/DocsPythonHttpSites.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsPythonNativeProtocol.psm1 | .claude/lib/docs/DocsPythonNativeProtocol.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsPythonSyntax.psm1 | .claude/lib/docs/DocsPythonSyntax.psm1 | 99.45 | 99.45 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsPythonTokens.psm1 | .claude/lib/docs/DocsPythonTokens.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsReceipt.psm1 | .claude/lib/docs/DocsReceipt.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsReceiptRevision.psm1 | .claude/lib/docs/DocsReceiptRevision.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsReferenceFrontMatter.psm1 | .claude/lib/docs/DocsReferenceFrontMatter.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsReferenceMarkers.psm1 | .claude/lib/docs/DocsReferenceMarkers.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsReferencePlan.psm1 | .claude/lib/docs/DocsReferencePlan.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsReferenceRender.psm1 | .claude/lib/docs/DocsReferenceRender.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsReferenceReport.psm1 | .claude/lib/docs/DocsReferenceReport.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsReferenceSplit.psm1 | .claude/lib/docs/DocsReferenceSplit.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsReferenceWriter.psm1 | .claude/lib/docs/DocsReferenceWriter.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsReviewCadence.psm1 | .claude/lib/docs/DocsReviewCadence.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsScannerCommon.psm1 | .claude/lib/docs/DocsScannerCommon.psm1 | 98.34 | 98.34 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsSchema.psm1 | .claude/lib/docs/DocsSchema.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsSchemaWalk.psm1 | .claude/lib/docs/DocsSchemaWalk.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsSourceText.psm1 | .claude/lib/docs/DocsSourceText.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsStaleness.psm1 | .claude/lib/docs/DocsStaleness.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsSurface.psm1 | .claude/lib/docs/DocsSurface.psm1 | 99.24 | 99.24 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsSurfaceDelta.psm1 | .claude/lib/docs/DocsSurfaceDelta.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsSurfaceDeltaCommands.psm1 | .claude/lib/docs/DocsSurfaceDeltaCommands.psm1 | 97.33 | 97.33 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsTomlKeys.psm1 | .claude/lib/docs/DocsTomlKeys.psm1 | 99.46 | 99.46 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsTypeScriptCliSupport.psm1 | .claude/lib/docs/DocsTypeScriptCliSupport.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsTypeScriptHttpDeclaration.psm1 | .claude/lib/docs/DocsTypeScriptHttpDeclaration.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsTypeScriptHttpSupport.psm1 | .claude/lib/docs/DocsTypeScriptHttpSupport.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsTypeScriptSyntax.psm1 | .claude/lib/docs/DocsTypeScriptSyntax.psm1 | 99.07 | 99.07 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsTypeScriptTokens.psm1 | .claude/lib/docs/DocsTypeScriptTokens.psm1 | 97.05 | 97.05 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsValidateCommands.psm1 | .claude/lib/docs/DocsValidateCommands.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsValidation.psm1 | .claude/lib/docs/DocsValidation.psm1 | 98.8 | 98.8 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/DocsYamlKeys.psm1 | .claude/lib/docs/DocsYamlKeys.psm1 | 99.35 | 99.35 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/docs/Invoke-DocsCommand.ps1 | .claude/lib/docs/Invoke-DocsCommand.ps1 | 91.08 | 91.08 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/epic-wave/EpicCrossDependency.psm1 | .claude/lib/epic-wave/EpicCrossDependency.psm1 | 98.09 | 98.09 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/epic-wave/EpicWave.psm1 | .claude/lib/epic-wave/EpicWave.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/hook-payload/HookPayload.psm1 | .claude/lib/hook-payload/HookPayload.psm1 | 98.08 | 98.08 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | .claude/lib/worktree-resolution/AgentTargetWorktree.psm1 | 98.77 | 98.77 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/worktree-resolution/EpicScopeReadiness.psm1 | .claude/lib/worktree-resolution/EpicScopeReadiness.psm1 | 98 | 98 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/worktree-resolution/EpicScopeResolution.psm1 | .claude/lib/worktree-resolution/EpicScopeResolution.psm1 | 94.64 | 94.64 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/worktree-resolution/HookTargetWorktree.psm1 | .claude/lib/worktree-resolution/HookTargetWorktree.psm1 | 99.35 | 99.35 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/worktree-resolution/WorktreeResolution.psm1 | .claude/lib/worktree-resolution/WorktreeResolution.psm1 | 98.65 | 98.65 | line 0.00, branch n/a | PASS |
| ps | .claude/lib/worktree-resolution/WorktreeTargetResolution.psm1 | .claude/lib/worktree-resolution/WorktreeTargetResolution.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .codex/hooks/agent-target-worktree.ps1 | .codex/hooks/agent-target-worktree.ps1 | 98.72 | 98.72 | line 0.00, branch n/a | PASS |
| ps | .codex/hooks/enforce-epic-merge-gate-release.ps1 | .codex/hooks/enforce-epic-merge-gate-release.ps1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .codex/hooks/enforce-epic-worktree-removal-gate-planner.ps1 | .codex/hooks/enforce-epic-worktree-removal-gate-planner.ps1 | 93.33 | 93.33 | line 0.00, branch n/a | PASS |
| ps | .codex/hooks/enforce-orchestration-preimplementation-gate-bookkeeping.ps1 | .codex/hooks/enforce-orchestration-preimplementation-gate-bookkeeping.ps1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .codex/hooks/enforce-orchestration-preimplementation-gate-commands.ps1 | .codex/hooks/enforce-orchestration-preimplementation-gate-commands.ps1 | 99 | 99 | line 0.00, branch n/a | PASS |
| ps | .codex/hooks/enforce-orchestration-preimplementation-gate-epic-resolution.ps1 | .codex/hooks/enforce-orchestration-preimplementation-gate-epic-resolution.ps1 | 95.92 | 95.92 | line 0.00, branch n/a | PASS |
| ps | .codex/hooks/enforce-orchestration-preimplementation-gate-epic-scope.ps1 | .codex/hooks/enforce-orchestration-preimplementation-gate-epic-scope.ps1 | 98.12 | 98.12 | line 0.00, branch n/a | PASS |
| ps | .codex/hooks/enforce-orchestration-preimplementation-gate-release.ps1 | .codex/hooks/enforce-orchestration-preimplementation-gate-release.ps1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .codex/hooks/feature-review-coverage-target.ps1 | .codex/hooks/feature-review-coverage-target.ps1 | 98.81 | 98.81 | line 0.00, branch n/a | PASS |
| ps | .codex/hooks/hook-cleanup-context.ps1 | .codex/hooks/hook-cleanup-context.ps1 | 97.96 | 97.96 | line 0.00, branch n/a | PASS |
| ps | .codex/hooks/hook-epic-fan-in.ps1 | .codex/hooks/hook-epic-fan-in.ps1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .codex/hooks/hook-release-allowance-context.ps1 | .codex/hooks/hook-release-allowance-context.ps1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | .codex/hooks/hook-release-pull-request-context.ps1 | .codex/hooks/hook-release-pull-request-context.ps1 | 96.3 | 96.3 | line 0.00, branch n/a | PASS |
| ps | .codex/hooks/hook-target-worktree.ps1 | .codex/hooks/hook-target-worktree.ps1 | 99.33 | 99.33 | line 0.00, branch n/a | PASS |
| ps | .codex/hooks/validate-feature-review-coverage-freshness.ps1 | .codex/hooks/validate-feature-review-coverage-freshness.ps1 | 98.73 | 98.73 | line 0.00, branch n/a | PASS |
| ps | scripts/ci/PushDownPrivacyScan.psm1 | scripts/ci/PushDownPrivacyScan.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | scripts/ci/Wait-PinnedMcpServerVersion.ps1 | scripts/ci/Wait-PinnedMcpServerVersion.ps1 | 92.73 | 92.73 | line 0.00, branch n/a | PASS |
| ps | scripts/dev-tools/Invoke-FullRelease.ps1 | scripts/dev-tools/Invoke-FullRelease.ps1 | 91.35 | 91.35 | line 0.00, branch n/a | PASS |
| ps | scripts/dev-tools/Invoke-MarketplacePublish.ps1 | scripts/dev-tools/Invoke-MarketplacePublish.ps1 | 90.32 | 90.32 | line 0.00, branch n/a | PASS |
| ps | scripts/dev-tools/Invoke-ReleaseTagPush.ps1 | scripts/dev-tools/Invoke-ReleaseTagPush.ps1 | 98.13 | 98.13 | line 0.00, branch n/a | PASS |
| ps | scripts/dev-tools/ProcessReductionChain.psm1 | scripts/dev-tools/ProcessReductionChain.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | scripts/dev-tools/SideloadedExtensionPublish.psm1 | scripts/dev-tools/SideloadedExtensionPublish.psm1 | 97.86 | 97.86 | line 0.00, branch n/a | PASS |
| ps | scripts/harness-generation/HarnessGeneration.psm1 | scripts/harness-generation/HarnessGeneration.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | scripts/harness-generation/HarnessInstructions.psm1 | scripts/harness-generation/HarnessInstructions.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | scripts/harness/HarnessInventory.psm1 | scripts/harness/HarnessInventory.psm1 | 100 | 100 | line 0.00, branch n/a | PASS |
| ps | scripts/powershell/Publish-DrmCopilotExtension.ps1 | scripts/powershell/Publish-DrmCopilotExtension.ps1 | 93.97 | 93.97 | line 0.00, branch n/a | PASS |
