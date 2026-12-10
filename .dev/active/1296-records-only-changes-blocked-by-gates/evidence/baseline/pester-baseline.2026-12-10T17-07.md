# Phase 0 Baseline: Pester (full Invoke-PoshQCParallelTest)

Timestamp: 2026-12-10T17-07
Command: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
EXIT_CODE: 0
Output Summary:
- Run: Invoke-PoshQCParallelTest, workers=8, wall-clock 727.31 s, every shard exit 0; merged JUnit and coverage written.
- Counts (artifacts/pester/pester-junit.xml): tests=34014, passed=33992, failures=0, errors=0, disabled=22.
- Pre-existing failing tests: none.
- Repo-wide line coverage (artifacts/pester/powershell-coverage.xml): 51431 covered, 1565 missed, 97.05%.
- Changed-existing set, line coverage:
  - .claude/hooks/enforce-orchestration-preimplementation-gate.ps1: 175/181, 96.69%
  - .codex/hooks/enforce-orchestration-preimplementation-gate.ps1: 186/186, 100.00%
  - .claude/hooks/enforce-model-routing-receipt.ps1: 112/116, 96.55%
  - .claude/lib/review-verdict/ReviewVerdictEligibility.psm1: 208/208, 100.00%
  - .claude/hooks/hook-docs-only-diff.ps1: 129/131, 98.47%
  - .codex/hooks/hook-docs-only-diff.ps1: 128/131, 97.71%
  - .claude/hooks/enforce-pr-author-skill.docs-only.ps1: 54/55, 98.18%
  - .claude/hooks/enforce-pr-author-skill.ps1: 52/57, 91.23%
- Tier: CURRENT (local Phase 0 baseline run).
- Note: the [P1-T1] test files were drafted in the worktree while this run was in progress; the run reported zero failures, so none of the new rows (which fail by design before the fix) was executed by it.
