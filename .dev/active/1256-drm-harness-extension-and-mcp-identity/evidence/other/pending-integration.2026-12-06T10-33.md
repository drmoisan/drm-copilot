# Pending-Integration Nodes (#1256)

Timestamp: 2026-12-06T10-33
Command: SCRATCH/exec/issue-1256-owner.ps1 (Get-ProductRenameSurfaceMap over the committed scripts/product-rename/rename-surfaces.json) for each test file and data file below; token presence confirmed by an ordinal search of each data file on the post-apply tree
EXIT_CODE: 0
Output Summary:
- Decisions: orchestrator-decision.2026-12-06T10-29.md (rows 1 to 4 of premise-falsified.2026-12-06T10-27.md, 30 nodes) and orchestrator-decision.2026-12-06T09-28.md (1 python-surface node, already deselected since [P1-T2]).
- Total pending nodes: 31 (Pester 4, jest-extension 26, pytest 1).
- Every node's failure is traced to a file owned by the release, push-down, harness, residual, or python surface that still holds a pre-rename token. Integration CI on the epic integration pull request is the gate for these nodes.
- No listed test, swept file, or #1250 file is hand-edited; no test is tagged `[expect-fail]`.

## Local Gate Handling

- pytest: `--deselect <node id>` passed to the launcher (one node).
- jest-extension: whole-file exclusion by omitting the file from the launcher's file list, only where every test in the file is a listed node (`test/extension.push-down-claude-customizations.test.ts`, 7 of 7; `test/repo-automation-command-registration-admin.push-down.test.ts`, 5 of 5). The launcher passes arguments to Jest unchanged and Jest has no per-test exclusion other than `--testNamePattern`, so the three files that also hold passing tests stay in the run and the gate artifact shows that every failure in them is a listed node.
- Pester: `Invoke-PoshQCParallelTest` exposes no per-`It` exclusion (only `-ExcludeTag`), so the four files stay in the run and the gate artifact shows that every failure is a listed node.

## Nodes

| # | Suite | Node id | Test file surface | File read (surface) | Pre-rename token |
|---|---|---|---|---|---|
| 1 | Pester | `tests/scripts/dev-tools/Invoke-FullRelease.Tests.ps1` :: `Invoke-FullReleaseGuarded.confirmed run opens a PR.bumps both manifests and opens a PR against main` | release | `tests/scripts/dev-tools/Invoke-FullRelease.Tests.ps1` (release) | `extensions[\\/]drm-copilot` regular expression |
| 2 | Pester | `tests/scripts/dev-tools/Invoke-MarketplacePublish.Tests.ps1` :: `Invoke-MarketplacePublishGuarded.confirmed run opens a PR.bumps only the extension manifest and opens a PR against main` | release | `tests/scripts/dev-tools/Invoke-MarketplacePublish.Tests.ps1` (release) | `extensions[\\/]drm-copilot` regular expression |
| 3 | Pester | `tests/scripts/dev-tools/publish-sideloaded-extension.Tests.ps1` :: `AC05-PUBLISH-WHATIF-NOSEAMS` | extension | `scripts/dev-tools/SideloadedExtensionPublish.psm1` (release) | `drm-copilot-{0}.vsix` |
| 4 | Pester | `tests/scripts/dev-tools/publish-sideloaded-extension.Tests.ps1` :: `AC15-PUBLISH-INHERITED-WHATIF-NOSEAMS` | extension | `scripts/dev-tools/SideloadedExtensionPublish.psm1` (release) | `drm-copilot-{0}.vsix` |
| 5 | jest-extension | `test/extension.push-down-claude-customizations.test.ts` :: `drm-copilot pushDownClaudeCustomizations command › aborts without publishing when the C# variant prompt is cancelled` | push-down | the test file (push-down) | `drmCopilotExtension.` |
| 6 | jest-extension | same file :: `… › aborts without publishing when the memory-mode prompt is cancelled` | push-down | the test file (push-down) | `drmCopilotExtension.` |
| 7 | jest-extension | same file :: `… › aborts without publishing when the pack selection is cancelled` | push-down | the test file (push-down) | `drmCopilotExtension.` |
| 8 | jest-extension | same file :: `… › maps pack and memory selections through to the in-process port` | push-down | the test file (push-down) | `drmCopilotExtension.` |
| 9 | jest-extension | same file :: `… › prompts for the C# variant when C# is selected` | push-down | the test file (push-down) | `drmCopilotExtension.` |
| 10 | jest-extension | same file :: `… › registers the command 'drmCopilotExtension.pushDownClaudeCustomizations' when activate() runs` | push-down | the test file (push-down) | `drmCopilotExtension.` |
| 11 | jest-extension | same file :: `… › skips the C# variant prompt when C# is not selected` | push-down | the test file (push-down) | `drmCopilotExtension.` |
| 12 | jest-extension | `test/repo-automation-command-registration-admin.push-down.test.ts` :: `push-down command additions (issue #1029) › does not call the service when the Copilot pack selection is cancelled` | push-down | the test file (push-down) | `drmCopilotExtension.` |
| 13 | jest-extension | same file :: `… › forwards the Copilot pack selection` | push-down | the test file (push-down) | `drmCopilotExtension.` |
| 14 | jest-extension | same file :: `… › shows the push-down conflict warning for the Claude command beside the exclusion warning` | push-down | the test file (push-down) | `drmCopilotExtension.` |
| 15 | jest-extension | same file :: `… › shows the push-down conflict warning for the Codex command` | push-down | the test file (push-down) | `drmCopilotExtension.` |
| 16 | jest-extension | same file :: `… › shows the push-down conflict warning for the Copilot command` | push-down | the test file (push-down) | `drmCopilotExtension.` |
| 17 | jest-extension | `test/packaging/additive-index-wiring.test.ts` :: `additive index wiring: skills and agent › AC-47: the orchestrate remediation section ends with the additive index pass and keeps items 1 to 7` | extension | `.claude/skills/orchestrate/SKILL.md` (harness) | `mcp__drm-copilot__resolve_additive_index_conflicts` |
| 18 | jest-extension | same file :: `… › AC-48: the parallel per-item section calls the tool before the #643 resolver and keeps the RSC-PARALLEL literals` | extension | `.claude/skills/parallel-orchestrate/SKILL.md` (harness) | `mcp__drm-copilot__resolve_additive_index_conflicts` |
| 19 | jest-extension | same file :: `… › AC-49: the cleanup skill calls the tool after a cherry-pick CONFLICT, scopes the shortcut bullet, and allows the tool` | extension | `.claude/skills/cleanup-merged-worktrees/SKILL.md` (harness) | `mcp__drm-copilot__resolve_additive_index_conflicts` |
| 20 | jest-extension | same file :: `… › AC-50: the parallel-orchestrator agent lists the tool right after validate_orchestration_artifacts` | extension | `.claude/agents/parallel-orchestrator.md` (harness) | `mcp__drm-copilot__resolve_additive_index_conflicts` |
| 21 | jest-extension | `test/lib/validate/semantic-mcp-identity.test.ts` :: `semantic MCP identity › matches shared Python parity fixture for mcp__drm_copilot__resolve_orchestration_topology` | extension | `tests/fixtures/orchestration-handoff/contract/semantic-mcp-alias-cases.json` (harness) | `drm-copilot.` semantic ids |
| 22 | jest-extension | same file :: `… for mcp__drm_copilot__resolve_provider_routing` | extension | same fixture (harness) | `drm-copilot.` semantic ids |
| 23 | jest-extension | same file :: `… for mcp__drm_copilot__transition_prepared_orchestration` | extension | same fixture (harness) | `drm-copilot.` semantic ids |
| 24 | jest-extension | same file :: `… for mcp__drm_copilot__validate_orchestration_artifacts` | extension | same fixture (harness) | `drm-copilot.` semantic ids |
| 25 | jest-extension | same file :: `… for mcp__drm-copilot__resolve_orchestration_topology` | extension | same fixture (harness) | `drm-copilot.` semantic ids |
| 26 | jest-extension | same file :: `… for mcp__drm-copilot__resolve_provider_routing` | extension | same fixture (harness) | `drm-copilot.` semantic ids |
| 27 | jest-extension | same file :: `… for mcp__drm-copilot__transition_prepared_orchestration` | extension | same fixture (harness) | `drm-copilot.` semantic ids |
| 28 | jest-extension | same file :: `… for mcp__drm-copilot__validate_orchestration_artifacts` | extension | same fixture (harness) | `drm-copilot.` semantic ids |
| 29 | jest-extension | `test/lib/validate/orchestration-handoff-authority-service-binding.test.ts` :: `independent binding authority over a mutated envelope › blocks an equal relationship whose observed HEAD differs from the expected source HEAD` | extension | `tests/fixtures/orchestration-handoff/contract/valid-ordinary-claude-to-codex.json` and `valid-parallel-codex-to-claude.json` (residual) | `C:/Users/operator/drm-copilot` |
| 30 | jest-extension | same file :: `independent binding authority over a mutated envelope › blocks when the observed checkout branch contradicts the independent context` | extension | same fixtures (residual) | `C:/Users/operator/drm-copilot` |
| 31 | pytest | `tests/scripts/dev_tools/test_discovery_documentation_contracts.py::test_gateway_operations_and_modes_match_the_service_contract` | extension | `packages/discovery-runtime/src/drm_copilot_discovery/` (python, #1251) | `drm_copilot_discovery` module path |

`…` repeats the describe-block prefix of the row above. Jest file paths are relative to `extensions/drm-harness/`.
