# Task Check [P3-T3]

Timestamp: 2026-12-06T11-34
Command: sh SCRATCH/exec/issue-1256-readers-lit.sh <worktree> SCRATCH/exec p3t3 "README.md" (D-18 selection); sh SCRATCH/exec/issue-1256-tcprep.sh <worktree> SCRATCH/exec p3t3 write (prettier --write then --check on the README and the new test; eslint and npm --prefix extensions/drm-harness run typecheck; launcher suites jest-extension, pytest (with the pending node 31 --deselect), and pester -TestPath over the selection below)
EXIT_CODE: 0
Output Summary:
- Changed files: `extensions/drm-harness/README.md` (new section `## Deprecated command ids`, 11 inserted lines and no other change; the prefix lines each contain `deprecated`; the section holds `removed in the next release` and `installed after the new extension activates`; the previous extension is named only as "the previous extension"), `extensions/drm-harness/test/legacy-identity/readme-deprecation-note.test.ts` (new; the six named tests; no coverage entry, test-only file).
- prettier 0 ("All matched files use Prettier code style!"), eslint 0, tsc 0.
- jest-extension: 24 suites, 460 tests passed (the six README tests pass). pytest: 424 passed. Pester: 3900 cases, 0 failed, 0 skipped.
- Each README test fails when its rule is broken: a missing or duplicated heading, no prefix line or a prefix line outside the section, a prefix line without `deprecated` (case-insensitive), a missing removal token, a missing conflict token, or a line holding `drm-copilot`, `drmcopilot`, `drm copilot`, or `drm_copilot` after the legacy prefix and the frozen identifiers are removed.
- ED-18: the README already holds the repository slug `drmoisan/drm-copilot` (line with `harness-<pack>.yml`), an X-1 protected span that the rename never rewrites. The test `readme holds no old-name token other than the legacy prefix` therefore also removes the values of the committed `protected_spans` of `scripts/product-rename/rename-mapping.json` that carry no `paths` or `line_contains` qualifier (asserting that list is non-empty) before searching; every other occurrence still fails the test.

## Selection and Rule

Rule: the new test plus the D-18 readers of `extensions/drm-harness/README.md`: tracked test-tree files whose text holds the repository-relative path in either spelling or the package-relative form `README.md` (ordinal search for `README.md`, which subsumes both full spellings); the support files `enforce-orchestration-preimplementation-gate.Parity.Cases.ps1`, `enforce-orchestration-preimplementation-gate.ReleaseAllowance.Cases.ps1`, `FileSizePolicy.Cases.ps1`, and `ProductRename.SpecTables.ps1` are replaced by the test files that name them; integration-lane files are left to CI. 132 matched files; selection below (24 jest-extension, 19 pytest, 75 Pester).

| Suite | Test file |
|---|---|
| jest-extension | test/extension.resolve-hard-lock-prompt.test.ts |
| jest-extension | test/legacy-identity/readme-deprecation-note.test.ts |
| jest-extension | test/lib/codex-native-converter/classifier.test.ts |
| jest-extension | test/lib/codex-native-converter/models.test.ts |
| jest-extension | test/lib/codex-native-converter/pipeline.test.ts |
| jest-extension | test/lib/collect-commit-context.test.ts |
| jest-extension | test/lib/development-docs-migration/layout-map.test.ts |
| jest-extension | test/lib/development-docs-migration/migrate-development-docs-service-call.test.ts |
| jest-extension | test/lib/development-docs-migration/migration-apply.test.ts |
| jest-extension | test/lib/development-docs-migration/migration-git.test.ts |
| jest-extension | test/lib/development-docs-migration/migration-plan.test.ts |
| jest-extension | test/lib/development-docs-migration/migration-report.test.ts |
| jest-extension | test/lib/development-docs-migration/reference-rewrite.test.ts |
| jest-extension | test/lib/new-active-feature-folder/flow.test.ts |
| jest-extension | test/lib/new-active-feature-folder/io.test.ts |
| jest-extension | test/lib/new-potential-bug-entry.test.ts |
| jest-extension | test/lib/pr-context/render-feature-excerpts.test.ts |
| jest-extension | test/lib/push-down/blast-radius-derive-core.test.ts |
| jest-extension | test/lib/push-down/claude-filesystem-adapter.test.ts |
| jest-extension | test/lib/push-down-integration/integration-detect.test.ts |
| jest-extension | test/lib/validate/development-docs-matchers.test.ts |
| jest-extension | test/lib/validate/epic-planner-readiness-integrity.test.ts |
| jest-extension | test/lib/validate/evidence-locations.test.ts |
| jest-extension | test/repo-automation-service.new-potential-entry-root.test.ts |
| pytest | tests/scripts/dev_tools/atomic_executor/test_cli_part3.py |
| pytest | tests/scripts/dev_tools/atomic_executor/test_qc_runner.py |
| pytest | tests/scripts/dev_tools/codex_native_converter/test_classifier.py |
| pytest | tests/scripts/dev_tools/codex_native_converter/test_end_to_end.py |
| pytest | tests/scripts/dev_tools/codex_native_converter/test_inventory.py |
| pytest | tests/scripts/dev_tools/test_blast_radius_extraction.py |
| pytest | tests/scripts/dev_tools/test_blast_radius_extraction_rules.py |
| pytest | tests/scripts/dev_tools/test_collect_commit_context.py |
| pytest | tests/scripts/dev_tools/test_discovery_documentation_contracts.py |
| pytest | tests/scripts/dev_tools/test_minor_audit_acceptance_criteria_contracts.py |
| pytest | tests/scripts/dev_tools/test_poshqc_bundled_parity.py |
| pytest | tests/scripts/dev_tools/test_push_down_claude_blast_radius_derive.py |
| pytest | tests/scripts/dev_tools/test_push_down_claude_blast_radius_derive_manifests.py |
| pytest | tests/scripts/dev_tools/test_push_down_claude_config_carriage.py |
| pytest | tests/scripts/dev_tools/test_push_down_claude_customizations.py |
| pytest | tests/scripts/dev_tools/test_push_down_codex_and_agents_customizations.py |
| pytest | tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py |
| pytest | tests/scripts/dev_tools/test_quality_tiers_contract.py |
| pytest | tests/scripts/dev_tools/test_render_helpers.py |
| pester | tests/scripts/ci/CiChangeScope.Tests.ps1 |
| pester | tests/scripts/ci/HarnessSelfTest.Tests.ps1 |
| pester | tests/scripts/ci/New-FileSizeBaseline.Tests.ps1 |
| pester | tests/scripts/claude-hooks/docs-role-contract.Tests.ps1 |
| pester | tests/scripts/claude-hooks/enforce-completion-consistency.HelperImportFailure.Tests.ps1 |
| pester | tests/scripts/claude-hooks/enforce-completion-consistency.Payload.Tests.ps1 |
| pester | tests/scripts/claude-hooks/enforce-discovery-artifact-gate.HelperImportFailure.Tests.ps1 |
| pester | tests/scripts/claude-hooks/enforce-discovery-artifact-gate.Tests.ps1 |
| pester | tests/scripts/claude-hooks/enforce-docs-role-write-scope.Tests.ps1 |
| pester | tests/scripts/claude-hooks/enforce-file-size-limit.Tests.ps1 |
| pester | tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Cleanup.Tests.ps1 |
| pester | tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Parity.Tests.ps1 |
| pester | tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.ReleaseAllowance.Tests.ps1 |
| pester | tests/scripts/claude-hooks/enforce-powershell-batch-budget.Tests.ps1 |
| pester | tests/scripts/claude-hooks/enforce-powershell-batch-budget-routing.Tests.ps1 |
| pester | tests/scripts/claude-hooks/enforce-pr-author-skill.Issue824.Tests.ps1 |
| pester | tests/scripts/claude-hooks/enforce-python-batch-budget.Tests.ps1 |
| pester | tests/scripts/claude-hooks/enforce-python-batch-budget-routing.Tests.ps1 |
| pester | tests/scripts/claude-hooks/hook-cleanup-context.Tests.ps1 |
| pester | tests/scripts/claude-hooks/hook-command-invocation.Issue824.Tests.ps1 |
| pester | tests/scripts/claude-hooks/hook-dependency-failure.Claude.Tests.ps1 |
| pester | tests/scripts/claude-hooks/hook-dependency-failure.SpecialCases.Tests.ps1 |
| pester | tests/scripts/claude-hooks/hook-docs-only-diff.Tests.ps1 |
| pester | tests/scripts/claude-hooks/hook-release-pull-request-context.Tests.ps1 |
| pester | tests/scripts/claude-lib/blast-radius/BlastRadiusExtraction.Path.Tests.ps1 |
| pester | tests/scripts/claude-lib/blast-radius/BlastRadiusTokenShape.Tests.ps1 |
| pester | tests/scripts/claude-lib/docs/DocsAuthorPageTemplates.Acceptance.Tests.ps1 |
| pester | tests/scripts/claude-lib/docs/DocsFamilyCheck.Tests.ps1 |
| pester | tests/scripts/claude-lib/docs/DocsPageCheck.LinkMap.Tests.ps1 |
| pester | tests/scripts/claude-lib/docs/DocsPageCheck.MalformedLink.Tests.ps1 |
| pester | tests/scripts/claude-lib/docs/DocsPageCheck.Tests.ps1 |
| pester | tests/scripts/claude-lib/docs/DocsPageLinks.Tests.ps1 |
| pester | tests/scripts/claude-lib/docs/DocsPageMetadata.ReviewDate.Tests.ps1 |
| pester | tests/scripts/claude-lib/docs/DocsPageOrphans.Tests.ps1 |
| pester | tests/scripts/claude-lib/docs/DocsParity.Properties.Tests.ps1 |
| pester | tests/scripts/claude-lib/docs/DocsParity.Tests.ps1 |
| pester | tests/scripts/claude-lib/docs/DocumentationEstateEpicTemplate.Tests.ps1 |
| pester | tests/scripts/claude-lib/docs/DocumentationEstateOnboarding.Tests.ps1 |
| pester | tests/scripts/claude-lib/docs/Invoke-DocsCommand.Tests.ps1 |
| pester | tests/scripts/claude-lib/file-size-policy/FileSizePolicy.HookDecision.Tests.ps1 |
| pester | tests/scripts/claude-lib/file-size-policy/FileSizePolicy.Tests.ps1 |
| pester | tests/scripts/claude-lib/parallel-admission/Invoke-ParallelAdmission.Tests.ps1 |
| pester | tests/scripts/claude-lib/parallel-admission/ParallelAdmission.Tests.ps1 |
| pester | tests/scripts/claude-lib/review-verdict/ReviewVerdictEligibility.PullRequest.Tests.ps1 |
| pester | tests/scripts/claude-runtime/claude-architecture-doc.Tests.ps1 |
| pester | tests/scripts/claude-runtime/copilot-layer-retirement.Tests.ps1 |
| pester | tests/scripts/claude-runtime/policy-toolchain-naming.Tests.ps1 |
| pester | tests/scripts/claude-runtime/runtime-tier-wording.Tests.ps1 |
| pester | tests/scripts/codex-hooks/codex-bundle-hook-probe.Tests.ps1 |
| pester | tests/scripts/codex-hooks/codex-powershell-batch-budget-routing.Tests.ps1 |
| pester | tests/scripts/codex-hooks/codex-pretooluse-transport.Tests.ps1 |
| pester | tests/scripts/codex-hooks/codex-python-batch-budget-routing.Tests.ps1 |
| pester | tests/scripts/codex-hooks/codex-worktree-binding-hook.Tests.ps1 |
| pester | tests/scripts/codex-hooks/enforce-file-size-limit.Tests.ps1 |
| pester | tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-cleanup.Tests.ps1 |
| pester | tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-release-allowance.Tests.ps1 |
| pester | tests/scripts/codex-hooks/enforce-promotion-mcp-only-decision-surface.Tests.ps1 |
| pester | tests/scripts/codex-hooks/file-size-policy.Tests.ps1 |
| pester | tests/scripts/codex-hooks/legacy-codex-hook-contracts.Tests.ps1 |
| pester | tests/scripts/codex-hooks/validate-bash-decision-surface.Tests.ps1 |
| pester | tests/scripts/dev-tools/bootstrap-host.Tests.ps1 |
| pester | tests/scripts/dev-tools/HostBootstrap.Invoke.Tests.ps1 |
| pester | tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1 |
| pester | tests/scripts/dev-tools/ProcessReductionLedger.Index.Tests.ps1 |
| pester | tests/scripts/harness/HarnessInventory.Tests.ps1 |
| pester | tests/scripts/harness-generation/HarnessGeneration.Tests.ps1 |
| pester | tests/scripts/powershell/PoshQC/PoshQC.VendoredCoverage.RepoGate.Tests.ps1 |
| pester | tests/scripts/powershell/Publish-DrmCopilotExtension.Tests.ps1 |
| pester | tests/scripts/product-rename/Invoke-ProductRename.Apply.Tests.ps1 |
| pester | tests/scripts/product-rename/Invoke-ProductRename.Tests.ps1 |
| pester | tests/scripts/product-rename/Invoke-ProductRenameGuard.Tests.ps1 |
| pester | tests/scripts/product-rename/ProductRename.Mapping.Tests.ps1 |
| pester | tests/scripts/product-rename/ProductRename.RepoGate.Tests.ps1 |
| pester | tests/scripts/product-rename/ProductRename.Report.Tests.ps1 |
| pester | tests/scripts/product-rename/ProductRename.Surface.Tests.ps1 |
