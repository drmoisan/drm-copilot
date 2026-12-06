# Pending Integration: final full run (remediation cycle 2, P3-T3)

Timestamp: 2026-12-06T14-44
Command: classification of the failing set F of final-qc-pytest.2026-12-06T14-43.md (SCRATCH/issue-1251-final2-junit.xml) by the pending-integration rule, with surfaces from sh SCRATCH/issue-1251-classify.sh (Get-ProductRenameSurfaceMap) and pre-rename token counts from grep -c -F
EXIT_CODE: 0
Output Summary: F holds 21 nodes, identical by node id to the 21 nodes of pending-integration.2026-12-06T14-12.md (diff of the sorted lists is empty). Each test file is on the python surface; each data file it reads is on the harness or residual surface and still carries a pre-rename drm-copilot token. All 21 are pending integration; no other failure exists. The final run deselected no node, so per-file coverage reflects every owned test.

Rule: a failing node is pending integration only when its test file, or a data file it reads, is owned by another surface and the failure is a pre-rename token.

| Node id | Owning surface (data file) | Data file | Pre-rename token |
| --- | --- | --- | --- |
| tests/scripts/dev_tools/test_host_environment_contracts.py::test_local_workspace_uses_live_source_and_isolated_linux_dependencies | residual | .devcontainer/local/devcontainer.json | `/workspaces/drm-copilot` |
| tests/scripts/dev_tools/test_host_environment_contracts.py::test_development_node_workflow_matches_host_baseline[_drm-harness-extension-tests.yml] | residual | .github/workflows/_drm-copilot-extension-tests.yml (expected renamed file absent) | `_drm-copilot-extension-tests.yml` (file name) |
| tests/scripts/dev_tools/test_completion_gate_documentation_contracts.py::test_feature_review_agent_grants_mcp_artifact_validator | harness | .claude/agents/feature-review.md | `mcp__drm-copilot__validate_orchestration_artifacts` |
| tests/scripts/dev_tools/test_completion_gate_documentation_contracts.py::test_feature_review_agent_body_validates_each_review_artifact_type | harness | .claude/agents/feature-review.md | `mcp__drm-copilot__validate_orchestration_artifacts` |
| tests/scripts/dev_tools/test_discovery_agent_contracts.py::test_tool_allowlist_is_exact_and_has_no_root_or_general_capability[legacy-parity-analyst] | harness | .github/agents/legacy-parity-analyst.agent.md | `drmcopilotextension/` |
| tests/scripts/dev_tools/test_discovery_agent_contracts.py::test_tool_allowlist_is_exact_and_has_no_root_or_general_capability[runtime-characterization-analyst] | harness | .github/agents/runtime-characterization-analyst.agent.md | `drmcopilotextension/` |
| tests/scripts/dev_tools/test_discovery_agent_contracts.py::test_tool_allowlist_is_exact_and_has_no_root_or_general_capability[requirements-reconciler] | harness | .github/agents/requirements-reconciler.agent.md | `drmcopilotextension/` |
| tests/scripts/dev_tools/test_discovery_agent_contracts.py::test_tool_allowlist_is_exact_and_has_no_root_or_general_capability[migration-coverage-reviewer] | harness | .github/agents/migration-coverage-reviewer.agent.md | `drmcopilotextension/` |
| tests/scripts/dev_tools/test_discovery_publication_contracts.py::test_role_tools_resolve_to_registered_mcp_tools[legacy-parity-analyst] | harness | .github/agents/legacy-parity-analyst.agent.md | `drmcopilotextension/` |
| tests/scripts/dev_tools/test_discovery_publication_contracts.py::test_role_tools_resolve_to_registered_mcp_tools[runtime-characterization-analyst] | harness | .github/agents/runtime-characterization-analyst.agent.md | `drmcopilotextension/` |
| tests/scripts/dev_tools/test_discovery_publication_contracts.py::test_role_tools_resolve_to_registered_mcp_tools[requirements-reconciler] | harness | .github/agents/requirements-reconciler.agent.md | `drmcopilotextension/` |
| tests/scripts/dev_tools/test_discovery_publication_contracts.py::test_role_tools_resolve_to_registered_mcp_tools[migration-coverage-reviewer] | harness | .github/agents/migration-coverage-reviewer.agent.md | `drmcopilotextension/` |
| tests/scripts/dev_tools/test_orchestration_guardrail_contracts.py::test_claude_feature_promotion_lifecycle_requires_mcp_preflight | harness | .claude/skills/feature-promotion-lifecycle/SKILL.md | `` `drm-copilot` MCP tools `` |
| tests/scripts/dev_tools/test_execution_environment_brief_contracts.py::test_brief_ci_section_names_jobs_and_required_contexts | harness | .claude/skills/execution-environment/SKILL.md | `drm-copilot-extension-tests` |
| tests/scripts/dev_tools/test_parallel_planner_surface_contracts.py::test_agent_frontmatter_declares_required_tool_allowlist | harness | .claude/agents/parallel-planner.md | `mcp__drm-copilot__validate_orchestration_artifacts` |
| tests/scripts/dev_tools/test_orchestrator_direct_command_contracts.py::test_root_orchestrators_use_direct_potential_entry_commands | harness | .github/agents/orchestrator.agent.md | `drmCopilotExtension.newPotentialEntry` |
| tests/scripts/dev_tools/test_orchestrator_direct_command_contracts.py::test_root_orchestrators_use_direct_potential_to_issue_commands | harness | .github/agents/orchestrator.agent.md | `drmCopilotExtension` |
| tests/scripts/dev_tools/test_orchestrator_direct_command_contracts.py::test_root_orchestrators_use_direct_new_active_feature_folder_commands | harness | .github/agents/orchestrator.agent.md | `drmCopilotExtension` |
| tests/scripts/dev_tools/test_orchestrator_direct_command_contracts.py::test_mirrored_orchestrator_agents_match_root_direct_command_contracts | harness | extensions/drm-harness/resources/customizations/.github/agents/orchestrator.agent.md | `drmCopilotExtension.newPotentialEntry` |
| tests/scripts/dev_tools/test_push_down_codex_and_agents_customizations.py::test_every_selected_pack_generates_identical_handoff_runtime_files | harness | extensions/drm-harness/resources/config/orchestration-handoff-registry.json | `drm-copilot.validate_orchestration_artifacts` |
| tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py::test_codex_config_files_retain_full_drm_harness_transport | harness | .codex/config.toml | `mcp_servers.drm-copilot` |

Coverage of files this child owns is not pending integration (see coverage-comparison.2026-12-06T14-44.md).
