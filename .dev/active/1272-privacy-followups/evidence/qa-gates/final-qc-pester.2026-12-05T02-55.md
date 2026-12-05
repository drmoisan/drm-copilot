# Final QC: Pester (P3-T3), pass 1 (FAILED acceptance)

Timestamp: 2026-12-05T02-55
Command: sh SCRATCH/issue-1272-retry-suite.sh final-pester-r pester (re-runs sh <worktree>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pester only on exit 75; one Invoke-PoshQCParallelTest run); figures read by sh SCRATCH/issue-1272-pester-figures.sh from artifacts/pester/pester-junit.xml and artifacts/pester/powershell-coverage.xml (both rewritten by this run)
EXIT_CODE: 0
Output Summary:
- Pass type: full
- Tier: CURRENT
- Restart reason: none (first final-QA pass)
- Trigger files: none
- Duration seconds: 848 (Invoke-PoshQCParallelTest wall-clock 828.5 s; workers 8; every shard exited 0)
- Queue: a preceding launcher attempt at 2026-12-05T02-31 exited 75 (TEST_EXECUTION_QUEUE_TIMEOUT, lock held by a Pester run of another worktree); recorded as a queue timeout, not a failure.
- JUnit: tests 32650, failures 0, errors 0, disabled 22. Baseline: tests 32620, failures 0. No failure absent from the baseline.
- Repo-wide line coverage: 96.96% (49835 covered, 1565 missed); baseline 96.96% (49803 covered, 1561 missed). No drop.
- scripts/ci/PushDownPrivacyScan.psm1 line coverage: 95.74% (90 covered, 4 missed; missed lines are the valid surrogate-pair paths of Test-PushDownPrivacyUnpairedSurrogate and of the lowering loop of ConvertTo-PushDownPrivacyComparableText); baseline 100.00% (58 covered, 0 missed).
- Result: FAIL. The module is above 85% but drops against the baseline, so the "no drop" condition is not met.
- Corrective action: a supplementary-plane normalization vector is added to tests/fixtures/push-down-privacy/vectors.json (task-check.P3-T3 evidence), and the final QA loop restarts from [P3-T1].
