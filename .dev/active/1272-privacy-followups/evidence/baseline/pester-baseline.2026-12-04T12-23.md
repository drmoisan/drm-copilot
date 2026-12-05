# Phase 0 Baseline: Pester (P0-T3)

Timestamp: 2026-12-04T12-23
Command: sh SCRATCH/issue-1272-run-suite.sh pester-baseline pester (runs sh <worktree>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pester, one Invoke-PoshQCParallelTest run, from the worktree root); figures read by sh SCRATCH/issue-1272-pester-figures.sh from artifacts/pester/pester-junit.xml and artifacts/pester/powershell-coverage.xml
EXIT_CODE: 0
Output Summary:
- Run window: 2026-12-04T12-09 to 2026-12-04T12-22; Duration seconds: 808; workers 8; every shard exited 0.
- JUnit: tests 32620, passed 32598, failures 0, errors 0, disabled (skipped) 22.
- Pre-existing failures: none.
- Repo-wide line coverage: 96.96% (49803 covered, 1561 missed).
- scripts/ci/PushDownPrivacyScan.psm1 line coverage: 100.00% (58 covered, 0 missed).
- Tier: CURRENT (full local run).
