# Phase 0 Baseline: Pester (P0-T5)

Timestamp: 2026-11-29T03-46
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester (one full launcher run; Invoke-PoshQCParallelTest with coverage, integration and golden lanes excluded)
EXIT_CODE: 0
Output Summary:
- Queue timeout recorded: the first attempt (started 2026-11-29T03-28) exited 75 with TEST_EXECUTION_QUEUE_TIMEOUT (machine test-suite lock held by a pester run of another worktree); it was re-run and is not a failure.
- Recorded run: started 2026-11-29T03-30, completed 2026-11-29T03-44; Invoke-PoshQCParallelTest: workers=8; wall-clock=790.84s; exit code=0; every shard exited 0.
- Pass and fail counts (artifacts/pester/pester-junit.xml): 895 test files, 30581 tests, 30563 passed, 0 failed, 0 errors, 18 skipped.
- Repository-wide line coverage (artifacts/pester/powershell-coverage.xml): 96.91% (48369 covered, 1541 missed; 493 measured files).
- Per-file line coverage of existing PowerShell production files a later task edits:
  - .claude/hooks/enforce-epic-merge-gate.ps1: 98.66% (147 covered, 2 missed)
  - .codex/hooks/enforce-epic-merge-gate.ps1: 99.45% (182 covered, 1 missed)
  - .claude/hooks/enforce-completion-helpers.ps1: 93.33% (84 covered, 6 missed)
  - .codex/hooks/enforce-completion-helpers.ps1: 100.00% (90 covered, 0 missed)
  - .claude/hooks/enforce-completion-consistency.ps1: 96.27% (155 covered, 6 missed)
  - .codex/hooks/enforce-completion-consistency.ps1: 100.00% (164 covered, 0 missed)
  - .claude/hooks/hook-epic-fan-in.ps1: 100.00% (143 covered, 0 missed)
  - .codex/hooks/hook-epic-fan-in.ps1: 100.00% (143 covered, 0 missed)
  - .claude/lib/orchestrator-state/OrchestratorStateCompletionChecks.psm1: 98.69% (151 covered, 2 missed)
  - .claude/lib/orchestrator-state/OrchestratorStateRoutingContract.psm1: 99.11% (111 covered, 1 missed)
  - .claude/lib/orchestrator-state/OrchestratorStateCompletion.psm1: 100.00% (98 covered, 0 missed)
  - scripts/ci/CiRequiredGate.psm1: 100.00% (90 covered, 0 missed)
- New files (the four .claude/skills/test-execution-policy/scripts/ files, .claude/hooks/enforce-epic-merge-gate-direct.ps1 and its Codex twin, .claude/lib/orchestrator-state/OrchestratorStateFastMode.psm1, scripts/ci/HarnessSelfTest.psm1, scripts/ci/Invoke-HarnessSelfTest.ps1): N/A - no pre-change run.
- Pass type: full; Tier: CURRENT.
