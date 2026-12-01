# Phase 0 Baseline: pytest (P0-T6)

Timestamp: 2026-11-29T03-50
Command: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch --cov-report=term-missing --cov-report=json:SCRATCH/issue-1244-pytest-baseline.json (one full launcher run; poetry run pytest -n auto; integration and golden lanes excluded)
EXIT_CODE: 0
Output Summary:
- Queue timeout recorded: the first attempt (started 2026-11-29T03-45) exited 75 with TEST_EXECUTION_QUEUE_TIMEOUT (machine test-suite lock held by a pester run of another worktree); it was re-run and is not a failure.
- Recorded run: started 2026-11-29T03-47, completed 2026-11-29T03-50; 17132 passed, 6 skipped, 0 failed in 186.50s.
- Repository-wide coverage (JSON report totals): line 98.02% (36128 statements, 717 missing), branch 95.48% (13740 branches, 13119 covered); combined 97.32%; terminal TOTAL row 97%.
- scripts.dev_tools._orchestrator_state_route_gates: line 91.84% (90/98), branch 81.82% (36/44).
- scripts.dev_tools._orchestrator_state_routing: line 92.80% (116/125), branch 85.29% (58/68).
- scripts.dev_tools.validate_orchestrator_state: line 99.52% (209/210), branch 99.00% (99/100).
- Pass type: full; Tier: CURRENT.
