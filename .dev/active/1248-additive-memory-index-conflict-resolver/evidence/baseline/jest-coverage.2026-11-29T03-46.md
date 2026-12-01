# Jest Coverage Baseline (Phase 0 baseline, issue #1248)

Timestamp: 2026-11-29T03-46
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension --coverage --coverageReporters=lcov --coverageReporters=text-summary --json --outputFile=SCRATCH/issue-1248-p0-jest.json (absolute launcher path in the sibling worktree, wrapped by SCRATCH/issue-1248-retry.sh, which re-runs on a launcher exit 75)
EXIT_CODE: 0
Output Summary:
- Queue: 12 launcher exits 75 (machine test-suite lock held by sibling Pester runs) recorded as queue timeouts, not failures; attempt 13 ran the suite.
- Test Suites: 413 passed, 413 total. Tests: 6741 passed, 0 failed, 6741 total (integration lane excluded by the launcher).
- Repo-wide (text-summary): Statements 97.61% (74690/76518), Branches 94.99% (11942/12571), Functions 93.36% (2253/2413), Lines 97.61% (74690/76518).
- Per-file, from extensions/drm-copilot/coverage/lcov.info (LH/LF and BRH/BRF):
  - src/mcp-tools.ts: lines 96.97% (480/495), branches 93.40% (99/106)
  - src/mcp-tool-definitions.ts: lines 100.00% (475/475), branches 100.00% (0/0)
  - src/mcp-repo-automation-tool-definitions.ts: lines 100.00% (438/438), branches 100.00% (0/0)
  - src/repo-automation-tool-names.ts: lines 100.00% (56/56), branches 100.00% (0/0)
  - src/repo-automation-service.ts: lines 100.00% (528/528), branches 94.12% (48/51)
  - src/repo-automation-service-contract.ts: lines 0.00% (0/346), branches 0.00% (0/1) (type and interface declarations; the v8 provider reports no executed line)
  - src/repo-automation-command-registration.ts: lines 100.00% (21/21), branches 100.00% (1/1)
