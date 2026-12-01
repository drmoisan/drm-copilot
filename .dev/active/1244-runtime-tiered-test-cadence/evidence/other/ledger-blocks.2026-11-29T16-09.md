# Ledger Blocks of Entries 0016 and 0017 (P6-T1)

Timestamp: 2026-11-29T16-09
Command: sh SCRATCH/issue-1244-p6t1-lk.sh (LK re-confirmation through Get-ProcessReductionDerivedSource on the current tree); sh SCRATCH/issue-1244-p6t1-blocks.sh (block derivation from the merge-base diff, member by member, with disjointness check); sh SCRATCH/issue-1244-p6t1-compose.sh (entry composition); sh SCRATCH/issue-1244-p6t1-ledger.sh (launcher pester -TestPath over the five ledger tests)
EXIT_CODE: 0
Output Summary:
- LK re-confirmation (step 1): every LK-01 to LK-51 row returns the result the LK table states; MISMATCH_COUNT=0, so no #1244 spec decision line is needed and every block set follows the LK Blocks cells.
- Entry 0016: 25 keys, 37 blocks; before-generation blocks first, then after-generation blocks, each class in LK order; every count equals its LK Blocks cell.
- Entry 0017: 41 non-derived keys, 88 blocks; `.agents/skills/execution-environment/SKILL.md` is derived and takes none. The digest block of `tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py` has a `Prior` equal to the `Current` fence of entry 0015 for that region.
- Disjointness on the four shared keys: 0 overlapping windows, 0 blocks holding a line the other entry adds, 0 blocks holding a line of the two #1247-rewritten brief bullets.
- Ledger tests: launcher exit 0; ProcessReductionChain.Ledger.Tests.ps1 5/5, ProcessReductionChain.Tests.ps1 56/56, ProcessReductionLedger.Tests.ps1 69/69, ProcessReductionLedger.Index.Tests.ps1 15/15, ProcessReductionLedger.Replay.Tests.ps1 4/4 (PRC-LEDGER-CHAIN-HOLDS, PRC-LEDGER-END-STATE-RECORDED, PRC-LEDGER-SUBCHAIN-HOLDS, PRC-LEDGER-NO-EXCEPTIONS, PRL-REAL-LEDGER-AGREES pass).

## Method

Each key's hunks come from the zero-context diff of the merge base of `origin/main` and `HEAD` against the tree. On the four shared keys each hunk is assigned to #1246 (text naming `#1246`, `enforce-epic-merge-gate-direct`, or `OrchestratorStateFastMode`), #1247 (the rewritten `- Jobs in` and `- Docs-only behavior` bullets), or #1244 (every other hunk; the `- Jobs in` hunk is split into the #1247 rewrite and the #1244 `python-coverage` insertion). Entry 0017 blocks are cut from the live text; entry 0016 blocks from the live text with the #1246 hunks removed, which is the chain state after 0017 is reverted. Context lines are original merge-base lines only, are never shared by two windows of one key, and are extended until each `Current` occurs once.

## LK Rows (0016)

Format: ID | key | derivation result | blocks

- LK-01 | .claude/skills/atomic-plan-contract/SKILL.md | non-derived | 3
- LK-02 | .agents/skills/atomic-plan-contract/SKILL.md | non-derived | 3
- LK-03, LK-04 | atomic-plan-contract bundle copies | derived | 0
- LK-05 | scripts/harness-generation/sources/rules/general-code-change.md | non-derived | 1
- LK-06 | .claude/rules/general-code-change.md | non-derived | 1
- LK-07 | .agents/skills/general-code-change/SKILL.md | non-derived | 1
- LK-08, LK-09 | general-code-change bundle copies | derived | 0
- LK-10 | Copilot instruction and bundle copy | unchanged | 0
- LK-11 | AGENTS.md | non-derived | 1
- LK-12 | AGENTS.md bundle copy | derived | 0
- LK-13 | scripts/harness-generation/sources/agents/atomic-executor.md | non-derived | 1
- LK-14 | .claude/agents/atomic-executor.md | non-derived | 1
- LK-15 | bundle copy | derived | 0
- LK-16 | .codex/agents/atomic-executor.toml | non-derived | 1
- LK-17 | bundle copy | derived | 0
- LK-18 | ten executor variants | generated | 0
- LK-19 | scripts/harness-generation/sources/agents/atomic-planner.md | non-derived | 4 (each ending at the next harness-section marker)
- LK-20 | .claude/agents/atomic-planner.md | non-derived | 2
- LK-21 | bundle copy | derived | 0
- LK-22 | .codex/agents/atomic-planner.toml | non-derived | 2
- LK-23 | bundle copy | derived | 0
- LK-24 | ten planner variants | generated | 0
- LK-25 | .agents/skills/execution-environment/SKILL.md | derived (maps to LK-26) | 0
- LK-26 | .claude/skills/execution-environment/SKILL.md | non-derived | 3
- LK-27, LK-28 | brief bundle copies | derived | 0
- LK-29 | .agents/skills/test-execution-policy/SKILL.md | derived (maps to LK-30) | 0
- LK-30 | .claude/skills/test-execution-policy/SKILL.md | non-derived | 1
- LK-31, LK-32 | bundle copies | derived | 0
- LK-33 | .agents/skills/evidence-and-timestamp-conventions/SKILL.md | non-derived | 1
- LK-34 | .claude/skills/evidence-and-timestamp-conventions/SKILL.md | non-derived | 1
- LK-35, LK-36 | bundle copies | derived | 0
- LK-37 | .claude/skills/orchestrate/SKILL.md | non-derived | 2
- LK-38 | bundle copy | derived | 0
- LK-39 | .claude/skills/feature-review-workflow/SKILL.md | non-derived | 1
- LK-40 | .agents/skills/feature-review-workflow/SKILL.md | non-derived | 1
- LK-41, LK-42 | bundle copies | derived | 0
- LK-43 | docs/features/templates/bug/plan.yyyy-MM-ddTHH-mm.md | non-derived | 1
- LK-44 | docs/features/templates/feature/plan.yyyy-MM-ddTHH-mm.md | non-derived | 1
- LK-45 | docs/features/templates/refactor/plan.yyyy-MM-ddTHH-mm.md | non-derived | 1
- LK-46 to LK-48 | feature-templates copies | derived | 0
- LK-49 | .github/workflows/_quality-checks.yml | non-derived | 1
- LK-50 | claude-customizations pack-manifests/core.json | non-derived | 1
- LK-51 | codex-and-agents-customizations pack-manifests/core.json | non-derived | 1
- LK-52 | README.md | none (index row) | 0
- LK-53 | created files | none | 0

## Keys (0017)

Format: key | blocks

- .claude/skills/orchestrate/SKILL.md | 2
- .agents/skills/orchestrate/SKILL.md | 2
- .claude/skills/epic-orchestrate/SKILL.md | 5
- .agents/skills/epic-orchestrate/SKILL.md | 4
- .claude/skills/epic-run/SKILL.md | 2
- .agents/skills/epic-run/SKILL.md | 1
- .agents/skills/epic-plan/SKILL.md | 1
- .claude/skills/epic-plan/SKILL.md | 2
- scripts/harness-generation/sources/skills/epic-plan.substitutions.json | 1
- scripts/harness-generation/sources/rules/orchestrator-state.md | 2
- scripts/harness-generation/sources/rules/orchestrator-state.json | 1
- .claude/rules/orchestrator-state.md | 2
- .claude/skills/execution-environment/SKILL.md | 4
- .dev/templates/epic/epic.md | 1
- .claude/hooks/enforce-epic-merge-gate.ps1 | 3
- .codex/hooks/enforce-epic-merge-gate.ps1 | 4
- .claude/hooks/enforce-completion-helpers.ps1 | 1
- .codex/hooks/enforce-completion-helpers.ps1 | 1
- .claude/hooks/enforce-completion-consistency.ps1 | 1
- .codex/hooks/enforce-completion-consistency.ps1 | 1
- .claude/hooks/hook-epic-fan-in.ps1 | 2
- .codex/hooks/hook-epic-fan-in.ps1 | 2
- .claude/lib/orchestrator-state/OrchestratorStateCompletion.psm1 | 3
- .claude/lib/orchestrator-state/OrchestratorStateCompletionChecks.psm1 | 2
- .claude/lib/orchestrator-state/OrchestratorStateRoutingContract.psm1 | 3
- extensions/drm-copilot/resources/claude-customizations/pack-manifests/core.json | 2
- extensions/drm-copilot/resources/codex-and-agents-customizations/pack-manifests/core.json | 1
- scripts/dev_tools/_orchestrator_state_route_gates.py | 4
- scripts/dev_tools/_orchestrator_state_routing.py | 8
- scripts/dev_tools/validate_orchestrator_state.py | 2
- extensions/drm-copilot/src/lib/validate/orchestrator-state-completion.ts | 2
- extensions/drm-copilot/src/lib/validate/orchestrator-state-routing.ts | 3
- extensions/drm-copilot/src/lib/validate/orchestrator-state-core.ts | 3
- extensions/drm-copilot/jest.config.cjs | 1
- tests/scripts/dev_tools/test_validate_orchestrator_state_completion.py | 3
- tests/scripts/claude-hooks/enforce-completion-consistency.Tests.ps1 | 1
- tests/scripts/codex-hooks/codex-completion-consistency-hook.Tests.ps1 | 1
- tests/scripts/codex-hooks/enforce-completion-helpers.Tests.ps1 | 1
- tests/scripts/claude-hooks/hook-epic-fan-in.Tests.ps1 | 1
- tests/scripts/claude-lib/orchestrator-state/OrchestratorState.Manifest.Tests.ps1 | 1
- tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py | 1 (digest block)

## Disjointness

- .claude/skills/orchestrate/SKILL.md | 0016 blocks=2 | 0017 blocks=2 | overlaps=0 | cross-member lines=0 | #1247 lines=0
- .claude/skills/execution-environment/SKILL.md | 0016 blocks=3 | 0017 blocks=4 | overlaps=0 | cross-member lines=0 | #1247 lines=0
- extensions/drm-copilot/resources/claude-customizations/pack-manifests/core.json | 0016 blocks=1 | 0017 blocks=2 | overlaps=0 | cross-member lines=0 | #1247 lines=0
- extensions/drm-copilot/resources/codex-and-agents-customizations/pack-manifests/core.json | 0016 blocks=1 | 0017 blocks=1 | overlaps=0 | cross-member lines=0 | #1247 lines=0

Result: no overlap.
