# Preflight fixes

- Timestamp: 2026-11-29T14-24
- Plan: .dev/active/1257-drm-harness-residual-sweep-and-guard-enforcement/plan.2026-11-28T21-25.md

## Fixes

1. P2-T4 | missing commit boundary | The brief-update branch edited the `.agents` source and regenerated three copies but did not state a commit, so the P2-T3 and later merge-base diffs and the clean-tree conditions could not hold. Added that the source edit and regenerated copies are committed in one commit with `git status --porcelain` empty (spec Constraints: commit at invocation boundaries, brief update).

## Checks with no change

- Plan validators: MCP validator and branch-current Python CLI both pass; 117 physical lines, 20 canonical tasks.
- X-1, X-2, X-3, X-4, X-6, X-7, X-8 alignment and the #1250 CLI, data files, and report sections cited by the plan match the #1250 spec.
- Tests asserting renamed workflow, job, and check names (searched under tests/ for the workflow file name, job id, and check name): CiChangeScopeWorkflow.Tests.ps1, CiRequiredGate.Tests.ps1, Invoke-CiRequiredGate.Tests.ps1, test_host_environment_contracts.py, test_execution_environment_brief_contracts.py; all are named with dispositions in the plan Test Plan.
