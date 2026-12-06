Timestamp: 2026-12-06T19-30
Command: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch --cov-report=term --cov-report=json:artifacts/python/coverage-1253.json --deselect=<2 pending-integration nodes of tests/scripts/dev_tools/test_host_environment_contracts.py>
EXIT_CODE: 0
Head: a824b30e77197f94720c332998e212b8ad7165cf
Pass type: full
Tier: CURRENT
Restart reason: pass 1 Jest per-file branch-ratio drop (see final-qc-jest); this is the pass 2 run
Trigger files: none
Duration seconds: 196
Output Summary: one pytest -n auto run through the launcher with the two pending-integration nodes deselected: 17144 passed, 6 skipped, 0 failed. Repo-wide coverage from the JSON report: lines 98.03% (35429/36140), branches 95.52% (13124/13740), combined 97.34%; baseline identical, no drop. Module scripts.dev_tools.push_down_claude_gitignore_merge: lines 100% (48/48), branches 100% (14/14); baseline identical. The same run without deselection (2026-12-06T19-25) had exactly the two pending-integration nodes failing, both also failing in the Phase 0 baseline.
