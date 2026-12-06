# Phase Gate P3 ([P3-T5])

Timestamp: 2026-12-06T11-50
Command: sh SCRATCH/exec/issue-1256-phasegate.sh <worktree> SCRATCH/exec p3g, which runs sh SCRATCH/exec/issue-1256-static.sh (stages 1 to 3 for TypeScript, PowerShell, and Python, repository-wide) and then the unit stage through the launcher: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension <union files>; env -u VIRTUAL_ENV sh ... pytest --deselect tests/scripts/dev_tools/test_discovery_documentation_contracts.py::test_gateway_operations_and_modes_match_the_service_contract <union files>; sh ... pester -TestPath <union files>
EXIT_CODE: 0
Output Summary:
- Stage 1 to 3 (static, repository-wide): all exit 0. TypeScript extension and root: Prettier "All matched files use Prettier code style!", ESLint 0 findings, tsc 0 errors. PowerShell: FORMAT_WOULD_CHANGE=0, ANALYZE_FINDINGS=0. Python: Black "1072 files would be left unchanged.", Ruff "All checks passed!", Pyright "0 errors, 0 warnings, 0 informations".
- Stage 4 (architecture boundaries): not configured; no `.dependency-cruiser.cjs` (same as Phase 0).
- Stage 6 (contract checks): the coverage-map, README, marker, and RepoGate contract tests are in the union.
- Unit stage (the root `jest` union is empty: no root `tests/unit` file reads a Phase 3 path; recorded as "no selected tests"):
  - jest-extension: 48 suites, 710 tests passed (includes the nine named [P3-T1] tests, the seven non-integration [P3-T2] callers, the six README tests, and the marker test). The two integration-lane callers are type-checked and run in CI.
  - pytest: 424 passed (pending node 31 deselected; it is in `test_discovery_documentation_contracts.py`, a README reader).
  - Pester: 3900 cases, 0 failed, 0 skipped; `ProductRename.RepoGate.Tests.ps1` with the tracked marker: `holds only .gitkeep and valid markers in enforced/ (rule R6)` PASS and the four `(rule R10)` cases PASS.
- Result: PASS.

## Union and Rule

Rule: the union of the selections recorded in task-check.P3-T1.2026-12-06T11-26.md, task-check.P3-T2.2026-12-06T11-28.md (every file derived in activation-callers.2026-12-06T11-28.md, integration lane left to CI), task-check.P3-T3.2026-12-06T11-34.md (D-18 readers of the README), and task-check.P3-T4.2026-12-06T11-42.md (the marker test, `ProductRename.RepoGate.Tests.ps1` with its R6 and R10 cases, and the D-18 readers of `enforced/`); the D-18 readers of `src/extension.ts`, the activation module, and `jest.legacy-identity-coverage.json` are in the [P3-T1] and [P3-T2] selections.

| Suite | Test file |
|---|---|
| jest-extension | test/claude-worktree-session-command.test.ts |
| jest-extension | test/codex-worktree-session-command.test.ts |
| jest-extension | test/discovery-artifact-commands.test.ts |
| jest-extension | test/extension.collect-commit-context-inprocess.test.ts |
| jest-extension | test/extension.collect-pr-context.test.ts |
| jest-extension | test/extension.collect-pr-context-gh-resolution.test.ts |
| jest-extension | test/extension.discovery-commands.test.ts |
| jest-extension | test/extension.legacy-identity-wiring.test.ts |
| jest-extension | test/extension.list-mcp-tools.test.ts |
| jest-extension | test/extension.new-active-feature-folder.test.ts |
| jest-extension | test/extension.new-active-feature-folder-inprocess.test.ts |
| jest-extension | test/extension.new-potential-bug-entry-inprocess.test.ts |
| jest-extension | test/extension.potential-to-issue.test.ts |
| jest-extension | test/extension.resolve-atomic-plan-prompt.test.ts |
| jest-extension | test/extension.resolve-hard-lock-prompt.test.ts |
| jest-extension | test/extension.resolve-policy-audit-template.test.ts |
| jest-extension | test/extension.run-poshqc-commands.test.ts |
| jest-extension | test/extension.run-poshqc-suite.test.ts |
| jest-extension | test/extension.test.ts |
| jest-extension | test/extension.workflow-commands.test.ts |
| jest-extension | test/legacy-identity/guard-marker.test.ts |
| jest-extension | test/legacy-identity/legacy-identity-activation.test.ts |
| jest-extension | test/legacy-identity/legacy-identity-coverage.test.ts |
| jest-extension | test/legacy-identity/legacy-identity-map.test.ts |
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
| jest-extension | test/lib/potential-to-issue/potential-to-issue-service-call.test.ts |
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
