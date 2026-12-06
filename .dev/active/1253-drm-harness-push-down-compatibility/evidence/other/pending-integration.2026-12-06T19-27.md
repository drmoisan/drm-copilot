# Pending Integration - #1253

Timestamp: 2026-12-06T19-27
Command: owner resolved with Get-ProductRenameSurfaceMap from scripts/product-rename/ProductRename.Surface.psm1 over the delivered rename-surfaces.json (sh SCRATCH/issue-1253-surf.ps1); failure messages read from the shard logs and runner output of the Phase 0 baseline and final QA runs
EXIT_CODE: 0
Output Summary: every failing test of the final QA loop is pending integration: each failure exists identically in the Phase 0 baseline, no test file or data file involved is in the push-down surface, and each failure is a pre-rename token held by a surface whose child has not landed (residual, #1257) against a renamed side. The reviewer must verify each node below after #1257 lands. Coverage of files this child owns is not pending integration.

Classification rule: a node is pending integration only when its test file, or a data file it reads, is owned by another surface and the failure is a pre-rename token. The local gates deselect these nodes: Jest by `--testNamePattern` with a negative lookahead, pytest by `--deselect`, and Pester at the result level (the failed set of the full run equals this list exactly; `Invoke-PoshQCParallelTest` has no per-test deselection).

## Jest (2 nodes)

Test file `extensions/drm-harness/test/lib/validate/orchestration-handoff-authority-service-binding.test.ts` (surface extension) reads `tests/fixtures/orchestration-handoff/contract/valid-ordinary-claude-to-codex.json` (surface residual), whose binding `workspace_root` still names the old product while the test expects the renamed root (`HANDOFF_WORKSPACE_MISMATCH` instead of `HANDOFF_BRANCH_LINEAGE_MISMATCH`).

- independent binding authority over a mutated envelope › blocks an equal relationship whose observed HEAD differs from the expected source HEAD
- independent binding authority over a mutated envelope › blocks when the observed checkout branch contradicts the independent context

## pytest (2 nodes)

Test file `tests/scripts/dev_tools/test_host_environment_contracts.py` (surface python) reads residual-owned files (`.github/workflows/_drm-copilot-extension-tests.yml`, `.devcontainer/` configuration) that still hold the old extension-folder and workflow names.

- tests/scripts/dev_tools/test_host_environment_contracts.py::test_local_workspace_uses_live_source_and_isolated_linux_dependencies
- tests/scripts/dev_tools/test_host_environment_contracts.py::test_development_node_workflow_matches_host_baseline[_drm-harness-extension-tests.yml]

## Pester (298 nodes in 6 files)

The full node list (298 lines, `<file> :: <Describe>.<It>`) is identical in the Phase 0 baseline and the final run (`diff` of the two lists reports no difference); it is held in SCRATCH as `base-pester-failed.txt` and `fqc2-pester-failed.txt`. By file:

| Test file (surface) | Nodes | Data file read (surface) | Pre-rename token |
| --- | --- | --- | --- |
| tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 (harness) | 244 | config/test-cadence.json (residual) | job-name prefix `drm-copilot-extension-tests / drm-copilot Extension Tests (` against renamed timing data |
| tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 (harness) | 46 | config/test-cadence.json (residual) | same job-name prefix |
| tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1 (residual) | 3 | .dev/engineering/process-reductions/0017-epic-fast-mode.md (residual) | revert blocks quote pre-rename skill text that the harness child regenerated |
| tests/scripts/claude-lib/docs/DocsSchemaContract.Tests.ps1 (harness) | 3 | schemas/docs/v1/ (residual) against .claude/lib/docs runtime copies (harness) | runtime copy renamed, residual source not yet renamed (byte-identity check) |
| tests/scripts/claude-runtime/runtime-tier-ledger.Tests.ps1 (harness) | 1 | .dev/engineering/process-reductions/0016-runtime-tiered-test-cadence.md (residual) | ledger blocks quote pre-rename text |
| tests/scripts/ci/Wait-PinnedMcpServerVersion.Tests.ps1 (residual) | 1 | .codex/config.toml (harness) | test expects `@danmoisan/drm-copilot-mcp@` while the config names the renamed package |

Reviewer action: after #1257 merges into the integration branch, re-run each listed node and confirm it passes; none of these files is changed by #1253.
