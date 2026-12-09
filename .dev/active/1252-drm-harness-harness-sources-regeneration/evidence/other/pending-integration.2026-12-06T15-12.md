# Pending Integration Record (append-only)

Timestamp: 2026-12-06T15-12
Plan: .dev/active/1252-drm-harness-harness-sources-regeneration/plan.2026-11-28T21-23.md
Classification rule: a failing test is pending integration only when its test file, or a data file it reads, is owned by another rename surface (resolved with Get-ProductRenameSurfaceMap from scripts/product-rename/ProductRename.Surface.psm1 over the delivered rename-surfaces.json) and the failure is a pre-rename or post-rename token mismatch caused by that surface. Each node below is deselected (pytest, --deselect) or accepted as a listed failure (Pester, which cannot deselect single cases) in the local gates; the gate evidence records the deselection.

## Group A: pytest, test file owned by surface python (child #1251, not yet merged)

Token involved: the test files assert pre-rename literals (`mcp__drm-copilot__*` tool names, `drmcopilotextension/*` routing names, `drmCopilotExtension.*` command ids, `drm-copilot.*` semantic ids, the `drm-copilot` Codex MCP server key and `@danmoisan/drm-copilot-mcp` package, `drm-copilot-extension-tests` CI context names, and the `drm-copilot` MCP availability sentence) that the harness sweep renamed in harness-owned agents, skills, configs, and the brief.

| Node id | Owning surface | Token |
| --- | --- | --- |
| tests/scripts/dev_tools/test_completion_gate_documentation_contracts.py::test_feature_review_agent_grants_mcp_artifact_validator | python | `mcp__drm-copilot__validate_orchestration_artifacts` |
| tests/scripts/dev_tools/test_completion_gate_documentation_contracts.py::test_feature_review_agent_body_validates_each_review_artifact_type | python | `mcp__drm-copilot__validate_orchestration_artifacts` |
| tests/scripts/dev_tools/test_discovery_agent_contracts.py::test_tool_allowlist_is_exact_and_has_no_root_or_general_capability[legacy-parity-analyst] | python | `drmcopilotextension/read_discovery_source` |
| tests/scripts/dev_tools/test_discovery_agent_contracts.py::test_tool_allowlist_is_exact_and_has_no_root_or_general_capability[runtime-characterization-analyst] | python | `drmcopilotextension/read_discovery_source` |
| tests/scripts/dev_tools/test_discovery_agent_contracts.py::test_tool_allowlist_is_exact_and_has_no_root_or_general_capability[requirements-reconciler] | python | `drmcopilotextension/read_discovery_source` |
| tests/scripts/dev_tools/test_discovery_agent_contracts.py::test_tool_allowlist_is_exact_and_has_no_root_or_general_capability[migration-coverage-reviewer] | python | `drmcopilotextension/read_discovery_source` |
| tests/scripts/dev_tools/test_discovery_publication_contracts.py::test_role_tools_resolve_to_registered_mcp_tools[legacy-parity-analyst] | python | `mcp__drm-copilot__` (no tools found under the old prefix) |
| tests/scripts/dev_tools/test_discovery_publication_contracts.py::test_role_tools_resolve_to_registered_mcp_tools[runtime-characterization-analyst] | python | `mcp__drm-copilot__` |
| tests/scripts/dev_tools/test_discovery_publication_contracts.py::test_role_tools_resolve_to_registered_mcp_tools[requirements-reconciler] | python | `mcp__drm-copilot__` |
| tests/scripts/dev_tools/test_discovery_publication_contracts.py::test_role_tools_resolve_to_registered_mcp_tools[migration-coverage-reviewer] | python | `mcp__drm-copilot__` |
| tests/scripts/dev_tools/test_execution_environment_brief_contracts.py::test_brief_ci_section_names_jobs_and_required_contexts | python | `drm-copilot-extension-tests / drm-copilot Extension Tests` |
| tests/scripts/dev_tools/test_orchestration_guardrail_contracts.py::test_claude_feature_promotion_lifecycle_requires_mcp_preflight | python | `drm-copilot` MCP availability sentence |
| tests/scripts/dev_tools/test_orchestrator_direct_command_contracts.py::test_root_orchestrators_use_direct_potential_entry_commands | python | `drmCopilotExtension.newPotentialEntry` |
| tests/scripts/dev_tools/test_orchestrator_direct_command_contracts.py::test_root_orchestrators_use_direct_potential_to_issue_commands | python | `drmCopilotExtension.potentialToIssue` |
| tests/scripts/dev_tools/test_orchestrator_direct_command_contracts.py::test_root_orchestrators_use_direct_new_active_feature_folder_commands | python | `drmCopilotExtension.newActiveFeatureFolder` |
| tests/scripts/dev_tools/test_orchestrator_direct_command_contracts.py::test_mirrored_orchestrator_agents_match_root_direct_command_contracts | python | `drmCopilotExtension.newPotentialEntry` |
| tests/scripts/dev_tools/test_parallel_planner_surface_contracts.py::test_agent_frontmatter_declares_required_tool_allowlist | python | `mcp__drm-copilot__validate_orchestration_artifacts` |
| tests/scripts/dev_tools/test_push_down_codex_and_agents_customizations.py::test_every_selected_pack_generates_identical_handoff_runtime_files | python | `drm-copilot.*` semantic ids |
| tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py::test_codex_config_files_retain_full_drm_copilot_transport | python | `drm-copilot` Codex MCP server key, `@danmoisan/drm-copilot-mcp` |

## Group B: pytest, test file owned by surface extension; also failing at the Phase 0 baseline

| Node id | Owning surface | Token |
| --- | --- | --- |
| tests/scripts/dev_tools/test_discovery_documentation_contracts.py::test_gateway_operations_and_modes_match_the_service_contract | extension (reads packages/discovery-runtime, surface python) | `drm_harness_discovery` path versus the unrenamed `drm_copilot_discovery` package directory (python surface, #1251); pre-existing at the Phase 0 baseline, not caused by this child |

## Group C: Pester, harness-owned test file reading residual-owned data (child #1257)

| Node id | Owning surface of the data file | Token |
| --- | --- | --- |
| tests/scripts/claude-lib/docs/DocsSchemaContract.Tests.ps1 :: Committed examples.validates the docs-validation-receipt example with Test-Json True and no Test-DocsArtifactText finding | residual (`examples/docs/v1/docs-validation-receipt.example.json`) | writer tool `drm-copilot-docs` versus the renamed runtime schema const `drm-harness-docs` |
| tests/scripts/claude-lib/docs/DocsSchemaContract.Tests.ps1 :: Artifact schema rejections.accepts docs-validation-receipt with the root extensions member vendor.note and rejects the member note at /extensions/note | residual (`examples/docs/v1/docs-validation-receipt.example.json`) | `drm-copilot-docs` |
| tests/scripts/claude-lib/docs/DocsSchemaContract.Tests.ps1 :: Runtime copies, parity and references.keeps the runtime schema file set equal to schemas/docs/v1 with byte-identical pairs | residual (`schemas/docs/v1/docs-validation-receipt.schema.json`) | `drm-copilot-docs` const in the canonical schema |
| tests/scripts/claude-runtime/runtime-tier-ledger.Tests.ps1 :: Ledger entry 0016 key table (LK).RTL-BLOCK-ORDER orders the blocks by class, LK row, and file position | residual (`.dev/engineering/process-reductions/0016-runtime-tiered-test-cadence.md`) | `mcp__drm-copilot__run_poshqc_test` quoted in the ledger block versus the renamed skill text |
| tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 (244 cases, listed below) | residual (`config/test-cadence.json`) | job-name prefix `drm-copilot-extension-tests / drm-copilot Extension Tests (` versus the renamed fixtures |
| tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 (46 cases, listed below) | residual (`config/test-cadence.json`) | same job-name prefix |

### Group C case list (Pester JUnit names, file :: case)


- tests/scripts/claude-lib/docs/DocsSchemaContract.Tests.ps1 :: Committed examples.validates the docs-validation-receipt example with Test-Json True and no Test-DocsArtifactText finding
- tests/scripts/claude-lib/docs/DocsSchemaContract.Tests.ps1 :: Artifact schema rejections.accepts docs-validation-receipt with the root extensions member vendor.note and rejects the member note at /extensions/note
- tests/scripts/claude-lib/docs/DocsSchemaContract.Tests.ps1 :: Runtime copies, parity and references.keeps the runtime schema file set equal to schemas/docs/v1 with byte-identical pairs
- tests/scripts/claude-runtime/runtime-tier-ledger.Tests.ps1 :: Ledger entry 0016 key table (LK).RTL-BLOCK-ORDER orders the blocks by class, LK row, and file position
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-09 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-21 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-22 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-26 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-27 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-31 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-32 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-39 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-41 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-42 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-53 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-63 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-64 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-65 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-66 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-71 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-72 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-73 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-78 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-95 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-96 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-99 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-100 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-105 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-124 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-130 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-132 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-133 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier timing-record field table (TRF).TCT-TRF-CASE TRF-134 gives the table record state, detail, reasons, and seconds
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-03@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-03@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-03@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-03@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-03@mstest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-03@bats resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-07@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-07@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-07@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-07@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-07@mstest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-07@bats resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-08@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-08@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-08@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-08@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-08@mstest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-08@bats resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-09@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-09@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-09@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-09@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-09@mstest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-09@bats resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-10@mstest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-10@bats resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-11@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-11@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-11@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-11@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-12@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-12@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-12@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-12@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-13@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-13@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-13@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-13@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-14@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-14@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-14@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-14@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-15@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-15@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-15@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-15@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-16@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-16@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-16@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-16@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-17@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-17@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-17@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-17@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-18@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-18@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-18@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-18@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-19@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-19@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-19@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-19@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-20@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-20@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-20@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-20@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-21@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-21@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-21@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-21@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-22@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-22@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-22@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-22@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-23@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-23@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-23@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-23@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-24@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-24@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-24@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-24@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-25@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-25@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-25@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-25@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-26@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-26@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-26@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-26@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-27@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-27@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-27@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-27@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-28@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-28@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-28@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-28@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-29@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-29@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-29@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-29@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-30@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-30@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-30@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-30@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-31@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-31@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-31@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-31@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-32@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-32@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-32@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-32@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-33@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-33@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-33@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-33@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-34@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-34@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-34@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-34@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-35@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-35@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-35@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-35@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-36@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-36@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-36@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-36@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-37@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-37@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-37@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-37@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-38@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-38@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-38@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-38@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-39@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-39@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-39@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-39@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-40@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-40@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-40@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-40@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-41@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-41@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-41@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-41@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-42@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-42@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-42@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-42@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-43@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-43@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-43@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-43@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-44 resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-45@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-45@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-46@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-46@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-46@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-46@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-47@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-47@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-47@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-47@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-48@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-48@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-48@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-48@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-49@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-49@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-49@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-49@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-50@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-50@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-50@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-50@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-51@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-51@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-51@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-51@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-52@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-52@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-52@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-52@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-53@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-53@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-53@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-53@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-54@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-54@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-54@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-54@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-55@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-55@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-55@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-55@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-56@pester resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-56@pytest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-56@jest resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-56@jest-extension resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-57 resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-58 resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier tier-resolution table (TRS).TCT-TRS-CASE TRS-59 resolves every suite field and the exit code
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier configuration.TCT-CONFIG-COMMITTED declares every default, the four prefixes, and the coverage artifacts
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier configuration.TCT-CONFIG-OVERRIDE-t0MaxSeconds changes the decision at the shifted boundary
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier configuration.TCT-CONFIG-OVERRIDE-diagnosticMinSeconds changes the decision at the shifted boundary
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier configuration.TCT-CONFIG-OVERRIDE-t4MinSeconds changes the decision at the shifted boundary
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier configuration.TCT-CONFIG-OVERRIDE-t6MinSeconds changes the decision at the shifted boundary
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier configuration.TCT-CONFIG-OVERRIDE-staleAfterSeconds changes the decision at the shifted boundary
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 :: TestCadenceTier configuration.TCT-CONFIG-OVERRIDE-maxRuntimeSeconds changes the decision at the shifted boundary
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh job mapping (TRJ).ITC-TRJ-CASE TRJ-01 records the table seconds and job names
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh job mapping (TRJ).ITC-TRJ-CASE TRJ-02 records the table seconds and job names
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh job mapping (TRJ).ITC-TRJ-CASE TRJ-03 records the table seconds and job names
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh job mapping (TRJ).ITC-TRJ-CASE TRJ-04 records the table seconds and job names
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh job mapping (TRJ).ITC-TRJ-CASE TRJ-05 records the table seconds and job names
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh job mapping (TRJ).ITC-TRJ-CASE TRJ-06 records the table seconds and job names
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh job mapping (TRJ).ITC-TRJ-CASE TRJ-07 records the table seconds and job names
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh job mapping (TRJ).ITC-TRJ-CASE TRJ-08 records the table seconds and job names
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh job mapping (TRJ).ITC-TRJ-CASE TRJ-09 records the table seconds and job names
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh job mapping (TRJ).ITC-TRJ-CASE TRJ-10 records the table seconds and job names
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh job mapping (TRJ).ITC-TRJ-CASE TRJ-11 records the table seconds and job names
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh job mapping (TRJ).ITC-TRJ-CASE TRJ-12 records the table seconds and job names
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh job mapping (TRJ).ITC-TRJ-CASE TRJ-13 records the table seconds and job names
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh job mapping (TRJ).ITC-TRJ-CASE TRJ-14 records the table seconds and job names
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-TRN-CASE TRN-01 selects the table run and writes the record as stated
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-TRN-CASE TRN-02 selects the table run and writes the record as stated
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-TRN-CASE TRN-03 selects the table run and writes the record as stated
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-TRN-CASE TRN-04 selects the table run and writes the record as stated
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-TRN-CASE TRN-05 selects the table run and writes the record as stated
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-TRN-CASE TRN-06 selects the table run and writes the record as stated
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-TRN-CASE TRN-07 selects the table run and writes the record as stated
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-TRN-CASE TRN-08 selects the table run and writes the record as stated
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-TRN-CASE TRN-09 selects the table run and writes the record as stated
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-TRN-CASE TRN-10 selects the table run and writes the record as stated
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-TRN-CASE TRN-11 selects the table run and writes the record as stated
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-TRN-CASE TRN-16 selects the table run and writes the record as stated
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-TRN-CASE TRN-17 selects the table run and writes the record as stated
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-TRN-CASE TRN-18 selects the table run and writes the record as stated
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-TRN-CASE TRN-19 selects the table run and writes the record as stated
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-TRN-CASE TRN-20 selects the table run and writes the record as stated
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-REFRESH-QUALIFY-NEGATIVE-DURATION skips the newer run and selects the older qualifying run
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-REFRESH-QUALIFY-NO-STARTED-AT skips the newer run and selects the older qualifying run
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-REFRESH-QUALIFY-NO-COMPLETED-AT skips the newer run and selects the older qualifying run
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-REFRESH-QUALIFY-NO-JOB-PYTEST skips the newer run and selects the older qualifying run
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-REFRESH-QUALIFY-NO-JOB-JEST skips the newer run and selects the older qualifying run
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-REFRESH-QUALIFY-NO-JOB-JEST-EXTENSION skips the newer run and selects the older qualifying run
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-REFRESH-QUALIFY-JOB-NOT-SUCCESS-PYTEST skips the newer run and selects the older qualifying run
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-REFRESH-QUALIFY-JOB-NOT-SUCCESS-JEST skips the newer run and selects the older qualifying run
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-REFRESH-QUALIFY-JOB-NOT-SUCCESS-JEST-EXTENSION skips the newer run and selects the older qualifying run
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-REFRESH-RECORD writes the TR-2 fields and no path, host, user, or session value
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence refresh run selection (TRN).ITC-REFRESH-DEFAULT-PATH writes artifacts/test-cadence/ci-timings.json when no path is given
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence command results and exit codes.ITC-EXIT-refresh-0 returns exit 0
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence command results and exit codes.ITC-EXIT-resolve-0 returns exit 0
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence command results and exit codes.ITC-RESOLVE-DIAGNOSE-SAME-RUN downloads the artifacts of the timing record run
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence command results and exit codes.ITC-RESOLVE-DOWNLOAD-FAILURE gives DIAGNOSTIC_NOT_RUN and CURRENT
- tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 :: Invoke-TestCadence evidence, paths, and dot-sourcing.ITC-EVIDENCE-RESOLVE renders the FR-2 fields


## Addendum 2026-12-06T16-42: nodes first seen in the P3-T2 full Pester gate

Classification rule and handling as above. These files lie outside the Phase 1 and Phase 2 unions, so they first ran in the full final gate. The four group D nodes also failed at the Phase 0 baseline, before any change by this child.

### Group D: Pester, test files owned by surfaces extension and release (pre-existing at the Phase 0 baseline)

| Node id | Owning surface | Token |
| --- | --- | --- |
| tests/scripts/dev-tools/publish-sideloaded-extension.Tests.ps1 :: publish-sideloaded-extension.ps1 entry point - real orchestrator.AC05-PUBLISH-WHATIF-NOSEAMS makes no state-changing seam call under -WhatIf | extension test; reads the release-owned `scripts/dev-tools/publish-sideloaded-extension.ps1` | VSIX name `drm-harness-*.vsix` expected; release-owned script still emits `drm-copilot-<stamp>.vsix` |
| tests/scripts/dev-tools/publish-sideloaded-extension.Tests.ps1 :: publish-sideloaded-extension.ps1 entry point - real orchestrator.AC15-PUBLISH-INHERITED-WHATIF-NOSEAMS makes no state-changing seam call under an inherited WhatIfPreference | extension test, release script | same |
| tests/scripts/dev-tools/Invoke-MarketplacePublish.Tests.ps1 :: Invoke-MarketplacePublish.ps1 - Invoke-MarketplacePublishGuarded.confirmed run opens a PR.bumps only the extension manifest and opens a PR against main | release | test asserts `extensions[\\/]drm-copilot`; the script already names `extensions/drm-harness` (extension child reference rewrite) |
| tests/scripts/dev-tools/Invoke-FullRelease.Tests.ps1 :: Invoke-FullRelease.ps1 - Invoke-FullReleaseGuarded.confirmed run opens a PR.bumps both manifests and opens a PR against main | release | same `extensions[\\/]drm-copilot` assertion |

### Group E: Pester, test files owned by surface residual (child #1257)

| Node id | Owning surface | Token |
| --- | --- | --- |
| tests/scripts/ci/Wait-PinnedMcpServerVersion.Tests.ps1 :: Wait-PinnedMcpServerVersion gate.config read seam.returns the text of the repository's bundled config | residual | test expects `@danmoisan/drm-copilot-mcp@` in the harness-owned bundled Codex config, which now holds `@danmoisan/drm-harness-mcp@` |
| tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1 :: Committed process-reduction ledger chain.PRC-LEDGER-CHAIN-HOLDS reverts every entry newest-first with no error | residual (reads `.dev/engineering/process-reductions/0017-epic-fast-mode.md`, residual) | ledger 0017 revert blocks quote pre-rename text of the harness-owned epic-orchestrate and execution-environment skills |
| tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1 :: Committed process-reduction ledger chain.PRC-LEDGER-SUBCHAIN-HOLDS reverts the newer entries and later landings before each stored patch with no error | residual | same |
| tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1 :: Committed process-reduction ledger chain.PRC-LEDGER-NO-EXCEPTIONS holds for the brief and carries no skip or allowed-error list | residual | same, for the execution-environment brief |

Coverage note: the 291 group C cadence failures stop the TestCadenceTier and Invoke-TestCadence table cases before their later branches, so `.claude/skills/test-execution-policy/scripts/TestCadenceTier.psm1` (233/281 lines) and `Invoke-TestCadence.ps1` (168/195 lines) are under-covered in the final local run. Neither file is changed by this child; the coverage returns when the residual child renames `config/test-cadence.json`.

## Correction 2026-12-06T16-41

The heading "Addendum 2026-12-06T16-42" above carries a time that was not read from the clock. The addendum was appended at 2026-12-06T16-41 UTC (file write time read from the clock with `date -u -r`). The addendum content is unchanged.

## Addendum 2026-12-06T17-17: remediation cycle 1 (finding F1 and the code-review Jest Warning)

Classification rule and handling as above. Ownership of every file below was resolved with Get-ProductRenameSurfaceMap over the delivered `scripts/product-rename/rename-surfaces.json`. These nodes ran for the first time in this cycle (evidence/qa-gates/bats-codex-web.2026-12-06T17-16.md and evidence/qa-gates/jest-resources.2026-12-06T17-16.md); no gate of this child had selected them before.

### Group F: bats, test files owned by surface residual (child #1257)

`tests/shell/**` is claimed by no surface include pattern, so it resolves to `residual`, the only surface with `fallback: true` and an empty include list. The scripts the cases read, `.github/codex/codex-web-setup.sh` and `.github/codex/codex-web-maintenance.sh`, resolve to `harness`; the harness sweep renamed their banners.

| Node id | Owning surface | Token |
| --- | --- | --- |
| tests/shell/test_codex_web_setup_source_safety.bats :: codex-web-setup.sh naming banner uses drm-copilot | residual | `drm-copilot setup:` versus the renamed harness-owned banner `drm-harness setup:` |
| tests/shell/test_codex_web_setup_pypi_connectivity.bats :: codex-web-maintenance.sh naming banner uses drm-copilot | residual | `drm-copilot [maintenance]` versus the renamed harness-owned banner `drm-harness [maintenance]` |

### Group G: Jest, test files owned by surface push-down (child drm-harness-push-down-compatibility)

The test files match the push-down include patterns `extensions/*/test/lib/push-down/**` and `extensions/*/test/**/*push-down*`.

| Node id | Owning surface | Token |
| --- | --- | --- |
| extensions/drm-harness/test/lib/push-down/push-down-ci-contract.test.ts :: destination CI contract › every brief copy names the CI data file after the refresh rule | push-down | `.github/drm-copilot/ci-required-checks.json` versus `.github/drm-harness/ci-required-checks.json` in the four harness-owned execution-environment brief copies |
| extensions/drm-harness/test/packaging/push-down-integration-exposure.test.ts :: push-down integration host exposure › S55 positive: the bundled Codex config enables both tools after validate_orchestration_artifacts with no approval table | push-down | `[mcp_servers.drm-copilot]` versus `[mcp_servers.drm-harness]` in the harness-owned bundled `.codex/config.toml` |
| extensions/drm-harness/test/extension.push-down-claude-customizations.test.ts :: drm-copilot pushDownClaudeCustomizations command › maps pack and memory selections through to the in-process port | push-down (test); cause in surface extension | `drmCopilotExtension.pushDownClaudeCustomizations`, now a forwarding alias of `drmHarnessExtension.pushDownClaudeCustomizations` registered by the extension surface; not caused by this child (the test mocks `node:fs` and reads no file this child changed) |
| extensions/drm-harness/test/extension.push-down-claude-customizations.test.ts :: drm-copilot pushDownClaudeCustomizations command › skips the C# variant prompt when C# is not selected | push-down (test); cause in surface extension | same |
| extensions/drm-harness/test/extension.push-down-claude-customizations.test.ts :: drm-copilot pushDownClaudeCustomizations command › prompts for the C# variant when C# is selected | push-down (test); cause in surface extension | same |
| extensions/drm-harness/test/extension.push-down-claude-customizations.test.ts :: drm-copilot pushDownClaudeCustomizations command › aborts without publishing when the pack selection is cancelled | push-down (test); cause in surface extension | same |

### Count correction

The coverage note of the 2026-12-06T16-42 addendum states "the 291 group C cadence failures". The group C cadence nodes are 290: 244 TestCadenceTier.Tests.ps1 cases plus 46 Invoke-TestCadence.Tests.ps1 cases, as the group C table states. Group C as a whole holds 294 nodes (290 cadence cases plus the three DocsSchemaContract cases and the one runtime-tier-ledger case). The coverage statement is otherwise unchanged.

### Totals after this addendum

322 nodes recorded before this addendum (20 pytest, 302 Pester), plus 2 bats nodes (group F) and 6 Jest nodes (group G): 330 nodes. Local runs listed in this addendum are evidence only; the integration pull request CI run is the gate for `shell-coverage / Shell Coverage (Bats + kcov)` and the extension Jest jobs.
