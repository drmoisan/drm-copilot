# Rename Tool Apply (P1-T4)

Timestamp: 2026-12-06T08-47
Command: sh SCRATCH/issue-1251-rename.sh apply (runs pwsh -NoProfile -File scripts/product-rename/Invoke-ProductRename.ps1 -Surface python -Apply on a clean tree; report captured from standard output)
EXIT_CODE: 0
Output Summary: Mode apply, Surface python, Scope full-mapping, mapping version 1. 493 files rewritten, 2998 occurrences, 1 path rename applied (packages/discovery-runtime/src/drm_copilot_discovery -> packages/discovery-runtime/src/drm_harness_discovery, directory, git mv), 0 skipped, 0 cross-surface references; standard error empty. Single apply invocation. Afterwards git status --porcelain showed 364 modified files and 185 staged renames (56 pure, 129 renamed and modified); the old directory no longer exists. The file list and counts equal the P1-T2 dry-run report.
Written: 2026-12-06T08-54

## Tool Report (verbatim, headings demoted one level)

## Product Rename Report

- Mode: apply
- Surface: python
- Scope: full-mapping
- Mapping version: 1

### Summary

| Metric | Value |
| --- | --- |
| Files changed | 493 |
| Occurrences | 2998 |
| Path renames | 1 |
| .dev/active folders included | 3 |
| .dev/active folders excluded | 122 |
| Skipped files | 0 |

### Files

| Path | Surface | Occurrences | Detail |
| --- | --- | --- | --- |
| packages/discovery-runtime/README.md | python | 10 | `drm-copilot` x1; `drm_copilot` x9 |
| packages/discovery-runtime/pyproject.toml | python | 35 | `drm-copilot` x1; `drm_copilot` x34 |
| packages/discovery-runtime/src/drm_copilot_discovery/__init__.py | python | 2 | `drm_copilot` x2 |
| packages/discovery-runtime/src/drm_copilot_discovery/_build_manifest.json | python | 1 | `drm-copilot` x1 |
| packages/discovery-runtime/src/drm_copilot_discovery/acceptance_generation.py | python | 12 | `drm_copilot` x12 |
| packages/discovery-runtime/src/drm_copilot_discovery/acceptance_generation_context.py | python | 19 | `drm_copilot` x19 |
| packages/discovery-runtime/src/drm_copilot_discovery/acceptance_models.py | python | 4 | `drm_copilot` x4 |
| packages/discovery-runtime/src/drm_copilot_discovery/acceptance_render_text.py | python | 2 | `drm_copilot` x2 |
| packages/discovery-runtime/src/drm_copilot_discovery/acceptance_rules.py | python | 15 | `drm_copilot` x15 |
| packages/discovery-runtime/src/drm_copilot_discovery/activation_filesystem.py | python | 3 | `drm_copilot` x3 |
| packages/discovery-runtime/src/drm_copilot_discovery/activation_models.py | python | 4 | `drm_copilot` x4 |
| packages/discovery-runtime/src/drm_copilot_discovery/activation_store.py | python | 12 | `drm_copilot` x12 |
| packages/discovery-runtime/src/drm_copilot_discovery/agent_output.py | python | 9 | `drm_copilot` x9 |
| packages/discovery-runtime/src/drm_copilot_discovery/analyzer/__init__.py | python | 2 | `drm_copilot` x2 |
| packages/discovery-runtime/src/drm_copilot_discovery/analyzer/api_access.py | python | 6 | `drm_copilot` x6 |
| packages/discovery-runtime/src/drm_copilot_discovery/analyzer/api_syntax.py | python | 2 | `drm_copilot` x2 |
| packages/discovery-runtime/src/drm_copilot_discovery/analyzer/com_interop.py | python | 9 | `drm_copilot` x9 |
| packages/discovery-runtime/src/drm_copilot_discovery/analyzer/com_syntax.py | python | 2 | `drm_copilot` x2 |
| packages/discovery-runtime/src/drm_copilot_discovery/analyzer/configuration.py | python | 6 | `drm_copilot` x6 |
| packages/discovery-runtime/src/drm_copilot_discovery/analyzer/configuration_input.py | python | 6 | `drm_copilot` x6 |
| packages/discovery-runtime/src/drm_copilot_discovery/analyzer/csharp_declarations.py | python | 2 | `drm_copilot` x2 |
| packages/discovery-runtime/src/drm_copilot_discovery/analyzer/dependencies.py | python | 9 | `drm_copilot` x9 |
| packages/discovery-runtime/src/drm_copilot_discovery/analyzer/dependency_dotnet.py | python | 4 | `drm_copilot` x4 |
| packages/discovery-runtime/src/drm_copilot_discovery/analyzer/dependency_inputs.py | python | 4 | `drm_copilot` x4 |
| packages/discovery-runtime/src/drm_copilot_discovery/analyzer/dependency_node.py | python | 4 | `drm_copilot` x4 |
| packages/discovery-runtime/src/drm_copilot_discovery/analyzer/dependency_python.py | python | 1 | `drm_copilot` x1 |
| packages/discovery-runtime/src/drm_copilot_discovery/analyzer/dotnet_inventory.py | python | 11 | `drm_copilot` x11 |
| packages/discovery-runtime/src/drm_copilot_discovery/analyzer/dotnet_projects.py | python | 6 | `drm_copilot` x6 |
| packages/discovery-runtime/src/drm_copilot_discovery/analyzer/emitter.py | python | 8 | `drm_copilot` x8 |
| packages/discovery-runtime/src/drm_copilot_discovery/analyzer/event_subscriptions.py | python | 2 | `drm_copilot` x2 |
| packages/discovery-runtime/src/drm_copilot_discovery/analyzer/filesystem_access.py | python | 3 | `drm_copilot` x3 |
| packages/discovery-runtime/src/drm_copilot_discovery/analyzer/findings.py | python | 2 | `drm_copilot` x2 |
| packages/discovery-runtime/src/drm_copilot_discovery/analyzer/input_capture.py | python | 11 | `drm_copilot` x11 |
| packages/discovery-runtime/src/drm_copilot_discovery/analyzer/inventory.py | python | 6 | `drm_copilot` x6 |
| packages/discovery-runtime/src/drm_copilot_discovery/analyzer/models.py | python | 6 | `drm_copilot` x6 |
| packages/discovery-runtime/src/drm_copilot_discovery/analyzer/optional/vsto_office.py | python | 11 | `drm_copilot` x11 |
| packages/discovery-runtime/src/drm_copilot_discovery/analyzer/optional/vsto_syntax.py | python | 8 | `drm_copilot` x8 |
| packages/discovery-runtime/src/drm_copilot_discovery/analyzer/pipeline.py | python | 13 | `drm_copilot` x13 |
| packages/discovery-runtime/src/drm_copilot_discovery/analyzer/registry.py | python | 16 | `drm_copilot` x16 |
| packages/discovery-runtime/src/drm_copilot_discovery/analyzer/registry_access.py | python | 3 | `drm_copilot` x3 |
| packages/discovery-runtime/src/drm_copilot_discovery/analyzer/source_text.py | python | 1 | `drm_copilot` x1 |
| packages/discovery-runtime/src/drm_copilot_discovery/analyzer/test_reference_syntax.py | python | 3 | `drm_copilot` x3 |
| packages/discovery-runtime/src/drm_copilot_discovery/analyzer/test_references.py | python | 11 | `drm_copilot` x11 |
| packages/discovery-runtime/src/drm_copilot_discovery/analyzer/ui_callbacks.py | python | 10 | `drm_copilot` x10 |
| packages/discovery-runtime/src/drm_copilot_discovery/build_identity.py | python | 13 | `drm-copilot` x2; `drm_copilot` x11 |
| packages/discovery-runtime/src/drm_copilot_discovery/catalog.py | python | 4 | `drm_copilot` x4 |
| packages/discovery-runtime/src/drm_copilot_discovery/claim_rules.py | python | 10 | `drm_copilot` x10 |
| packages/discovery-runtime/src/drm_copilot_discovery/cli.py | python | 13 | `drm_copilot` x13 |
| packages/discovery-runtime/src/drm_copilot_discovery/cli_arguments.py | python | 6 | `drm_copilot` x6 |
| packages/discovery-runtime/src/drm_copilot_discovery/cli_commands.py | python | 1 | `drm_copilot` x1 |
| packages/discovery-runtime/src/drm_copilot_discovery/completion_report.py | python | 12 | `drm_copilot` x12 |
| packages/discovery-runtime/src/drm_copilot_discovery/completion_rules.py | python | 14 | `drm_copilot` x14 |
| packages/discovery-runtime/src/drm_copilot_discovery/configuration.py | python | 7 | `drm_copilot` x7 |
| packages/discovery-runtime/src/drm_copilot_discovery/coverage_population.py | python | 11 | `drm_copilot` x11 |
| packages/discovery-runtime/src/drm_copilot_discovery/coverage_report.py | python | 12 | `drm_copilot` x12 |
| packages/discovery-runtime/src/drm_copilot_discovery/coverage_rules.py | python | 13 | `drm_copilot` x13 |
| packages/discovery-runtime/src/drm_copilot_discovery/coverage_scope_rules.py | python | 8 | `drm_copilot` x8 |
| packages/discovery-runtime/src/drm_copilot_discovery/decision_rules.py | python | 10 | `drm_copilot` x10 |
| packages/discovery-runtime/src/drm_copilot_discovery/dimension_rules.py | python | 14 | `drm_copilot` x14 |
| packages/discovery-runtime/src/drm_copilot_discovery/doctor.py | python | 13 | `drm_copilot` x13 |
| packages/discovery-runtime/src/drm_copilot_discovery/domain_profile.py | python | 3 | `drm_copilot` x3 |
| packages/discovery-runtime/src/drm_copilot_discovery/draft_contracts.py | python | 8 | `drm_copilot` x8 |
| packages/discovery-runtime/src/drm_copilot_discovery/draft_scenarios.py | python | 8 | `drm_copilot` x8 |
| packages/discovery-runtime/src/drm_copilot_discovery/evidence_linking.py | python | 14 | `drm_copilot` x14 |
| packages/discovery-runtime/src/drm_copilot_discovery/evidence_rules.py | python | 9 | `drm_copilot` x9 |
| packages/discovery-runtime/src/drm_copilot_discovery/extension_inputs.py | python | 8 | `drm_copilot` x8 |
| packages/discovery-runtime/src/drm_copilot_discovery/extension_results.py | python | 11 | `drm_copilot` x11 |
| packages/discovery-runtime/src/drm_copilot_discovery/extension_validation.py | python | 8 | `drm_copilot` x8 |
| packages/discovery-runtime/src/drm_copilot_discovery/gateway.py | python | 16 | `drm_copilot` x16 |
| packages/discovery-runtime/src/drm_copilot_discovery/gateway_host.py | python | 23 | `drm_copilot` x23 |
| packages/discovery-runtime/src/drm_copilot_discovery/gateway_host_baseline.py | python | 11 | `drm_copilot` x11 |
| packages/discovery-runtime/src/drm_copilot_discovery/gateway_host_reads.py | python | 4 | `drm_copilot` x4 |
| packages/discovery-runtime/src/drm_copilot_discovery/gateway_local.py | python | 16 | `drm_copilot` x16 |
| packages/discovery-runtime/src/drm_copilot_discovery/gherkin.py | python | 6 | `drm_copilot` x6 |
| packages/discovery-runtime/src/drm_copilot_discovery/init_flow.py | python | 11 | `drm_copilot` x11 |
| packages/discovery-runtime/src/drm_copilot_discovery/init_io.py | python | 12 | `drm_copilot` x12 |
| packages/discovery-runtime/src/drm_copilot_discovery/init_projection.py | python | 13 | `drm_copilot` x13 |
| packages/discovery-runtime/src/drm_copilot_discovery/migration_capture.py | python | 9 | `drm_copilot` x9 |
| packages/discovery-runtime/src/drm_copilot_discovery/migration_conversion.py | python | 8 | `drm_copilot` x8 |
| packages/discovery-runtime/src/drm_copilot_discovery/migration_models.py | python | 8 | `drm_copilot` x8 |
| packages/discovery-runtime/src/drm_copilot_discovery/migration_v1.py | python | 14 | `drm_copilot` x14 |
| packages/discovery-runtime/src/drm_copilot_discovery/models.py | python | 1 | `drm_copilot` x1 |
| packages/discovery-runtime/src/drm_copilot_discovery/mutation_filesystem.py | python | 2 | `drm_copilot` x2 |
| packages/discovery-runtime/src/drm_copilot_discovery/mutation_io.py | python | 11 | `drm_copilot` x11 |
| packages/discovery-runtime/src/drm_copilot_discovery/mutation_plan.py | python | 15 | `drm_copilot` x15 |
| packages/discovery-runtime/src/drm_copilot_discovery/operation_grants.py | python | 5 | `drm_copilot` x5 |
| packages/discovery-runtime/src/drm_copilot_discovery/operations.py | python | 23 | `drm_copilot` x23 |
| packages/discovery-runtime/src/drm_copilot_discovery/parity_entry_rules.py | python | 15 | `drm_copilot` x15 |
| packages/discovery-runtime/src/drm_copilot_discovery/parity_metrics.py | python | 12 | `drm_copilot` x12 |
| packages/discovery-runtime/src/drm_copilot_discovery/parity_models.py | python | 3 | `drm_copilot` x3 |
| packages/discovery-runtime/src/drm_copilot_discovery/parity_report.py | python | 16 | `drm_copilot` x16 |
| packages/discovery-runtime/src/drm_copilot_discovery/parity_rules.py | python | 22 | `drm_copilot` x22 |
| packages/discovery-runtime/src/drm_copilot_discovery/parity_target_rules.py | python | 11 | `drm_copilot` x11 |
| packages/discovery-runtime/src/drm_copilot_discovery/parsing.py | python | 3 | `drm_copilot` x3 |
| packages/discovery-runtime/src/drm_copilot_discovery/path_models.py | python | 1 | `drm_copilot` x1 |
| packages/discovery-runtime/src/drm_copilot_discovery/path_policy.py | python | 5 | `drm_copilot` x5 |
| packages/discovery-runtime/src/drm_copilot_discovery/profile_models.py | python | 3 | `drm_copilot` x3 |
| packages/discovery-runtime/src/drm_copilot_discovery/profile_v2.py | python | 6 | `drm_copilot` x6 |
| packages/discovery-runtime/src/drm_copilot_discovery/protected_records.py | python | 7 | `drm_copilot` x7 |
| packages/discovery-runtime/src/drm_copilot_discovery/reference_links.py | python | 4 | `drm_copilot` x4 |
| packages/discovery-runtime/src/drm_copilot_discovery/references.py | python | 6 | `drm_copilot` x6 |
| packages/discovery-runtime/src/drm_copilot_discovery/report_models.py | python | 4 | `drm_copilot` x4 |
| packages/discovery-runtime/src/drm_copilot_discovery/report_rendering.py | python | 4 | `drm_copilot` x4 |
| packages/discovery-runtime/src/drm_copilot_discovery/repository_binding.py | python | 8 | `drm_copilot` x8 |
| packages/discovery-runtime/src/drm_copilot_discovery/repository_reader.py | python | 1 | `drm_copilot` x1 |
| packages/discovery-runtime/src/drm_copilot_discovery/resources.py | python | 2 | `drm_copilot` x2 |
| packages/discovery-runtime/src/drm_copilot_discovery/revision_rules.py | python | 8 | `drm_copilot` x8 |
| packages/discovery-runtime/src/drm_copilot_discovery/runtime_claim_rules.py | python | 3 | `drm_copilot` x3 |
| packages/discovery-runtime/src/drm_copilot_discovery/schema_validation.py | python | 4 | `drm_copilot` x4 |
| packages/discovery-runtime/src/drm_copilot_discovery/service.py | python | 21 | `drm_copilot` x21 |
| packages/discovery-runtime/src/drm_copilot_discovery/service_bootstrap.py | python | 14 | `drm_copilot` x14 |
| packages/discovery-runtime/src/drm_copilot_discovery/service_contracts.py | python | 14 | `drm_copilot` x14 |
| packages/discovery-runtime/src/drm_copilot_discovery/service_finalization.py | python | 7 | `drm_copilot` x7 |
| packages/discovery-runtime/src/drm_copilot_discovery/service_inspection.py | python | 20 | `drm_copilot` x20 |
| packages/discovery-runtime/src/drm_copilot_discovery/service_mutations.py | python | 15 | `drm_copilot` x15 |
| packages/discovery-runtime/src/drm_copilot_discovery/service_preparation.py | python | 7 | `drm_copilot` x7 |
| packages/discovery-runtime/src/drm_copilot_discovery/service_reports.py | python | 10 | `drm_copilot` x10 |
| packages/discovery-runtime/src/drm_copilot_discovery/service_request_rules.py | python | 1 | `drm_copilot` x1 |
| packages/discovery-runtime/src/drm_copilot_discovery/service_selection.py | python | 8 | `drm_copilot` x8 |
| packages/discovery-runtime/src/drm_copilot_discovery/service_serialization.py | python | 9 | `drm_copilot` x9 |
| packages/discovery-runtime/src/drm_copilot_discovery/snapshot.py | python | 8 | `drm_copilot` x8 |
| packages/discovery-runtime/src/drm_copilot_discovery/snapshot_inventory_inputs.py | python | 3 | `drm_copilot` x3 |
| packages/discovery-runtime/src/drm_copilot_discovery/snapshot_io.py | python | 9 | `drm_copilot` x9 |
| packages/discovery-runtime/src/drm_copilot_discovery/snapshot_loading.py | python | 17 | `drm_copilot` x17 |
| packages/discovery-runtime/src/drm_copilot_discovery/source_read_models.py | python | 2 | `drm_copilot` x2 |
| packages/discovery-runtime/src/drm_copilot_discovery/source_reads.py | python | 13 | `drm_copilot` x13 |
| packages/discovery-runtime/src/drm_copilot_discovery/source_snapshots.py | python | 17 | `drm-copilot` x1; `drm_copilot` x16 |
| packages/discovery-runtime/src/drm_copilot_discovery/transport_manifest.py | python | 7 | `drm_copilot` x7 |
| packages/discovery-runtime/src/drm_copilot_discovery/validation.py | python | 13 | `drm_copilot` x13 |
| packages/discovery-runtime/src/drm_copilot_discovery/validation_inputs.py | python | 7 | `drm_copilot` x7 |
| packages/discovery-runtime/src/drm_copilot_discovery/validation_operation.py | python | 23 | `drm_copilot` x23 |
| pyproject.toml | python | 34 | `drm-copilot` x3; `drm_copilot` x31 |
| scripts/dev_tools/_epic_orchestrator_state_wave_barrier.py | python | 1 | `drm-copilot` x1 |
| scripts/dev_tools/_orchestrator_state_light_cycle.py | python | 1 | `drm-copilot` x1 |
| scripts/dev_tools/_orchestrator_state_promotion_tools.py | python | 1 | `drm-copilot` x1 |
| scripts/dev_tools/build_discovery_runtime.py | python | 9 | `drm_copilot` x9 |
| scripts/dev_tools/codex_native_converter/README.md | python | 3 | `drmCopilotExtension` x1; `drm-copilot` x2 |
| scripts/dev_tools/codex_native_converter/rewrites.py | python | 9 | `drmCopilotExtension` x9 |
| scripts/dev_tools/codex_native_converter/rewrites_detection.py | python | 1 | `drmCopilotExtension` x1 |
| scripts/dev_tools/discovery/__init__.py | python | 1 | `drm_copilot` x1 |
| scripts/dev_tools/discovery/analyzer/__init__.py | python | 2 | `drm_copilot` x2 |
| scripts/dev_tools/discovery/analyzer/cli.py | python | 5 | `drm_copilot` x5 |
| scripts/dev_tools/discovery/analyzer/dotnet_inventory.py | python | 2 | `drm_copilot` x2 |
| scripts/dev_tools/discovery/analyzer/emitter.py | python | 2 | `drm_copilot` x2 |
| scripts/dev_tools/discovery/analyzer/inventory.py | python | 6 | `drm_copilot` x6 |
| scripts/dev_tools/discovery/analyzer/models.py | python | 8 | `drm_copilot` x8 |
| scripts/dev_tools/discovery/analyzer/pipeline.py | python | 4 | `drm_copilot` x4 |
| scripts/dev_tools/discovery/analyzer/source_text.py | python | 8 | `drm_copilot` x8 |
| scripts/dev_tools/discovery/analyzer/stack_cli.py | python | 1 | `drm_copilot` x1 |
| scripts/dev_tools/discovery/analyzer/vsto_office.py | python | 11 | `drm_copilot` x11 |
| scripts/dev_tools/discovery/analyzer/vsto_patterns.py | python | 2 | `drm_copilot` x2 |
| scripts/dev_tools/discovery/completion_report.py | python | 5 | `drm_copilot` x5 |
| scripts/dev_tools/discovery/coverage_report.py | python | 4 | `drm_copilot` x4 |
| scripts/dev_tools/discovery/domain_profile.py | python | 1 | `drm_copilot` x1 |
| scripts/dev_tools/discovery/domain_profile_models.py | python | 1 | `drm_copilot` x1 |
| scripts/dev_tools/discovery/init_cli.py | python | 1 | `drm_copilot` x1 |
| scripts/dev_tools/discovery/init_flow.py | python | 1 | `drm_copilot` x1 |
| scripts/dev_tools/discovery/init_models.py | python | 1 | `drm_copilot` x1 |
| scripts/dev_tools/discovery/io.py | python | 1 | `drm_copilot` x1 |
| scripts/dev_tools/discovery/parity_report.py | python | 4 | `drm_copilot` x4 |
| scripts/dev_tools/discovery/profile_cli.py | python | 3 | `drm_copilot` x3 |
| scripts/dev_tools/discovery/rendering.py | python | 1 | `drm_copilot` x1 |
| scripts/dev_tools/discovery_build_identity.py | python | 5 | `drm_copilot` x5 |
| scripts/dev_tools/generate_acceptance_scenarios.py | python | 1 | `drm_copilot` x1 |
| scripts/dev_tools/generate_codex_agent_variants.py | python | 1 | `drm-copilot` x1 |
| scripts/dev_tools/push_down_claude_blast_radius_derive.py | python | 1 | `drm-copilot` x1 |
| scripts/dev_tools/push_down_claude_blast_radius_derive_core.py | python | 2 | `drm-copilot` x2 |
| scripts/dev_tools/push_down_claude_blast_radius_derive_manifests.py | python | 1 | `drm-copilot` x1 |
| scripts/dev_tools/push_down_claude_blast_radius_overlay.py | python | 1 | `drm-copilot` x1 |
| scripts/dev_tools/push_down_claude_customizations.py | python | 1 | `drm-copilot` x1 |
| scripts/dev_tools/push_down_claude_destination_writes.py | python | 1 | `drm-copilot` x1 |
| scripts/dev_tools/push_down_claude_routing_merge.py | python | 1 | `drm-copilot` x1 |
| scripts/dev_tools/push_down_codex_and_agents_customizations.py | python | 1 | `drm-copilot` x1 |
| scripts/dev_tools/push_down_copilot_customizations_rewrites.py | python | 12 | `drmCopilotExtension` x6; `drm-copilot` x6 |
| scripts/dev_tools/quality_tiers_contract.py | python | 1 | `drm-copilot` x1 |
| scripts/dev_tools/skill_bundle_contract.py | python | 1 | `drm-copilot` x1 |
| scripts/dev_tools/skill_bundle_contract_cli.py | python | 1 | `drm-copilot` x1 |
| scripts/dev_tools/validate_discovery_artifacts.py | python | 3 | `drm_copilot` x3 |
| scripts/dev_tools/validate_discovery_profile.py | python | 5 | `drm_copilot` x5 |
| scripts/dev_tools/validate_discovery_schema_artifacts.py | python | 2 | `drm_copilot` x2 |
| tests/discovery_runtime/analyzer/__init__.py | python | 1 | `drm_copilot` x1 |
| tests/discovery_runtime/analyzer/test_com_candidates.py | python | 5 | `drm_copilot` x5 |
| tests/discovery_runtime/analyzer/test_com_interop.py | python | 10 | `drm_copilot` x10 |
| tests/discovery_runtime/analyzer/test_configuration.py | python | 10 | `drm_copilot` x10 |
| tests/discovery_runtime/analyzer/test_configuration_input.py | python | 4 | `drm_copilot` x4 |
| tests/discovery_runtime/analyzer/test_csharp_declaration_regressions.py | python | 4 | `drm_copilot` x4 |
| tests/discovery_runtime/analyzer/test_csharp_declarations.py | python | 11 | `drm_copilot` x11 |
| tests/discovery_runtime/analyzer/test_csharp_tokens.py | python | 1 | `drm_copilot` x1 |
| tests/discovery_runtime/analyzer/test_dependencies.py | python | 8 | `drm_copilot` x8 |
| tests/discovery_runtime/analyzer/test_dependency_dotnet.py | python | 2 | `drm_copilot` x2 |
| tests/discovery_runtime/analyzer/test_dependency_input_limits.py | python | 2 | `drm_copilot` x2 |
| tests/discovery_runtime/analyzer/test_dependency_inputs.py | python | 2 | `drm_copilot` x2 |
| tests/discovery_runtime/analyzer/test_dependency_node.py | python | 2 | `drm_copilot` x2 |
| tests/discovery_runtime/analyzer/test_dependency_node_limits.py | python | 3 | `drm_copilot` x3 |
| tests/discovery_runtime/analyzer/test_dependency_projection_limits.py | python | 7 | `drm_copilot` x7 |
| tests/discovery_runtime/analyzer/test_dependency_python.py | python | 2 | `drm_copilot` x2 |
| tests/discovery_runtime/analyzer/test_dotnet_projects.py | python | 10 | `drm_copilot` x10 |
| tests/discovery_runtime/analyzer/test_emitter_extensions.py | python | 9 | `drm_copilot` x9 |
| tests/discovery_runtime/analyzer/test_event_subscriptions.py | python | 7 | `drm_copilot` x7 |
| tests/discovery_runtime/analyzer/test_filesystem_access.py | python | 11 | `drm_copilot` x11 |
| tests/discovery_runtime/analyzer/test_input_capture.py | python | 11 | `drm_copilot` x11 |
| tests/discovery_runtime/analyzer/test_inventory_selection.py | python | 15 | `drm_copilot` x15 |
| tests/discovery_runtime/analyzer/test_optional_adapter.py | python | 11 | `drm_copilot` x11 |
| tests/discovery_runtime/analyzer/test_optional_limits.py | python | 8 | `drm_copilot` x8 |
| tests/discovery_runtime/analyzer/test_pipeline.py | python | 12 | `drm_copilot` x12 |
| tests/discovery_runtime/analyzer/test_registry.py | python | 10 | `drm_copilot` x10 |
| tests/discovery_runtime/analyzer/test_registry_access.py | python | 8 | `drm_copilot` x8 |
| tests/discovery_runtime/analyzer/test_registry_dispatch.py | python | 14 | `drm_copilot` x14 |
| tests/discovery_runtime/analyzer/test_repository.py | python | 13 | `drm_copilot` x13 |
| tests/discovery_runtime/analyzer/test_solution_input.py | python | 1 | `drm_copilot` x1 |
| tests/discovery_runtime/analyzer/test_source_masking.py | python | 1 | `drm_copilot` x1 |
| tests/discovery_runtime/analyzer/test_test_reference_syntax.py | python | 8 | `drm_copilot` x8 |
| tests/discovery_runtime/analyzer/test_test_references.py | python | 9 | `drm_copilot` x9 |
| tests/discovery_runtime/analyzer/test_ui_callback_limits.py | python | 8 | `drm_copilot` x8 |
| tests/discovery_runtime/analyzer/test_ui_callbacks.py | python | 9 | `drm_copilot` x9 |
| tests/discovery_runtime/analyzer/test_xml_input.py | python | 2 | `drm_copilot` x2 |
| tests/discovery_runtime/cli_test_support.py | python | 4 | `drm_copilot` x4 |
| tests/discovery_runtime/draft_test_support.py | python | 3 | `drm_copilot` x3 |
| tests/discovery_runtime/evidence_test_support.py | python | 5 | `drm_copilot` x5 |
| tests/discovery_runtime/gateway_host_test_support.py | python | 9 | `drm_copilot` x9 |
| tests/discovery_runtime/gateway_test_support.py | python | 16 | `drm_copilot` x16 |
| tests/discovery_runtime/host_test_support.py | python | 16 | `drm_copilot` x16 |
| tests/discovery_runtime/initialization_test_support.py | python | 8 | `drm_copilot` x8 |
| tests/discovery_runtime/mutation_test_support.py | python | 10 | `drm_copilot` x10 |
| tests/discovery_runtime/parity_test_support.py | python | 7 | `drm_copilot` x7 |
| tests/discovery_runtime/public_parity_test_support.py | python | 6 | `drm_copilot` x6 |
| tests/discovery_runtime/public_workflow_test_support.py | python | 10 | `drm_copilot` x10 |
| tests/discovery_runtime/source_snapshot_test_support.py | python | 16 | `drm_copilot` x16 |
| tests/discovery_runtime/test_acceptance_decisions.py | python | 7 | `drm_copilot` x7 |
| tests/discovery_runtime/test_acceptance_generation.py | python | 10 | `drm_copilot` x10 |
| tests/discovery_runtime/test_acceptance_generation_limits.py | python | 21 | `drm_copilot` x21 |
| tests/discovery_runtime/test_acceptance_properties.py | python | 5 | `drm_copilot` x5 |
| tests/discovery_runtime/test_acceptance_render_limits.py | python | 5 | `drm_copilot` x5 |
| tests/discovery_runtime/test_acceptance_rules.py | python | 10 | `drm_copilot` x10 |
| tests/discovery_runtime/test_acceptance_scope.py | python | 5 | `drm_copilot` x5 |
| tests/discovery_runtime/test_acceptance_tags.py | python | 5 | `drm_copilot` x5 |
| tests/discovery_runtime/test_activation_authority_fixture.py | python | 2 | `drm_copilot` x2 |
| tests/discovery_runtime/test_activation_filesystem.py | python | 4 | `drm_copilot` x4 |
| tests/discovery_runtime/test_activation_store.py | python | 6 | `drm_copilot` x6 |
| tests/discovery_runtime/test_agent_output.py | python | 8 | `drm_copilot` x8 |
| tests/discovery_runtime/test_agent_output_manifest.py | python | 6 | `drm_copilot` x6 |
| tests/discovery_runtime/test_build_identity.py | python | 6 | `drm-copilot` x1; `drm_copilot` x5 |
| tests/discovery_runtime/test_catalog.py | python | 6 | `drm_copilot` x6 |
| tests/discovery_runtime/test_cli_commands.py | python | 6 | `drm_copilot` x6 |
| tests/discovery_runtime/test_cli_dry_run.py | python | 6 | `drm_copilot` x6 |
| tests/discovery_runtime/test_cli_errors.py | python | 9 | `drm_copilot` x9 |
| tests/discovery_runtime/test_completion_planning.py | python | 11 | `drm_copilot` x11 |
| tests/discovery_runtime/test_completion_projection.py | python | 8 | `drm_copilot` x8 |
| tests/discovery_runtime/test_completion_report.py | python | 11 | `drm_copilot` x11 |
| tests/discovery_runtime/test_completion_rules.py | python | 11 | `drm_copilot` x11 |
| tests/discovery_runtime/test_configuration.py | python | 5 | `drm_copilot` x5 |
| tests/discovery_runtime/test_coverage_report.py | python | 14 | `drm_copilot` x14 |
| tests/discovery_runtime/test_coverage_report_contract.py | python | 16 | `drm_copilot` x16 |
| tests/discovery_runtime/test_coverage_rules.py | python | 10 | `drm_copilot` x10 |
| tests/discovery_runtime/test_coverage_scope.py | python | 8 | `drm_copilot` x8 |
| tests/discovery_runtime/test_decision_rules.py | python | 7 | `drm_copilot` x7 |
| tests/discovery_runtime/test_decision_supersession.py | python | 3 | `drm_copilot` x3 |
| tests/discovery_runtime/test_dimension_rules.py | python | 8 | `drm_copilot` x8 |
| tests/discovery_runtime/test_doctor.py | python | 12 | `drm_copilot` x12 |
| tests/discovery_runtime/test_doctor_capability.py | python | 6 | `drm_copilot` x6 |
| tests/discovery_runtime/test_draft_contracts.py | python | 6 | `drm_copilot` x6 |
| tests/discovery_runtime/test_draft_scenarios.py | python | 6 | `drm_copilot` x6 |
| tests/discovery_runtime/test_evidence_linking.py | python | 8 | `drm_copilot` x8 |
| tests/discovery_runtime/test_evidence_payloads.py | python | 11 | `drm_copilot` x11 |
| tests/discovery_runtime/test_evidence_rules.py | python | 9 | `drm_copilot` x9 |
| tests/discovery_runtime/test_extension_input_limits.py | python | 7 | `drm_copilot` x7 |
| tests/discovery_runtime/test_extension_inputs.py | python | 8 | `drm_copilot` x8 |
| tests/discovery_runtime/test_extension_inventory_merge.py | python | 15 | `drm_copilot` x15 |
| tests/discovery_runtime/test_extension_results.py | python | 10 | `drm_copilot` x10 |
| tests/discovery_runtime/test_extension_validation_limits.py | python | 11 | `drm_copilot` x11 |
| tests/discovery_runtime/test_findings.py | python | 1 | `drm_copilot` x1 |
| tests/discovery_runtime/test_gateway.py | python | 10 | `drm_copilot` x10 |
| tests/discovery_runtime/test_gateway_binding.py | python | 7 | `drm_copilot` x7 |
| tests/discovery_runtime/test_gateway_boundaries.py | python | 17 | `drm_copilot` x17 |
| tests/discovery_runtime/test_gateway_factory.py | python | 6 | `drm_copilot` x6 |
| tests/discovery_runtime/test_gateway_host.py | python | 6 | `drm_copilot` x6 |
| tests/discovery_runtime/test_gateway_host_baseline.py | python | 4 | `drm_copilot` x4 |
| tests/discovery_runtime/test_gateway_host_main.py | python | 4 | `drm_copilot` x4 |
| tests/discovery_runtime/test_gateway_host_read_refusals.py | python | 2 | `drm_copilot` x2 |
| tests/discovery_runtime/test_gateway_host_reads.py | python | 4 | `drm_copilot` x4 |
| tests/discovery_runtime/test_gateway_host_refusals.py | python | 3 | `drm_copilot` x3 |
| tests/discovery_runtime/test_gateway_local.py | python | 18 | `drm_copilot` x18 |
| tests/discovery_runtime/test_gherkin.py | python | 9 | `drm_copilot` x9 |
| tests/discovery_runtime/test_initialization.py | python | 18 | `drm_copilot` x18 |
| tests/discovery_runtime/test_initialization_conflicts.py | python | 9 | `drm_copilot` x9 |
| tests/discovery_runtime/test_legacy_adapters.py | python | 3 | `drm_copilot` x3 |
| tests/discovery_runtime/test_migration_capture.py | python | 12 | `drm_copilot` x12 |
| tests/discovery_runtime/test_migration_unknowns.py | python | 8 | `drm_copilot` x8 |
| tests/discovery_runtime/test_migration_v1.py | python | 16 | `drm_copilot` x16 |
| tests/discovery_runtime/test_mutation_commit.py | python | 5 | `drm_copilot` x5 |
| tests/discovery_runtime/test_mutation_filesystem.py | python | 3 | `drm_copilot` x3 |
| tests/discovery_runtime/test_mutation_plan.py | python | 6 | `drm_copilot` x6 |
| tests/discovery_runtime/test_observation_claims.py | python | 8 | `drm_copilot` x8 |
| tests/discovery_runtime/test_operation_grants.py | python | 10 | `drm_copilot` x10 |
| tests/discovery_runtime/test_package_contract.py | python | 8 | `drm-copilot` x2; `drm_copilot` x6 |
| tests/discovery_runtime/test_parity_axes.py | python | 4 | `drm_copilot` x4 |
| tests/discovery_runtime/test_parity_clients.py | python | 12 | `drm_copilot` x12 |
| tests/discovery_runtime/test_parity_metrics.py | python | 14 | `drm_copilot` x14 |
| tests/discovery_runtime/test_parity_models.py | python | 13 | `drm_copilot` x13 |
| tests/discovery_runtime/test_parity_report.py | python | 20 | `drm_copilot` x20 |
| tests/discovery_runtime/test_parity_report_projection.py | python | 9 | `drm_copilot` x9 |
| tests/discovery_runtime/test_parity_rules.py | python | 3 | `drm_copilot` x3 |
| tests/discovery_runtime/test_parsing.py | python | 2 | `drm_copilot` x2 |
| tests/discovery_runtime/test_parsing_limits.py | python | 2 | `drm_copilot` x2 |
| tests/discovery_runtime/test_path_collisions.py | python | 5 | `drm_copilot` x5 |
| tests/discovery_runtime/test_path_policy.py | python | 3 | `drm_copilot` x3 |
| tests/discovery_runtime/test_path_resolution.py | python | 7 | `drm_copilot` x7 |
| tests/discovery_runtime/test_profile_dimensions.py | python | 5 | `drm_copilot` x5 |
| tests/discovery_runtime/test_profile_v2.py | python | 4 | `drm_copilot` x4 |
| tests/discovery_runtime/test_protected_records.py | python | 5 | `drm_copilot` x5 |
| tests/discovery_runtime/test_public_combined_workflow.py | python | 8 | `drm_copilot` x8 |
| tests/discovery_runtime/test_public_host_workflow.py | python | 9 | `drm_copilot` x9 |
| tests/discovery_runtime/test_public_source_workflow.py | python | 8 | `drm_copilot` x8 |
| tests/discovery_runtime/test_public_target_workflow.py | python | 3 | `drm_copilot` x3 |
| tests/discovery_runtime/test_reference_uniqueness.py | python | 4 | `drm_copilot` x4 |
| tests/discovery_runtime/test_references.py | python | 7 | `drm_copilot` x7 |
| tests/discovery_runtime/test_references_reports.py | python | 3 | `drm_copilot` x3 |
| tests/discovery_runtime/test_report_models.py | python | 3 | `drm_copilot` x3 |
| tests/discovery_runtime/test_report_rendering.py | python | 4 | `drm_copilot` x4 |
| tests/discovery_runtime/test_repository_binding.py | python | 3 | `drm_copilot` x3 |
| tests/discovery_runtime/test_repository_reader.py | python | 1 | `drm_copilot` x1 |
| tests/discovery_runtime/test_resources.py | python | 3 | `drm_copilot` x3 |
| tests/discovery_runtime/test_revision_rules.py | python | 9 | `drm_copilot` x9 |
| tests/discovery_runtime/test_runtime_claims.py | python | 4 | `drm_copilot` x4 |
| tests/discovery_runtime/test_schema_formats.py | python | 1 | `drm_copilot` x1 |
| tests/discovery_runtime/test_schema_validation.py | python | 4 | `drm_copilot` x4 |
| tests/discovery_runtime/test_sentinel_consumption_fixture.py | python | 1 | `drm_copilot` x1 |
| tests/discovery_runtime/test_service.py | python | 21 | `drm_copilot` x21 |
| tests/discovery_runtime/test_service_boundaries.py | python | 19 | `drm_copilot` x19 |
| tests/discovery_runtime/test_service_context_guards.py | python | 12 | `drm_copilot` x12 |
| tests/discovery_runtime/test_service_failures.py | python | 9 | `drm_copilot` x9 |
| tests/discovery_runtime/test_service_finalization.py | python | 5 | `drm_copilot` x5 |
| tests/discovery_runtime/test_service_host_admission.py | python | 4 | `drm_copilot` x4 |
| tests/discovery_runtime/test_service_inspection_guards.py | python | 17 | `drm_copilot` x17 |
| tests/discovery_runtime/test_service_migration.py | python | 11 | `drm_copilot` x11 |
| tests/discovery_runtime/test_service_mutation_guards.py | python | 16 | `drm_copilot` x16 |
| tests/discovery_runtime/test_service_preparation.py | python | 1 | `drm_copilot` x1 |
| tests/discovery_runtime/test_service_publication.py | python | 6 | `drm_copilot` x6 |
| tests/discovery_runtime/test_service_report_guards.py | python | 13 | `drm_copilot` x13 |
| tests/discovery_runtime/test_service_request_rules.py | python | 5 | `drm_copilot` x5 |
| tests/discovery_runtime/test_service_result_limits.py | python | 6 | `drm_copilot` x6 |
| tests/discovery_runtime/test_service_selection.py | python | 11 | `drm_copilot` x11 |
| tests/discovery_runtime/test_snapshot.py | python | 8 | `drm_copilot` x8 |
| tests/discovery_runtime/test_snapshot_export.py | python | 13 | `drm_copilot` x13 |
| tests/discovery_runtime/test_snapshot_import.py | python | 14 | `drm_copilot` x14 |
| tests/discovery_runtime/test_snapshot_imports.py | python | 5 | `drm_copilot` x5 |
| tests/discovery_runtime/test_snapshot_io.py | python | 6 | `drm_copilot` x6 |
| tests/discovery_runtime/test_snapshot_loading.py | python | 5 | `drm_copilot` x5 |
| tests/discovery_runtime/test_snapshot_loading_inventory.py | python | 8 | `drm_copilot` x8 |
| tests/discovery_runtime/test_snapshot_replica_resolution.py | python | 1 | `drm_copilot` x1 |
| tests/discovery_runtime/test_source_read_limits.py | python | 7 | `drm_copilot` x7 |
| tests/discovery_runtime/test_source_read_snapshot_scope.py | python | 5 | `drm_copilot` x5 |
| tests/discovery_runtime/test_source_reads.py | python | 6 | `drm_copilot` x6 |
| tests/discovery_runtime/test_t2_properties.py | python | 4 | `drm_copilot` x4 |
| tests/discovery_runtime/test_tool_authorization_fixture.py | python | 1 | `drm_copilot` x1 |
| tests/discovery_runtime/test_validation_modes.py | python | 6 | `drm_copilot` x6 |
| tests/discovery_runtime/validation_test_support.py | python | 7 | `drm_copilot` x7 |
| tests/schemas/discovery/test_v2_common_schemas.py | python | 1 | `drm_copilot` x1 |
| tests/schemas/discovery/test_v2_control_schemas.py | python | 1 | `drm_copilot` x1 |
| tests/schemas/discovery/test_v2_inventory_schemas.py | python | 1 | `drm_copilot` x1 |
| tests/schemas/discovery/test_v2_observation_schemas.py | python | 1 | `drm_copilot` x1 |
| tests/schemas/discovery/test_v2_service_result_failures.py | python | 4 | `drm_copilot` x4 |
| tests/schemas/discovery/test_v2_target_schemas.py | python | 1 | `drm_copilot` x1 |
| tests/schemas/discovery/v2_control_test_support.py | python | 1 | `mcp__drm-copilot__` x1 |
| tests/scripts/dev_tools/blast_radius_parity_test_support.py | python | 2 | `drm-copilot` x2 |
| tests/scripts/dev_tools/codex_native_converter/test_rewrites.py | python | 2 | `drmCopilotExtension` x2 |
| tests/scripts/dev_tools/discovery/analyzer/test_cli.py | python | 5 | `drm_copilot` x5 |
| tests/scripts/dev_tools/discovery/analyzer/test_domain_neutrality.py | python | 5 | `drm_copilot` x5 |
| tests/scripts/dev_tools/discovery/analyzer/test_source_text.py | python | 1 | `drm_copilot` x1 |
| tests/scripts/dev_tools/discovery/analyzer/test_stack_cli.py | python | 4 | `drm_copilot` x4 |
| tests/scripts/dev_tools/discovery/analyzer/test_stack_neutrality.py | python | 1 | `drm_copilot` x1 |
| tests/scripts/dev_tools/discovery/analyzer/test_vsto_compatibility.py | python | 10 | `drm_copilot` x10 |
| tests/scripts/dev_tools/discovery/analyzer/test_vsto_office.py | python | 2 | `drm_copilot` x2 |
| tests/scripts/dev_tools/discovery/test_domain_neutrality.py | python | 4 | `drm_copilot` x4 |
| tests/scripts/dev_tools/discovery/test_domain_profile.py | python | 4 | `drm_copilot` x4 |
| tests/scripts/dev_tools/discovery/test_init_cli.py | python | 2 | `drm_copilot` x2 |
| tests/scripts/dev_tools/discovery/test_init_flow.py | python | 1 | `drm_copilot` x1 |
| tests/scripts/dev_tools/discovery/test_init_models.py | python | 2 | `drm_copilot` x2 |
| tests/scripts/dev_tools/discovery/test_io.py | python | 1 | `drm_copilot` x1 |
| tests/scripts/dev_tools/discovery/test_profile_cli.py | python | 2 | `drm_copilot` x2 |
| tests/scripts/dev_tools/discovery/test_rendering.py | python | 1 | `drm_copilot` x1 |
| tests/scripts/dev_tools/merge_queue_documentation_expectations.py | python | 2 | `drm-copilot` x2 |
| tests/scripts/dev_tools/pr_context/test_issue_reference_pattern.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/pr_context/test_verification_evidence.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/push_down_customizations_test_support.py | python | 3 | `drm-copilot` x3 |
| tests/scripts/dev_tools/push_down_handoff_test_support.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_acceptance_generation_projection.py | python | 7 | `drm_copilot` x7 |
| tests/scripts/dev_tools/test_bash_command_shape_surfaces.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_blast_radius_combination_threshold.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_blast_radius_config.py | python | 3 | `drm-copilot` x3 |
| tests/scripts/dev_tools/test_blast_radius_config_parity.py | python | 2 | `drm-copilot` x2 |
| tests/scripts/dev_tools/test_blast_radius_config_tolerance_keys.py | python | 2 | `drm-copilot` x2 |
| tests/scripts/dev_tools/test_blast_radius_contract_weight.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_blast_radius_extraction_rules.py | python | 4 | `drm-copilot` x4 |
| tests/scripts/dev_tools/test_blast_radius_mergeable_paths.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_blast_radius_regression_452.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_blast_radius_verification_integrity.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_build_discovery_runtime.py | python | 15 | `drm-copilot` x2; `drm_copilot` x13 |
| tests/scripts/dev_tools/test_build_discovery_runtime_io.py | python | 2 | `drm_copilot` x2 |
| tests/scripts/dev_tools/test_check_quality_tiers.py | python | 2 | `drm-copilot` x2 |
| tests/scripts/dev_tools/test_ci_gate_all_checks_contracts.py | python | 2 | `drm-copilot` x2 |
| tests/scripts/dev_tools/test_ci_gate_epic_child_contracts.py | python | 2 | `drm-copilot` x2 |
| tests/scripts/dev_tools/test_claude_planning_integrity_contracts.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_claude_rules_frontmatter.py | python | 2 | `drm-copilot` x2 |
| tests/scripts/dev_tools/test_codex_agent_role_schema.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_codex_agent_wrapper_contracts.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_codex_core_manifest_closure.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_codex_full_migration_inventory.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_codex_handoff_contract_parity.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_codex_model_policy_config_parity.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_codex_model_routing_skill.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_codex_orchestration_contracts.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_codex_topology_policy_config_parity.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_completion_gate_documentation_contracts.py | python | 4 | `mcp__drm-copilot__` x2; `drm-copilot` x2 |
| tests/scripts/dev_tools/test_csharp_orchestration_contracts.py | python | 5 | `drm-copilot` x5 |
| tests/scripts/dev_tools/test_dependabot_config_contract.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_discovery_agent_contracts.py | python | 1 | `drmcopilotextension` x1 |
| tests/scripts/dev_tools/test_discovery_build_identity.py | python | 6 | `drm-copilot` x2; `drm_copilot` x4 |
| tests/scripts/dev_tools/test_discovery_publication_contracts.py | python | 7 | `drmcopilotextension` x2; `mcp__drm-copilot__` x2; `drm-copilot` x3 |
| tests/scripts/dev_tools/test_epic_cross_dependency_parity_corpus.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_epic_orchestrate_main_sync_contract.py | python | 2 | `drm-copilot` x2 |
| tests/scripts/dev_tools/test_epic_run_kickoff_discovery_contract.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_epic_skill_script_citations_shipped.py | python | 2 | `drm-copilot` x2 |
| tests/scripts/dev_tools/test_epic_wave_barrier_early_start.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_evidence_timestamp_contracts.py | python | 2 | `drm-copilot` x2 |
| tests/scripts/dev_tools/test_execution_environment_brief_contracts.py | python | 4 | `drm-copilot` x4 |
| tests/scripts/dev_tools/test_host_environment_contracts.py | python | 10 | `drm-copilot` x10 |
| tests/scripts/dev_tools/test_legacy_discovery_skills_contracts.py | python | 3 | `drmcopilotextension` x1; `drm-copilot` x2 |
| tests/scripts/dev_tools/test_minor_audit_acceptance_criteria_contracts.py | python | 6 | `drm-copilot` x6 |
| tests/scripts/dev_tools/test_orchestration_guardrail_contracts.py | python | 2 | `drm-copilot` x2 |
| tests/scripts/dev_tools/test_orchestration_handoff_paths.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_orchestration_handoff_versions.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_orchestration_routing_config_parity.py | python | 2 | `drm-copilot` x2 |
| tests/scripts/dev_tools/test_orchestrator_direct_command_contracts.py | python | 11 | `drmCopilotExtension` x7; `drm-copilot` x4 |
| tests/scripts/dev_tools/test_orchestrator_state_blocked_reason_parity.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_orchestrator_state_issue_adoption_parity.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_orchestrator_state_promotion_type_parity.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_orchestrator_state_remediation_loop_parity.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_orchestrator_state_required_keys_docs.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_parallel_cohort_barrier_parity.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_parallel_drift_detection_quiesce.py | python | 5 | `drm-copilot` x5 |
| tests/scripts/dev_tools/test_parallel_issue_combination_contracts.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_parallel_planner_no_scratch_worktree_contracts.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_parallel_planner_surface_contracts.py | python | 1 | `mcp__drm-copilot__` x1 |
| tests/scripts/dev_tools/test_parallel_state_scheduling_parity.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_plan_gate_document.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_plan_gate_document_docs.py | python | 2 | `drm-copilot` x2 |
| tests/scripts/dev_tools/test_plan_gate_document_parity.py | python | 3 | `drm-copilot` x3 |
| tests/scripts/dev_tools/test_plan_gate_guideline_cutoff.py | python | 3 | `drm-copilot` x3 |
| tests/scripts/dev_tools/test_plan_gate_parity.py | python | 3 | `drm-copilot` x3 |
| tests/scripts/dev_tools/test_plan_gate_scratch.py | python | 2 | `drm-copilot` x2 |
| tests/scripts/dev_tools/test_plan_gate_scratch_docs.py | python | 2 | `drm-copilot` x2 |
| tests/scripts/dev_tools/test_plan_gate_scratch_whitespace.py | python | 6 | `drm-copilot` x6 |
| tests/scripts/dev_tools/test_poshqc_bundled_parity.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_pr_context_freshness.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_push_down_claude_blast_radius_default_tolerance.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_push_down_claude_blast_radius_derive_core.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_push_down_claude_blast_radius_derive_core_guard.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_push_down_claude_blast_radius_derive_manifests.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_push_down_claude_blast_radius_overlay.py | python | 2 | `drm-copilot` x2 |
| tests/scripts/dev_tools/test_push_down_claude_blast_radius_overlay_demote.py | python | 2 | `drm-copilot` x2 |
| tests/scripts/dev_tools/test_push_down_claude_config_carriage.py | python | 2 | `drm-copilot` x2 |
| tests/scripts/dev_tools/test_push_down_claude_destination_writes.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_push_down_claude_exclusion_filter.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_push_down_claude_exclusion_parity.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_push_down_claude_overlay_parity.py | python | 2 | `drm-copilot` x2 |
| tests/scripts/dev_tools/test_push_down_claude_pack_end_to_end.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_push_down_claude_pack_manifest_completeness.py | python | 3 | `drm-copilot` x3 |
| tests/scripts/dev_tools/test_push_down_claude_pack_selection.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_push_down_claude_parity.py | python | 3 | `drm-copilot` x3 |
| tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py | python | 2 | `drm-copilot` x2 |
| tests/scripts/dev_tools/test_push_down_codex_and_agents_customizations.py | python | 8 | `drm-copilot` x8 |
| tests/scripts/dev_tools/test_push_down_codex_and_agents_pack_manifest_completeness.py | python | 2 | `drm-copilot` x2 |
| tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py | python | 16 | `@danmoisan/drm-copilot-mcp` x1; `drm_copilot` x11; `drm-copilot` x4 |
| tests/scripts/dev_tools/test_push_down_codex_and_agents_virtual_paths.py | python | 2 | `drm-copilot` x2 |
| tests/scripts/dev_tools/test_push_down_codex_pack_selection.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_push_down_copilot_customizations_helpers.py | python | 5 | `drmCopilotExtension` x3; `drm-copilot` x2 |
| tests/scripts/dev_tools/test_push_down_copilot_customizations_rewrites.py | python | 8 | `drmCopilotExtension` x5; `drm-copilot` x3 |
| tests/scripts/dev_tools/test_push_down_issue_824_follow_ups.py | python | 5 | `drm-copilot` x5 |
| tests/scripts/dev_tools/test_push_down_pack_manifest_dependency_closure.py | python | 2 | `drm-copilot` x2 |
| tests/scripts/dev_tools/test_push_down_tier_rule_adoption_gate.py | python | 3 | `drm-copilot` x3 |
| tests/scripts/dev_tools/test_pyright_config_alignment.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_quality_tiers_contract.py | python | 5 | `drm-copilot` x5 |
| tests/scripts/dev_tools/test_quality_tiers_contract_classification.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_scratch_location_contracts.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_single_pass_preflight_contracts.py | python | 3 | `drm-copilot` x3 |
| tests/scripts/dev_tools/test_skill_bundle_contract_repo.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_typescript_toolchain_instruction_contracts.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_validate_discovery_artifacts_dispatch.py | python | 2 | `drm_copilot` x2 |
| tests/scripts/dev_tools/test_validate_discovery_schema_artifacts.py | python | 1 | `drm_copilot` x1 |
| tests/scripts/dev_tools/test_validate_epic_orchestrator_state_wave_barrier.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/test_validate_epic_planner_state_planner_worktrees.py | python | 1 | `drm-copilot` x1 |
| tests/scripts/dev_tools/typescript_twin_test_support.py | python | 2 | `drm-copilot` x2 |

### Path Renames

| Old | New | Unit | Status |
| --- | --- | --- | --- |
| packages/discovery-runtime/src/drm_copilot_discovery | packages/discovery-runtime/src/drm_harness_discovery | directory | applied |

### .dev/active Folders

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

### Skipped Files

None.

### Cross-Surface References

None.

### Hash-Coupled Advisories

| Path Glob | Owner Surface | Note |
| --- | --- | --- |
| examples/discovery/v2/**/scn-*.feature | residual | named by content hash |
| packages/discovery-runtime/src/*/_build_manifest.json | python | records sha256 of package files |
| tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py | harness | pins byte hashes of harness files |

### .dev Areas Outside D1a

| Area | Files With Tokens |
| --- | --- |
| .dev/engineering/ | 36 |
| .dev/epics/ | 22 |
| .dev/parallel/ | 14 |
| .dev/potential/ | 19 |
| .dev/research/ | 23 |
