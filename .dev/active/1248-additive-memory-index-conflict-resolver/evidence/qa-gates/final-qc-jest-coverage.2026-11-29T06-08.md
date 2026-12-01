# Final QC Jest Coverage, Re-run After the AC-38 Fix (issue #1248)

Timestamp: 2026-11-29T06-08
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension --coverage --coverageReporters=lcov --coverageReporters=text-summary --json --outputFile=artifacts/issue-1248-draft/p4b-jest.json
EXIT_CODE: 0
Output Summary:
- Test Suites: 427 passed, 427 total. Tests: 6936 passed, 0 failed. Baseline: 413 suites, 6741 passed, 0 failed. No new failing test.
- Repo-wide: Statements 97.65% (76324/78159), Branches 95.08% (12244/12877), Lines 97.65% (76324/78159); baseline lines 97.61%, branches 94.99%.
- The per-file coverageThreshold gate passed (exit 0).
- New files (threshold 85% lines, 75% branches):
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
- Edited files (baseline in evidence/baseline/jest-coverage.2026-11-29T03-46.md: mcp-tools 96.97%/93.40%, service 100%/94.12%, contract 0%/0% type-only, the others 100%):
  - src/mcp-tools.ts: lines 97.05% (494/509), branches 93.52% (101/108)
  - src/mcp-tool-definitions.ts: lines 100.00% (477/477), branches 100.00% (0/0)
  - src/mcp-repo-automation-tool-definitions.ts: lines 100.00% (440/440), branches 100.00% (0/0)
  - src/repo-automation-tool-names.ts: lines 100.00% (57/57), branches 100.00% (0/0)
  - src/repo-automation-service.ts: lines 100.00% (541/541), branches 94.23% (49/52)
  - src/repo-automation-service-contract.ts: lines 0.00% (0/351), branches 0.00% (0/1)
  - src/repo-automation-command-registration.ts: lines 100.00% (23/23), branches 100.00% (1/1)
- No edited file drops against the Phase 0 baseline.
