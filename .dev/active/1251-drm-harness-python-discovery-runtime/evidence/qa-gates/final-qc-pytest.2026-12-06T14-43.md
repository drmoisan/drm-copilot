# Final QC: pytest full suite with coverage (remediation cycle 2, P3-T2)

Timestamp: 2026-12-06T14-43
Command: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov=drm_harness_discovery --cov=scripts.dev_tools --cov-branch --cov-report=term-missing --cov-report=json:SCRATCH/issue-1251-final2-coverage.json --junitxml=SCRATCH/issue-1251-final2-junit.xml
EXIT_CODE: 1
Output Summary: one parallel pytest -n auto run of the full suite on the synced head, no node deselected. JUnit: tests=17152, failures=21, errors=0, skipped=6 (17125 passed, 21 failed, 6 skipped; pytest wall time 185.39 s). Repo-wide coverage from the JSON report: line 97.96%, branch 95.38% (34223 statements, 12866 branches). F1 files: scripts/dev_tools/skill_bundle_contract_cli.py 93.10% line / 77.27% branch; scripts/dev_tools/generate_codex_agent_variants.py 95.28% / 90.91%. The failing set F (21 nodes, below) equals the 21 pending-integration nodes of pending-integration.2026-12-06T14-12.md; it is classified in P3-T3.
Pass type: full
Tier: CURRENT
Restart reason: none
Trigger files: none
Duration seconds: 190

## Failing node set F (from the JUnit file)

- tests/scripts/dev_tools/test_completion_gate_documentation_contracts.py::test_feature_review_agent_body_validates_each_review_artifact_type
- tests/scripts/dev_tools/test_completion_gate_documentation_contracts.py::test_feature_review_agent_grants_mcp_artifact_validator
- tests/scripts/dev_tools/test_discovery_agent_contracts.py::test_tool_allowlist_is_exact_and_has_no_root_or_general_capability[legacy-parity-analyst]
- tests/scripts/dev_tools/test_discovery_agent_contracts.py::test_tool_allowlist_is_exact_and_has_no_root_or_general_capability[migration-coverage-reviewer]
- tests/scripts/dev_tools/test_discovery_agent_contracts.py::test_tool_allowlist_is_exact_and_has_no_root_or_general_capability[requirements-reconciler]
- tests/scripts/dev_tools/test_discovery_agent_contracts.py::test_tool_allowlist_is_exact_and_has_no_root_or_general_capability[runtime-characterization-analyst]
- tests/scripts/dev_tools/test_discovery_publication_contracts.py::test_role_tools_resolve_to_registered_mcp_tools[legacy-parity-analyst]
- tests/scripts/dev_tools/test_discovery_publication_contracts.py::test_role_tools_resolve_to_registered_mcp_tools[migration-coverage-reviewer]
- tests/scripts/dev_tools/test_discovery_publication_contracts.py::test_role_tools_resolve_to_registered_mcp_tools[requirements-reconciler]
- tests/scripts/dev_tools/test_discovery_publication_contracts.py::test_role_tools_resolve_to_registered_mcp_tools[runtime-characterization-analyst]
- tests/scripts/dev_tools/test_execution_environment_brief_contracts.py::test_brief_ci_section_names_jobs_and_required_contexts
- tests/scripts/dev_tools/test_host_environment_contracts.py::test_development_node_workflow_matches_host_baseline[_drm-harness-extension-tests.yml]
- tests/scripts/dev_tools/test_host_environment_contracts.py::test_local_workspace_uses_live_source_and_isolated_linux_dependencies
- tests/scripts/dev_tools/test_orchestration_guardrail_contracts.py::test_claude_feature_promotion_lifecycle_requires_mcp_preflight
- tests/scripts/dev_tools/test_orchestrator_direct_command_contracts.py::test_mirrored_orchestrator_agents_match_root_direct_command_contracts
- tests/scripts/dev_tools/test_orchestrator_direct_command_contracts.py::test_root_orchestrators_use_direct_new_active_feature_folder_commands
- tests/scripts/dev_tools/test_orchestrator_direct_command_contracts.py::test_root_orchestrators_use_direct_potential_entry_commands
- tests/scripts/dev_tools/test_orchestrator_direct_command_contracts.py::test_root_orchestrators_use_direct_potential_to_issue_commands
- tests/scripts/dev_tools/test_parallel_planner_surface_contracts.py::test_agent_frontmatter_declares_required_tool_allowlist
- tests/scripts/dev_tools/test_push_down_codex_and_agents_customizations.py::test_every_selected_pack_generates_identical_handoff_runtime_files
- tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py::test_codex_config_files_retain_full_drm_harness_transport

Test files of F: tests/scripts/dev_tools/test_completion_gate_documentation_contracts.py tests/scripts/dev_tools/test_discovery_agent_contracts.py tests/scripts/dev_tools/test_discovery_publication_contracts.py tests/scripts/dev_tools/test_execution_environment_brief_contracts.py tests/scripts/dev_tools/test_host_environment_contracts.py tests/scripts/dev_tools/test_orchestration_guardrail_contracts.py tests/scripts/dev_tools/test_orchestrator_direct_command_contracts.py tests/scripts/dev_tools/test_parallel_planner_surface_contracts.py tests/scripts/dev_tools/test_push_down_codex_and_agents_customizations.py tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py 

## Per-file coverage (JSON report; branch 100.00 shown for files with no branches)

| Path | Line % | Branch % | Statements | Branches |
| --- | --- | --- | --- | --- |
| packages/discovery-runtime/src/drm_harness_discovery/__init__.py | 100.00 | 100.00 | 4 | 0 |
| packages/discovery-runtime/src/drm_harness_discovery/acceptance_generation_context.py | 98.40 | 95.16 | 187 | 62 |
| packages/discovery-runtime/src/drm_harness_discovery/acceptance_generation.py | 97.92 | 95.65 | 144 | 46 |
| packages/discovery-runtime/src/drm_harness_discovery/acceptance_models.py | 100.00 | 100.00 | 180 | 82 |
| packages/discovery-runtime/src/drm_harness_discovery/acceptance_render_text.py | 95.74 | 92.00 | 94 | 50 |
| packages/discovery-runtime/src/drm_harness_discovery/acceptance_rules.py | 98.68 | 96.05 | 151 | 76 |
| packages/discovery-runtime/src/drm_harness_discovery/activation_filesystem.py | 100.00 | 100.00 | 102 | 30 |
| packages/discovery-runtime/src/drm_harness_discovery/activation_models.py | 100.00 | 100.00 | 28 | 4 |
| packages/discovery-runtime/src/drm_harness_discovery/activation_store.py | 100.00 | 100.00 | 162 | 58 |
| packages/discovery-runtime/src/drm_harness_discovery/agent_output.py | 99.29 | 98.53 | 141 | 68 |
| packages/discovery-runtime/src/drm_harness_discovery/analyzer/__init__.py | 100.00 | 100.00 | 3 | 0 |
| packages/discovery-runtime/src/drm_harness_discovery/analyzer/api_access.py | 100.00 | 100.00 | 91 | 30 |
| packages/discovery-runtime/src/drm_harness_discovery/analyzer/api_syntax.py | 100.00 | 100.00 | 115 | 64 |
| packages/discovery-runtime/src/drm_harness_discovery/analyzer/com_interop.py | 100.00 | 100.00 | 121 | 46 |
| packages/discovery-runtime/src/drm_harness_discovery/analyzer/com_syntax.py | 100.00 | 100.00 | 85 | 42 |
| packages/discovery-runtime/src/drm_harness_discovery/analyzer/configuration_input.py | 98.53 | 93.33 | 204 | 90 |
| packages/discovery-runtime/src/drm_harness_discovery/analyzer/configuration.py | 100.00 | 100.00 | 89 | 32 |
| packages/discovery-runtime/src/drm_harness_discovery/analyzer/csharp_declarations.py | 100.00 | 100.00 | 174 | 98 |
| packages/discovery-runtime/src/drm_harness_discovery/analyzer/csharp_tokens.py | 98.98 | 97.92 | 98 | 48 |
| packages/discovery-runtime/src/drm_harness_discovery/analyzer/dependencies.py | 100.00 | 100.00 | 149 | 62 |
| packages/discovery-runtime/src/drm_harness_discovery/analyzer/dependency_dotnet.py | 100.00 | 100.00 | 141 | 72 |
| packages/discovery-runtime/src/drm_harness_discovery/analyzer/dependency_inputs.py | 100.00 | 100.00 | 174 | 74 |
| packages/discovery-runtime/src/drm_harness_discovery/analyzer/dependency_node.py | 100.00 | 100.00 | 103 | 52 |
| packages/discovery-runtime/src/drm_harness_discovery/analyzer/dependency_python.py | 100.00 | 100.00 | 156 | 86 |
| packages/discovery-runtime/src/drm_harness_discovery/analyzer/dependency_values.py | 100.00 | 100.00 | 101 | 68 |
| packages/discovery-runtime/src/drm_harness_discovery/analyzer/dotnet_inventory.py | 100.00 | 100.00 | 137 | 36 |
| packages/discovery-runtime/src/drm_harness_discovery/analyzer/dotnet_projects.py | 100.00 | 100.00 | 126 | 50 |
| packages/discovery-runtime/src/drm_harness_discovery/analyzer/emitter.py | 100.00 | 100.00 | 100 | 48 |
| packages/discovery-runtime/src/drm_harness_discovery/analyzer/event_subscriptions.py | 100.00 | 100.00 | 47 | 28 |
| packages/discovery-runtime/src/drm_harness_discovery/analyzer/filesystem_access.py | 100.00 | 100.00 | 11 | 0 |
| packages/discovery-runtime/src/drm_harness_discovery/analyzer/findings.py | 100.00 | 100.00 | 22 | 2 |
| packages/discovery-runtime/src/drm_harness_discovery/analyzer/input_capture.py | 100.00 | 100.00 | 112 | 46 |
| packages/discovery-runtime/src/drm_harness_discovery/analyzer/inventory.py | 100.00 | 100.00 | 80 | 22 |
| packages/discovery-runtime/src/drm_harness_discovery/analyzer/models.py | 100.00 | 100.00 | 109 | 24 |
| packages/discovery-runtime/src/drm_harness_discovery/analyzer/optional/__init__.py | 100.00 | 100.00 | 0 | 0 |
| packages/discovery-runtime/src/drm_harness_discovery/analyzer/optional/vsto_office.py | 100.00 | 100.00 | 127 | 34 |
| packages/discovery-runtime/src/drm_harness_discovery/analyzer/optional/vsto_patterns.py | 100.00 | 100.00 | 16 | 0 |
| packages/discovery-runtime/src/drm_harness_discovery/analyzer/optional/vsto_syntax.py | 100.00 | 100.00 | 162 | 92 |
| packages/discovery-runtime/src/drm_harness_discovery/analyzer/pipeline.py | 100.00 | 100.00 | 70 | 18 |
| packages/discovery-runtime/src/drm_harness_discovery/analyzer/registry_access.py | 100.00 | 100.00 | 9 | 0 |
| packages/discovery-runtime/src/drm_harness_discovery/analyzer/registry.py | 100.00 | 100.00 | 80 | 38 |
| packages/discovery-runtime/src/drm_harness_discovery/analyzer/solution_input.py | 100.00 | 100.00 | 63 | 34 |
| packages/discovery-runtime/src/drm_harness_discovery/analyzer/source_text.py | 100.00 | 100.00 | 145 | 50 |
| packages/discovery-runtime/src/drm_harness_discovery/analyzer/test_reference_syntax.py | 98.39 | 97.37 | 62 | 38 |
| packages/discovery-runtime/src/drm_harness_discovery/analyzer/test_references.py | 98.12 | 94.83 | 160 | 58 |
| packages/discovery-runtime/src/drm_harness_discovery/analyzer/ui_callbacks.py | 100.00 | 100.00 | 164 | 58 |
| packages/discovery-runtime/src/drm_harness_discovery/analyzer/xml_input.py | 100.00 | 100.00 | 101 | 32 |
| packages/discovery-runtime/src/drm_harness_discovery/build_identity.py | 100.00 | 100.00 | 225 | 96 |
| packages/discovery-runtime/src/drm_harness_discovery/catalog.py | 100.00 | 100.00 | 187 | 86 |
| packages/discovery-runtime/src/drm_harness_discovery/claim_rules.py | 99.22 | 97.22 | 128 | 72 |
| packages/discovery-runtime/src/drm_harness_discovery/cli_arguments.py | 100.00 | 100.00 | 182 | 70 |
| packages/discovery-runtime/src/drm_harness_discovery/cli_commands.py | 100.00 | 100.00 | 41 | 10 |
| packages/discovery-runtime/src/drm_harness_discovery/cli.py | 100.00 | 100.00 | 147 | 12 |
| packages/discovery-runtime/src/drm_harness_discovery/completion_report.py | 100.00 | 100.00 | 95 | 24 |
| packages/discovery-runtime/src/drm_harness_discovery/completion_rules.py | 100.00 | 100.00 | 72 | 46 |
| packages/discovery-runtime/src/drm_harness_discovery/configuration.py | 100.00 | 100.00 | 123 | 48 |
| packages/discovery-runtime/src/drm_harness_discovery/coverage_population.py | 98.26 | 92.00 | 115 | 50 |
| packages/discovery-runtime/src/drm_harness_discovery/coverage_report.py | 100.00 | 100.00 | 111 | 26 |
| packages/discovery-runtime/src/drm_harness_discovery/coverage_rules.py | 100.00 | 100.00 | 106 | 62 |
| packages/discovery-runtime/src/drm_harness_discovery/coverage_scope_rules.py | 100.00 | 100.00 | 142 | 78 |
| packages/discovery-runtime/src/drm_harness_discovery/decision_rules.py | 100.00 | 100.00 | 183 | 76 |
| packages/discovery-runtime/src/drm_harness_discovery/dimension_rules.py | 100.00 | 100.00 | 98 | 32 |
| packages/discovery-runtime/src/drm_harness_discovery/doctor.py | 100.00 | 100.00 | 142 | 42 |
| packages/discovery-runtime/src/drm_harness_discovery/domain_profile_models.py | 100.00 | 100.00 | 55 | 14 |
| packages/discovery-runtime/src/drm_harness_discovery/domain_profile.py | 99.51 | 98.78 | 203 | 82 |
| packages/discovery-runtime/src/drm_harness_discovery/draft_contracts.py | 99.17 | 97.37 | 120 | 38 |
| packages/discovery-runtime/src/drm_harness_discovery/draft_scenarios.py | 100.00 | 100.00 | 50 | 14 |
| packages/discovery-runtime/src/drm_harness_discovery/evidence_linking.py | 100.00 | 100.00 | 108 | 38 |
| packages/discovery-runtime/src/drm_harness_discovery/evidence_rules.py | 100.00 | 100.00 | 110 | 42 |
| packages/discovery-runtime/src/drm_harness_discovery/extension_inputs.py | 100.00 | 100.00 | 187 | 76 |
| packages/discovery-runtime/src/drm_harness_discovery/extension_results.py | 100.00 | 100.00 | 122 | 46 |
| packages/discovery-runtime/src/drm_harness_discovery/extension_validation.py | 100.00 | 100.00 | 214 | 102 |
| packages/discovery-runtime/src/drm_harness_discovery/findings.py | 100.00 | 97.22 | 78 | 36 |
| packages/discovery-runtime/src/drm_harness_discovery/gateway_host_baseline.py | 96.30 | 90.00 | 81 | 30 |
| packages/discovery-runtime/src/drm_harness_discovery/gateway_host_reads.py | 100.00 | 100.00 | 34 | 8 |
| packages/discovery-runtime/src/drm_harness_discovery/gateway_host_store.py | 90.00 | 83.33 | 30 | 6 |
| packages/discovery-runtime/src/drm_harness_discovery/gateway_host.py | 96.24 | 91.67 | 133 | 12 |
| packages/discovery-runtime/src/drm_harness_discovery/gateway_local.py | 99.32 | 97.50 | 147 | 40 |
| packages/discovery-runtime/src/drm_harness_discovery/gateway.py | 99.31 | 100.00 | 145 | 36 |
| packages/discovery-runtime/src/drm_harness_discovery/gherkin.py | 99.32 | 98.28 | 148 | 58 |
| packages/discovery-runtime/src/drm_harness_discovery/init_flow.py | 98.53 | 94.44 | 136 | 36 |
| packages/discovery-runtime/src/drm_harness_discovery/init_io.py | 97.86 | 94.00 | 140 | 50 |
| packages/discovery-runtime/src/drm_harness_discovery/init_models.py | 100.00 | 100.00 | 30 | 0 |
| packages/discovery-runtime/src/drm_harness_discovery/init_projection.py | 100.00 | 100.00 | 178 | 60 |
| packages/discovery-runtime/src/drm_harness_discovery/io.py | 100.00 | 100.00 | 16 | 2 |
| packages/discovery-runtime/src/drm_harness_discovery/migration_capture.py | 96.67 | 90.91 | 120 | 44 |
| packages/discovery-runtime/src/drm_harness_discovery/migration_conversion.py | 100.00 | 100.00 | 76 | 26 |
| packages/discovery-runtime/src/drm_harness_discovery/migration_models.py | 100.00 | 100.00 | 96 | 22 |
| packages/discovery-runtime/src/drm_harness_discovery/migration_v1.py | 100.00 | 100.00 | 131 | 46 |
| packages/discovery-runtime/src/drm_harness_discovery/models.py | 100.00 | 100.00 | 84 | 36 |
| packages/discovery-runtime/src/drm_harness_discovery/mutation_filesystem.py | 99.07 | 94.44 | 216 | 54 |
| packages/discovery-runtime/src/drm_harness_discovery/mutation_io.py | 99.26 | 97.22 | 136 | 36 |
| packages/discovery-runtime/src/drm_harness_discovery/mutation_plan.py | 98.60 | 96.88 | 214 | 96 |
| packages/discovery-runtime/src/drm_harness_discovery/operation_grants.py | 96.15 | 91.67 | 26 | 12 |
| packages/discovery-runtime/src/drm_harness_discovery/operations.py | 100.00 | 100.00 | 153 | 38 |
| packages/discovery-runtime/src/drm_harness_discovery/parity_entry_rules.py | 98.56 | 94.64 | 139 | 56 |
| packages/discovery-runtime/src/drm_harness_discovery/parity_metrics.py | 100.00 | 91.07 | 151 | 56 |
| packages/discovery-runtime/src/drm_harness_discovery/parity_models.py | 100.00 | 100.00 | 35 | 0 |
| packages/discovery-runtime/src/drm_harness_discovery/parity_report.py | 100.00 | 100.00 | 45 | 8 |
| packages/discovery-runtime/src/drm_harness_discovery/parity_rules.py | 100.00 | 100.00 | 104 | 38 |
| packages/discovery-runtime/src/drm_harness_discovery/parity_target_rules.py | 100.00 | 98.00 | 99 | 50 |
| packages/discovery-runtime/src/drm_harness_discovery/parsing.py | 97.09 | 97.67 | 206 | 86 |
| packages/discovery-runtime/src/drm_harness_discovery/path_models.py | 100.00 | 100.00 | 98 | 34 |
| packages/discovery-runtime/src/drm_harness_discovery/path_policy.py | 100.00 | 100.00 | 161 | 86 |
| packages/discovery-runtime/src/drm_harness_discovery/profile_models.py | 100.00 | 100.00 | 173 | 20 |
| packages/discovery-runtime/src/drm_harness_discovery/profile_v2.py | 100.00 | 100.00 | 153 | 36 |
| packages/discovery-runtime/src/drm_harness_discovery/protected_records.py | 96.40 | 96.15 | 111 | 52 |
| packages/discovery-runtime/src/drm_harness_discovery/reference_links.py | 100.00 | 97.06 | 93 | 68 |
| packages/discovery-runtime/src/drm_harness_discovery/references.py | 98.84 | 97.62 | 172 | 84 |
| packages/discovery-runtime/src/drm_harness_discovery/rendering.py | 100.00 | 100.00 | 15 | 2 |
| packages/discovery-runtime/src/drm_harness_discovery/report_models.py | 100.00 | 100.00 | 138 | 64 |
| packages/discovery-runtime/src/drm_harness_discovery/report_rendering.py | 100.00 | 100.00 | 17 | 4 |
| packages/discovery-runtime/src/drm_harness_discovery/repository_binding.py | 100.00 | 100.00 | 49 | 12 |
| packages/discovery-runtime/src/drm_harness_discovery/repository_reader.py | 100.00 | 100.00 | 83 | 24 |
| packages/discovery-runtime/src/drm_harness_discovery/resources.py | 100.00 | 100.00 | 103 | 34 |
| packages/discovery-runtime/src/drm_harness_discovery/revision_rules.py | 99.47 | 98.15 | 187 | 108 |
| packages/discovery-runtime/src/drm_harness_discovery/runtime_claim_rules.py | 97.83 | 91.67 | 92 | 60 |
| packages/discovery-runtime/src/drm_harness_discovery/schema_validation.py | 100.00 | 100.00 | 146 | 60 |
| packages/discovery-runtime/src/drm_harness_discovery/service_bootstrap.py | 95.50 | 82.14 | 111 | 28 |
| packages/discovery-runtime/src/drm_harness_discovery/service_contracts.py | 100.00 | 100.00 | 132 | 26 |
| packages/discovery-runtime/src/drm_harness_discovery/service_finalization.py | 95.45 | 87.50 | 44 | 16 |
| packages/discovery-runtime/src/drm_harness_discovery/service_inspection.py | 99.17 | 97.06 | 121 | 34 |
| packages/discovery-runtime/src/drm_harness_discovery/service_mutations.py | 100.00 | 100.00 | 96 | 40 |
| packages/discovery-runtime/src/drm_harness_discovery/service_preparation.py | 95.00 | 95.00 | 60 | 20 |
| packages/discovery-runtime/src/drm_harness_discovery/service_reports.py | 100.00 | 100.00 | 84 | 28 |
| packages/discovery-runtime/src/drm_harness_discovery/service_request_rules.py | 97.33 | 96.55 | 75 | 58 |
| packages/discovery-runtime/src/drm_harness_discovery/service_selection.py | 99.14 | 98.00 | 116 | 50 |
| packages/discovery-runtime/src/drm_harness_discovery/service_serialization.py | 100.00 | 100.00 | 154 | 56 |
| packages/discovery-runtime/src/drm_harness_discovery/service.py | 99.18 | 96.67 | 122 | 30 |
| packages/discovery-runtime/src/drm_harness_discovery/snapshot_inventory_inputs.py | 100.00 | 100.00 | 22 | 14 |
| packages/discovery-runtime/src/drm_harness_discovery/snapshot_io.py | 100.00 | 100.00 | 186 | 88 |
| packages/discovery-runtime/src/drm_harness_discovery/snapshot_loading.py | 100.00 | 98.31 | 204 | 118 |
| packages/discovery-runtime/src/drm_harness_discovery/snapshot.py | 100.00 | 100.00 | 116 | 28 |
| packages/discovery-runtime/src/drm_harness_discovery/source_read_models.py | 100.00 | 100.00 | 200 | 72 |
| packages/discovery-runtime/src/drm_harness_discovery/source_reads.py | 100.00 | 100.00 | 209 | 104 |
| packages/discovery-runtime/src/drm_harness_discovery/source_snapshots.py | 98.68 | 96.15 | 152 | 52 |
| packages/discovery-runtime/src/drm_harness_discovery/transport_manifest.py | 97.39 | 93.75 | 115 | 48 |
| packages/discovery-runtime/src/drm_harness_discovery/validation_inputs.py | 100.00 | 100.00 | 51 | 22 |
| packages/discovery-runtime/src/drm_harness_discovery/validation_operation.py | 100.00 | 100.00 | 98 | 22 |
| packages/discovery-runtime/src/drm_harness_discovery/validation.py | 100.00 | 100.00 | 89 | 44 |
| scripts/dev_tools/__init__.py | 100.00 | 100.00 | 0 | 0 |
| scripts/dev_tools/_blast_radius_aggregate.py | 100.00 | 100.00 | 35 | 10 |
| scripts/dev_tools/_blast_radius_combination.py | 100.00 | 95.83 | 80 | 24 |
| scripts/dev_tools/_blast_radius_conflicts.py | 100.00 | 100.00 | 62 | 22 |
| scripts/dev_tools/_blast_radius_extraction.py | 100.00 | 100.00 | 97 | 44 |
| scripts/dev_tools/_blast_radius_glob.py | 98.28 | 96.43 | 58 | 28 |
| scripts/dev_tools/_blast_radius_guards.py | 100.00 | 100.00 | 19 | 10 |
| scripts/dev_tools/_blast_radius_mergeable.py | 100.00 | 100.00 | 28 | 14 |
| scripts/dev_tools/_blast_radius_normalization.py | 100.00 | 100.00 | 13 | 6 |
| scripts/dev_tools/_blast_radius_scheduling.py | 100.00 | 100.00 | 171 | 40 |
| scripts/dev_tools/_blast_radius_thresholds.py | 100.00 | 100.00 | 10 | 4 |
| scripts/dev_tools/_blast_radius_token_shapes.py | 100.00 | 100.00 | 33 | 10 |
| scripts/dev_tools/_blast_radius_validation.py | 100.00 | 100.00 | 101 | 32 |
| scripts/dev_tools/_blast_radius_write_intent.py | 98.02 | 95.24 | 101 | 42 |
| scripts/dev_tools/_codex_discovery_routing.py | 100.00 | 100.00 | 70 | 20 |
| scripts/dev_tools/_epic_orchestrator_state_launch_binding.py | 100.00 | 100.00 | 119 | 56 |
| scripts/dev_tools/_epic_orchestrator_state_resolution.py | 100.00 | 100.00 | 178 | 102 |
| scripts/dev_tools/_epic_orchestrator_state_wave_barrier.py | 100.00 | 100.00 | 98 | 50 |
| scripts/dev_tools/_orchestrator_state_blocked_reason.py | 100.00 | 100.00 | 15 | 8 |
| scripts/dev_tools/_orchestrator_state_codex_model_routing.py | 93.68 | 83.33 | 95 | 54 |
| scripts/dev_tools/_orchestrator_state_codex_topology.py | 100.00 | 95.83 | 126 | 72 |
| scripts/dev_tools/_orchestrator_state_complexity.py | 100.00 | 100.00 | 45 | 20 |
| scripts/dev_tools/_orchestrator_state_concurrent_review.py | 100.00 | 100.00 | 30 | 12 |
| scripts/dev_tools/_orchestrator_state_feature_folder_record.py | 100.00 | 100.00 | 43 | 14 |
| scripts/dev_tools/_orchestrator_state_human_interaction.py | 100.00 | 100.00 | 32 | 14 |
| scripts/dev_tools/_orchestrator_state_issue_adoption.py | 100.00 | 100.00 | 119 | 48 |
| scripts/dev_tools/_orchestrator_state_light_cycle.py | 100.00 | 100.00 | 56 | 28 |
| scripts/dev_tools/_orchestrator_state_model_routing_gate.py | 98.57 | 92.11 | 70 | 38 |
| scripts/dev_tools/_orchestrator_state_model_routing.py | 100.00 | 100.00 | 45 | 16 |
| scripts/dev_tools/_orchestrator_state_pr_creation_readiness.py | 100.00 | 100.00 | 21 | 12 |
| scripts/dev_tools/_orchestrator_state_preparation_terminal.py | 100.00 | 100.00 | 14 | 8 |
| scripts/dev_tools/_orchestrator_state_promotion_tools.py | 100.00 | 100.00 | 10 | 2 |
| scripts/dev_tools/_orchestrator_state_remediation_loop.py | 100.00 | 100.00 | 140 | 74 |
| scripts/dev_tools/_orchestrator_state_route_gates.py | 94.55 | 87.50 | 110 | 48 |
| scripts/dev_tools/_orchestrator_state_routing.py | 93.33 | 85.71 | 135 | 70 |
| scripts/dev_tools/_orchestrator_state_step_status.py | 100.00 | 100.00 | 24 | 10 |
| scripts/dev_tools/_parallel_drift_cli_io.py | 100.00 | 100.00 | 41 | 18 |
| scripts/dev_tools/_parallel_drift_scheduling.py | 100.00 | 100.00 | 47 | 18 |
| scripts/dev_tools/_parallel_drift_shape.py | 100.00 | 100.00 | 51 | 26 |
| scripts/dev_tools/_parallel_kickoff_tables.py | 100.00 | 100.00 | 72 | 38 |
| scripts/dev_tools/_parallel_mutation_entries.py | 100.00 | 100.00 | 13 | 0 |
| scripts/dev_tools/_parallel_mutation_errors.py | 100.00 | 100.00 | 37 | 2 |
| scripts/dev_tools/_parallel_mutation_models.py | 100.00 | 100.00 | 93 | 30 |
| scripts/dev_tools/_parallel_orchestrator_state_cohort_barrier.py | 99.08 | 98.21 | 109 | 56 |
| scripts/dev_tools/_parallel_orchestrator_state_drift.py | 100.00 | 100.00 | 44 | 14 |
| scripts/dev_tools/_parallel_orchestrator_state_mode_completion.py | 100.00 | 100.00 | 66 | 32 |
| scripts/dev_tools/_parallel_orchestrator_state_mutations.py | 100.00 | 100.00 | 65 | 28 |
| scripts/dev_tools/_parallel_planner_state_routing.py | 100.00 | 100.00 | 50 | 16 |
| scripts/dev_tools/_parallel_state_common.py | 100.00 | 100.00 | 122 | 62 |
| scripts/dev_tools/_parallel_state_records.py | 100.00 | 100.00 | 191 | 96 |
| scripts/dev_tools/_parallel_state_structures.py | 100.00 | 100.00 | 149 | 86 |
| scripts/dev_tools/agentic_sync_artifacts.py | 100.00 | 100.00 | 58 | 2 |
| scripts/dev_tools/agentic_sync_filesystem.py | 100.00 | 100.00 | 33 | 6 |
| scripts/dev_tools/agentic_sync.py | 98.02 | 94.12 | 101 | 34 |
| scripts/dev_tools/atomic_executor/__init__.py | 100.00 | 100.00 | 6 | 0 |
| scripts/dev_tools/atomic_executor/cli_copilot_runtime.py | 82.55 | 70.45 | 235 | 88 |
| scripts/dev_tools/atomic_executor/cli_execute_one_task.py | 89.47 | 76.09 | 133 | 46 |
| scripts/dev_tools/atomic_executor/cli_preflight.py | 100.00 | 98.78 | 160 | 82 |
| scripts/dev_tools/atomic_executor/cli_task_runtime.py | 98.84 | 94.23 | 173 | 52 |
| scripts/dev_tools/atomic_executor/cli_workspace.py | 90.32 | 76.47 | 124 | 34 |
| scripts/dev_tools/atomic_executor/cli.py | 93.44 | 82.69 | 183 | 52 |
| scripts/dev_tools/atomic_executor/copilot_runner.py | 100.00 | 100.00 | 6 | 0 |
| scripts/dev_tools/atomic_executor/copilot_throttling.py | 90.91 | 73.08 | 88 | 26 |
| scripts/dev_tools/atomic_executor/feature_resolver.py | 98.36 | 96.15 | 61 | 26 |
| scripts/dev_tools/atomic_executor/plan_discovery.py | 100.00 | 91.67 | 38 | 12 |
| scripts/dev_tools/atomic_executor/plan_parser.py | 93.78 | 85.11 | 225 | 94 |
| scripts/dev_tools/atomic_executor/prompt_builder.py | 100.00 | 100.00 | 125 | 44 |
| scripts/dev_tools/atomic_executor/pytest_expectations.py | 77.56 | 63.41 | 156 | 82 |
| scripts/dev_tools/atomic_executor/qc_runner_expectations.py | 100.00 | 97.14 | 134 | 70 |
| scripts/dev_tools/atomic_executor/qc_runner_loop.py | 83.64 | 73.53 | 110 | 34 |
| scripts/dev_tools/atomic_executor/qc_runner_process.py | 58.06 | 25.00 | 31 | 8 |
| scripts/dev_tools/atomic_executor/qc_runner.py | 93.58 | 81.82 | 109 | 22 |
| scripts/dev_tools/atomic_executor/qc_toolchain.py | 100.00 | 100.00 | 15 | 0 |
| scripts/dev_tools/build_discovery_runtime.py | 100.00 | 100.00 | 236 | 110 |
| scripts/dev_tools/check_python_coverage_thresholds.py | 96.72 | 85.71 | 61 | 14 |
| scripts/dev_tools/check_quality_tiers.py | 100.00 | 92.86 | 70 | 14 |
| scripts/dev_tools/clean_devcontainer.py | 94.44 | 90.00 | 36 | 10 |
| scripts/dev_tools/codex_native_converter/__init__.py | 100.00 | 100.00 | 2 | 0 |
| scripts/dev_tools/codex_native_converter/__main__.py | 100.00 | 100.00 | 1 | 0 |
| scripts/dev_tools/codex_native_converter/_pipeline_traces.py | 95.83 | 80.00 | 24 | 10 |
| scripts/dev_tools/codex_native_converter/_reporting_topology.py | 100.00 | 100.00 | 57 | 14 |
| scripts/dev_tools/codex_native_converter/classifier_claude.py | 93.02 | 90.00 | 43 | 20 |
| scripts/dev_tools/codex_native_converter/classifier.py | 96.88 | 94.12 | 64 | 34 |
| scripts/dev_tools/codex_native_converter/cli.py | 100.00 | 100.00 | 45 | 6 |
| scripts/dev_tools/codex_native_converter/engine.py | 98.97 | 96.88 | 97 | 32 |
| scripts/dev_tools/codex_native_converter/intermediate_state.py | 100.00 | 100.00 | 30 | 0 |
| scripts/dev_tools/codex_native_converter/inventory.py | 97.78 | 95.00 | 45 | 20 |
| scripts/dev_tools/codex_native_converter/mapping.py | 96.43 | 92.31 | 56 | 26 |
| scripts/dev_tools/codex_native_converter/models_intermediate.py | 100.00 | 100.00 | 66 | 0 |
| scripts/dev_tools/codex_native_converter/models.py | 98.75 | 100.00 | 80 | 0 |
| scripts/dev_tools/codex_native_converter/parser.py | 90.91 | 78.95 | 88 | 38 |
| scripts/dev_tools/codex_native_converter/pipeline.py | 98.77 | 95.00 | 81 | 40 |
| scripts/dev_tools/codex_native_converter/reporting.py | 95.31 | 100.00 | 64 | 12 |
| scripts/dev_tools/codex_native_converter/rewrites_detection.py | 100.00 | 100.00 | 9 | 4 |
| scripts/dev_tools/codex_native_converter/rewrites.py | 90.24 | 80.00 | 41 | 10 |
| scripts/dev_tools/codex_native_converter/section_intent.py | 100.00 | 100.00 | 41 | 18 |
| scripts/dev_tools/codex_native_converter/validation.py | 98.28 | 96.88 | 58 | 32 |
| scripts/dev_tools/collect_commit_context.py | 99.19 | 95.00 | 123 | 20 |
| scripts/dev_tools/compute_blast_radius.py | 100.00 | 100.00 | 83 | 16 |
| scripts/dev_tools/compute_complexity_floor.py | 100.00 | 100.00 | 16 | 2 |
| scripts/dev_tools/copy_research_to_issue.py | 100.00 | 100.00 | 82 | 26 |
| scripts/dev_tools/discovery_build_identity.py | 100.00 | 100.00 | 97 | 36 |
| scripts/dev_tools/discovery/__init__.py | 100.00 | 100.00 | 2 | 0 |
| scripts/dev_tools/discovery/analyzer/__init__.py | 100.00 | 100.00 | 11 | 4 |
| scripts/dev_tools/discovery/analyzer/__main__.py | 100.00 | 100.00 | 2 | 0 |
| scripts/dev_tools/discovery/analyzer/cli.py | 100.00 | 100.00 | 19 | 4 |
| scripts/dev_tools/discovery/analyzer/dotnet_inventory.py | 100.00 | 100.00 | 2 | 0 |
| scripts/dev_tools/discovery/analyzer/emitter.py | 100.00 | 100.00 | 2 | 0 |
| scripts/dev_tools/discovery/analyzer/inventory.py | 100.00 | 100.00 | 6 | 0 |
| scripts/dev_tools/discovery/analyzer/models.py | 100.00 | 100.00 | 8 | 0 |
| scripts/dev_tools/discovery/analyzer/pipeline.py | 100.00 | 100.00 | 4 | 0 |
| scripts/dev_tools/discovery/analyzer/source_text.py | 100.00 | 100.00 | 8 | 0 |
| scripts/dev_tools/discovery/analyzer/stack_cli.py | 100.00 | 100.00 | 7 | 0 |
| scripts/dev_tools/discovery/analyzer/vsto_office.py | 100.00 | 100.00 | 52 | 8 |
| scripts/dev_tools/discovery/analyzer/vsto_patterns.py | 100.00 | 100.00 | 8 | 2 |
| scripts/dev_tools/discovery/completion_report.py | 100.00 | 100.00 | 65 | 10 |
| scripts/dev_tools/discovery/coverage_report.py | 100.00 | 100.00 | 50 | 8 |
| scripts/dev_tools/discovery/domain_profile_models.py | 100.00 | 100.00 | 2 | 0 |
| scripts/dev_tools/discovery/domain_profile.py | 100.00 | 100.00 | 2 | 0 |
| scripts/dev_tools/discovery/init_cli.py | 100.00 | 100.00 | 13 | 0 |
| scripts/dev_tools/discovery/init_flow.py | 100.00 | 100.00 | 2 | 0 |
| scripts/dev_tools/discovery/init_models.py | 100.00 | 100.00 | 5 | 0 |
| scripts/dev_tools/discovery/io.py | 100.00 | 100.00 | 2 | 0 |
| scripts/dev_tools/discovery/parity_report.py | 100.00 | 100.00 | 50 | 8 |
| scripts/dev_tools/discovery/profile_cli.py | 100.00 | 100.00 | 36 | 6 |
| scripts/dev_tools/discovery/rendering.py | 100.00 | 100.00 | 2 | 0 |
| scripts/dev_tools/epic_kickoff_contract.py | 92.81 | 85.94 | 153 | 64 |
| scripts/dev_tools/epic_planner_git_integrity.py | 100.00 | 100.00 | 159 | 90 |
| scripts/dev_tools/epic_planner_launch_evidence.py | 92.31 | 89.13 | 195 | 92 |
| scripts/dev_tools/epic_planner_readiness.py | 100.00 | 93.18 | 193 | 88 |
| scripts/dev_tools/epic_wave_computation.py | 100.00 | 100.00 | 34 | 12 |
| scripts/dev_tools/fix_all_branches_extra.py | 100.00 | 100.00 | 86 | 24 |
| scripts/dev_tools/fix_all_branches.py | 100.00 | 100.00 | 111 | 34 |
| scripts/dev_tools/fix_all_runtime.py | 98.80 | 95.45 | 83 | 22 |
| scripts/dev_tools/fix_all.py | 90.71 | 76.56 | 183 | 64 |
| scripts/dev_tools/format_json.py | 100.00 | 100.00 | 64 | 22 |
| scripts/dev_tools/generate_acceptance_scenarios.py | 100.00 | 100.00 | 75 | 0 |
| scripts/dev_tools/generate_codex_agent_variants.py | 95.28 | 90.91 | 127 | 44 |
| scripts/dev_tools/json_config.py | 99.19 | 97.73 | 123 | 44 |
| scripts/dev_tools/markdown_label_formatter.py | 100.00 | 100.00 | 65 | 18 |
| scripts/dev_tools/new_active_feature_folder_docs.py | 98.75 | 90.00 | 80 | 40 |
| scripts/dev_tools/new_active_feature_folder_flow.py | 92.50 | 90.32 | 160 | 62 |
| scripts/dev_tools/new_active_feature_folder_io.py | 97.39 | 90.00 | 115 | 50 |
| scripts/dev_tools/new_active_feature_folder_markdown.py | 96.97 | 76.09 | 99 | 46 |
| scripts/dev_tools/new_active_feature_folder_models.py | 98.63 | 92.86 | 73 | 28 |
| scripts/dev_tools/new_active_feature_folder.py | 100.00 | 100.00 | 7 | 0 |
| scripts/dev_tools/new_potential_bug_entry.py | 95.10 | 100.00 | 102 | 24 |
| scripts/dev_tools/orchestration_handoff_adapters.py | 100.00 | 100.00 | 128 | 22 |
| scripts/dev_tools/orchestration_handoff_contract_support.py | 92.13 | 81.58 | 89 | 38 |
| scripts/dev_tools/orchestration_handoff_contract.py | 98.70 | 94.57 | 307 | 92 |
| scripts/dev_tools/parallel_cohort_computation.py | 100.00 | 100.00 | 59 | 22 |
| scripts/dev_tools/parallel_drift_detection_cli.py | 100.00 | 100.00 | 75 | 10 |
| scripts/dev_tools/parallel_drift_detection.py | 100.00 | 100.00 | 80 | 26 |
| scripts/dev_tools/parallel_drift_halt.py | 100.00 | 100.00 | 42 | 6 |
| scripts/dev_tools/parallel_drift_resolution.py | 100.00 | 100.00 | 15 | 0 |
| scripts/dev_tools/parallel_kickoff_contract.py | 100.00 | 100.00 | 92 | 26 |
| scripts/dev_tools/parallel_lane_assertion.py | 100.00 | 100.00 | 143 | 44 |
| scripts/dev_tools/parallel_manifest_contract.py | 100.00 | 100.00 | 168 | 82 |
| scripts/dev_tools/parallel_mutation_abandon_cli.py | 100.00 | 100.00 | 62 | 10 |
| scripts/dev_tools/parallel_mutation_protocol.py | 100.00 | 100.00 | 49 | 24 |
| scripts/dev_tools/plan_gate_commands.py | 99.10 | 95.00 | 111 | 40 |
| scripts/dev_tools/plan_gate_coverage.py | 100.00 | 100.00 | 48 | 22 |
| scripts/dev_tools/plan_gate_discrimination.py | 99.26 | 98.08 | 136 | 52 |
| scripts/dev_tools/plan_gate_document.py | 100.00 | 100.00 | 146 | 60 |
| scripts/dev_tools/plan_gate_observability.py | 97.12 | 91.94 | 139 | 62 |
| scripts/dev_tools/plan_gate_scratch.py | 100.00 | 100.00 | 52 | 16 |
| scripts/dev_tools/plan_progress_report.py | 99.02 | 96.15 | 102 | 26 |
| scripts/dev_tools/potential_to_issue_adapters.py | 100.00 | 100.00 | 48 | 16 |
| scripts/dev_tools/potential_to_issue_content.py | 97.06 | 82.14 | 102 | 28 |
| scripts/dev_tools/potential_to_issue_filesystem.py | 100.00 | 100.00 | 31 | 14 |
| scripts/dev_tools/potential_to_issue.py | 99.31 | 97.50 | 144 | 40 |
| scripts/dev_tools/pr_context/__init__.py | 100.00 | 100.00 | 2 | 0 |
| scripts/dev_tools/pr_context/autoclose.py | 100.00 | 100.00 | 45 | 16 |
| scripts/dev_tools/pr_context/collector_documents.py | 96.67 | 90.91 | 60 | 22 |
| scripts/dev_tools/pr_context/collector.py | 93.53 | 84.00 | 170 | 50 |
| scripts/dev_tools/pr_context/feature_docs.py | 94.58 | 88.64 | 166 | 88 |
| scripts/dev_tools/pr_context/git.py | 100.00 | 90.00 | 61 | 10 |
| scripts/dev_tools/pr_context/github.py | 93.43 | 81.33 | 350 | 166 |
| scripts/dev_tools/pr_context/models.py | 99.21 | 92.86 | 126 | 14 |
| scripts/dev_tools/pr_context/render_feature_excerpts.py | 86.84 | 76.32 | 152 | 76 |
| scripts/dev_tools/pr_context/render_pr_helpers.py | 96.21 | 95.45 | 132 | 66 |
| scripts/dev_tools/pr_context/render.py | 83.70 | 73.91 | 135 | 46 |
| scripts/dev_tools/pr_context/summary_helpers.py | 91.36 | 81.43 | 162 | 70 |
| scripts/dev_tools/pr_context/verification_evidence.py | 100.00 | 93.75 | 57 | 16 |
| scripts/dev_tools/prompt_mode_contract.py | 97.73 | 96.15 | 44 | 26 |
| scripts/dev_tools/push_down_claude_blast_radius_derive_core.py | 100.00 | 100.00 | 61 | 16 |
| scripts/dev_tools/push_down_claude_blast_radius_derive_manifests.py | 100.00 | 100.00 | 46 | 14 |
| scripts/dev_tools/push_down_claude_blast_radius_derive.py | 100.00 | 100.00 | 46 | 10 |
| scripts/dev_tools/push_down_claude_blast_radius_overlay.py | 100.00 | 100.00 | 135 | 64 |
| scripts/dev_tools/push_down_claude_customizations.py | 93.67 | 87.50 | 79 | 16 |
| scripts/dev_tools/push_down_claude_destination_writes.py | 99.01 | 92.86 | 101 | 14 |
| scripts/dev_tools/push_down_claude_exclusion_filter.py | 99.00 | 93.75 | 100 | 16 |
| scripts/dev_tools/push_down_claude_filesystem.py | 96.46 | 92.86 | 113 | 28 |
| scripts/dev_tools/push_down_claude_gitignore_merge.py | 100.00 | 100.00 | 48 | 14 |
| scripts/dev_tools/push_down_claude_pack_selection.py | 93.98 | 83.33 | 83 | 30 |
| scripts/dev_tools/push_down_claude_routing_merge.py | 100.00 | 100.00 | 44 | 18 |
| scripts/dev_tools/push_down_codex_and_agents_customizations.py | 98.20 | 88.89 | 111 | 18 |
| scripts/dev_tools/push_down_codex_filesystem.py | 93.48 | 87.50 | 46 | 8 |
| scripts/dev_tools/push_down_codex_pack_selection.py | 98.99 | 95.24 | 99 | 42 |
| scripts/dev_tools/push_down_copilot_customizations_filesystem.py | 100.00 | 100.00 | 29 | 18 |
| scripts/dev_tools/push_down_copilot_customizations_rewrites.py | 98.25 | 90.00 | 57 | 10 |
| scripts/dev_tools/push_down_copilot_customizations.py | 94.62 | 77.78 | 130 | 18 |
| scripts/dev_tools/push_down_exclusion_manifest.py | 100.00 | 100.00 | 104 | 34 |
| scripts/dev_tools/quality_tiers_contract.py | 100.00 | 100.00 | 191 | 78 |
| scripts/dev_tools/resolve_codex_deployment.py | 100.00 | 100.00 | 83 | 18 |
| scripts/dev_tools/resolve_codex_topology.py | 100.00 | 100.00 | 105 | 36 |
| scripts/dev_tools/resolve_delegation_model.py | 100.00 | 100.00 | 19 | 4 |
| scripts/dev_tools/resolve_execute_plan_prompt.py | 95.35 | 91.67 | 172 | 48 |
| scripts/dev_tools/resolve_file_prompt.py | 92.90 | 85.19 | 183 | 54 |
| scripts/dev_tools/resolve_hard_lock_prompt.py | 97.62 | 97.06 | 126 | 34 |
| scripts/dev_tools/schema_loading.py | 100.00 | 100.00 | 35 | 14 |
| scripts/dev_tools/skill_bundle_contract_cli.py | 93.10 | 77.27 | 58 | 22 |
| scripts/dev_tools/skill_bundle_contract.py | 96.45 | 95.00 | 141 | 60 |
| scripts/dev_tools/tk_dialog_helpers.py | 42.42 | 53.33 | 99 | 30 |
| scripts/dev_tools/validate_discovery_artifacts.py | 100.00 | 100.00 | 103 | 32 |
| scripts/dev_tools/validate_discovery_profile.py | 100.00 | 100.00 | 18 | 6 |
| scripts/dev_tools/validate_discovery_schema_artifacts.py | 100.00 | 100.00 | 33 | 2 |
| scripts/dev_tools/validate_epic_orchestrator_state.py | 98.46 | 96.77 | 130 | 62 |
| scripts/dev_tools/validate_epic_planner_state.py | 100.00 | 99.21 | 241 | 126 |
| scripts/dev_tools/validate_evidence_locations.py | 100.00 | 100.00 | 40 | 12 |
| scripts/dev_tools/validate_json.py | 79.59 | 57.89 | 98 | 38 |
| scripts/dev_tools/validate_orchestration_artifacts.py | 97.99 | 92.86 | 149 | 56 |
| scripts/dev_tools/validate_orchestration_review_artifacts.py | 100.00 | 90.00 | 20 | 10 |
| scripts/dev_tools/validate_orchestrator_state_cli.py | 96.97 | 100.00 | 33 | 4 |
| scripts/dev_tools/validate_orchestrator_state.py | 99.53 | 99.00 | 211 | 100 |
| scripts/dev_tools/validate_parallel_orchestrator_state.py | 97.78 | 94.12 | 90 | 34 |
| scripts/dev_tools/validate_parallel_planner_state.py | 100.00 | 100.00 | 117 | 46 |
| scripts/dev_tools/validate_policy_audit_artifact.py | 90.40 | 85.14 | 125 | 74 |
| TOTAL | 97.96 | 95.38 | 34223 | 12866 |
