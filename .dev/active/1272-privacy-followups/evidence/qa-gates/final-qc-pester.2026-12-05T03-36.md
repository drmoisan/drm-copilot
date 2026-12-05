# Final QC: Pester (P3-T3), loop pass 3

Timestamp: 2026-12-05T03-36
Command: sh SCRATCH/issue-1272-retry-suite.sh final-pester-p3 pester (re-runs sh <worktree>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pester only on exit 75; one Invoke-PoshQCParallelTest run); figures read by sh SCRATCH/issue-1272-pester-figures.sh from artifacts/pester/pester-junit.xml and artifacts/pester/powershell-coverage.xml (both rewritten by this run)
EXIT_CODE: 0
Output Summary:
- Pass type: full
- Tier: CURRENT
- Restart reason: the [P3-T5] pass 1 per-file branch drop of push-down-privacy-guard.ts (final-qc-jest-extension.2026-12-05T03-21.md), fixed in its Jest test; loop restarted from [P3-T1] (static pass 3 clean).
- Trigger files: none
- Duration seconds: 808 (Invoke-PoshQCParallelTest wall-clock 806.35 s; workers 8; all 8 shards exited 0; first launcher attempt acquired the lock)
- JUnit: tests 32651, failures 0, errors 0, disabled 22. Baseline (pester-baseline.2026-12-04T12-23.md): tests 32620, failures 0. No failure absent from the baseline.
- Repo-wide line coverage: 96.96% (49839 covered, 1561 missed; 96.963%); baseline 96.96% (49803 covered, 1561 missed; 96.961%). No drop.
- scripts/ci/PushDownPrivacyScan.psm1 line coverage: 100.00% (94 covered, 0 missed); baseline 100.00% (58 covered, 0 missed). At or above 85%, no drop.
- Result: PASS.
