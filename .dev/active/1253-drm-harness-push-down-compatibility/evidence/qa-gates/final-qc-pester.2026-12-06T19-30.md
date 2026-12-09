Timestamp: 2026-12-06T19-30
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
EXIT_CODE: 1
Head: a824b30e77197f94720c332998e212b8ad7165cf
Pass type: full
Tier: CURRENT
Restart reason: pass 1 Jest per-file branch-ratio drop (see final-qc-jest); this is the pass 2 run
Trigger files: none
Duration seconds: 712
Output Summary: one Invoke-PoshQCParallelTest run (workers=8; wall-clock=712.02s). Totals aggregated from the eight shard JUnit files: 34007 tests, 33687 passed, 298 failed, 0 errors, 22 skipped. The 298 failed nodes equal the Phase 0 baseline failed set exactly (diff of the two node lists is empty) and are all pending integration (pending-integration.2026-12-06T19-27.md); with those nodes deselected at the result level the gate has 0 failures. Repo-wide line coverage from the shard JaCoCo files: 96.92% (51361/52993), baseline 96.92% (51360/52992), no drop. scripts/ci/Set-CiRequiredChecks.ps1 line coverage: 98.39% (61/62), baseline 98.36% (60/61), no drop. No merged artifact was written because shards 1, 3, 4, and 8 exited non-zero on the pending-integration nodes; the figures are read from artifacts/pester/parallel/shard-<i>/ of this run (decision D14).

New failing tests: none. The three It blocks added by P2-T6 pass (+3 tests against the baseline).
