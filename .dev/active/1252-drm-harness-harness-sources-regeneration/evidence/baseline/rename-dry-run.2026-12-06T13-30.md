# Rename Dry Run and Premise Check (surface harness, Phase 0)

Timestamp: 2026-12-06T13-24
Command: pwsh -NoProfile -File scripts/product-rename/Invoke-ProductRename.ps1 -Surface harness -DryRun (run through sh SCRATCH/issue-1252-rename.sh); premise checks through sh SCRATCH/issue-1252-premise.sh (imports scripts/product-rename/ProductRename.Mapping.psm1, ProductRename.Surface.psm1, ProductRename.Report.psm1; applies Get-ProductRenameSurfaceMap, Get-ProductRenameExclusionRule, and an in-memory Invoke-ProductRenameRewrite)
EXIT_CODE: 0
Head: f1fd45a0877b48b035f22f6ef6063551f65e08d6
Output Summary: tool exit 0; dry run reports 473 files changed, 2327 occurrences, 0 path renames, 1 skipped file (BINARY icon.png), 0 cross-surface references. Premise checks (a) PASS, (b) PASS, (c) PASS (13 AD3/AD3a items owned by harness; 7 ci-workflows files owned by push-down), (d) PASS (each AD1/AD2 token has the same matching-line count before and after the in-memory rewrite over 3320 harness-owned files). PREMISE_FAILURES=0.

## Premise Checks

| Check | Observation | Result |
| --- | --- | --- |
| (a) tool and guard entry points | Tool: `scripts/product-rename/Invoke-ProductRename.ps1` (modules `ProductRename.Mapping.psm1`, `ProductRename.Surface.psm1`, `ProductRename.Report.psm1`; data `rename-mapping.json`, `rename-surfaces.json`). Guard: `scripts/product-rename/Invoke-ProductRenameGuard.ps1`. Marker path for surface harness: `scripts/product-rename/enforced/harness.json` (stem equals surface name, per `Test-ProductRenameMarker`). | PASS |
| (b) upstream extension move | `extensions/drm-harness/resources/` exists; `BUNDLE_ROOT` in `scripts/dev_tools/generate_codex_agent_variants.py` joins `"extensions" / "drm-harness" / "resources"`. | PASS |
| (c) AD3 and AD3a ownership | See table below; every item is owned by `harness`, and `extensions/*/resources/ci-workflows/**` is owned by `push-down`. | PASS |
| (d) AD1/AD2 tokens untouched | See table below; the delivered `protected_spans` of `rename-mapping.json` mask every token, so no rewrite changes a matching line. | PASS |

Surface id for this child in the delivered `rename-surfaces.json`: `harness` (owner_child `drm-harness-harness-sources-regeneration`, invocable, no directory renames, no reference follow-through).

## Phase 0 Token Counts and Ownership (for P1-T4 comparison)

The "Matching lines now" column is the Phase 0 matching-line count of each (d) token over the harness-surface paths.


| Check (c) item | Tracked paths | Owner(s) | Result |
| --- | --- | --- | --- |
| `scripts/harness/**` | 4 | harness | PASS |
| `tests/scripts/harness/**` | 6 | harness | PASS |
| `tests/scripts/copilot-hooks/**` | 6 | harness | PASS |
| `config/harness-parity-matrix.schema.json` | 1 | harness | PASS |
| `config/orchestration-handoff-registry.json` | 1 | harness | PASS |
| `config/orchestration-handoff.schema.json` | 1 | harness | PASS |
| `scripts/dev_tools/orchestration_handoff_contract_support.py` | 1 | harness | PASS |
| `.dev/engineering/claude-code-architecture.md` | 1 | harness | PASS |
| `tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py` | 1 | harness | PASS |
| `tests/fixtures/discovery_host/sentinel-consumption.json` | 1 | harness | PASS |
| `tests/fixtures/codex-hooks/invalid-operation-orchestration-handoff-registry.json` | 1 | harness | PASS |
| `tests/fixtures/codex-hooks/invalid-alias-orchestration-handoff-registry.json` | 1 | harness | PASS |
| `tests/fixtures/orchestration-handoff/contract/semantic-mcp-alias-cases.json` | 1 | harness | PASS |
| `extensions/*/resources/ci-workflows/**` | 7 | push-down | PASS |

Harness-owned non-excluded tracked files scanned: 3320

| Check (d) token | Matching lines now | Matching lines after in-memory rewrite | Result |
| --- | --- | --- | --- |
| `urn:drm-copilot:` | 338 | 338 | PASS |
| `drm-copilot.dev/schemas/` | 11 | 11 | PASS |
| `drm-copilot/test-execution` | 18 | 18 | PASS |
| `'drm-copilot', 'test-execution'` | 4 | 4 | PASS |
| `AuthorityRootSegments` | 6 | 6 | PASS |
| `'drm-copilot', 'discovery'` | 6 | 6 | PASS |
| `drmoisan/drm-copilot` | 55 | 55 | PASS |

PREMISE_FAILURES=0

## Full Tool Report

# Product Rename Report

- Mode: dry-run
- Surface: harness
- Scope: full-mapping
- Mapping version: 1

## Summary

| Metric | Value |
| --- | --- |
| Files changed | 473 |
| Occurrences | 2327 |
| Path renames | 0 |
| .dev/active folders included | 3 |
| .dev/active folders excluded | 122 |
| Skipped files | 1 |

## Files

| Path | Surface | Occurrences | Detail |
| --- | --- | --- | --- |
| .agents/README.md | harness | 2 | `drmCopilotExtension` x1; `drm-copilot` x1 |
| .agents/skills/atomic-plan-contract/SKILL.md | harness | 2 | `mcp__drm-copilot__` x2 |
| .agents/skills/commit-message/SKILL.md | harness | 1 | `drm-copilot` x1 |
| .agents/skills/csharp-change-budget-router/SKILL.md | harness | 1 | `drm-copilot` x1 |
| .agents/skills/epic-orchestrate/SKILL.md | harness | 1 | `mcp__drm-copilot__` x1 |
| .agents/skills/epic-plan/SKILL.md | harness | 2 | `mcp__drm-copilot__` x2 |
| .agents/skills/execute-hard-lock/SKILL.md | harness | 6 | `mcp__drm-copilot__` x3; `drm-copilot` x3 |
| .agents/skills/execution-environment/SKILL.md | harness | 15 | `mcp__drm-copilot__` x7; `drm-copilot` x8 |
| .agents/skills/feature-promotion-lifecycle/SKILL.md | harness | 10 | `mcp__drm-copilot__` x8; `drm-copilot` x2 |
| .agents/skills/orchestrate/SKILL.md | harness | 2 | `drm-copilot` x2 |
| .agents/skills/orchestrator-workflow/SKILL.md | harness | 1 | `drmCopilotExtension` x1 |
| .agents/skills/policy-audit-template-usage/SKILL.md | harness | 3 | `mcp__drm-copilot__` x3 |
| .agents/skills/powershell-change-budget-router/SKILL.md | harness | 1 | `drm-copilot` x1 |
| .agents/skills/powershell-qa-gate/SKILL.md | harness | 2 | `mcp__drm-copilot__` x2 |
| .agents/skills/powershell/SKILL.md | harness | 4 | `mcp__drm-copilot__` x4 |
| .agents/skills/pr-base-branch-merge-base/SKILL.md | harness | 3 | `mcp__drm-copilot__` x3 |
| .agents/skills/python-change-budget-router/SKILL.md | harness | 1 | `drm-copilot` x1 |
| .agents/skills/remediation-handoff-atomic-planner/SKILL.md | harness | 1 | `mcp__drm-copilot__` x1 |
| .agents/skills/repo-automation-adapter/SKILL.md | harness | 18 | `drmCopilotExtension` x10; `drm-copilot` x8 |
| .agents/skills/repo-automation-adapter/agents/openai.yaml | harness | 2 | `drm-copilot` x2 |
| .agents/skills/test-execution-policy/SKILL.md | harness | 2 | `mcp__drm-copilot__` x2 |
| .claude/agents/atomic-executor.md | harness | 10 | `mcp__drm-copilot__` x10 |
| .claude/agents/atomic-planner.md | harness | 2 | `mcp__drm-copilot__` x2 |
| .claude/agents/discovery-capability-sentinel.md | harness | 2 | `mcp__drm-copilot__` x1; `drm-copilot` x1 |
| .claude/agents/docs-architect.md | harness | 3 | `mcp__drm-copilot__` x3 |
| .claude/agents/docs-author.md | harness | 2 | `mcp__drm-copilot__` x2 |
| .claude/agents/docs-coverage-reviewer.md | harness | 3 | `mcp__drm-copilot__` x3 |
| .claude/agents/docs-reconciler.md | harness | 3 | `mcp__drm-copilot__` x3 |
| .claude/agents/epic-orchestrator.md | harness | 3 | `mcp__drm-copilot__` x3 |
| .claude/agents/epic-planner.md | harness | 3 | `mcp__drm-copilot__` x3 |
| .claude/agents/feature-review.md | harness | 2 | `mcp__drm-copilot__` x2 |
| .claude/agents/legacy-parity-analyst.md | harness | 6 | `mcp__drm-copilot__` x6 |
| .claude/agents/migration-coverage-reviewer.md | harness | 4 | `mcp__drm-copilot__` x4 |
| .claude/agents/orchestrator.md | harness | 14 | `mcp__drm-copilot__` x14 |
| .claude/agents/parallel-orchestrator.md | harness | 5 | `mcp__drm-copilot__` x5 |
| .claude/agents/parallel-planner.md | harness | 3 | `mcp__drm-copilot__` x3 |
| .claude/agents/powershell-typed-engineer.md | harness | 1 | `mcp__drm-copilot__` x1 |
| .claude/agents/requirements-reconciler.md | harness | 5 | `mcp__drm-copilot__` x5 |
| .claude/agents/runtime-characterization-analyst.md | harness | 5 | `mcp__drm-copilot__` x5 |
| .claude/hooks/enforce-pr-author-skill-helpers.ps1 | harness | 3 | `mcp__drm-copilot__` x3 |
| .claude/hooks/enforce-pr-author-skill.ps1 | harness | 1 | `mcp__drm-copilot__` x1 |
| .claude/hooks/enforce-promotion-mcp-only.ps1 | harness | 5 | `mcp__drm-copilot__` x3; `drm-copilot` x2 |
| .claude/hooks/enforce-test-execution-policy.ps1 | harness | 4 | `mcp__drm-copilot__` x4 |
| .claude/hooks/pretooluse-dispatch.json | harness | 2 | `mcp__drm-copilot__` x2 |
| .claude/hooks/validate-executor-output.ps1 | harness | 1 | `mcp__drm-copilot__` x1 |
| .claude/lib/discovery-validation/DiscoveryAuthority.psd1 | harness | 3 | `drm-copilot` x3 |
| .claude/lib/discovery-validation/DiscoveryCapability.psm1 | harness | 2 | `mcp__drm-copilot__` x1; `drm-copilot` x1 |
| .claude/lib/discovery-validation/DiscoveryObservation.psm1 | harness | 1 | `drm-copilot` x1 |
| .claude/lib/discovery-validation/DiscoveryToolRouting.psm1 | harness | 3 | `drmCopilotExtension` x1; `drm-copilot` x1; `drm_copilot` x1 |
| .claude/lib/docs/DocsReceipt.psm1 | harness | 1 | `drm-copilot` x1 |
| .claude/lib/docs/schemas/v1/docs-validation-receipt.schema.json | harness | 1 | `drm-copilot` x1 |
| .claude/lib/orchestrator-state/OrchestratorState.psm1 | harness | 1 | `drm-copilot` x1 |
| .claude/lib/orchestrator-state/OrchestratorStateRoutingMatrix.psm1 | harness | 1 | `drm-copilot` x1 |
| .claude/rules/parallel-orchestration.md | harness | 1 | `mcp__drm-copilot__` x1 |
| .claude/rules/powershell.md | harness | 4 | `mcp__drm-copilot__` x4 |
| .claude/settings.json | harness | 13 | `mcp__drm-copilot__` x13 |
| .claude/settings.local.json | harness | 1 | `drm-copilot` x1 |
| .claude/skills/atomic-plan-contract/SKILL.md | harness | 2 | `mcp__drm-copilot__` x2 |
| .claude/skills/cleanup-merged-worktrees/SKILL.md | harness | 12 | `mcp__drm-copilot__` x8; `drm-copilot` x4 |
| .claude/skills/epic-orchestrate/SKILL.md | harness | 4 | `mcp__drm-copilot__` x4 |
| .claude/skills/epic-plan/SKILL.md | harness | 3 | `mcp__drm-copilot__` x3 |
| .claude/skills/execute-hard-lock/SKILL.md | harness | 7 | `drmCopilotExtension` x1; `mcp__drm-copilot__` x3; `drm-copilot` x3 |
| .claude/skills/execution-environment/SKILL.md | harness | 15 | `mcp__drm-copilot__` x7; `drm-copilot` x8 |
| .claude/skills/feature-promotion-lifecycle/SKILL.md | harness | 8 | `mcp__drm-copilot__` x6; `drm-copilot` x2 |
| .claude/skills/orchestrate/SKILL.md | harness | 4 | `mcp__drm-copilot__` x4 |
| .claude/skills/parallel-orchestrate/SKILL.md | harness | 3 | `mcp__drm-copilot__` x3 |
| .claude/skills/parallel-plan/SKILL.md | harness | 3 | `mcp__drm-copilot__` x3 |
| .claude/skills/policy-audit-template-usage/SKILL.md | harness | 3 | `mcp__drm-copilot__` x3 |
| .claude/skills/powershell-qa-gate/SKILL.md | harness | 2 | `mcp__drm-copilot__` x2 |
| .claude/skills/pr-base-branch-merge-base/SKILL.md | harness | 3 | `mcp__drm-copilot__` x3 |
| .claude/skills/remediation-handoff-atomic-planner/SKILL.md | harness | 1 | `mcp__drm-copilot__` x1 |
| .claude/skills/show-my-agent-tree/SKILL.md | harness | 2 | `mcp__drm-copilot__` x2 |
| .claude/skills/test-execution-policy/SKILL.md | harness | 2 | `mcp__drm-copilot__` x2 |
| .codex/agents/atomic-executor-c1.toml | harness | 8 | `mcp__drm-copilot__` x8 |
| .codex/agents/atomic-executor-c2.toml | harness | 8 | `mcp__drm-copilot__` x8 |
| .codex/agents/atomic-executor-c3-elevated.toml | harness | 8 | `mcp__drm-copilot__` x8 |
| .codex/agents/atomic-executor-c3.toml | harness | 8 | `mcp__drm-copilot__` x8 |
| .codex/agents/atomic-executor-c4.toml | harness | 8 | `mcp__drm-copilot__` x8 |
| .codex/agents/atomic-executor.toml | harness | 8 | `mcp__drm-copilot__` x8 |
| .codex/agents/atomic-planner-c1.toml | harness | 1 | `mcp__drm-copilot__` x1 |
| .codex/agents/atomic-planner-c2.toml | harness | 1 | `mcp__drm-copilot__` x1 |
| .codex/agents/atomic-planner-c3-elevated.toml | harness | 1 | `mcp__drm-copilot__` x1 |
| .codex/agents/atomic-planner-c3.toml | harness | 1 | `mcp__drm-copilot__` x1 |
| .codex/agents/atomic-planner-c4.toml | harness | 1 | `mcp__drm-copilot__` x1 |
| .codex/agents/atomic-planner.toml | harness | 1 | `mcp__drm-copilot__` x1 |
| .codex/agents/discovery-capability-sentinel.toml | harness | 2 | `mcp__drm-copilot__` x1; `drm-copilot` x1 |
| .codex/agents/docs-architect.toml | harness | 4 | `mcp__drm-copilot__` x4 |
| .codex/agents/docs-author.toml | harness | 3 | `mcp__drm-copilot__` x3 |
| .codex/agents/docs-coverage-reviewer.toml | harness | 4 | `mcp__drm-copilot__` x4 |
| .codex/agents/docs-reconciler.toml | harness | 4 | `mcp__drm-copilot__` x4 |
| .codex/agents/legacy-parity-analyst-c1.toml | harness | 6 | `mcp__drm-copilot__` x6 |
| .codex/agents/legacy-parity-analyst-c2.toml | harness | 6 | `mcp__drm-copilot__` x6 |
| .codex/agents/legacy-parity-analyst-c3-elevated.toml | harness | 6 | `mcp__drm-copilot__` x6 |
| .codex/agents/legacy-parity-analyst-c3.toml | harness | 6 | `mcp__drm-copilot__` x6 |
| .codex/agents/legacy-parity-analyst-c4.toml | harness | 6 | `mcp__drm-copilot__` x6 |
| .codex/agents/legacy-parity-analyst.toml | harness | 6 | `mcp__drm-copilot__` x6 |
| .codex/agents/migration-coverage-reviewer-c1.toml | harness | 4 | `mcp__drm-copilot__` x4 |
| .codex/agents/migration-coverage-reviewer-c2.toml | harness | 4 | `mcp__drm-copilot__` x4 |
| .codex/agents/migration-coverage-reviewer-c3-elevated.toml | harness | 4 | `mcp__drm-copilot__` x4 |
| .codex/agents/migration-coverage-reviewer-c3.toml | harness | 4 | `mcp__drm-copilot__` x4 |
| .codex/agents/migration-coverage-reviewer-c4.toml | harness | 4 | `mcp__drm-copilot__` x4 |
| .codex/agents/migration-coverage-reviewer.toml | harness | 4 | `mcp__drm-copilot__` x4 |
| .codex/agents/orchestrator-c1.toml | harness | 2 | `drmCopilotExtension` x1; `drm-copilot` x1 |
| .codex/agents/orchestrator-c2.toml | harness | 2 | `drmCopilotExtension` x1; `drm-copilot` x1 |
| .codex/agents/orchestrator-c3-elevated.toml | harness | 2 | `drmCopilotExtension` x1; `drm-copilot` x1 |
| .codex/agents/orchestrator-c3.toml | harness | 2 | `drmCopilotExtension` x1; `drm-copilot` x1 |
| .codex/agents/orchestrator-c4.toml | harness | 2 | `drmCopilotExtension` x1; `drm-copilot` x1 |
| .codex/agents/orchestrator.toml | harness | 2 | `drmCopilotExtension` x1; `drm-copilot` x1 |
| .codex/agents/powershell-atomic-executor.toml | harness | 3 | `mcp__drm-copilot__` x3 |
| .codex/agents/powershell-typed-engineer-c1.toml | harness | 1 | `mcp__drm-copilot__` x1 |
| .codex/agents/powershell-typed-engineer-c2.toml | harness | 1 | `mcp__drm-copilot__` x1 |
| .codex/agents/powershell-typed-engineer-c3-elevated.toml | harness | 1 | `mcp__drm-copilot__` x1 |
| .codex/agents/powershell-typed-engineer-c3.toml | harness | 1 | `mcp__drm-copilot__` x1 |
| .codex/agents/powershell-typed-engineer-c4.toml | harness | 1 | `mcp__drm-copilot__` x1 |
| .codex/agents/powershell-typed-engineer.toml | harness | 1 | `mcp__drm-copilot__` x1 |
| .codex/agents/requirements-reconciler-c1.toml | harness | 5 | `mcp__drm-copilot__` x5 |
| .codex/agents/requirements-reconciler-c2.toml | harness | 5 | `mcp__drm-copilot__` x5 |
| .codex/agents/requirements-reconciler-c3-elevated.toml | harness | 5 | `mcp__drm-copilot__` x5 |
| .codex/agents/requirements-reconciler-c3.toml | harness | 5 | `mcp__drm-copilot__` x5 |
| .codex/agents/requirements-reconciler-c4.toml | harness | 5 | `mcp__drm-copilot__` x5 |
| .codex/agents/requirements-reconciler.toml | harness | 5 | `mcp__drm-copilot__` x5 |
| .codex/agents/runtime-characterization-analyst-c1.toml | harness | 5 | `mcp__drm-copilot__` x5 |
| .codex/agents/runtime-characterization-analyst-c2.toml | harness | 5 | `mcp__drm-copilot__` x5 |
| .codex/agents/runtime-characterization-analyst-c3-elevated.toml | harness | 5 | `mcp__drm-copilot__` x5 |
| .codex/agents/runtime-characterization-analyst-c3.toml | harness | 5 | `mcp__drm-copilot__` x5 |
| .codex/agents/runtime-characterization-analyst-c4.toml | harness | 5 | `mcp__drm-copilot__` x5 |
| .codex/agents/runtime-characterization-analyst.toml | harness | 5 | `mcp__drm-copilot__` x5 |
| .codex/config.toml | harness | 18 | `@danmoisan/drm-copilot-mcp` x1; `drm-copilot` x17 |
| .codex/hooks/enforce-epic-child-worktree-binding.ps1 | harness | 4 | `mcp__drm-copilot__` x1; `drm-copilot` x3 |
| .codex/hooks/enforce-epic-planning-only.ps1 | harness | 13 | `mcp__drm-copilot__` x6; `drm-copilot` x6; `drm_copilot` x1 |
| .codex/hooks/enforce-epic-wave-barrier.ps1 | harness | 2 | `mcp__drm-copilot__` x2 |
| .codex/hooks/enforce-promotion-mcp-only.ps1 | harness | 5 | `mcp__drm-copilot__` x3; `drm-copilot` x2 |
| .codex/hooks/enforce-test-execution-policy.ps1 | harness | 4 | `mcp__drm-copilot__` x4 |
| .codex/hooks/pretooluse-dispatch.json | harness | 2 | `mcp__drm-copilot__` x2 |
| .dev/engineering/claude-code-architecture.md | harness | 4 | `mcp__drm-copilot__` x4 |
| .github/agents/Powershell DI Unit Test Engineer.agent.md | harness | 2 | `drmcopilotextension` x1; `mcp__drm-copilot__` x1 |
| .github/agents/atomic_executor.agent.md | harness | 2 | `mcp__drm-copilot__` x2 |
| .github/agents/atomic_planning.agent.md | harness | 13 | `drmcopilotextension` x2; `mcp__drm-copilot__` x10; `mcp_drmcopilotext_` x1 |
| .github/agents/commentary-remediation.agent.md | harness | 1 | `drmcopilotextension` x1 |
| .github/agents/csharp-atomic-executor.agent.md | harness | 1 | `drmcopilotextension` x1 |
| .github/agents/csharp-atomic-planning.agent.md | harness | 1 | `drmcopilotextension` x1 |
| .github/agents/csharp-orchestrator.agent.md | harness | 1 | `drmcopilotextension` x1 |
| .github/agents/csharp-typed-engineer.agent.md | harness | 1 | `drmcopilotextension` x1 |
| .github/agents/discovery-capability-sentinel.agent.md | harness | 2 | `drmcopilotextension` x1; `drm-copilot` x1 |
| .github/agents/docs-architect.agent.md | harness | 3 | `drmcopilotextension` x3 |
| .github/agents/docs-author.agent.md | harness | 2 | `drmcopilotextension` x2 |
| .github/agents/docs-coverage-reviewer.agent.md | harness | 3 | `drmcopilotextension` x3 |
| .github/agents/docs-reconciler.agent.md | harness | 3 | `drmcopilotextension` x3 |
| .github/agents/epic-review.agent.md | harness | 1 | `drmcopilotextension` x1 |
| .github/agents/expert-nextjs-developer.agent.md | harness | 1 | `drmcopilotextension` x1 |
| .github/agents/expert-react-frontend-engineer.agent.md | harness | 1 | `drmcopilotextension` x1 |
| .github/agents/feature-review.agent.md | harness | 2 | `drmcopilotextension` x1; `drm-copilot` x1 |
| .github/agents/gpt-5-beast-mode.agent.md | harness | 1 | `drmcopilotextension` x1 |
| .github/agents/hlbpa.agent.md | harness | 1 | `drmcopilotextension` x1 |
| .github/agents/legacy-parity-analyst.agent.md | harness | 6 | `drmcopilotextension` x6 |
| .github/agents/mentor.agent.md | harness | 1 | `drmcopilotextension` x1 |
| .github/agents/migration-coverage-reviewer.agent.md | harness | 4 | `drmcopilotextension` x4 |
| .github/agents/orchestrator.agent.md | harness | 1 | `drmcopilotextension` x1 |
| .github/agents/powershell-atomic-executor.agent.md | harness | 8 | `drmcopilotextension` x1; `mcp__drm-copilot__` x7 |
| .github/agents/powershell-atomic-planning.agent.md | harness | 12 | `drmcopilotextension` x1; `mcp__drm-copilot__` x10; `mcp_drmcopilotext_` x1 |
| .github/agents/powershell-orchestrator.agent.md | harness | 1 | `drmcopilotextension` x1 |
| .github/agents/powershell-typed-engineer.agent.md | harness | 3 | `drmcopilotextension` x1; `mcp__drm-copilot__` x2 |
| .github/agents/prd-feature.agent.md | harness | 1 | `drmcopilotextension` x1 |
| .github/agents/prd.agent.md | harness | 1 | `drmcopilotextension` x1 |
| .github/agents/pytest-unit-test-coding.agent.md | harness | 1 | `drmcopilotextension` x1 |
| .github/agents/python-atomic-executor.agent.md | harness | 1 | `drmcopilotextension` x1 |
| .github/agents/python-atomic-planning.agent.md | harness | 1 | `drmcopilotextension` x1 |
| .github/agents/python-execution-only-typed.agent.md | harness | 1 | `drmcopilotextension` x1 |
| .github/agents/python-orchestrator.agent.md | harness | 1 | `drmcopilotextension` x1 |
| .github/agents/python-typed-engineer.agent.md | harness | 1 | `drmcopilotextension` x1 |
| .github/agents/requirements-reconciler.agent.md | harness | 5 | `drmcopilotextension` x5 |
| .github/agents/runtime-characterization-analyst.agent.md | harness | 5 | `drmcopilotextension` x5 |
| .github/agents/staged-review.agent.md | harness | 2 | `drmcopilotextension` x1; `drm-copilot` x1 |
| .github/agents/status_updater.agent.md | harness | 1 | `drmcopilotextension` x1 |
| .github/agents/task-researcher.agent.md | harness | 1 | `drmcopilotextension` x1 |
| .github/agents/tdd-green.agent.md | harness | 1 | `drmcopilotextension` x1 |
| .github/agents/tdd-red.agent.md | harness | 1 | `drmcopilotextension` x1 |
| .github/agents/tdd-refactor.agent.md | harness | 1 | `drmcopilotextension` x1 |
| .github/agents/typescript-engineer.agent.md | harness | 1 | `drmcopilotextension` x1 |
| .github/agents/voidbeast-gpt41enhanced.agent.md | harness | 1 | `drmcopilotextension` x1 |
| .github/codex/codex-web-maintenance.sh | harness | 2 | `drm-copilot` x2 |
| .github/codex/codex-web-setup.sh | harness | 2 | `drm-copilot` x2 |
| .github/instructions/powershell-code-change.instructions.md | harness | 10 | `mcp__drm-copilot__` x8; `mcp_drmcopilotext_` x2 |
| .github/instructions/powershell-unit-test.instructions.md | harness | 2 | `mcp_drmcopilotext_` x2 |
| .mcp.json | harness | 2 | `@danmoisan/drm-copilot-mcp` x1; `drm-copilot` x1 |
| config/harness-parity-matrix.json | harness | 16 | `mcp__drm-copilot__` x8; `drm-copilot` x8 |
| config/orchestration-handoff-registry.json | harness | 12 | `mcp__drm-copilot__` x4; `drm-copilot` x4; `drm_copilot` x4 |
| extensions/drm-harness/resources/claude-customizations/.claude/agents/atomic-executor.md | harness | 10 | `mcp__drm-copilot__` x10 |
| extensions/drm-harness/resources/claude-customizations/.claude/agents/atomic-planner.md | harness | 2 | `mcp__drm-copilot__` x2 |
| extensions/drm-harness/resources/claude-customizations/.claude/agents/discovery-capability-sentinel.md | harness | 2 | `mcp__drm-copilot__` x1; `drm-copilot` x1 |
| extensions/drm-harness/resources/claude-customizations/.claude/agents/docs-architect.md | harness | 3 | `mcp__drm-copilot__` x3 |
| extensions/drm-harness/resources/claude-customizations/.claude/agents/docs-author.md | harness | 2 | `mcp__drm-copilot__` x2 |
| extensions/drm-harness/resources/claude-customizations/.claude/agents/docs-coverage-reviewer.md | harness | 3 | `mcp__drm-copilot__` x3 |
| extensions/drm-harness/resources/claude-customizations/.claude/agents/docs-reconciler.md | harness | 3 | `mcp__drm-copilot__` x3 |
| extensions/drm-harness/resources/claude-customizations/.claude/agents/epic-orchestrator.md | harness | 3 | `mcp__drm-copilot__` x3 |
| extensions/drm-harness/resources/claude-customizations/.claude/agents/epic-planner.md | harness | 3 | `mcp__drm-copilot__` x3 |
| extensions/drm-harness/resources/claude-customizations/.claude/agents/feature-review.md | harness | 2 | `mcp__drm-copilot__` x2 |
| extensions/drm-harness/resources/claude-customizations/.claude/agents/legacy-parity-analyst.md | harness | 6 | `mcp__drm-copilot__` x6 |
| extensions/drm-harness/resources/claude-customizations/.claude/agents/migration-coverage-reviewer.md | harness | 4 | `mcp__drm-copilot__` x4 |
| extensions/drm-harness/resources/claude-customizations/.claude/agents/orchestrator.md | harness | 14 | `mcp__drm-copilot__` x14 |
| extensions/drm-harness/resources/claude-customizations/.claude/agents/parallel-orchestrator.md | harness | 5 | `mcp__drm-copilot__` x5 |
| extensions/drm-harness/resources/claude-customizations/.claude/agents/parallel-planner.md | harness | 3 | `mcp__drm-copilot__` x3 |
| extensions/drm-harness/resources/claude-customizations/.claude/agents/powershell-typed-engineer.md | harness | 1 | `mcp__drm-copilot__` x1 |
| extensions/drm-harness/resources/claude-customizations/.claude/agents/requirements-reconciler.md | harness | 5 | `mcp__drm-copilot__` x5 |
| extensions/drm-harness/resources/claude-customizations/.claude/agents/runtime-characterization-analyst.md | harness | 5 | `mcp__drm-copilot__` x5 |
| extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-pr-author-skill-helpers.ps1 | harness | 3 | `mcp__drm-copilot__` x3 |
| extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-pr-author-skill.ps1 | harness | 1 | `mcp__drm-copilot__` x1 |
| extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-promotion-mcp-only.ps1 | harness | 5 | `mcp__drm-copilot__` x3; `drm-copilot` x2 |
| extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-test-execution-policy.ps1 | harness | 4 | `mcp__drm-copilot__` x4 |
| extensions/drm-harness/resources/claude-customizations/.claude/hooks/pretooluse-dispatch.json | harness | 2 | `mcp__drm-copilot__` x2 |
| extensions/drm-harness/resources/claude-customizations/.claude/hooks/validate-executor-output.ps1 | harness | 1 | `mcp__drm-copilot__` x1 |
| extensions/drm-harness/resources/claude-customizations/.claude/lib/discovery-validation/DiscoveryAuthority.psd1 | harness | 3 | `drm-copilot` x3 |
| extensions/drm-harness/resources/claude-customizations/.claude/lib/discovery-validation/DiscoveryCapability.psm1 | harness | 2 | `mcp__drm-copilot__` x1; `drm-copilot` x1 |
| extensions/drm-harness/resources/claude-customizations/.claude/lib/discovery-validation/DiscoveryObservation.psm1 | harness | 1 | `drm-copilot` x1 |
| extensions/drm-harness/resources/claude-customizations/.claude/lib/discovery-validation/DiscoveryToolRouting.psm1 | harness | 3 | `drmCopilotExtension` x1; `drm-copilot` x1; `drm_copilot` x1 |
| extensions/drm-harness/resources/claude-customizations/.claude/lib/docs/DocsReceipt.psm1 | harness | 1 | `drm-copilot` x1 |
| extensions/drm-harness/resources/claude-customizations/.claude/lib/docs/schemas/v1/docs-validation-receipt.schema.json | harness | 1 | `drm-copilot` x1 |
| extensions/drm-harness/resources/claude-customizations/.claude/lib/orchestrator-state/OrchestratorState.psm1 | harness | 1 | `drm-copilot` x1 |
| extensions/drm-harness/resources/claude-customizations/.claude/lib/orchestrator-state/OrchestratorStateRoutingMatrix.psm1 | harness | 1 | `drm-copilot` x1 |
| extensions/drm-harness/resources/claude-customizations/.claude/rules/parallel-orchestration.md | harness | 1 | `mcp__drm-copilot__` x1 |
| extensions/drm-harness/resources/claude-customizations/.claude/rules/powershell.md | harness | 4 | `mcp__drm-copilot__` x4 |
| extensions/drm-harness/resources/claude-customizations/.claude/settings.json | harness | 13 | `mcp__drm-copilot__` x13 |
| extensions/drm-harness/resources/claude-customizations/.claude/skills/atomic-plan-contract/SKILL.md | harness | 2 | `mcp__drm-copilot__` x2 |
| extensions/drm-harness/resources/claude-customizations/.claude/skills/cleanup-merged-worktrees/SKILL.md | harness | 12 | `mcp__drm-copilot__` x8; `drm-copilot` x4 |
| extensions/drm-harness/resources/claude-customizations/.claude/skills/epic-orchestrate/SKILL.md | harness | 4 | `mcp__drm-copilot__` x4 |
| extensions/drm-harness/resources/claude-customizations/.claude/skills/epic-plan/SKILL.md | harness | 3 | `mcp__drm-copilot__` x3 |
| extensions/drm-harness/resources/claude-customizations/.claude/skills/execute-hard-lock/SKILL.md | harness | 7 | `drmCopilotExtension` x1; `mcp__drm-copilot__` x3; `drm-copilot` x3 |
| extensions/drm-harness/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md | harness | 15 | `mcp__drm-copilot__` x7; `drm-copilot` x8 |
| extensions/drm-harness/resources/claude-customizations/.claude/skills/feature-promotion-lifecycle/SKILL.md | harness | 8 | `mcp__drm-copilot__` x6; `drm-copilot` x2 |
| extensions/drm-harness/resources/claude-customizations/.claude/skills/orchestrate/SKILL.md | harness | 4 | `mcp__drm-copilot__` x4 |
| extensions/drm-harness/resources/claude-customizations/.claude/skills/parallel-orchestrate/SKILL.md | harness | 3 | `mcp__drm-copilot__` x3 |
| extensions/drm-harness/resources/claude-customizations/.claude/skills/parallel-plan/SKILL.md | harness | 3 | `mcp__drm-copilot__` x3 |
| extensions/drm-harness/resources/claude-customizations/.claude/skills/policy-audit-template-usage/SKILL.md | harness | 3 | `mcp__drm-copilot__` x3 |
| extensions/drm-harness/resources/claude-customizations/.claude/skills/powershell-qa-gate/SKILL.md | harness | 2 | `mcp__drm-copilot__` x2 |
| extensions/drm-harness/resources/claude-customizations/.claude/skills/pr-base-branch-merge-base/SKILL.md | harness | 3 | `mcp__drm-copilot__` x3 |
| extensions/drm-harness/resources/claude-customizations/.claude/skills/remediation-handoff-atomic-planner/SKILL.md | harness | 1 | `mcp__drm-copilot__` x1 |
| extensions/drm-harness/resources/claude-customizations/.claude/skills/show-my-agent-tree/SKILL.md | harness | 2 | `mcp__drm-copilot__` x2 |
| extensions/drm-harness/resources/claude-customizations/.claude/skills/test-execution-policy/SKILL.md | harness | 2 | `mcp__drm-copilot__` x2 |
| extensions/drm-harness/resources/claude-dir-customizations/.mcp.json | harness | 2 | `@danmoisan/drm-copilot-mcp` x1; `drm-copilot` x1 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.agents/README.md | harness | 2 | `drmCopilotExtension` x1; `drm-copilot` x1 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/atomic-plan-contract/SKILL.md | harness | 2 | `mcp__drm-copilot__` x2 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/commit-message/SKILL.md | harness | 1 | `drm-copilot` x1 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/csharp-change-budget-router/SKILL.md | harness | 1 | `drm-copilot` x1 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/epic-orchestrate/SKILL.md | harness | 1 | `mcp__drm-copilot__` x1 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/epic-plan/SKILL.md | harness | 2 | `mcp__drm-copilot__` x2 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/execute-hard-lock/SKILL.md | harness | 6 | `mcp__drm-copilot__` x3; `drm-copilot` x3 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md | harness | 15 | `mcp__drm-copilot__` x7; `drm-copilot` x8 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/feature-promotion-lifecycle/SKILL.md | harness | 10 | `mcp__drm-copilot__` x8; `drm-copilot` x2 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/orchestrate/SKILL.md | harness | 2 | `drm-copilot` x2 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/orchestrator-workflow/SKILL.md | harness | 1 | `drmCopilotExtension` x1 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/policy-audit-template-usage/SKILL.md | harness | 3 | `mcp__drm-copilot__` x3 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/powershell-change-budget-router/SKILL.md | harness | 1 | `drm-copilot` x1 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/powershell-qa-gate/SKILL.md | harness | 2 | `mcp__drm-copilot__` x2 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/powershell/SKILL.md | harness | 4 | `mcp__drm-copilot__` x4 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/pr-base-branch-merge-base/SKILL.md | harness | 3 | `mcp__drm-copilot__` x3 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/python-change-budget-router/SKILL.md | harness | 1 | `drm-copilot` x1 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/remediation-handoff-atomic-planner/SKILL.md | harness | 1 | `mcp__drm-copilot__` x1 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/repo-automation-adapter/SKILL.md | harness | 18 | `drmCopilotExtension` x10; `drm-copilot` x8 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/repo-automation-adapter/agents/openai.yaml | harness | 2 | `drm-copilot` x2 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/test-execution-policy/SKILL.md | harness | 2 | `mcp__drm-copilot__` x2 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c1.toml | harness | 8 | `mcp__drm-copilot__` x8 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c2.toml | harness | 8 | `mcp__drm-copilot__` x8 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c3-elevated.toml | harness | 8 | `mcp__drm-copilot__` x8 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c3.toml | harness | 8 | `mcp__drm-copilot__` x8 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/atomic-executor-c4.toml | harness | 8 | `mcp__drm-copilot__` x8 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/atomic-executor.toml | harness | 8 | `mcp__drm-copilot__` x8 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/atomic-planner-c1.toml | harness | 1 | `mcp__drm-copilot__` x1 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/atomic-planner-c2.toml | harness | 1 | `mcp__drm-copilot__` x1 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/atomic-planner-c3-elevated.toml | harness | 1 | `mcp__drm-copilot__` x1 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/atomic-planner-c3.toml | harness | 1 | `mcp__drm-copilot__` x1 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/atomic-planner-c4.toml | harness | 1 | `mcp__drm-copilot__` x1 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/atomic-planner.toml | harness | 1 | `mcp__drm-copilot__` x1 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/discovery-capability-sentinel.toml | harness | 2 | `mcp__drm-copilot__` x1; `drm-copilot` x1 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/docs-architect.toml | harness | 4 | `mcp__drm-copilot__` x4 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/docs-author.toml | harness | 3 | `mcp__drm-copilot__` x3 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/docs-coverage-reviewer.toml | harness | 4 | `mcp__drm-copilot__` x4 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/docs-reconciler.toml | harness | 4 | `mcp__drm-copilot__` x4 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/legacy-parity-analyst-c1.toml | harness | 6 | `mcp__drm-copilot__` x6 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/legacy-parity-analyst-c2.toml | harness | 6 | `mcp__drm-copilot__` x6 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/legacy-parity-analyst-c3-elevated.toml | harness | 6 | `mcp__drm-copilot__` x6 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/legacy-parity-analyst-c3.toml | harness | 6 | `mcp__drm-copilot__` x6 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/legacy-parity-analyst-c4.toml | harness | 6 | `mcp__drm-copilot__` x6 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/legacy-parity-analyst.toml | harness | 6 | `mcp__drm-copilot__` x6 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/migration-coverage-reviewer-c1.toml | harness | 4 | `mcp__drm-copilot__` x4 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/migration-coverage-reviewer-c2.toml | harness | 4 | `mcp__drm-copilot__` x4 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/migration-coverage-reviewer-c3-elevated.toml | harness | 4 | `mcp__drm-copilot__` x4 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/migration-coverage-reviewer-c3.toml | harness | 4 | `mcp__drm-copilot__` x4 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/migration-coverage-reviewer-c4.toml | harness | 4 | `mcp__drm-copilot__` x4 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/migration-coverage-reviewer.toml | harness | 4 | `mcp__drm-copilot__` x4 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/orchestrator-c1.toml | harness | 2 | `drmCopilotExtension` x1; `drm-copilot` x1 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/orchestrator-c2.toml | harness | 2 | `drmCopilotExtension` x1; `drm-copilot` x1 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/orchestrator-c3-elevated.toml | harness | 2 | `drmCopilotExtension` x1; `drm-copilot` x1 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/orchestrator-c3.toml | harness | 2 | `drmCopilotExtension` x1; `drm-copilot` x1 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/orchestrator-c4.toml | harness | 2 | `drmCopilotExtension` x1; `drm-copilot` x1 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/orchestrator.toml | harness | 2 | `drmCopilotExtension` x1; `drm-copilot` x1 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/powershell-atomic-executor.toml | harness | 3 | `mcp__drm-copilot__` x3 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/powershell-typed-engineer-c1.toml | harness | 1 | `mcp__drm-copilot__` x1 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/powershell-typed-engineer-c2.toml | harness | 1 | `mcp__drm-copilot__` x1 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/powershell-typed-engineer-c3-elevated.toml | harness | 1 | `mcp__drm-copilot__` x1 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/powershell-typed-engineer-c3.toml | harness | 1 | `mcp__drm-copilot__` x1 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/powershell-typed-engineer-c4.toml | harness | 1 | `mcp__drm-copilot__` x1 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/powershell-typed-engineer.toml | harness | 1 | `mcp__drm-copilot__` x1 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/requirements-reconciler-c1.toml | harness | 5 | `mcp__drm-copilot__` x5 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/requirements-reconciler-c2.toml | harness | 5 | `mcp__drm-copilot__` x5 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/requirements-reconciler-c3-elevated.toml | harness | 5 | `mcp__drm-copilot__` x5 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/requirements-reconciler-c3.toml | harness | 5 | `mcp__drm-copilot__` x5 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/requirements-reconciler-c4.toml | harness | 5 | `mcp__drm-copilot__` x5 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/requirements-reconciler.toml | harness | 5 | `mcp__drm-copilot__` x5 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/runtime-characterization-analyst-c1.toml | harness | 5 | `mcp__drm-copilot__` x5 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/runtime-characterization-analyst-c2.toml | harness | 5 | `mcp__drm-copilot__` x5 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/runtime-characterization-analyst-c3-elevated.toml | harness | 5 | `mcp__drm-copilot__` x5 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/runtime-characterization-analyst-c3.toml | harness | 5 | `mcp__drm-copilot__` x5 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/runtime-characterization-analyst-c4.toml | harness | 5 | `mcp__drm-copilot__` x5 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents/runtime-characterization-analyst.toml | harness | 5 | `mcp__drm-copilot__` x5 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/config.toml | harness | 18 | `@danmoisan/drm-copilot-mcp` x1; `drm-copilot` x17 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-epic-child-worktree-binding.ps1 | harness | 4 | `mcp__drm-copilot__` x1; `drm-copilot` x3 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-epic-planning-only.ps1 | harness | 13 | `mcp__drm-copilot__` x6; `drm-copilot` x6; `drm_copilot` x1 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-epic-wave-barrier.ps1 | harness | 2 | `mcp__drm-copilot__` x2 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-promotion-mcp-only.ps1 | harness | 5 | `mcp__drm-copilot__` x3; `drm-copilot` x2 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-test-execution-policy.ps1 | harness | 4 | `mcp__drm-copilot__` x4 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/pretooluse-dispatch.json | harness | 2 | `mcp__drm-copilot__` x2 |
| extensions/drm-harness/resources/config/orchestration-handoff-registry.json | harness | 12 | `mcp__drm-copilot__` x4; `drm-copilot` x4; `drm_copilot` x4 |
| extensions/drm-harness/resources/customizations/.github/agents/Powershell DI Unit Test Engineer.agent.md | harness | 2 | `drmcopilotextension` x1; `mcp__drm-copilot__` x1 |
| extensions/drm-harness/resources/customizations/.github/agents/atomic_executor.agent.md | harness | 2 | `mcp__drm-copilot__` x2 |
| extensions/drm-harness/resources/customizations/.github/agents/atomic_planning.agent.md | harness | 13 | `drmcopilotextension` x2; `mcp__drm-copilot__` x10; `mcp_drmcopilotext_` x1 |
| extensions/drm-harness/resources/customizations/.github/agents/commentary-remediation.agent.md | harness | 1 | `drmcopilotextension` x1 |
| extensions/drm-harness/resources/customizations/.github/agents/csharp-atomic-executor.agent.md | harness | 1 | `drmcopilotextension` x1 |
| extensions/drm-harness/resources/customizations/.github/agents/csharp-atomic-planning.agent.md | harness | 1 | `drmcopilotextension` x1 |
| extensions/drm-harness/resources/customizations/.github/agents/csharp-orchestrator.agent.md | harness | 1 | `drmcopilotextension` x1 |
| extensions/drm-harness/resources/customizations/.github/agents/csharp-typed-engineer.agent.md | harness | 1 | `drmcopilotextension` x1 |
| extensions/drm-harness/resources/customizations/.github/agents/discovery-capability-sentinel.agent.md | harness | 2 | `drmcopilotextension` x1; `drm-copilot` x1 |
| extensions/drm-harness/resources/customizations/.github/agents/docs-architect.agent.md | harness | 3 | `drmcopilotextension` x3 |
| extensions/drm-harness/resources/customizations/.github/agents/docs-author.agent.md | harness | 2 | `drmcopilotextension` x2 |
| extensions/drm-harness/resources/customizations/.github/agents/docs-coverage-reviewer.agent.md | harness | 3 | `drmcopilotextension` x3 |
| extensions/drm-harness/resources/customizations/.github/agents/docs-reconciler.agent.md | harness | 3 | `drmcopilotextension` x3 |
| extensions/drm-harness/resources/customizations/.github/agents/epic-review.agent.md | harness | 1 | `drmcopilotextension` x1 |
| extensions/drm-harness/resources/customizations/.github/agents/expert-nextjs-developer.agent.md | harness | 1 | `drmcopilotextension` x1 |
| extensions/drm-harness/resources/customizations/.github/agents/expert-react-frontend-engineer.agent.md | harness | 1 | `drmcopilotextension` x1 |
| extensions/drm-harness/resources/customizations/.github/agents/feature-review.agent.md | harness | 2 | `drmcopilotextension` x1; `drm-copilot` x1 |
| extensions/drm-harness/resources/customizations/.github/agents/gpt-5-beast-mode.agent.md | harness | 1 | `drmcopilotextension` x1 |
| extensions/drm-harness/resources/customizations/.github/agents/hlbpa.agent.md | harness | 1 | `drmcopilotextension` x1 |
| extensions/drm-harness/resources/customizations/.github/agents/legacy-parity-analyst.agent.md | harness | 6 | `drmcopilotextension` x6 |
| extensions/drm-harness/resources/customizations/.github/agents/mentor.agent.md | harness | 1 | `drmcopilotextension` x1 |
| extensions/drm-harness/resources/customizations/.github/agents/migration-coverage-reviewer.agent.md | harness | 4 | `drmcopilotextension` x4 |
| extensions/drm-harness/resources/customizations/.github/agents/orchestrator.agent.md | harness | 1 | `drmcopilotextension` x1 |
| extensions/drm-harness/resources/customizations/.github/agents/powershell-atomic-executor.agent.md | harness | 8 | `drmcopilotextension` x1; `mcp__drm-copilot__` x7 |
| extensions/drm-harness/resources/customizations/.github/agents/powershell-atomic-planning.agent.md | harness | 12 | `drmcopilotextension` x1; `mcp__drm-copilot__` x10; `mcp_drmcopilotext_` x1 |
| extensions/drm-harness/resources/customizations/.github/agents/powershell-orchestrator.agent.md | harness | 1 | `drmcopilotextension` x1 |
| extensions/drm-harness/resources/customizations/.github/agents/powershell-typed-engineer.agent.md | harness | 3 | `drmcopilotextension` x1; `mcp__drm-copilot__` x2 |
| extensions/drm-harness/resources/customizations/.github/agents/prd-feature.agent.md | harness | 1 | `drmcopilotextension` x1 |
| extensions/drm-harness/resources/customizations/.github/agents/prd.agent.md | harness | 1 | `drmcopilotextension` x1 |
| extensions/drm-harness/resources/customizations/.github/agents/pytest-unit-test-coding.agent.md | harness | 1 | `drmcopilotextension` x1 |
| extensions/drm-harness/resources/customizations/.github/agents/python-atomic-executor.agent.md | harness | 1 | `drmcopilotextension` x1 |
| extensions/drm-harness/resources/customizations/.github/agents/python-atomic-planning.agent.md | harness | 1 | `drmcopilotextension` x1 |
| extensions/drm-harness/resources/customizations/.github/agents/python-execution-only-typed.agent.md | harness | 1 | `drmcopilotextension` x1 |
| extensions/drm-harness/resources/customizations/.github/agents/python-orchestrator.agent.md | harness | 1 | `drmcopilotextension` x1 |
| extensions/drm-harness/resources/customizations/.github/agents/python-typed-engineer.agent.md | harness | 1 | `drmcopilotextension` x1 |
| extensions/drm-harness/resources/customizations/.github/agents/requirements-reconciler.agent.md | harness | 5 | `drmcopilotextension` x5 |
| extensions/drm-harness/resources/customizations/.github/agents/runtime-characterization-analyst.agent.md | harness | 5 | `drmcopilotextension` x5 |
| extensions/drm-harness/resources/customizations/.github/agents/staged-review.agent.md | harness | 2 | `drmcopilotextension` x1; `drm-copilot` x1 |
| extensions/drm-harness/resources/customizations/.github/agents/status_updater.agent.md | harness | 1 | `drmcopilotextension` x1 |
| extensions/drm-harness/resources/customizations/.github/agents/task-researcher.agent.md | harness | 1 | `drmcopilotextension` x1 |
| extensions/drm-harness/resources/customizations/.github/agents/tdd-green.agent.md | harness | 1 | `drmcopilotextension` x1 |
| extensions/drm-harness/resources/customizations/.github/agents/tdd-red.agent.md | harness | 1 | `drmcopilotextension` x1 |
| extensions/drm-harness/resources/customizations/.github/agents/tdd-refactor.agent.md | harness | 1 | `drmcopilotextension` x1 |
| extensions/drm-harness/resources/customizations/.github/agents/typescript-engineer.agent.md | harness | 1 | `drmcopilotextension` x1 |
| extensions/drm-harness/resources/customizations/.github/agents/voidbeast-gpt41enhanced.agent.md | harness | 1 | `drmcopilotextension` x1 |
| extensions/drm-harness/resources/customizations/.github/instructions/powershell-code-change.instructions.md | harness | 10 | `mcp__drm-copilot__` x8; `mcp_drmcopilotext_` x2 |
| extensions/drm-harness/resources/customizations/.github/instructions/powershell-unit-test.instructions.md | harness | 2 | `mcp_drmcopilotext_` x2 |
| extensions/drm-harness/resources/lib/discovery-validation/DiscoveryAuthority.psd1 | harness | 3 | `drm-copilot` x3 |
| extensions/drm-harness/resources/lib/discovery-validation/DiscoveryCapability.psm1 | harness | 2 | `mcp__drm-copilot__` x1; `drm-copilot` x1 |
| extensions/drm-harness/resources/lib/discovery-validation/DiscoveryObservation.psm1 | harness | 1 | `drm-copilot` x1 |
| extensions/drm-harness/resources/lib/discovery-validation/DiscoveryToolRouting.psm1 | harness | 3 | `drmCopilotExtension` x1; `drm-copilot` x1; `drm_copilot` x1 |
| scripts/dev_tools/orchestration_handoff_contract_support.py | harness | 4 | `drm-copilot` x3; `drm_copilot` x1 |
| scripts/harness-generation/sources/agents/atomic-executor.json | harness | 6 | `mcp__drm-copilot__` x6 |
| scripts/harness-generation/sources/agents/atomic-executor.md | harness | 9 | `mcp__drm-copilot__` x9 |
| scripts/harness-generation/sources/agents/atomic-planner.json | harness | 1 | `mcp__drm-copilot__` x1 |
| scripts/harness-generation/sources/agents/atomic-planner.md | harness | 2 | `mcp__drm-copilot__` x2 |
| scripts/harness-generation/sources/agents/discovery-capability-sentinel.json | harness | 1 | `mcp__drm-copilot__` x1 |
| scripts/harness-generation/sources/agents/discovery-capability-sentinel.md | harness | 2 | `mcp__drm-copilot__` x1; `drm-copilot` x1 |
| scripts/harness-generation/sources/agents/docs-architect.json | harness | 3 | `mcp__drm-copilot__` x3 |
| scripts/harness-generation/sources/agents/docs-architect.md | harness | 4 | `mcp__drm-copilot__` x4 |
| scripts/harness-generation/sources/agents/docs-author.json | harness | 2 | `mcp__drm-copilot__` x2 |
| scripts/harness-generation/sources/agents/docs-author.md | harness | 3 | `mcp__drm-copilot__` x3 |
| scripts/harness-generation/sources/agents/docs-coverage-reviewer.json | harness | 3 | `mcp__drm-copilot__` x3 |
| scripts/harness-generation/sources/agents/docs-coverage-reviewer.md | harness | 4 | `mcp__drm-copilot__` x4 |
| scripts/harness-generation/sources/agents/docs-reconciler.json | harness | 3 | `mcp__drm-copilot__` x3 |
| scripts/harness-generation/sources/agents/docs-reconciler.md | harness | 4 | `mcp__drm-copilot__` x4 |
| scripts/harness-generation/sources/agents/epic-orchestrator.json | harness | 2 | `mcp__drm-copilot__` x2 |
| scripts/harness-generation/sources/agents/epic-orchestrator.md | harness | 1 | `mcp__drm-copilot__` x1 |
| scripts/harness-generation/sources/agents/epic-planner.json | harness | 2 | `mcp__drm-copilot__` x2 |
| scripts/harness-generation/sources/agents/epic-planner.md | harness | 1 | `mcp__drm-copilot__` x1 |
| scripts/harness-generation/sources/agents/feature-review.json | harness | 1 | `mcp__drm-copilot__` x1 |
| scripts/harness-generation/sources/agents/feature-review.md | harness | 1 | `mcp__drm-copilot__` x1 |
| scripts/harness-generation/sources/agents/legacy-parity-analyst.json | harness | 6 | `mcp__drm-copilot__` x6 |
| scripts/harness-generation/sources/agents/legacy-parity-analyst.md | harness | 6 | `mcp__drm-copilot__` x6 |
| scripts/harness-generation/sources/agents/migration-coverage-reviewer.json | harness | 4 | `mcp__drm-copilot__` x4 |
| scripts/harness-generation/sources/agents/migration-coverage-reviewer.md | harness | 4 | `mcp__drm-copilot__` x4 |
| scripts/harness-generation/sources/agents/orchestrator.json | harness | 13 | `mcp__drm-copilot__` x13 |
| scripts/harness-generation/sources/agents/orchestrator.md | harness | 3 | `drmCopilotExtension` x1; `mcp__drm-copilot__` x1; `drm-copilot` x1 |
| scripts/harness-generation/sources/agents/powershell-typed-engineer.json | harness | 1 | `mcp__drm-copilot__` x1 |
| scripts/harness-generation/sources/agents/powershell-typed-engineer.md | harness | 1 | `mcp__drm-copilot__` x1 |
| scripts/harness-generation/sources/agents/requirements-reconciler.json | harness | 5 | `mcp__drm-copilot__` x5 |
| scripts/harness-generation/sources/agents/requirements-reconciler.md | harness | 5 | `mcp__drm-copilot__` x5 |
| scripts/harness-generation/sources/agents/runtime-characterization-analyst.json | harness | 5 | `mcp__drm-copilot__` x5 |
| scripts/harness-generation/sources/agents/runtime-characterization-analyst.md | harness | 5 | `mcp__drm-copilot__` x5 |
| scripts/harness-generation/sources/mcp-servers.json | harness | 2 | `@danmoisan/drm-copilot-mcp` x1; `drm-copilot` x1 |
| scripts/harness-generation/sources/rules/parallel-orchestration.md | harness | 1 | `mcp__drm-copilot__` x1 |
| scripts/harness-generation/sources/rules/powershell.md | harness | 16 | `mcp__drm-copilot__` x12; `mcp_drmcopilotext_` x4 |
| scripts/harness-generation/sources/skills/commit-message.substitutions.json | harness | 1 | `drm-copilot` x1 |
| scripts/harness-generation/sources/skills/csharp-change-budget-router.substitutions.json | harness | 1 | `drm-copilot` x1 |
| scripts/harness-generation/sources/skills/epic-plan.substitutions.json | harness | 3 | `mcp__drm-copilot__` x3 |
| scripts/harness-generation/sources/skills/execute-hard-lock.substitutions.json | harness | 5 | `drmCopilotExtension` x1; `mcp__drm-copilot__` x2; `drm-copilot` x2 |
| scripts/harness-generation/sources/skills/feature-promotion-lifecycle.substitutions.json | harness | 6 | `mcp__drm-copilot__` x6 |
| scripts/harness-generation/sources/skills/powershell-change-budget-router.substitutions.json | harness | 1 | `drm-copilot` x1 |
| scripts/harness-generation/sources/skills/python-change-budget-router.substitutions.json | harness | 1 | `drm-copilot` x1 |
| tests/fixtures/codex-hooks/invalid-alias-orchestration-handoff-registry.json | harness | 1 | `drm-copilot` x1 |
| tests/fixtures/codex-hooks/invalid-operation-orchestration-handoff-registry.json | harness | 2 | `mcp__drm-copilot__` x1; `drm-copilot` x1 |
| tests/fixtures/discovery_host/sentinel-consumption.json | harness | 3 | `mcp__drm-copilot__` x2; `drm-copilot` x1 |
| tests/fixtures/orchestration-handoff/contract/semantic-mcp-alias-cases.json | harness | 19 | `mcp__drm-copilot__` x6; `drm-copilot` x9; `drm_copilot` x4 |
| tests/scripts/claude-hooks/PreToolUseDispatch.ParityCorpus.Claude.ps1 | harness | 2 | `mcp__drm-copilot__` x2 |
| tests/scripts/claude-hooks/PreToolUseDispatch.ParityCorpus.Codex.ps1 | harness | 2 | `mcp__drm-copilot__` x2 |
| tests/scripts/claude-hooks/cleanup-merged-worktrees.SkillText.Tests.ps1 | harness | 1 | `mcp__drm-copilot__` x1 |
| tests/scripts/claude-hooks/enforce-discovery-artifact-gate.Tests.ps1 | harness | 12 | `mcp__drm-copilot__` x12 |
| tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.ManifestBranch.Tests.ps1 | harness | 1 | `drm-copilot` x1 |
| tests/scripts/claude-hooks/enforce-owner-directive-pass-down.Tests.ps1 | harness | 1 | `mcp__drm-copilot__` x1 |
| tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate.Tests.ps1 | harness | 1 | `drm-copilot` x1 |
| tests/scripts/claude-hooks/enforce-promotion-mcp-only.Tests.ps1 | harness | 4 | `mcp__drm-copilot__` x4 |
| tests/scripts/claude-hooks/enforce-test-execution-policy.Tests.ps1 | harness | 4 | `mcp__drm-copilot__` x4 |
| tests/scripts/claude-hooks/test-execution-policy.Registration.Tests.ps1 | harness | 8 | `mcp__drm-copilot__` x8 |
| tests/scripts/claude-lib/cleanup-manifest/CleanupWorktreeManifest.Tests.ps1 | harness | 4 | `drm-copilot` x4 |
| tests/scripts/claude-lib/discovery-validation/DiscoveryAuthorization.Tests.ps1 | harness | 39 | `mcp__drm-copilot__` x38; `drm-copilot` x1 |
| tests/scripts/claude-lib/discovery-validation/DiscoveryCapability.Tests.ps1 | harness | 3 | `mcp__drm-copilot__` x2; `drm-copilot` x1 |
| tests/scripts/claude-lib/discovery-validation/DiscoveryObservation.Tests.ps1 | harness | 7 | `mcp__drm-copilot__` x4; `drm-copilot` x3 |
| tests/scripts/claude-lib/discovery-validation/DiscoveryPayload.Tests.ps1 | harness | 3 | `mcp__drm-copilot__` x3 |
| tests/scripts/claude-lib/discovery-validation/DiscoveryStart.TestSupport.ps1 | harness | 1 | `mcp__drm-copilot__` x1 |
| tests/scripts/claude-lib/discovery-validation/DiscoveryToolRouting.Tests.ps1 | harness | 5 | `drmCopilotExtension` x1; `mcp__drm-copilot__` x2; `drm-copilot` x1; `drm_copilot` x1 |
| tests/scripts/claude-lib/docs/DocsPageTemplates.Tests.ps1 | harness | 2 | `drm-copilot` x2 |
| tests/scripts/claude-lib/docs/DocsReceipt.Tests.ps1 | harness | 1 | `drm-copilot` x1 |
| tests/scripts/claude-lib/file-size-policy/FileSizePolicy.HookDecision.Tests.ps1 | harness | 1 | `drm-copilot` x1 |
| tests/scripts/claude-lib/hook-dispatch/HookDispatch.Tests.ps1 | harness | 1 | `mcp__drm-copilot__` x1 |
| tests/scripts/claude-runtime/agent-memory-skill-contract.Tests.ps1 | harness | 1 | `mcp__drm-copilot__` x1 |
| tests/scripts/claude-runtime/checkpoint-hygiene-skill-contract.Tests.ps1 | harness | 2 | `mcp__drm-copilot__` x2 |
| tests/scripts/claude-runtime/claude-architecture-doc.Tests.ps1 | harness | 15 | `mcp__drm-copilot__` x12; `mcp_drmcopilotext_` x3 |
| tests/scripts/claude-runtime/claude-settings.Tests.ps1 | harness | 7 | `mcp__drm-copilot__` x6; `mcp_drmcopilotext_` x1 |
| tests/scripts/claude-runtime/copilot-layer-retirement.Tests.ps1 | harness | 1 | `drmCopilotExtension` x1 |
| tests/scripts/claude-runtime/docs-authoring-roles.Allowlist.Tests.ps1 | harness | 2 | `drmcopilotextension` x1; `mcp__drm-copilot__` x1 |
| tests/scripts/claude-runtime/docs-authoring-roles.FamilyTemplates.Tests.ps1 | harness | 1 | `drm-copilot` x1 |
| tests/scripts/claude-runtime/docs-authoring-roles.Registration.Tests.ps1 | harness | 1 | `mcp__drm-copilot__` x1 |
| tests/scripts/claude-runtime/docs-authoring-roles.Skills.Tests.ps1 | harness | 2 | `drmcopilotextension` x1; `mcp__drm-copilot__` x1 |
| tests/scripts/claude-runtime/legacy-discovery-agent-roles.Tests.ps1 | harness | 15 | `drmcopilotextension` x4; `mcp__drm-copilot__` x9; `drm-copilot` x2 |
| tests/scripts/claude-runtime/parallel-gate-wording.Tests.ps1 | harness | 3 | `mcp__drm-copilot__` x2; `mcp_drmcopilotext_` x1 |
| tests/scripts/claude-runtime/push-down-privacy-wording.Tests.ps1 | harness | 1 | `mcp__drm-copilot__` x1 |
| tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 | harness | 6 | `drm-copilot` x6 |
| tests/scripts/claude-skills/test-execution-policy/TestCadenceDiagnostic.Tests.ps1 | harness | 2 | `drm-copilot` x2 |
| tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 | harness | 2 | `drm-copilot` x2 |
| tests/scripts/claude-skills/test-execution-policy/data/refresh-job-mapping.json | harness | 24 | `drm-copilot` x24 |
| tests/scripts/claude-skills/test-execution-policy/data/timing-record-fields.json | harness | 504 | `drm-copilot` x504 |
| tests/scripts/codex-hooks/codex-bundle-hook-probe.Tests.ps1 | harness | 1 | `drm_copilot` x1 |
| tests/scripts/codex-hooks/codex-planning-only-registry.Tests.ps1 | harness | 33 | `mcp__drm-copilot__` x20; `drm-copilot` x5; `drm_copilot` x8 |
| tests/scripts/codex-hooks/codex-pretooluse-integration.Tests.ps1 | harness | 1 | `drm_copilot` x1 |
| tests/scripts/codex-hooks/codex-worktree-binding-hook.Tests.ps1 | harness | 2 | `drm-copilot` x2 |
| tests/scripts/codex-hooks/discovery-pre-tool.Tests.ps1 | harness | 8 | `drmCopilotExtension` x8 |
| tests/scripts/codex-hooks/enforce-epic-wave-barrier.Coverage.Tests.ps1 | harness | 2 | `mcp__drm-copilot__` x2 |
| tests/scripts/codex-hooks/enforce-test-execution-policy.Tests.ps1 | harness | 4 | `mcp__drm-copilot__` x4 |
| tests/scripts/codex-hooks/epic-child-worktree-launcher.Tests.ps1 | harness | 3 | `mcp__drm-copilot__` x2; `drm-copilot` x1 |
| tests/scripts/codex-hooks/epic-execution-gates.Tests.ps1 | harness | 11 | `mcp__drm-copilot__` x6; `drm_copilot` x5 |
| tests/scripts/codex-hooks/hook-dispatch.Tests.ps1 | harness | 1 | `mcp__drm-copilot__` x1 |
| tests/scripts/codex-scripts/Resolve-CodexRouting.Parity.Tests.ps1 | harness | 1 | `drm-copilot` x1 |
| tests/scripts/copilot-hooks/discovery-pre-tool.Tests.ps1 | harness | 5 | `mcp__drm-copilot__` x5 |
| tests/scripts/dev_tools/test_orchestration_handoff_schema.py | harness | 1 | `drm-copilot` x1 |
| tests/scripts/harness/HarnessInventory.Tests.ps1 | harness | 10 | `drm-copilot` x10 |
| tests/scripts/harness/HarnessParityMatrix.Tests.ps1 | harness | 3 | `drm-copilot` x3 |

## Path Renames

None.

## .dev/active Folders

| Folder | Issue | State | Decision | Reason |
| --- | --- | --- | --- | --- |
| 0004-epic-1019-main-sync | - | UNRESOLVED | exclude | unresolved |
| 0527-poshqc-coverage-denominator-not-reproducible | #527 | CLOSED | exclude | closed |
| 0723-release-npm-gate-in-ci | - | UNRESOLVED | exclude | unresolved |
| 0724-marketplace-trusted-publishing | #724 | CLOSED | exclude | closed |
| 0973-ci-docs-only-pr-runs-full-ci | #973 | CLOSED | exclude | closed |
| 0977-current-codex-model-routing | #977 | OPEN | include | open |
| 0980-legacy-discovery-and-parity | #980 | CLOSED | exclude | closed |
| 0984-completion-helpers-missing-from-core-pack-manifest | #984 | CLOSED | exclude | closed |
| 0989-pr-author-issue-link-target-derivation-and-view-allowlist | #989 | CLOSED | exclude | closed |
| 0990-tiered-file-size-policy-500-700-800 | #990 | CLOSED | exclude | closed |
| 0992-completion-gate-rejects-adopted-feature-folder | #992 | CLOSED | exclude | closed |
| 0995-parallel-run-leaves-uncommitted-records-and-worktrees | #995 | CLOSED | exclude | closed |
| 0996-npm-audit-gate-release-1-1-23 | #996 | CLOSED | exclude | closed |
| 0997-standalone-orchestration-merge-on-green | #997 | CLOSED | exclude | closed |
| 1001-merge-gate-epic-mode-string-false-treated-as-true | #1001 | CLOSED | exclude | closed |
| 1002-parallel-planner-leaves-scratch-worktrees | #1002 | CLOSED | exclude | closed |
| 1003-new-claude-worktree-session-commands-concatenated-in-container | #1003 | CLOSED | exclude | closed |
| 1006-parallel-scheduling-false-hard-edges-from-shared-surface-and-sheet1 | #1006 | CLOSED | exclude | closed |
| 1009-batch-budget-hooks-use-coordinator-root-not-target-worktree | #1009 | CLOSED | exclude | closed |
| 1010-preimplementation-gate-denies-item-worktree-with-valid-checkpoint | #1010 | CLOSED | exclude | closed |
| 1011-pr-author-impossible-from-session-not-rooted-in-item-worktree | #1011 | CLOSED | exclude | closed |
| 1012-completion-stop-hook-traps-session-after-rejected-parallel-mutation | #1012 | CLOSED | exclude | closed |
| 1013-parallel-scheduling-balance-speed-against-integration-cost | #1013 | CLOSED | exclude | closed |
| 1016-move-development-docs-to-dev-root-and-reserve-docs-for-production | #1016 | CLOSED | exclude | closed |
| 1020-docs-profile-and-artifact-schemas | #1020 | CLOSED | exclude | closed |
| 1021-docs-page-quality-checker | #1021 | CLOSED | exclude | closed |
| 1022-docs-surface-analyzers-python-config | #1022 | CLOSED | exclude | closed |
| 1023-docs-coverage-ledger-and-receipt | #1023 | CLOSED | exclude | closed |
| 1024-docs-reference-generator | #1024 | CLOSED | exclude | closed |
| 1025-harness-survey-gold-standard-contracts-parity-matrix | #1025 | CLOSED | exclude | closed |
| 1026-cleanup-worktrees-workflow-blocked-by-checkpoint-gates | #1026 | CLOSED | exclude | closed |
| 1027-cleanup-preserve-copies-older-snapshot-over-newer-main | #1027 | CLOSED | exclude | closed |
| 1028-shared-source-generators-skills-rules-mcp-agents | #1028 | CLOSED | exclude | closed |
| 1029-push-down-consolidation-and-ecosystem-packs | #1029 | CLOSED | exclude | closed |
| 1030-hook-parity-across-claude-codex-copilot | #1030 | CLOSED | exclude | closed |
| 1031-docs-surface-analyzer-python-native | #1031 | CLOSED | exclude | closed |
| 1032-retire-github-skills-and-thin-copilot-layer | #1032 | CLOSED | exclude | closed |
| 1033-docs-surface-analyzers-typescript-dotnet | #1033 | CLOSED | exclude | closed |
| 1034-docs-enforcement-and-ci | #1034 | CLOSED | exclude | closed |
| 1035-dev-docs-root-resolver-and-feature-folder-name-parser | #1035 | CLOSED | exclude | closed |
| 1036-docs-mcp-tools | #1036 | CLOSED | exclude | closed |
| 1037-docs-authoring-workflow | #1037 | CLOSED | exclude | closed |
| 1038-documentation-estate-template-and-onboarding | #1038 | CLOSED | exclude | closed |
| 1047-parallel-add-and-plan-resume-prepared-items-without-replanning | #1047 | CLOSED | exclude | closed |
| 1048-pytest-xdist-parallel-test-cycle | - | UNRESOLVED | exclude | unresolved |
| 1049-pushed-down-vendored-code-coverage-carve-out | #1049 | CLOSED | exclude | closed |
| 1050-push-down-ci-workflows-per-ecosystem-pack | #1050 | CLOSED | exclude | closed |
| 1051-push-down-integration-mcp-tools-and-skill | #1051 | CLOSED | exclude | closed |
| 1066-run-actionlint-test-path-env-leak | #1066 | CLOSED | exclude | closed |
| 1067-pester-fixtures-platform-independent | #1067 | CLOSED | exclude | closed |
| 1069-refresh-host-tooling | #1069 | OPEN | include | open |
| 1074-ci-single-required-gate-docs-only-skip | #1074 | CLOSED | exclude | closed |
| 1080-epic-progress-report-script | #1080 | CLOSED | exclude | closed |
| 1082-devcontainer-current-baseline | #1082 | OPEN | include | open |
| 1093-epic-progress-report-skill | #1093 | CLOSED | exclude | closed |
| 1094-parallel-only-test-gates-and-leak-scan | #1094 | CLOSED | exclude | closed |
| 1096-pester-static-leak-scan | #1096 | CLOSED | exclude | closed |
| 1097-reduce-feature-cycle-time-with-revertible-ledger | #1097 | CLOSED | exclude | closed |
| 1105-hooks-read-main-checkout-not-item-worktree | #1105 | CLOSED | exclude | closed |
| 1106-policy-file-consistency-mstest-pester6 | #1106 | CLOSED | exclude | closed |
| 1114-codex-review-coverage-hook-reads-stale-or-foreign-artifacts | #1114 | CLOSED | exclude | closed |
| 1117-epic-main-sync-plain-merge | #1117 | CLOSED | exclude | closed |
| 1118-progress-report-orchestration-step-model | #1118 | CLOSED | exclude | closed |
| 1127-worktree-agent-inherits-main-venv | #1127 | CLOSED | exclude | closed |
| 1128-runbook-commands-not-checked-against-pinned-tool-versions | #1128 | CLOSED | exclude | closed |
| 1129-epic-plan-cites-unshipped-wave-computation-script | #1129 | CLOSED | exclude | closed |
| 1130-epic-child-pr-merges-without-ci | #1130 | CLOSED | exclude | closed |
| 1136-preimpl-gate-blocks-post-fanin-integration-writes | #1136 | CLOSED | exclude | closed |
| 1138-epic-preparation-orchestrators-lack-agent-tool-at-depth | #1138 | CLOSED | exclude | closed |
| 1139-owner-directive-relay | #1139 | CLOSED | exclude | closed |
| 1141-preimpl-gate-demands-checkpoint-for-merged-feature-followup | #1141 | CLOSED | exclude | closed |
| 1145-orchestrator-stop-hook-validates-wrong-worktree-checkpoint | #1145 | CLOSED | exclude | closed |
| 1153-progress-report-critical-path-velocity | #1153 | CLOSED | exclude | closed |
| 1156-regenerate-after-integration-merge | #1156 | CLOSED | exclude | closed |
| 1157-owner-directive-pass-down | #1157 | CLOSED | exclude | closed |
| 1158-test-execution-policy-machine-lock | #1158 | CLOSED | exclude | closed |
| 1159-hook-dispatcher-process-cost | #1159 | CLOSED | exclude | closed |
| 1160-preimplementation-gate-false-positives | #1160 | CLOSED | exclude | closed |
| 1161-planner-worktree-removal-authorization | #1161 | CLOSED | exclude | closed |
| 1162-cross-epic-dependencies | #1162 | CLOSED | exclude | closed |
| 1163-hook-session-root-resolution | #1163 | CLOSED | exclude | closed |
| 1164-parallel-planner-time-based-edge-rule | #1164 | CLOSED | exclude | closed |
| 1165-cd-chained-command-recurring-deny | #1165 | CLOSED | exclude | closed |
| 1167-orchestration-test-cadence-targeted-per-task | #1167 | CLOSED | exclude | closed |
| 1169-documentation-workflow-end-to-end-runnable | #1169 | CLOSED | exclude | closed |
| 1173-documentation-workflow-tooling-defects-part-b | #1173 | CLOSED | exclude | closed |
| 1179-prettier-format-check-fails-on-docs-fixtures | #1179 | CLOSED | exclude | closed |
| 1182-parallel-close-records-pr-blocked-by-routing-receipt | #1182 | CLOSED | exclude | closed |
| 1187-owner-directive-pass-down-fails-on-non-ascii-text | #1187 | CLOSED | exclude | closed |
| 1188-preimplementation-gate-resolves-sibling-worktree-bash-to-session-root | #1188 | CLOSED | exclude | closed |
| 1190-ci-shard-powershell-and-python-coverage | #1190 | CLOSED | exclude | closed |
| 1192-test-launcher-drops-positional-jest-path | #1192 | CLOSED | exclude | closed |
| 1195-preimplementation-gate-wrapped-shell-commands-and-test-rows | #1195 | CLOSED | exclude | closed |
| 1201-release-commit-allowance-preimplementation-gate | #1201 | CLOSED | exclude | closed |
| 1204-npm-audit-gate-advisory-exception | #1204 | CLOSED | exclude | closed |
| 1218-docs-family-profile-model | #1218 | CLOSED | exclude | closed |
| 1219-docs-prose-markdown-lint | #1219 | CLOSED | exclude | closed |
| 1220-docs-review-cadence | #1220 | CLOSED | exclude | closed |
| 1221-docs-family-gate-and-ia | #1221 | CLOSED | exclude | closed |
| 1222-docs-family-page-templates | #1222 | CLOSED | exclude | closed |
| 1223-docs-epic-scale-routing | #1223 | CLOSED | exclude | closed |
| 1228-targeted-test-cadence | #1228 | CLOSED | exclude | closed |
| 1231-pr-author-release-exemption | #1231 | CLOSED | exclude | closed |
| 1233-epic-child-ci-opt-out | #1233 | CLOSED | exclude | closed |
| 1234-merge-gate-release-exemption | #1234 | CLOSED | exclude | closed |
| 1244-runtime-tiered-test-cadence | #1244 | CLOSED | exclude | closed |
| 1245-progress-report-eastern-timestamp-and-next-tasks | #1245 | CLOSED | exclude | closed |
| 1246-epic-fast-mode-direct-child-merge | #1246 | CLOSED | exclude | closed |
| 1247-bundled-ci-workflows-generated-and-exercised | #1247 | CLOSED | exclude | closed |
| 1248-additive-memory-index-conflict-resolver | #1248 | CLOSED | exclude | closed |
| 1250-drm-harness-rename-tool-and-guard | #1250 | OPEN | exclude | epic-child |
| 1251-drm-harness-python-discovery-runtime | #1251 | OPEN | exclude | epic-child |
| 1252-drm-harness-harness-sources-regeneration | #1252 | OPEN | exclude | epic-child |
| 1253-drm-harness-push-down-compatibility | #1253 | OPEN | exclude | epic-child |
| 1254-drm-harness-release-and-deprecation | #1254 | OPEN | exclude | epic-child |
| 1255-drm-harness-rename-runbook | #1255 | OPEN | exclude | epic-child |
| 1256-drm-harness-extension-and-mcp-identity | #1256 | OPEN | exclude | epic-child |
| 1257-drm-harness-residual-sweep-and-guard-enforcement | #1257 | OPEN | exclude | epic-child |
| 1262-docs-init-pyproject-blank-lines | #1262 | CLOSED | exclude | closed |
| 1270-push-down-privacy-leaks | #1270 | CLOSED | exclude | closed |
| 1272-privacy-followups | #1272 | CLOSED | exclude | closed |
| 1273-agent-memory-commit-points | #1273 | CLOSED | exclude | closed |
| 1274-epic-child-resume-after-abnormal-stop | #1274 | CLOSED | exclude | closed |
| 2026-11-06-docs-tokenizer-scaling-1019 | - | UNRESOLVED | exclude | unresolved |
| 2026-11-06-execution-env-test-worktree-filter-1019 | - | UNRESOLVED | exclude | unresolved |

## Skipped Files

| Path | Reason |
| --- | --- |
| extensions/drm-harness/resources/icon.png | BINARY |

## Cross-Surface References

None.

## Hash-Coupled Advisories

| Path Glob | Owner Surface | Note |
| --- | --- | --- |
| examples/discovery/v2/**/scn-*.feature | residual | named by content hash |
| packages/discovery-runtime/src/*/_build_manifest.json | python | records sha256 of package files |
| tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py | harness | pins byte hashes of harness files |

## .dev Areas Outside D1a

| Area | Files With Tokens |
| --- | --- |
| .dev/engineering/ | 18 |
| .dev/epics/ | 11 |
| .dev/parallel/ | 3 |
| .dev/potential/ | 5 |
| .dev/research/ | 22 |

