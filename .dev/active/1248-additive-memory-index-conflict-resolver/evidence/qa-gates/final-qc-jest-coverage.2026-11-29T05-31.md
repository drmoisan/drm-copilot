# Final QC Jest Coverage (issue #1248)

Timestamp: 2026-11-29T05-31
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension --coverage --coverageReporters=lcov --coverageReporters=text-summary --json --outputFile=artifacts/issue-1248-draft/p4-jest.json (absolute launcher path in the sibling worktree, wrapped by the exit-75 retry script; the launcher excludes the integration lane)
EXIT_CODE: 0
Output Summary:
- Queue: 1 launcher exit 75 recorded as a queue timeout; attempt 2 ran the suite.
- Test Suites: 427 passed, 427 total. Tests: 6936 passed, 0 failed, 6936 total. Phase 0 baseline (evidence/baseline/jest-coverage.2026-11-29T03-46.md): 413 suites, 6741 passed, 0 failed. No new failing test; the 14 added suites are the new test files.
- Repo-wide (text-summary): Statements 97.65% (76318/78153), Branches 95.08% (12243/12876), Functions 93.52% (2311/2471), Lines 97.65% (76318/78153). Baseline: lines 97.61%, branches 94.99%. No repo-wide drop.
- The per-file coverageThreshold gate (including the 11 entries of jest.additive-index-coverage.json) passed: the run exited 0 with no threshold message.
- New files (lcov.info LH/LF, BRH/BRF; threshold 85% lines, 75% branches):
  - src/lib/additive-index/additive-index-lines.ts: lines 100.00% (121/121), branches 100.00% (24/24)
  - src/lib/additive-index/additive-index-union.ts: lines 99.42% (344/346), branches 96.10% (74/77)
  - src/lib/additive-index/additive-index-git.ts: lines 100.00% (169/169), branches 100.00% (29/29)
  - src/lib/additive-index/additive-index-config.ts: lines 100.00% (102/102), branches 97.06% (33/34)
  - src/lib/additive-index/resolve-additive-index-conflicts.ts: lines 100.00% (268/268), branches 100.00% (41/41)
  - src/lib/additive-index/additive-index-scm-context-key.ts: lines 100.00% (119/119), branches 100.00% (18/18)
  - src/lib/additive-index/additive-index-command-target.ts: lines 100.00% (85/85), branches 100.00% (19/19)
  - src/mcp-additive-index-tool-definitions.ts: lines 100.00% (35/35), branches 100.00% (0/0)
  - src/mcp-handlers/additive-index-handlers.ts: lines 100.00% (47/47), branches 100.00% (4/4)
  - src/additive-index-scm-context.ts: lines 100.00% (221/221), branches 100.00% (45/45)
  - src/additive-index-command-registration.ts: lines 100.00% (89/89), branches 100.00% (12/12)
- Edited files (final against Phase 0 baseline):
  - src/mcp-tools.ts: lines 97.02% (488/503) vs 96.97%; branches 93.46% (100/107) vs 93.40%
  - src/mcp-tool-definitions.ts: lines 100.00% (477/477) vs 100.00%; branches 100.00% (0/0) vs 100.00%
  - src/mcp-repo-automation-tool-definitions.ts: lines 100.00% (440/440) vs 100.00%; branches 100.00% (0/0) vs 100.00%
  - src/repo-automation-tool-names.ts: lines 100.00% (57/57) vs 100.00%; branches 100.00% (0/0) vs 100.00%
  - src/repo-automation-service.ts: lines 100.00% (541/541) vs 100.00%; branches 94.23% (49/52) vs 94.12%
  - src/repo-automation-service-contract.ts: lines 0.00% (0/351) vs 0.00% (0/346); branches 0.00% (0/1) vs 0.00% (type and interface declarations; unchanged state)
  - src/repo-automation-command-registration.ts: lines 100.00% (23/23) vs 100.00%; branches 100.00% (1/1) vs 100.00%
- No edited file shows a drop. New and changed code: every new file is at or above 99.42% lines and 96.10% branches.
- Local part of AC-73: the 13 harness activation suites and the 7 own-mock activation suites passed in this run with src/extension.ts and test/extension-test-harness.ts unchanged; test/extension.integration.test.ts is integration-lane CI evidence.
