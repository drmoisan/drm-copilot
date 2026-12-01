# Final QC: Pester Gate (P11-T5)

Timestamp: 2026-11-29T19-38
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester (one full launcher run, through SCRATCH/issue-1244-p11t5.sh; Invoke-PoshQCParallelTest with coverage, integration and golden lanes excluded); figures read by SCRATCH/issue-1244-pester-figures.ps1 from artifacts/pester/pester-junit.xml and artifacts/pester/powershell-coverage.xml
EXIT_CODE: 0
Output Summary:
- Run started 2026-11-29T19-23-55 and completed 2026-11-29T19-37-31 (clock reads); Invoke-PoshQCParallelTest: workers=8; wall-clock=814s; exit code=0; launcher exit 0 on the first attempt (no queue timeout).
- Pass and fail counts (artifacts/pester/pester-junit.xml): 909 test files, 32440 tests, 32422 passed, 0 failed, 0 errors, 18 skipped. `enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1` is among the passing files.
- Repository-wide line coverage: 96.91% (49625 covered, 1580 missed; 502 measured files).
- Per-file line coverage:
  - .claude/skills/test-execution-policy/scripts/TestCadenceTier.psm1: 99.64% (280 covered, 1 missed)
  - .claude/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1: 98.21% (110 covered, 2 missed)
  - .claude/skills/test-execution-policy/scripts/TestCadenceCoverage.psm1: 100.00% (86 covered, 0 missed)
  - .claude/skills/test-execution-policy/scripts/Invoke-TestCadence.ps1: 85.57% (166 covered, 28 missed)
  - .claude/hooks/enforce-epic-merge-gate-direct.ps1: 99.54% (217 covered, 1 missed)
  - .codex/hooks/enforce-epic-merge-gate-direct.ps1: 99.54% (217 covered, 1 missed)
  - .claude/hooks/enforce-epic-merge-gate.ps1: 98.68% (149 covered, 2 missed)
  - .codex/hooks/enforce-epic-merge-gate.ps1: 99.47% (189 covered, 1 missed)
  - .claude/hooks/enforce-completion-helpers.ps1: 93.75% (90 covered, 6 missed)
  - .codex/hooks/enforce-completion-helpers.ps1: 100.00% (96 covered, 0 missed)
  - .claude/hooks/enforce-completion-consistency.ps1: 96.27% (155 covered, 6 missed)
  - .codex/hooks/enforce-completion-consistency.ps1: 100.00% (164 covered, 0 missed)
  - .claude/hooks/hook-epic-fan-in.ps1: 100.00% (143 covered, 0 missed)
  - .codex/hooks/hook-epic-fan-in.ps1: 100.00% (143 covered, 0 missed)
  - .claude/lib/orchestrator-state/OrchestratorStateFastMode.psm1: 100.00% (18 covered, 0 missed)
  - .claude/lib/orchestrator-state/OrchestratorStateCompletionChecks.psm1: 98.71% (153 covered, 2 missed)
  - .claude/lib/orchestrator-state/OrchestratorStateRoutingContract.psm1: 99.13% (114 covered, 1 missed)
  - .claude/lib/orchestrator-state/OrchestratorStateCompletion.psm1: 100.00% (106 covered, 0 missed)
  - scripts/ci/HarnessSelfTest.psm1: 100.00% (85 covered, 0 missed)
  - scripts/ci/Invoke-HarnessSelfTest.ps1: 87.76% (43 covered, 6 missed)
  - scripts/ci/CiRequiredGate.psm1: 100.00% (90 covered, 0 missed)
- Pass type: full
- Tier: CURRENT
- Restart reason: none
- Trigger files: none
- Duration seconds: 815
