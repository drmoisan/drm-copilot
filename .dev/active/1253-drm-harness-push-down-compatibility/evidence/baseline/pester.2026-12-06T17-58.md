Timestamp: 2026-12-06T17-58
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
EXIT_CODE: 1
Head: 70d7ec5ff
Pass type: full
Tier: CURRENT
Output Summary: Phase 0 baseline, one Invoke-PoshQCParallelTest run (workers=8; wall-clock=723.26s). Totals aggregated from the eight shard JUnit files: 34004 tests, 33684 passed, 298 failed, 0 errors, 22 skipped. Repo-wide line coverage aggregated from the shard JaCoCo files: 96.92% (51360/52992 lines over 515 files). scripts/ci/Set-CiRequiredChecks.ps1 line coverage: 98.36% (60/61). No merged artifact was written because shards 1, 3, 4, and 8 exited non-zero; the figures are read from artifacts/pester/parallel/shard-<i>/ of this run.

## Baseline Failures by File (298)

| File | Failed |
| --- | --- |
| tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 | 244 |
| tests/scripts/claude-skills/test-execution-policy/Invoke-TestCadence.Tests.ps1 | 46 |
| tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1 | 3 |
| tests/scripts/claude-lib/docs/DocsSchemaContract.Tests.ps1 | 3 |
| tests/scripts/claude-runtime/runtime-tier-ledger.Tests.ps1 | 1 |
| tests/scripts/ci/Wait-PinnedMcpServerVersion.Tests.ps1 | 1 |

None of these files is in the push-down surface; `tests/scripts/ci/Set-CiRequiredChecks.Tests.ps1` and `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1` have no failure. The full failed-test list is kept in SCRATCH (`base-pester-failed.txt`).
