# Tool Data Edits ([P1-T1], AC-44)

Timestamp: 2026-12-06T09-06
Command: hand edits of scripts/product-rename/rename-surfaces.json and scripts/product-rename/rename-mapping.json; sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/product-rename
EXIT_CODE: 0
Output Summary:
- Precondition: scripts/product-rename/Invoke-ProductRename.ps1, rename-mapping.json, rename-surfaces.json, and the #1250 test files under tests/scripts/product-rename/ are tracked (merged into the integration branch at the merge base).
- Every X-10 to X-13 and D-19 edit was absent from the committed data and is `applied`.
- Selection (every file under tests/scripts/product-rename/): 457 testcases, 457 passed, 0 failed (workers=7, wall-clock 190.13s).
- Changed tracked files outside FEATURE: the two data files only.

## Data Edits

| Row | File | Row block | Edit | State |
|---|---|---|---|---|
| X-10 | rename-surfaces.json | extension `reference_rewrites` | add `"extensions" / "drm-copilot"` -> `"extensions" / "drm-harness"` | applied |
| D-19 (1) | rename-surfaces.json | extension `reference_rewrites` | add `/ "drm-copilot"` -> `/ "drm-harness"` | applied |
| D-19 (2) | rename-surfaces.json | extension `reference_rewrites` | add `-AdditionalChildPath 'drm-copilot'` -> `-AdditionalChildPath 'drm-harness'` | applied |
| D-19 (3) | rename-surfaces.json | extension `reference_rewrites` | add `'drm-copilot', 'resources'` -> `'drm-harness', 'resources'` | applied |
| D-19 (4) | rename-surfaces.json | extension `reference_rewrites` | add `  "drm-copilot",` (two-space indent) -> `  "drm-harness",` | applied |
| X-11 | rename-surfaces.json | extension `reference_rewrites` | remove the pair whose `from` is `drm-copilot-extension-tests` | applied |
| X-11 | rename-surfaces.json | extension `exclude` | add `extensions/*/test/package-typecheck-script.test.ts` | applied |
| X-13 | rename-surfaces.json | extension `include` | add `tests/scripts/dev-tools/publish-sideloaded-extension.Tests.ps1` | applied |
| X-13 | rename-surfaces.json | release `include` | remove `tests/scripts/dev-tools/publish-sideloaded-extension.Tests.ps1` | applied |
| X-12 | rename-mapping.json | `protected_spans` (after span 17) | add `drm_copilot_discovery-2.0.0-py3-none-any.whl`, `paths` = the three D-16 documents, no `line_contains` | applied |
| X-12 | rename-mapping.json | `protected_spans` | add `drm-copilot.vsix`, `paths` = the two D-16 documents, no `line_contains` | applied |
| X-12 | rename-mapping.json | `protected_spans` | add `danmoisan-drm-copilot-mcp-1.1.22.tgz`, `paths` = the two D-16 documents, no `line_contains` | applied |

## D-20 Rule-Test Groups (after the data edits)

Plan-to-tool reconciliation (trivial renames, recorded in the executor decisions file): the #1250 merged files name the groups by Describe and It title, not by the plan's group labels.

| File | Plan group | Rule | Merged Describe / It titles | Data edit it checks | Executed | Failed | Result |
|---|---|---|---|---|---|---|---|
| ProductRename.Mapping.Tests.ps1 | Tests (committed load, rule R1) | R1 | Describe `Committed rename-mapping.json (rule R1)`: `passes M1 to M6 with schema_version 1 and a positive integer mapping_version`, `contains the spec entry <From> -> <To>`, `contains spec span <Number> with equal value, paths, and line_contains`, `rewrites every loaded from, alone in a probe file, to its own to` | X-12 spans (M6) | 36 | 0 | PASS |
| ProductRename.Surface.Tests.ps1 | Tests (committed data, rule R3) | R3 | Describe `Committed rename-surfaces.json (rule R3)`: `passes S1 to S6 with schema_version 1`, `sets reference_follow_through on <Name> to <Expected>`, `lists the X-3 old-folder form <Form> among the extension reference_rewrites`, `lists <Glob> in permanent_exclusions`, `holds the runbook path, the eight epic child slugs, the four lock globs, and the five .dev areas` | X-10, D-19 pairs (S4), X-11 and X-13 globs (S3), the seven X-3 forms kept after the X-11 removal | 27 | 0 | PASS |
| ProductRename.RepoGate.Tests.ps1 | Surface rows | R7 | `resolves <Path> to <Surface> in its tracked form (rule R7)` | X-13 and X-11 surface assignment | 36 | 0 | PASS |
| ProductRename.RepoGate.Tests.ps1 | Advisories (rule R8) | R8 | `assigns every hash-coupled advisory to the surface that claims its paths (rule R8)` | surface claims after the edits | 1 | 0 | PASS |
| ProductRename.RepoGate.Tests.ps1 | R10 behavior case | R10 | `passes S1 to S6 (rule R10)`, `has no collision on the tracked list (rule R10)`, `has no collision on the tracked list with extensions/drm-copilot/ moved to extensions/drm-harness/ (rule R10)`, `passes the guard on the current tree (rule R10)` | X-13 (no collision after the release removal) | 4 | 0 | PASS |

## Files Under tests/scripts/product-rename/

| File | Disposition |
|---|---|
| tests/scripts/product-rename/Invoke-ProductRename.Apply.Tests.ps1 | unchanged |
| tests/scripts/product-rename/Invoke-ProductRename.Tests.ps1 | unchanged |
| tests/scripts/product-rename/Invoke-ProductRenameGuard.Tests.ps1 | unchanged |
| tests/scripts/product-rename/ProductRename.Mapping.Tests.ps1 | unchanged |
| tests/scripts/product-rename/ProductRename.RepoGate.Tests.ps1 | unchanged |
| tests/scripts/product-rename/ProductRename.Report.Tests.ps1 | unchanged |
| tests/scripts/product-rename/ProductRename.SpecTables.ps1 | unchanged |
| tests/scripts/product-rename/ProductRename.Surface.Tests.ps1 | unchanged |

## D-18 Readers of the Two Data Files

Rule: tracked test-tree files whose text names `scripts/product-rename/rename-surfaces.json` or `scripts/product-rename/rename-mapping.json` (joined, package-relative, ancestor of at least three segments, or split quoted segments); a matched support module adds its importers. Derived by SCRATCH/exec/issue-1256-readers.ps1.

| Test or support file | Form | Matched path P | Disposition |
|---|---|---|---|
| tests/scripts/product-rename/Invoke-ProductRename.Apply.Tests.ps1 | importer | tests/scripts/product-rename/ProductRename.SpecTables.ps1 | unchanged: reads rewritten data |
| tests/scripts/product-rename/Invoke-ProductRename.Tests.ps1 | importer | tests/scripts/product-rename/ProductRename.SpecTables.ps1 | unchanged: reads rewritten data |
| tests/scripts/product-rename/Invoke-ProductRenameGuard.Tests.ps1 | importer | tests/scripts/product-rename/ProductRename.SpecTables.ps1 | unchanged: reads rewritten data |
| tests/scripts/product-rename/ProductRename.Mapping.Tests.ps1 | joined | scripts/product-rename/rename-mapping.json | unchanged: reads rewritten data |
| tests/scripts/product-rename/ProductRename.RepoGate.Tests.ps1 | joined | scripts/product-rename/rename-mapping.json | unchanged: reads rewritten data |
| tests/scripts/product-rename/ProductRename.Report.Tests.ps1 | importer | tests/scripts/product-rename/ProductRename.SpecTables.ps1 | unchanged: reads rewritten data |
| tests/scripts/product-rename/ProductRename.SpecTables.ps1 | joined | scripts/product-rename/rename-mapping.json | support module |
| tests/scripts/product-rename/ProductRename.Surface.Tests.ps1 | joined | scripts/product-rename/rename-mapping.json | unchanged: reads rewritten data |

## D-19 and X-10 Pair Matches (whole tree)

Classification: an extension file is rewritten by the full mapping; a file of another surface holds an old-folder segment rewritten by the follow-through; an excluded file (rules X1 to X4) is not swept; an open `.dev/active` folder is decided by the dry run (D1a, X-8). Every swept match is an old-folder segment, none overlaps a protected span, and none is a user-state, URN, schema, or X-1 form, except the two accepted D-19 matches of the two-space pair: the pyright `exclude` entry of `pyproject.toml` and the literal `test_pyright_config_alignment.py` asserts (rewritten consistently). The two-space pair also matches `extensions/drm-copilot/test/lib/push-down/ci-bundle-resource.test-helpers.ts` and `push-down-ci-bundle-sync.test.ts` (push-down surface, old-folder segments) and `extensions/drm-copilot/test/tools/sync-ci-workflow-bundle.test.ts` (extension file), which the plan's representative count did not list; each is an old-folder segment.

### Pair from: "extensions" / "drm-copilot"

| Path | Line | Owner surface | Exclusion | Classification |
|---|---|---|---|---|
| .dev/active/1251-drm-harness-python-discovery-runtime/research/research.2026-11-29T02-40.md | 70 | residual | X4 | excluded (X4) |
| .dev/active/1252-drm-harness-harness-sources-regeneration/research/research.2026-11-29T02-45.md | 36 | residual | X4 | excluded (X4) |
| .dev/active/1256-drm-harness-extension-and-mcp-identity/evidence/other/preflight-fixes.2026-11-29T17-12.md | 13 | residual | X3 | excluded (X3) |
| .dev/active/1256-drm-harness-extension-and-mcp-identity/plan.2026-11-28T21-25.md | 56 | residual | X4 | excluded (X4) |
| .dev/active/1256-drm-harness-extension-and-mcp-identity/research/2026-11-29T02-45-drm-harness-extension-and-mcp-identity-research.md | 201 | residual | X4 | excluded (X4) |
| .dev/active/1256-drm-harness-extension-and-mcp-identity/research/2026-11-29T02-45-drm-harness-extension-and-mcp-identity-research.md | 222 | residual | X4 | excluded (X4) |
| .dev/active/1256-drm-harness-extension-and-mcp-identity/spec.md | 82 | residual | X4 | excluded (X4) |
| .dev/archive/epic-planner-receipt-checks-key-gate-543/remediation-plan.2026-10-16T04-40.md | 321 | residual | X1 | excluded (X1) |
| .dev/completed/0162-push-down-claude-customizations/plan.2026-04-26T13-49.md | 367 | residual | X1 | excluded (X1) |
| .dev/completed/0196-resync-bundled-orchestration-validator/plan.2026-06-17T19-05.md | 74 | residual | X1 | excluded (X1) |
| .dev/completed/0275-epic-orchestrate/research/orchestration-mechanics.research.md | 339 | residual | X1 | excluded (X1) |
| .dev/completed/0452-blast-radius-under-reporting-gaps/v2/plan.2026-09-27T12-15.md | 398 | residual | X1 | excluded (X1) |
| .dev/completed/0573-epic-worktree-removal-gate-blocks-parallel-runs/research/research.2026-08-28T10-05.md | 193 | residual | X1 | excluded (X1) |
| .dev/completed/0632-cleanup-worktrees-dirt-classifier/research/2026-09-06-dirt-classifier-design-research.md | 929 | residual | X1 | excluded (X1) |
| .dev/engineering/process-reductions/patches/0008-g13-guideline-cutoff.patch | 1309 | residual | - | old-folder segment: follow-through |
| .dev/epics/drm-harness-rename/epic.md | 139 | residual | X3 | excluded (X3) |
| .dev/research/2026-06-17-196-bundled-validator-resync-research.md | 186 | residual | - | old-folder segment: follow-through |
| .dev/research/20260616-tocompare-claude-ecosystem-hardening-audit-research.md | 31 | residual | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_blast_radius_regression_452.py | 37 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_discovery_publication_contracts.py | 22 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_discovery_publication_contracts.py | 28 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_epic_run_kickoff_discovery_contract.py | 24 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_legacy_discovery_skills_contracts.py | 22 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_plan_gate_document_docs.py | 19 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_plan_gate_document_parity.py | 31 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_plan_gate_scratch_docs.py | 21 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py | 27 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_push_down_codex_and_agents_customizations.py | 33 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_push_down_codex_and_agents_customizations.py | 325 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_push_down_codex_and_agents_customizations.py | 380 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_push_down_pack_manifest_dependency_closure.py | 52 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/typescript_twin_test_support.py | 8 | python | - | old-folder segment: follow-through |

Total: 32 matches in 28 files; outside every exclusion rule: 17 matches in 14 files (open .dev/active folders listed as X2 until the dry run decides them).

### Pair from: / "drm-copilot"

| Path | Line | Owner surface | Exclusion | Classification |
|---|---|---|---|---|
| .dev/active/1251-drm-harness-python-discovery-runtime/research/research.2026-11-29T02-40.md | 69 | residual | X4 | excluded (X4) |
| .dev/active/1251-drm-harness-python-discovery-runtime/research/research.2026-11-29T02-40.md | 70 | residual | X4 | excluded (X4) |
| .dev/active/1252-drm-harness-harness-sources-regeneration/research/research.2026-11-29T02-45.md | 36 | residual | X4 | excluded (X4) |
| .dev/active/1256-drm-harness-extension-and-mcp-identity/evidence/other/preflight-fixes.2026-11-29T17-12.md | 13 | residual | X3 | excluded (X3) |
| .dev/active/1256-drm-harness-extension-and-mcp-identity/evidence/other/preflight-fixes.2026-11-29T17-37.md | 14 | residual | X3 | excluded (X3) |
| .dev/active/1256-drm-harness-extension-and-mcp-identity/plan.2026-11-28T21-25.md | 44 | residual | X4 | excluded (X4) |
| .dev/active/1256-drm-harness-extension-and-mcp-identity/plan.2026-11-28T21-25.md | 56 | residual | X4 | excluded (X4) |
| .dev/active/1256-drm-harness-extension-and-mcp-identity/research/2026-11-29T02-45-drm-harness-extension-and-mcp-identity-research.md | 201 | residual | X4 | excluded (X4) |
| .dev/active/1256-drm-harness-extension-and-mcp-identity/research/2026-11-29T02-45-drm-harness-extension-and-mcp-identity-research.md | 222 | residual | X4 | excluded (X4) |
| .dev/active/1256-drm-harness-extension-and-mcp-identity/spec.md | 82 | residual | X4 | excluded (X4) |
| .dev/active/1256-drm-harness-extension-and-mcp-identity/spec.md | 82 | residual | X4 | excluded (X4) |
| .dev/archive/epic-planner-receipt-checks-key-gate-543/remediation-plan.2026-10-16T04-40.md | 321 | residual | X1 | excluded (X1) |
| .dev/completed/0162-push-down-claude-customizations/plan.2026-04-26T13-49.md | 367 | residual | X1 | excluded (X1) |
| .dev/completed/0196-resync-bundled-orchestration-validator/plan.2026-06-17T19-05.md | 74 | residual | X1 | excluded (X1) |
| .dev/completed/0275-epic-orchestrate/research/orchestration-mechanics.research.md | 339 | residual | X1 | excluded (X1) |
| .dev/completed/0452-blast-radius-under-reporting-gaps/v2/plan.2026-09-27T12-15.md | 398 | residual | X1 | excluded (X1) |
| .dev/completed/0573-epic-worktree-removal-gate-blocks-parallel-runs/research/research.2026-08-28T10-05.md | 193 | residual | X1 | excluded (X1) |
| .dev/completed/0632-cleanup-worktrees-dirt-classifier/research/2026-09-06-dirt-classifier-design-research.md | 929 | residual | X1 | excluded (X1) |
| .dev/engineering/process-reductions/patches/0008-g13-guideline-cutoff.patch | 1309 | residual | - | old-folder segment: follow-through |
| .dev/engineering/process-reductions/patches/0008-g13-guideline-cutoff.patch | 1327 | residual | - | old-folder segment: follow-through |
| .dev/engineering/process-reductions/patches/0008-g13-guideline-cutoff.patch | 1442 | residual | - | old-folder segment: follow-through |
| .dev/engineering/process-reductions/patches/0008-g13-guideline-cutoff.patch | 1451 | residual | - | old-folder segment: follow-through |
| .dev/epics/drm-harness-rename/epic.md | 139 | residual | X3 | excluded (X3) |
| .dev/research/2026-06-17-196-bundled-validator-resync-research.md | 186 | residual | - | old-folder segment: follow-through |
| .dev/research/20260616-tocompare-claude-ecosystem-hardening-audit-research.md | 31 | residual | - | old-folder segment: follow-through |
| scripts/dev_tools/generate_codex_agent_variants.py | 26 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/push_down_customizations_test_support.py | 99 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/push_down_handoff_test_support.py | 39 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_blast_radius_combination_threshold.py | 31 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_blast_radius_config.py | 39 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_blast_radius_contract_weight.py | 56 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_blast_radius_mergeable_paths.py | 44 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_blast_radius_regression_452.py | 37 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_codex_agent_role_schema.py | 27 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_codex_agent_wrapper_contracts.py | 20 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_codex_core_manifest_closure.py | 29 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_codex_full_migration_inventory.py | 19 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_codex_handoff_contract_parity.py | 12 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_codex_model_policy_config_parity.py | 24 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_codex_model_routing_skill.py | 20 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_codex_orchestration_contracts.py | 11 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_codex_topology_policy_config_parity.py | 24 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_discovery_publication_contracts.py | 22 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_discovery_publication_contracts.py | 28 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_epic_run_kickoff_discovery_contract.py | 24 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_legacy_discovery_skills_contracts.py | 22 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_legacy_discovery_skills_contracts.py | 27 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_orchestration_guardrail_contracts.py | 19 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_orchestration_routing_config_parity.py | 26 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_plan_gate_document_docs.py | 19 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_plan_gate_document_docs.py | 74 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_plan_gate_document_parity.py | 31 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_plan_gate_document_parity.py | 36 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_plan_gate_guideline_cutoff.py | 40 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_plan_gate_guideline_cutoff.py | 49 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_plan_gate_parity.py | 39 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_plan_gate_parity.py | 55 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_plan_gate_scratch.py | 45 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_plan_gate_scratch_docs.py | 21 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_plan_gate_scratch_whitespace.py | 36 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_push_down_claude_blast_radius_default_tolerance.py | 30 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_push_down_claude_pack_manifest_completeness.py | 36 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_push_down_claude_pack_manifest_completeness.py | 44 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py | 27 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_push_down_codex_and_agents_customizations.py | 29 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_push_down_codex_and_agents_customizations.py | 33 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_push_down_codex_and_agents_customizations.py | 325 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_push_down_codex_and_agents_customizations.py | 380 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_push_down_codex_and_agents_pack_manifest_completeness.py | 54 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py | 15 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py | 23 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_push_down_pack_manifest_dependency_closure.py | 52 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/typescript_twin_test_support.py | 8 | python | - | old-folder segment: follow-through |

Total: 73 matches in 55 files; outside every exclusion rule: 54 matches in 40 files (open .dev/active folders listed as X2 until the dry run decides them).

### Pair from: -AdditionalChildPath 'drm-copilot'

| Path | Line | Owner surface | Exclusion | Classification |
|---|---|---|---|---|
| .dev/active/1256-drm-harness-extension-and-mcp-identity/evidence/other/preflight-fixes.2026-11-29T17-37.md | 15 | residual | X3 | excluded (X3) |
| .dev/active/1256-drm-harness-extension-and-mcp-identity/plan.2026-11-28T21-25.md | 44 | residual | X4 | excluded (X4) |
| .dev/active/1256-drm-harness-extension-and-mcp-identity/spec.md | 82 | residual | X4 | excluded (X4) |
| tests/scripts/claude-runtime/claude-settings.Tests.ps1 | 14 | harness | - | old-folder segment: follow-through |
| tests/scripts/dev-tools/SideloadedExtensionPublish.Invoke.Tests.ps1 | 30 | release | - | old-folder segment: follow-through |
| tests/scripts/dev-tools/publish-sideloaded-extension.Tests.ps1 | 44 | release | - | old-folder segment: follow-through |

Total: 6 matches in 6 files; outside every exclusion rule: 3 matches in 3 files (open .dev/active folders listed as X2 until the dry run decides them).

### Pair from: 'drm-copilot', 'resources'

| Path | Line | Owner surface | Exclusion | Classification |
|---|---|---|---|---|
| .dev/active/1256-drm-harness-extension-and-mcp-identity/evidence/other/preflight-fixes.2026-11-29T17-37.md | 16 | residual | X3 | excluded (X3) |
| .dev/active/1256-drm-harness-extension-and-mcp-identity/plan.2026-11-28T21-25.md | 44 | residual | X4 | excluded (X4) |
| .dev/active/1256-drm-harness-extension-and-mcp-identity/spec.md | 82 | residual | X4 | excluded (X4) |
| tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Tests.ps1 | 453 | harness | - | old-folder segment: follow-through |
| tests/scripts/claude-runtime/claude-settings.Tests.ps1 | 14 | harness | - | old-folder segment: follow-through |
| tests/scripts/claude-runtime/claude-settings.Tests.ps1 | 167 | harness | - | old-folder segment: follow-through |
| tests/scripts/claude-runtime/legacy-discovery-agent-roles.Tests.ps1 | 30 | harness | - | old-folder segment: follow-through |

Total: 7 matches in 6 files; outside every exclusion rule: 4 matches in 3 files (open .dev/active folders listed as X2 until the dry run decides them).

### Pair from:   "drm-copilot",

| Path | Line | Owner surface | Exclusion | Classification |
|---|---|---|---|---|
| .dev/active/1256-drm-harness-extension-and-mcp-identity/evidence/other/preflight-fixes.2026-11-29T17-37.md | 17 | residual | X3 | excluded (X3) |
| .dev/active/1256-drm-harness-extension-and-mcp-identity/plan.2026-11-28T21-25.md | 44 | residual | X4 | excluded (X4) |
| .dev/active/1256-drm-harness-extension-and-mcp-identity/spec.md | 82 | residual | X4 | excluded (X4) |
| .dev/completed/0275-epic-orchestrate/research/orchestration-mechanics.research.md | 433 | residual | X1 | excluded (X1) |
| .dev/completed/0500-blast-radius-bundled-config-stale-skeleton/2026-08-22T13-25-remediation/remediation-plan.2026-08-22T13-25.md | 239 | residual | X1 | excluded (X1) |
| extensions/drm-copilot/test/lib/push-down/blast-radius-default-tolerance.test.ts | 36 | push-down | - | old-folder segment: follow-through |
| extensions/drm-copilot/test/lib/push-down/ci-bundle-resource.test-helpers.ts | 19 | push-down | - | old-folder segment: follow-through |
| extensions/drm-copilot/test/lib/push-down/claude-config-carriage.test.ts | 96 | push-down | - | old-folder segment: follow-through |
| extensions/drm-copilot/test/lib/push-down/claude-config-carriage.test.ts | 119 | push-down | - | old-folder segment: follow-through |
| extensions/drm-copilot/test/lib/push-down/push-down-ci-bundle-sync.test.ts | 27 | push-down | - | old-folder segment: follow-through |
| extensions/drm-copilot/test/tools/sync-ci-workflow-bundle.test.ts | 28 | extension | - | extension file: full mapping |
| packages/mcp-server/prepack.cjs | 26 | extension | - | extension file: full mapping |
| pyproject.toml | 182 | python | - | old-folder segment: follow-through |
| tests/scripts/dev_tools/test_pyright_config_alignment.py | 25 | python | - | old-folder segment: follow-through |

Total: 14 matches in 13 files; outside every exclusion rule: 9 matches in 8 files (open .dev/active folders listed as X2 until the dry run decides them).


## git diff HEAD of the Changed Files

The data hunks fall only inside the extension and release row blocks of rename-surfaces.json and the `protected_spans` list of rename-mapping.json.

```diff
diff --git a/scripts/product-rename/rename-mapping.json b/scripts/product-rename/rename-mapping.json
index 9fde3faaf..f8df4816c 100644
--- a/scripts/product-rename/rename-mapping.json
+++ b/scripts/product-rename/rename-mapping.json
@@ -42,6 +42,25 @@
       "paths": ["scripts/ci/Set-CiRequiredChecks.ps1", "extensions/*/resources/ci-workflows/Set-CiRequiredChecks.ps1", "tests/scripts/ci/Set-CiRequiredChecks.Tests.ps1"],
       "line_contains": "Legacy"
     },
-    { "kind": "literal", "value": "drmCopilotExtension.", "paths": ["extensions/*/README.md"], "line_contains": "deprecated" }
+    { "kind": "literal", "value": "drmCopilotExtension.", "paths": ["extensions/*/README.md"], "line_contains": "deprecated" },
+    {
+      "kind": "literal",
+      "value": "drm_copilot_discovery-2.0.0-py3-none-any.whl",
+      "paths": [
+        "tests/scripts/dev_tools/test_discovery_documentation_contracts.py",
+        ".dev/engineering/legacy-discovery-and-parity/examples/taskmaster-tmw.md",
+        ".dev/active/0980-legacy-discovery-and-parity/handoff.md"
+      ]
+    },
+    {
+      "kind": "literal",
+      "value": "drm-copilot.vsix",
+      "paths": ["tests/scripts/dev_tools/test_discovery_documentation_contracts.py", ".dev/active/0980-legacy-discovery-and-parity/handoff.md"]
+    },
+    {
+      "kind": "literal",
+      "value": "danmoisan-drm-copilot-mcp-1.1.22.tgz",
+      "paths": ["tests/scripts/dev_tools/test_discovery_documentation_contracts.py", ".dev/active/0980-legacy-discovery-and-parity/handoff.md"]
+    }
   ]
 }
diff --git a/scripts/product-rename/rename-surfaces.json b/scripts/product-rename/rename-surfaces.json
index d729c8184..a75a6bcec 100644
--- a/scripts/product-rename/rename-surfaces.json
+++ b/scripts/product-rename/rename-surfaces.json
@@ -42,7 +42,8 @@
         "quality-tiers.yml",
         "tests/unit/**",
         "tests/scripts/dev_tools/test_discovery_documentation_contracts.py",
-        ".dev/engineering/legacy-discovery-and-parity/cli-reference.md"
+        ".dev/engineering/legacy-discovery-and-parity/cli-reference.md",
+        "tests/scripts/dev-tools/publish-sideloaded-extension.Tests.ps1"
       ],
       "exclude": [
         "extensions/*/resources/**",
@@ -56,7 +57,8 @@
         "extensions/*/test/*push-down*",
         "extensions/*/jest.push-down-coverage.json",
         "extensions/*/PUBLISHING.md",
-        "extensions/*/CHANGELOG.md"
+        "extensions/*/CHANGELOG.md",
+        "extensions/*/test/package-typecheck-script.test.ts"
       ],
       "directory_renames": ["extensions/drm-copilot"],
       "reference_follow_through": true,
@@ -68,7 +70,11 @@
         { "from": "\"extensions\", \"drm-copilot\"", "to": "\"extensions\", \"drm-harness\"" },
         { "from": "'extensions','drm-copilot'", "to": "'extensions','drm-harness'" },
         { "from": "'extensions', 'drm-copilot'", "to": "'extensions', 'drm-harness'" },
-        { "from": "drm-copilot-extension-tests", "to": "drm-harness-extension-tests" }
+        { "from": "\"extensions\" / \"drm-copilot\"", "to": "\"extensions\" / \"drm-harness\"" },
+        { "from": "/ \"drm-copilot\"", "to": "/ \"drm-harness\"" },
+        { "from": "-AdditionalChildPath 'drm-copilot'", "to": "-AdditionalChildPath 'drm-harness'" },
+        { "from": "'drm-copilot', 'resources'", "to": "'drm-harness', 'resources'" },
+        { "from": "  \"drm-copilot\",", "to": "  \"drm-harness\"," }
       ]
     },
     {
@@ -205,7 +211,6 @@
         "tests/scripts/dev-tools/Invoke-ReleaseTagPush*.Tests.ps1",
         "tests/scripts/dev-tools/Invoke-ReleaseVerification*.Tests.ps1",
         "tests/scripts/dev-tools/SideloadedExtensionPublish*.Tests.ps1",
-        "tests/scripts/dev-tools/publish-sideloaded-extension.Tests.ps1",
         "tests/scripts/workflows/PublishMcpNpmWorkflow.Tests.ps1",
         "tests/scripts/workflows/VerifyPublishedReleasesWorkflow.Tests.ps1"
       ],
```
