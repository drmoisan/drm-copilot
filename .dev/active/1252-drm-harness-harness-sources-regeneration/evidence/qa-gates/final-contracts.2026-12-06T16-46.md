# Final Contract and End-State Checks

Timestamp: 2026-12-06T16-45
Command: pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check and env -u VIRTUAL_ENV poetry run python -m scripts.dev_tools.generate_codex_agent_variants --check (P3-T1 run, SCRATCH/issue-1252-static.sh p3); pwsh -NoProfile -File scripts/product-rename/Invoke-ProductRename.ps1 -Surface harness -DryRun (SCRATCH/issue-1252-rename.sh dryrun p3t4); pwsh -NoProfile -File scripts/product-rename/Invoke-ProductRenameGuard.ps1 (SCRATCH/issue-1252-guard.sh p3t4); sha256sum of the four execution-environment SKILL.md copies; SCRATCH/issue-1252-junit-files.ps1 over the P3-T2 shard JUnit files and the P3-T3 artifacts/python/junit.xml; git diff --name-status --diff-filter=A 9c174e78a545781ddd76a1835ca65cd977c701ab HEAD with git status --porcelain
EXIT_CODE: 0
Head: 7a2e16b34
Output Summary: all rows PASS. Harness generation "no drift"; Codex variants --check exit 0; dry run 0 files, 0 occurrences, 0 path renames; guard exit 0 "PRODUCT_RENAME_GUARD_PASS: enforced=extension,harness; full=false"; the four brief copies share SHA-256 dbb493dafbf950d8e80ac2e8714e1888f12080b89cc044c95a2d14eee187b788; every named suite reports 0 failures in the final gates (two pytest files, test_push_down_codex_and_agents_resource_contracts.py and test_execution_environment_brief_contracts.py, each had one listed pending-integration node deselected); no .py file is added since the merge base (added paths: evidence files, the guard marker, and the new Pester file; porcelain lists only feature-folder evidence and plan changes).

| Row | Check | Observation | Result |
| --- | --- | --- | --- |
| 1 | `Invoke-HarnessGeneration.ps1 -Check` prints `harness-generation: no drift` | exit 0, "harness-generation: no drift" | PASS |
| 2 | `generate_codex_agent_variants.py --check` exits 0 | exit 0, no output | PASS |
| 3 | tool dry run for `-Surface harness` reports zero | Files changed 0, Occurrences 0, Path renames 0 (exit 0) | PASS |
| 4 | guard passes for `harness` | exit 0, enforced=extension,harness | PASS |
| 5 | P1-T4 SHA-256 identity of the four `execution-environment/SKILL.md` copies | all four dbb493dafbf950d8e80ac2e8714e1888f12080b89cc044c95a2d14eee187b788 | PASS |
| 6 | zero failures in the named suites (table below) | every row 0 failures | PASS |
| 7 | no added `.py` file since the merge base | `--diff-filter=A` lists no `.py`; porcelain lists no untracked `.py` | PASS |

## Named Suites in the Final Gates


| Test file | Runner | Tests | Failures |
| --- | --- | --- | --- |
| `HarnessGeneration.RepoGate.Tests.ps1` | Pester | 3 | 0 |
| `test-execution-policy.Registration.Tests.ps1` | Pester | 18 | 0 |
| `claude-architecture-doc.Tests.ps1` | Pester | 7 | 0 |
| `parallel-gate-wording.Tests.ps1` | Pester | 100 | 0 |
| `DiscoverySentinelConsumption.Contract.Tests.ps1` | Pester | 3 | 0 |
| `codex-planning-only-registry.Tests.ps1` | Pester | 38 | 0 |
| `test_push_down_claude_resource_contracts.py` | pytest | 14 | 0 |
| `test_push_down_codex_and_agents_resource_contracts.py` | pytest | 8 | 0 |
| `test_push_down_claude_pack_manifest_completeness.py` | pytest | 2 | 0 |
| `test_push_down_codex_and_agents_pack_manifest_completeness.py` | pytest | 2 | 0 |
| `test_push_down_pack_manifest_dependency_closure.py` | pytest | 18 | 0 |
| `test_claude_rules_frontmatter.py` | pytest | 9 | 0 |
| `test_execution_environment_brief_contracts.py` | pytest | 26 | 0 |
| `test_parallel_orchestrator_surface_contracts.py` | pytest | 38 | 0 |
| `test_orchestration_handoff_contract.py` | pytest | 7 | 0 |
| `test_orchestration_handoff_schema.py` | pytest | 9 | 0 |
| `test_sentinel_consumption_fixture.py` | pytest | 7 | 0 |

