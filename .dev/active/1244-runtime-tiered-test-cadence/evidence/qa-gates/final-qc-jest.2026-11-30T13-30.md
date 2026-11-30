# Final QC: Jest Gate (P11-T7)

Timestamp: 2026-11-30T13-30
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension --coverage --coverageReporters=json-summary --coverageReporters=text-summary (one full extensions/drm-copilot run through SCRATCH/issue-1244-p11t7.sh; node run-jest.cjs with its normal parallel workers); per-file figures read by SCRATCH/issue-1244-jestcov.cjs from extensions/drm-copilot/coverage/coverage-summary.json
EXIT_CODE: 0
Output Summary:
- Supersedes the failing run recorded in final-qc-jest.2026-11-30T12-54.md. Between the two runs: the brief order fix (commit "wip(1244): pause in final QA") and DEC-66 of the #1244 spec: the four `.agents/skills/test-execution-policy/scripts/` test-cadence files joined `SHARED_LAYER_ECOSYSTEM_EXCEPTIONS` in `extensions/drm-copilot/src/lib/push-down/push-down-shared-layer.ts`, the pin in `push-down-shared-layer.test.ts` moved from 3 to 7, and the two paths were recorded as LK-54 and LK-55 (0016 `## Files Changed` entries and after-generation blocks, `runtime-tier-ledger.json` rows, `RTL-LK-IDS-PINNED` and the `RTL-FILES-CHANGED` count). Static checks of the changed files: Prettier clean, extension lint and typecheck exit 0, PSScriptAnalyzer 0 findings on `runtime-tier-ledger.Tests.ps1`; selection: Jest 3 suites, 29 tests passed; `runtime-tier-ledger.Tests.ps1` and the five ledger suites exit 0.
- Run started 2026-11-30T13-27-59 and completed 2026-11-30T13-29-49 (clock reads). Queue timeout recorded: attempt 1 exited 75 at 2026-11-30T13-29-30 (machine test-suite lock busy); attempt 2 is the recorded run, launcher exit 0.
- Pass and fail counts: Test Suites 432 passed, 432 total; Tests 7010 passed, 0 failed.
- Repository-wide coverage (text-summary): Statements 97.66% (76710/78543), Branches 95.11% (12305/12937), Functions 93.56% (2327/2487), Lines 97.66% (76710/78543).
- Per-file coverage:
  - src/lib/validate/orchestrator-state-fast-mode.ts: lines 100% (57/57), branches 100% (8/8)
  - src/lib/validate/orchestrator-state-completion.ts: lines 100% (164/164), branches 100% (43/43)
  - src/lib/validate/orchestrator-state-routing.ts: lines 96.43% (460/477), branches 93.75% (105/112)
  - src/lib/validate/orchestrator-state-core.ts: lines 98.98% (488/493), branches 96.34% (79/82)
  - src/lib/push-down/push-down-ci-workflows.ts: lines 100% (366/366), branches 97.18% (69/71)
  - src/lib/push-down/push-down-ci-bundle-sync.ts: lines 100% (129/129), branches 100% (21/21)
  - src/tools/sync-ci-workflow-bundle.ts: lines 100% (98/98), branches 100% (15/15)
  - src/lib/push-down/push-down-shared-layer.ts (changed by DEC-66): lines 100% (162/162), branches 100% (6/6)
- Pass type: full
- Tier: CURRENT
- Restart reason: a failing first run (two failed tests, final-qc-jest.2026-11-30T12-54.md), fixed before this run
- Trigger files: none
- Duration seconds: 110
