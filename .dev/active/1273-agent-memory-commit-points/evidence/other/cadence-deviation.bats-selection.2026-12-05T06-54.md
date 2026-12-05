# cadence-deviation: bats selection

Timestamp: 2026-12-05T06-54

Reason: the launcher bats suite (sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh bats) accepts only --coverage and takes no file selection, and Get-TestSuiteRunScope has no bats selection rule, so a Phase 4 task check cannot run a bats selection through the launcher.

Decision: option b (plan PC-7). Each Phase 4 task check (P4-T1, P4-T2) and the P4-T3 unit stage run one launcher bats run with no selection; the whole bats suite stands in for the selection. shell-qc.sh is unchanged.

Tasks covered: P4-T1, P4-T2, P4-T3.

Pass rule: zero failures beyond the P0-T5 list (the Phase 0 bats baseline, bats-baseline.2026-12-05T04-22.md, recorded 0 failures, so the rule is zero failures).

Orchestrator decision record: D-11 in artifacts/orchestration/orchestrator-state.json.
