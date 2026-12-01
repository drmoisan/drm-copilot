# Phase 0 Baseline: Jest extension (P0-T7)

Timestamp: 2026-11-29T03-57
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension --coverage --coverageReporters=json-summary --coverageReporters=text-summary (one extensions/drm-copilot coverage run; node run-jest.cjs with its normal parallel workers)
EXIT_CODE: 0
Output Summary:
- Queue timeout recorded: the first attempt (started 2026-11-29T03-51) exited 75 (machine test-suite lock busy); it was re-run and is not a failure.
- Recorded run: started 2026-11-29T03-54, completed 2026-11-29T03-54; Test Suites: 413 passed, 413 total; Tests: 6741 passed, 0 failed.
- Repository-wide coverage (text-summary): Statements 97.61% (74690/76518), Branches 94.99% (11942/12571), Functions 93.36% (2253/2413), Lines 97.61% (74690/76518).
- Per-file coverage (extensions/drm-copilot/coverage/coverage-summary.json):
  - src/lib/validate/orchestrator-state-completion.ts: lines 100% (158/158), branches 100% (37/37)
  - src/lib/validate/orchestrator-state-routing.ts: lines 95.93% (448/467), branches 92.45% (98/106)
  - src/lib/validate/orchestrator-state-core.ts: lines 98.91% (456/461), branches 96.25% (77/80)
  - src/lib/push-down/push-down-ci-workflows.ts: lines 100% (338/338), branches 97.1% (67/69)
- New TypeScript files (orchestrator-state-fast-mode.ts, push-down-ci-bundle-sync.ts, sync-ci-workflow-bundle.ts): N/A - no pre-change run.
- Pass type: full; Tier: CURRENT.
