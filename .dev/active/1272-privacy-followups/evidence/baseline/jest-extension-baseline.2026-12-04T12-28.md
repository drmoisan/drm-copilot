# Phase 0 Baseline: Jest extension (P0-T5)

Timestamp: 2026-12-04T12-28
Command: sh <worktree>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension --coverage --coverageReporters=lcov --coverageReporters=text-summary --coverageReporters=json-summary (one coverage run, normal parallel workers; per-file figures read from extensions/drm-copilot/coverage/coverage-summary.json)
EXIT_CODE: 0
Output Summary:
- Duration seconds: 25 (Jest reported 16.887 s).
- Counts: 433 suites passed of 433; 7095 tests passed, 0 failed.
- Pre-existing failures: none.
- Repo-wide (extension) coverage: lines 97.68% (77015/78844), branches 95.14% (12369/13000), functions 93.65%.
- extensions/drm-copilot/src/lib/push-down/push-down-privacy-guard.ts: lines 100% (199/199), branches 93.93% (31/33), functions 100% (6/6).
- Tier: CURRENT (full local run).
