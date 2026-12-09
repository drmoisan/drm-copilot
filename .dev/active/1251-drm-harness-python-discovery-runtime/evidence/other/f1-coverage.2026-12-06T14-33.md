# F1 Per-File Coverage (remediation cycle 2, P2-T2)

Timestamp: 2026-12-06T14-33
Command: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest tests/scripts/dev_tools/test_skill_bundle_contract_cli.py tests/scripts/dev_tools/test_skill_bundle_contract_repo.py tests/scripts/dev_tools/test_generate_codex_agent_variants.py -p no:cacheprovider --cov=scripts.dev_tools.skill_bundle_contract_cli --cov=scripts.dev_tools.generate_codex_agent_variants --cov-branch --cov-report=term-missing --cov-report=json:SCRATCH/issue-1251-f1-coverage.json --junitxml=SCRATCH/issue-1251-f1-junit.xml
EXIT_CODE: 0
Output Summary: one pytest -n auto run on the synced head (88146674a), 31 passed, 0 failed (4.42 s; 7 launcher queue timeouts re-run first). Line and branch figures from the JSON report: scripts/dev_tools/skill_bundle_contract_cli.py 93.10% line / 77.27% branch; scripts/dev_tools/generate_codex_agent_variants.py 95.28% line / 90.91% branch. Both files are at or above 85% line and 75% branch, so F1 is closed with no test added and P2-T3 makes no edit.

| File | Line % | Branch % | Statements | Branches | Missing (term-missing) |
| --- | --- | --- | --- | --- | --- |
| scripts/dev_tools/skill_bundle_contract_cli.py | 93.10 | 77.27 | 58 | 22 | 62, 99, 130, 132, 141->143 |
| scripts/dev_tools/generate_codex_agent_variants.py | 95.28 | 90.91 | 127 | 44 | 120-121, 233, 246, 255, 266 |
| TOTAL | 94.59 | 86.36 | 185 | 66 | |

Failing covering nodes: none. No covering node is listed as pending integration, and coverage is not declared pending.

Condition: both files at or above 85% line and 75% branch means F1 is closed with no test added; otherwise P2-T3 adds tests. Result: closed.

Prior figures (from remediation-inputs.2026-12-06T13-20.md): 51.72% / 18.18% and 76.38% / 47.73%, measured before the integration branch carried `extensions/drm-harness/**`.
