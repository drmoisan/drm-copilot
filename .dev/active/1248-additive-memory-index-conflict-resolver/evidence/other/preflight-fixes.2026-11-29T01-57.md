# Preflight Fixes

Timestamp: 2026-11-29T01-57
Plan: .dev/active/1248-additive-memory-index-conflict-resolver/plan.2026-11-28T19-59.md
Pre-edit snapshot: SCRATCH/issue-1248-plan-snapshot-preflight1.md

## Fixes

1. Preamble, `Requirements` region | AC traceability (mapping only) | Added an `Other spec checkboxes` line that maps the spec's `## Seeded Test Conditions` and `## Definition of Done` checkboxes to tasks and names the CI line of `## Definition of Done` as CI-dependent (checked off by the orchestrator at S9). No task or assertion changed.
2. [P1-T5] | Stale symbol | `isDir` is not a member of `FileSystem` (`extensions/drm-copilot/src/lib/file-system.ts`); replaced with `fileSystem.isDirectory(workspaceRoot)`.
3. [P2-T2] | Changed-behavior test dispositions | Added the existing tests that read `REPO_AUTOMATION_TOOLS` or the definition surfaces and were not named: `test/mcp-docs-tool-definitions.test.ts`, `test/mcp-development-docs-tool-definitions.test.ts`, `test/mcp-server.push-down-integration-tools.test.ts`, `test/mcp-discovery-authorization-gate.test.ts`, each unchanged with its reason.
4. [P2-T3] | Changed-behavior test dispositions | Added `test/extension.test.ts`, `test/extension.discovery-commands.test.ts`, and `tests/scripts/dev_tools/test_discovery_documentation_contracts.py` (it reads `contributes.commands`), each unchanged with its reason.
5. [P2-T6] | Phase-gate union | "the six unchanged dependents" replaced with every unchanged dependent named in P2-T2 and P2-T3, so the union follows the added dispositions.
6. [P3-T4] | Mirror parity, generator output | `Get-HarnessSkillMirrorFileMap` (`scripts/harness-generation/HarnessSkillMirror.psm1`) writes `.claude/skills/<name>/` and its `claude-customizations` bundle copy only, so the task text claiming that the generator regenerates "the three other brief copies" was incorrect. Added a step that hand-copies `.agents/skills/execution-environment/SKILL.md` to its `codex-and-agents-customizations` bundle path and corrected the list of regenerated files. AC-52 (four byte-identical copies) is unchanged.
7. Pre-Mortem, `Mirror parity` | Mirror parity | States the hand copy of the `.agents` brief to its `codex-and-agents-customizations` bundle copy in P3-T4.
8. [P3-T6] | Phase-gate union | The enumerated pytest and Pester lists omitted tests that read the P3-changed files (for example `test_parallel_orchestrator_permission_contracts.py` reads the `parallel-orchestrator` `tools:` list, `test_execution_environment_brief_contracts.py` reads the brief, and `tests/scripts/harness-generation/HarnessMcpConfig.Tests.ps1` reads `mcp-servers.json` rendering). The union is now stated by the task-selection rule (every test file that names a P3-changed path) with the found files listed as a minimum.
