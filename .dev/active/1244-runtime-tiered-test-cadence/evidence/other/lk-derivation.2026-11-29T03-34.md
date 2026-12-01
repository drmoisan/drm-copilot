# LK Derivation Confirmation (P0-T9; #1244 DEC-52)

Timestamp: 2026-11-29T03-34
Command: pwsh (sh launcher under SCRATCH) SCRATCH/issue-1244-p0t9.ps1: imports scripts/dev-tools/ProcessReductionChain.psm1 with -PassThru, builds the -LiveText table from the files of LK-01 to LK-51 (docs/features/templates keys read from .dev/templates, as Resolve-ProcessReductionLivePath does), and calls Get-ProcessReductionMappedSource and Get-ProcessReductionDerivedSource in the module scope for each changed path
EXIT_CODE: 0
Output Summary:
- Every LK-01 to LK-51 row has a recorded result; LK-10 lists both of its paths, and LK-18 and LK-24 expand to the ten variant paths each (five profiles, repository and bundle copy).
- Mismatches against the LK Blocks cells: 0. No restatement decision line is needed; P6-T1 and P6-T3 follow the LK table as written.
- LK-52 and LK-53 are outside the derivation (README index row and created files) and take no block by the LK table.
- Measured on the current tree before any edit (pre-change state).

## Per-Row Results

Format: ID | path | file exists | returned value | expected Blocks cell | result

- LK-01 | .claude/skills/atomic-plan-contract/SKILL.md | exists=True | returned: null (non-derived, source) | expected: non-derived (block per LK Blocks cell) | MATCH
- LK-02 | .agents/skills/atomic-plan-contract/SKILL.md | exists=True | returned: null (non-derived, source) | expected: non-derived (block per LK Blocks cell) | MATCH
- LK-03 | extensions/drm-copilot/resources/claude-customizations/.claude/skills/atomic-plan-contract/SKILL.md | exists=True | returned: .claude/skills/atomic-plan-contract/SKILL.md | expected: derived (no block) | MATCH
- LK-04 | extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/atomic-plan-contract/SKILL.md | exists=True | returned: .agents/skills/atomic-plan-contract/SKILL.md | expected: derived (no block) | MATCH
- LK-05 | scripts/harness-generation/sources/rules/general-code-change.md | exists=True | returned: null (non-derived, source) | expected: non-derived | MATCH
- LK-06 | .claude/rules/general-code-change.md | exists=True | returned: null (non-derived, source) | expected: non-derived | MATCH
- LK-07 | .agents/skills/general-code-change/SKILL.md | exists=True | returned: null (non-derived, source) | expected: non-derived | MATCH
- LK-08 | extensions/drm-copilot/resources/claude-customizations/.claude/rules/general-code-change.md | exists=True | returned: .claude/rules/general-code-change.md | expected: derived (no block) | MATCH
- LK-09 | extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/general-code-change/SKILL.md | exists=True | returned: .agents/skills/general-code-change/SKILL.md | expected: derived (no block) | MATCH
- LK-10 | .github/instructions/general-code-change.instructions.md | exists=True | returned: null | expected: unchanged, none | MATCH
- LK-10 | extensions/drm-copilot/resources/customizations/.github/instructions/general-code-change.instructions.md | exists=True | returned: .github/instructions/general-code-change.instructions.md | expected: unchanged, none | MATCH
- LK-11 | AGENTS.md | exists=True | returned: null (non-derived, source) | expected: non-derived | MATCH
- LK-12 | extensions/drm-copilot/resources/codex-and-agents-customizations/AGENTS.md | exists=True | returned: AGENTS.md | expected: derived (no block) | MATCH
- LK-13 | scripts/harness-generation/sources/agents/atomic-executor.md | exists=True | returned: null (non-derived, source) | expected: non-derived | MATCH
- LK-14 | .claude/agents/atomic-executor.md | exists=True | returned: null (non-derived, source) | expected: non-derived | MATCH
- LK-15 | extensions/drm-copilot/resources/claude-customizations/.claude/agents/atomic-executor.md | exists=True | returned: .claude/agents/atomic-executor.md | expected: derived (no block) | MATCH
- LK-16 | .codex/agents/atomic-executor.toml | exists=True | returned: null (non-derived, source) | expected: non-derived | MATCH
- LK-17 | extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/agents/atomic-executor.toml | exists=True | returned: .codex/agents/atomic-executor.toml | expected: derived (no block) | MATCH
- LK-18 | .codex/agents/atomic-executor-c1.toml, -c2, -c3, -c3-elevated, -c4 and their codex-and-agents-customizations bundle copies (10 paths) | exists=True each | returned: generated (each) | expected: generated (no block) | MATCH (10 of 10)
- LK-19 | scripts/harness-generation/sources/agents/atomic-planner.md | exists=True | returned: null (non-derived, source) | expected: non-derived | MATCH
- LK-20 | .claude/agents/atomic-planner.md | exists=True | returned: null (non-derived, source) | expected: non-derived | MATCH
- LK-21 | extensions/drm-copilot/resources/claude-customizations/.claude/agents/atomic-planner.md | exists=True | returned: .claude/agents/atomic-planner.md | expected: derived (no block) | MATCH
- LK-22 | .codex/agents/atomic-planner.toml | exists=True | returned: null (non-derived, source) | expected: non-derived | MATCH
- LK-23 | extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/agents/atomic-planner.toml | exists=True | returned: .codex/agents/atomic-planner.toml | expected: derived (no block) | MATCH
- LK-24 | .codex/agents/atomic-planner-c1.toml, -c2, -c3, -c3-elevated, -c4 and their codex-and-agents-customizations bundle copies (10 paths) | exists=True each | returned: generated (each) | expected: generated (no block) | MATCH (10 of 10)
- LK-25 | .agents/skills/execution-environment/SKILL.md | exists=True | returned: .claude/skills/execution-environment/SKILL.md | expected: derived (no block) | MATCH
- LK-26 | .claude/skills/execution-environment/SKILL.md | exists=True | returned: null (non-derived, source) | expected: non-derived | MATCH
- LK-27 | extensions/drm-copilot/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md | exists=True | returned: .claude/skills/execution-environment/SKILL.md | expected: derived (no block) | MATCH
- LK-28 | extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md | exists=True | returned: .agents/skills/execution-environment/SKILL.md | expected: derived (no block) | MATCH
- LK-29 | .agents/skills/test-execution-policy/SKILL.md | exists=True | returned: .claude/skills/test-execution-policy/SKILL.md | expected: derived (no block) | MATCH
- LK-30 | .claude/skills/test-execution-policy/SKILL.md | exists=True | returned: null (non-derived, source) | expected: non-derived | MATCH
- LK-31 | extensions/drm-copilot/resources/claude-customizations/.claude/skills/test-execution-policy/SKILL.md | exists=True | returned: .claude/skills/test-execution-policy/SKILL.md | expected: derived (no block) | MATCH
- LK-32 | extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/test-execution-policy/SKILL.md | exists=True | returned: .agents/skills/test-execution-policy/SKILL.md | expected: derived (no block) | MATCH
- LK-33 | .agents/skills/evidence-and-timestamp-conventions/SKILL.md | exists=True | returned: null (non-derived, source) | expected: non-derived | MATCH
- LK-34 | .claude/skills/evidence-and-timestamp-conventions/SKILL.md | exists=True | returned: null (non-derived, source) | expected: non-derived | MATCH
- LK-35 | extensions/drm-copilot/resources/claude-customizations/.claude/skills/evidence-and-timestamp-conventions/SKILL.md | exists=True | returned: .claude/skills/evidence-and-timestamp-conventions/SKILL.md | expected: derived (no block) | MATCH
- LK-36 | extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/evidence-and-timestamp-conventions/SKILL.md | exists=True | returned: .agents/skills/evidence-and-timestamp-conventions/SKILL.md | expected: derived (no block) | MATCH
- LK-37 | .claude/skills/orchestrate/SKILL.md | exists=True | returned: null (non-derived, source) | expected: non-derived | MATCH
- LK-38 | extensions/drm-copilot/resources/claude-customizations/.claude/skills/orchestrate/SKILL.md | exists=True | returned: .claude/skills/orchestrate/SKILL.md | expected: derived (no block) | MATCH
- LK-39 | .claude/skills/feature-review-workflow/SKILL.md | exists=True | returned: null (non-derived, source) | expected: non-derived | MATCH
- LK-40 | .agents/skills/feature-review-workflow/SKILL.md | exists=True | returned: null (non-derived, source) | expected: non-derived | MATCH
- LK-41 | extensions/drm-copilot/resources/claude-customizations/.claude/skills/feature-review-workflow/SKILL.md | exists=True | returned: .claude/skills/feature-review-workflow/SKILL.md | expected: derived (no block) | MATCH
- LK-42 | extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/feature-review-workflow/SKILL.md | exists=True | returned: .agents/skills/feature-review-workflow/SKILL.md | expected: derived (no block) | MATCH
- LK-43 | docs/features/templates/bug/plan.yyyy-MM-ddTHH-mm.md (live text from .dev/templates) | exists=True | returned: null (non-derived, source) | expected: non-derived | MATCH
- LK-44 | docs/features/templates/feature/plan.yyyy-MM-ddTHH-mm.md (live text from .dev/templates) | exists=True | returned: null (non-derived, source) | expected: non-derived | MATCH
- LK-45 | docs/features/templates/refactor/plan.yyyy-MM-ddTHH-mm.md (live text from .dev/templates) | exists=True | returned: null (non-derived, source) | expected: non-derived | MATCH
- LK-46 | extensions/drm-copilot/resources/feature-templates/bug/plan.yyyy-MM-ddTHH-mm.md | exists=True | returned: docs/features/templates/bug/plan.yyyy-MM-ddTHH-mm.md | expected: derived through the LK-43 key | MATCH
- LK-47 | extensions/drm-copilot/resources/feature-templates/feature/plan.yyyy-MM-ddTHH-mm.md | exists=True | returned: docs/features/templates/feature/plan.yyyy-MM-ddTHH-mm.md | expected: derived through the LK-44 key | MATCH
- LK-48 | extensions/drm-copilot/resources/feature-templates/refactor/plan.yyyy-MM-ddTHH-mm.md | exists=True | returned: docs/features/templates/refactor/plan.yyyy-MM-ddTHH-mm.md | expected: derived through the LK-45 key | MATCH
- LK-49 | .github/workflows/_quality-checks.yml | exists=True | returned: null (non-derived, source) | expected: non-derived | MATCH
- LK-50 | extensions/drm-copilot/resources/claude-customizations/pack-manifests/core.json | exists=True | returned: null (non-derived, source) | expected: non-derived | MATCH
- LK-51 | extensions/drm-copilot/resources/codex-and-agents-customizations/pack-manifests/core.json | exists=True | returned: null (non-derived, source) | expected: non-derived | MATCH

MISMATCH_COUNT=0
