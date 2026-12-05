# pester-baseline

Timestamp: 2026-12-05T03-50
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
EXIT_CODE: 0
Output Summary:
- testcases=32616 failed=0 skipped=18 passed=32598
- repo-wide LINE covered=49803 missed=1561 pct=96.96
- .claude/hooks/enforce-orchestration-preimplementation-gate.ps1 : covered=175 missed=6 pct=96.69
- .claude/hooks/enforce-orchestration-preimplementation-gate-helpers.ps1 : covered=164 missed=1 pct=99.39
- .claude/hooks/enforce-orchestration-preimplementation-gate-bookkeeping.ps1 : covered=78 missed=0 pct=100.00
- .claude/hooks/enforce-epic-merge-gate-review.ps1 : covered=162 missed=1 pct=99.39
- .claude/hooks/hook-docs-only-diff.ps1 : covered=129 missed=2 pct=98.47
- .claude/hooks/hook-planner-worktree-removal.ps1 : covered=130 missed=0 pct=100.00
- .codex/hooks/enforce-orchestration-preimplementation-gate.ps1 : covered=186 missed=0 pct=100.00
- .codex/hooks/enforce-orchestration-preimplementation-gate-helpers.ps1 : covered=164 missed=1 pct=99.39
- .codex/hooks/enforce-orchestration-preimplementation-gate-bookkeeping.ps1 : covered=78 missed=0 pct=100.00
- .codex/hooks/enforce-epic-merge-gate-review.ps1 : covered=152 missed=11 pct=93.25
- .codex/hooks/hook-docs-only-diff.ps1 : covered=128 missed=3 pct=97.71
- .codex/hooks/hook-planner-worktree-removal.ps1 : covered=130 missed=0 pct=100.00
- .claude/lib/review-verdict/ReviewVerdictEligibility.psm1 : covered=206 missed=0 pct=100.00
- pre-existing failures: none (0 failed testcases in the merged JUnit)
- launcher: Invoke-PoshQCParallelTest workers=8 wall-clock=776.22s exit code=0
- sources: artifacts/pester/pester-junit.xml and artifacts/pester/powershell-coverage.xml
