# Coverage Comparison and Failure Classification (P2-T3)

Timestamp: 2026-12-06T09-24
Command: env -u VIRTUAL_ENV poetry run python SCRATCH/issue-1251-compare.py (baseline JSON and JUnit of P0-T4, final JSON and JUnit of P2-T2; per-file paths matched with `drm_copilot_discovery` mapped to `drm_harness_discovery`)
EXIT_CODE: 0
Output Summary: P2-T3 acceptance NOT met; the run stops with BLOCKED at P2-T3 as the plan directs. (1) Zero failures in S: met (0 of the new failures lie in S). (2) No per-file coverage drop: not met, 3 of 368 matched files drop. (3) Every new failure outside S carries a listed token: not met, 15 of 342 new failures carry none and are defects under the mechanical rule.
Baseline: evidence/baseline/pytest-baseline.2026-12-06T08-42.md. Final: evidence/qa-gates/final-qc-pytest.2026-12-06T09-23.md.

## Totals

| Metric | Phase 0 baseline | Final | Change |
| --- | --- | --- | --- |
| Repo-wide line % (measured packages) | 97.96 | 97.81 | -0.15 |
| Repo-wide branch % (measured packages) | 95.38 | 95.10 | -0.28 |
| Tests passed | 17146 | 16348 | -798 (collection errors and cross-surface failures) |
| Failing node ids | B = 0 | F = 342 | 342 new |
| Matched files | 368 | 368 | 0 new, 0 gone |

## New-failure classification (rule of P2-T3, applied mechanically to F minus B)

| Class | Count |
| --- | --- |
| In S (defect) | 0 |
| Outside S with a listed token (pending integration CI) | 327 (tokens: `drm-copilot` 297, `drm-harness` 23, `drmcopilotextension` 4, `drmHarness` 3) |
| Outside S without a listed token (defect under the rule) | 15 |

## Executor analysis (supporting only; it does not change the classification)

- The 15 rule-classified defects are in 6 test files (`test_codex_agent_role_schema.py`, `test_dependabot_config_contract.py`, `test_discovery_publication_contracts.py`, `test_push_down_claude_resource_contracts.py`, `test_push_down_codex_and_agents_resource_contracts.py`, `test_push_down_pack_manifest_dependency_closure.py`). Each file names a swept path or prefix (`extensions/drm-harness`, `/extensions/drm-harness` in the Dependabot contract, the renamed Copilot agent tool prefix) whose target the extension or harness child has not created yet. Their assertion messages report counts or empty lists (for example `0 != 98`, `expected 2 target npm entries, found 1`, `declares no Copilot tools`) and therefore carry no token. This matches the spec row "`extensions/drm-copilot/**` path strings inside `scripts/dev_tools/**` and their tests ... fail with missing-file errors until the extension folder is moved" (handoffs H-1 and H-3).
- The 3 per-file drops (`generate_codex_agent_variants.py`, `skill_bundle_contract_cli.py`, `push_down_claude_blast_radius_overlay.py`) are files whose covering tests are among the cross-surface failures and collection errors (the bundle and blast-radius suites read `extensions/drm-harness/resources`), so their lines are not executed in this run.
- Required decision for the planner or orchestrator: whether the token rule extends to failures whose test file names a swept cross-surface path, and whether per-file coverage of files covered only by cross-surface tests is judged on the integration PR. The executor does not choose the set.

## Per-file drops (matched files only)

- scripts/dev_tools/generate_codex_agent_variants.py line 95.28->76.38 branch 90.91->47.73
- scripts/dev_tools/push_down_claude_blast_radius_overlay.py line 100.00->98.52 branch 100.00->95.31
- scripts/dev_tools/skill_bundle_contract_cli.py line 93.10->51.72 branch 77.27->18.18

## Rule-classified defects (new failures outside S without a listed token)

- tests.scripts.dev_tools.test_codex_agent_role_schema::test_routed_role_file_counts_per_set[.codex-variants-1] file=tests/scripts/dev_tools/test_codex_agent_role_schema.py
- tests.scripts.dev_tools.test_codex_agent_role_schema::test_routed_role_file_counts_per_set[bundle/.codex/agents-98] file=tests/scripts/dev_tools/test_codex_agent_role_schema.py
- tests.scripts.dev_tools.test_dependabot_config_contract::test_exactly_two_target_npm_entries_are_checked file=tests/scripts/dev_tools/test_dependabot_config_contract.py
- tests.scripts.dev_tools.test_discovery_publication_contracts::test_role_tools_resolve_to_registered_mcp_tools[legacy-parity-analyst] file=tests/scripts/dev_tools/test_discovery_publication_contracts.py
- tests.scripts.dev_tools.test_discovery_publication_contracts::test_role_tools_resolve_to_registered_mcp_tools[migration-coverage-reviewer] file=tests/scripts/dev_tools/test_discovery_publication_contracts.py
- tests.scripts.dev_tools.test_discovery_publication_contracts::test_role_tools_resolve_to_registered_mcp_tools[requirements-reconciler] file=tests/scripts/dev_tools/test_discovery_publication_contracts.py
- tests.scripts.dev_tools.test_discovery_publication_contracts::test_role_tools_resolve_to_registered_mcp_tools[runtime-characterization-analyst] file=tests/scripts/dev_tools/test_discovery_publication_contracts.py
- tests.scripts.dev_tools.test_push_down_claude_resource_contracts::test_bundled_agent_memory_scopes_are_well_formed file=tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py
- tests.scripts.dev_tools.test_push_down_claude_resource_contracts::test_bundled_claude_payload_contains_all_repo_runtime_contracts file=tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py
- tests.scripts.dev_tools.test_push_down_claude_resource_contracts::test_bundled_claude_payload_contains_required_runtime_files file=tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py
- tests.scripts.dev_tools.test_push_down_codex_and_agents_resource_contracts::test_bundled_codex_and_agents_payload_contains_all_repo_runtime_contracts file=tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py
- tests.scripts.dev_tools.test_push_down_codex_and_agents_resource_contracts::test_bundled_codex_and_agents_payload_contains_required_runtime_files file=tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py
- tests.scripts.dev_tools.test_push_down_codex_and_agents_resource_contracts::test_bundled_codex_pack_manifests_and_variants_exist file=tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py
- tests.scripts.dev_tools.test_push_down_pack_manifest_dependency_closure::test_scanned_source_floor file=tests/scripts/dev_tools/test_push_down_pack_manifest_dependency_closure.py
- tests.scripts.dev_tools.test_push_down_pack_manifest_dependency_closure::test_scanned_source_floor_rejects_narrowed_scan file=tests/scripts/dev_tools/test_push_down_pack_manifest_dependency_closure.py
