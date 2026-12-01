# Final QC: pytest Gate (P11-T6)

Timestamp: 2026-11-30T12-48
Command: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch --cov-report=term-missing --cov-report=json:SCRATCH/issue-1244-pytest-final.json (one full launcher run through SCRATCH/issue-1244-p11t6.sh; poetry run pytest -n auto; integration and golden lanes excluded); figures read by SCRATCH/issue-1244-pycov.cjs from the JSON report
EXIT_CODE: 0
Output Summary:
- Tree: the merged head after the main sync (sync-check.2026-11-30T12-44.md).
- Run started 2026-11-30T12-45-33 and completed 2026-11-30T12-48-10 (clock reads); launcher exit 0 on the first attempt (no queue timeout).
- Pass and fail counts: 17145 passed, 6 skipped, 0 failed in 153.82s.
- Repository-wide coverage (JSON report totals): line 98.02% (36151 statements, 715 missing), branch 95.50% (13746 branches, 13127 covered); combined 97.33%.
- scripts.dev_tools._orchestrator_state_route_gates: line 94.55% (104/110), branch 87.50% (42/48).
- scripts.dev_tools._orchestrator_state_routing: line 93.33% (126/135), branch 85.71% (60/70).
- scripts.dev_tools.validate_orchestrator_state: line 99.53% (210/211), branch 99.00% (99/100).
- Pass type: full
- Tier: CURRENT
- Restart reason: none
- Trigger files: none
- Duration seconds: 157
