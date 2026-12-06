# Coverage Comparison and Failure Classification (P2-T3, resumed under OD-1 and OD-2)

Timestamp: 2026-12-06T09-28
Command: env -u VIRTUAL_ENV poetry run python SCRATCH/issue-1251-compare.py (output SCRATCH/issue-1251-compare.txt, reused from the earlier P2-T3 run over the P0-T4 and P2-T2 JUnit and coverage JSON); sh SCRATCH/issue-1251-od.sh; sh SCRATCH/issue-1251-od2.sh
EXIT_CODE: 0
Output Summary: P2-T3 acceptance met under orchestrator decisions OD-1 and OD-2 (evidence/other/executor-decisions.2026-12-06T09-28.md). (1) Zero failures in S: met (0 new failures in S). (2) No per-file coverage drop: met for every matched file except the three OD-2 files, whose diffs are one-line literal rewrites and whose per-file coverage is judged on the integration PR; no other matched file drops (3 of 368). (3) Every new failure outside S is pending integration CI: 327 by the listed-token rule and 15 by OD-1 (non-zero `drm-harness`/`drm_harness` count in each test file); 0 defects remain. The full suite was not re-run. This file supersedes nothing; the earlier coverage-comparison.2026-12-06T09-24.md is unchanged.
Baseline: evidence/baseline/pytest-baseline.2026-12-06T08-42.md. Final: evidence/qa-gates/final-qc-pytest.2026-12-06T09-23.md.

## Totals

| Metric | Phase 0 baseline | Final | Change |
| --- | --- | --- | --- |
| Repo-wide line % (measured packages) | 97.96 | 97.81 | -0.15 |
| Repo-wide branch % (measured packages) | 95.38 | 95.10 | -0.28 |
| Tests passed | 17146 | 16348 | -798 (collection errors and cross-surface failures) |
| Failing node ids | B = 0 | F = 342 | 342 new |
| Matched files | 368 | 368 | 0 new, 0 gone |

The repo-wide decrease is accounted for by the three OD-2 files, whose covering tests are cross-surface suites that fail or fail to collect until the extension and harness children merge; it is judged on the integration PR with them.

## New-failure classification (F minus B)

| Class | Count |
| --- | --- |
| In S (defect) | 0 |
| Outside S with a listed token (pending integration CI, P2-T3 rule) | 327 |
| Outside S, token-free, test file holds a swept `drm-harness`/`drm_harness` literal (pending integration CI, OD-1) | 15 |
| Outside S, token-free, file count 0 (defect) | 0 |

## OD-1 file counts

| Test file | Nodes | Count | Count at merge base |
| --- | --- | --- | --- |
| tests/scripts/dev_tools/test_codex_agent_role_schema.py | 2 | 1 | 0 |
| tests/scripts/dev_tools/test_dependabot_config_contract.py | 1 | 1 | 0 |
| tests/scripts/dev_tools/test_discovery_publication_contracts.py | 4 | 5 | 0 |
| tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py | 3 | 2 | 0 |
| tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py | 3 | 15 | 0 |
| tests/scripts/dev_tools/test_push_down_pack_manifest_dependency_closure.py | 2 | 2 | 0 |

## OD-2 per-file drops (judged on the integration PR)

| File | Line % base -> final | Branch % base -> final | Diff vs merge base (added/deleted) | Covering test files |
| --- | --- | --- | --- | --- |
| scripts/dev_tools/generate_codex_agent_variants.py | 95.28 -> 76.38 | 90.91 -> 47.73 | 1/1 literal rewrite | tests/scripts/dev_tools/test_generate_codex_agent_variants.py |
| scripts/dev_tools/skill_bundle_contract_cli.py | 93.10 -> 51.72 | 77.27 -> 18.18 | 1/1 literal rewrite | tests/scripts/dev_tools/test_skill_bundle_contract_cli.py, tests/scripts/dev_tools/test_skill_bundle_contract_repo.py |
| scripts/dev_tools/push_down_claude_blast_radius_overlay.py | 100.00 -> 98.52 | 100.00 -> 95.31 | 1/1 literal rewrite (docstring) | tests/scripts/dev_tools/test_push_down_claude_blast_radius_overlay.py, test_push_down_claude_blast_radius_overlay_demote.py, test_push_down_claude_blast_radius_default_tolerance.py, test_push_down_claude_overlay_parity.py, test_blast_radius_config_parity.py (all under tests/scripts/dev_tools/) |

## Pending-integration-CI acceptance criteria (unchecked)

- spec S14, spec S15, user story U10.
