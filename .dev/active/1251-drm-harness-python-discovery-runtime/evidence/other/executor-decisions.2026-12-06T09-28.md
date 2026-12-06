# Executor Decisions (resume at P2-T3)

Timestamp: 2026-12-06T09-28
Plan: .dev/active/1251-drm-harness-python-discovery-runtime/plan.2026-11-28T21-23.md
Command: sh SCRATCH/issue-1251-od.sh; sh SCRATCH/issue-1251-od2.sh
EXIT_CODE: 0
Output Summary: the resumed run applies the orchestrator decisions OD-1, OD-2, and OD-3 recorded in the orchestration checkpoint. OD-1 reclassifies all 15 token-free new failures as pending integration CI (every test file has a non-zero `drm-harness`/`drm_harness` count and a zero count at the merge base). OD-2 holds for all three per-file drops (each diff is one deleted and one added line, a literal rewrite). OD-3 records the poetry.lock deviation; spec S5 stays unchecked. P0-T1 to P2-T2 are not re-run and the full suite is not re-run; P2-T3 reuses the P2-T2 JUnit and coverage JSON in SCRATCH. Earlier evidence files are unchanged.

## Orchestrator decisions applied

- OD-1 (extended P2-T3 failure rule): a new failure outside S whose test file contains a `drm-harness` or `drm_harness` literal written by the python-surface sweep is pending integration CI, not a defect; a node whose file count is 0 stays a defect. Mechanical result for the 15 nodes (count in the swept file; count at the `git merge-base origin/epic/drm-harness-rename-integration HEAD` revision of the same file):

| Test file | Nodes | Count | Count at merge base |
| --- | --- | --- | --- |
| tests/scripts/dev_tools/test_codex_agent_role_schema.py | 2 | 1 | 0 |
| tests/scripts/dev_tools/test_dependabot_config_contract.py | 1 | 1 | 0 |
| tests/scripts/dev_tools/test_discovery_publication_contracts.py | 4 | 5 | 0 |
| tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py | 3 | 2 | 0 |
| tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py | 3 | 15 | 0 |
| tests/scripts/dev_tools/test_push_down_pack_manifest_dependency_closure.py | 2 | 2 | 0 |

  No node has a file count of 0, so no defect remains and the run continues. The zero merge-base count shows each literal was written by the sweep.

- OD-2 (per-file coverage judged on the integration PR): each file's diff against the merge base is a literal rewrite only (numstat `1 1`):
  - `scripts/dev_tools/generate_codex_agent_variants.py`: path segment `"drm-copilot"` to `"drm-harness"`. Covering test file: `tests/scripts/dev_tools/test_generate_codex_agent_variants.py` (6 new pending failures).
  - `scripts/dev_tools/skill_bundle_contract_cli.py`: `BUNDLE_ROOT` path `extensions/drm-copilot/...` to `extensions/drm-harness/...`. Covering test files: `tests/scripts/dev_tools/test_skill_bundle_contract_cli.py`, `tests/scripts/dev_tools/test_skill_bundle_contract_repo.py` (4 new pending failures).
  - `scripts/dev_tools/push_down_claude_blast_radius_overlay.py`: docstring path `extensions/drm-copilot/src/...` to `extensions/drm-harness/src/...`. Covering test files: `tests/scripts/dev_tools/test_push_down_claude_blast_radius_overlay.py`, `test_push_down_claude_blast_radius_overlay_demote.py` (collection error, pending), `test_push_down_claude_blast_radius_default_tolerance.py` (2 pending), `test_push_down_claude_overlay_parity.py` (4 pending), `test_blast_radius_config_parity.py` (collection error, pending), all under `tests/scripts/dev_tools/`.
  No other matched file drops, so no stop applies.

- OD-3 (poetry.lock serialization): the poetry.lock diff written by the CI-pinned Poetry 2.5.1 (generated-by header, marker reorderings, equivalent constraint respellings; no package version or file hash changed; see ED-9 in `executor-decisions.2026-12-06T09-03.md`) is an accepted non-blocking deviation from spec S5. Spec S5 stays unchecked; the lock is not edited.

## Executor decision

- ED-12 (selection S definition used by P2-T3): the earlier recorded deviation ED-3 (`executor-decisions.2026-12-06T08-39.md`) stands: `tests/scripts/dev_tools/test_discovery_documentation_contracts.py` is extension-owned, untouched by this child (empty `git diff --stat` against the merge base), and outside S, so its new failure `test_gateway_operations_and_modes_match_the_service_contract` is classified outside S (it carries a token). No other change to S.
