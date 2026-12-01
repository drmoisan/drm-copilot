# Review Coverage Selection Runs (feature review, issue #1248)

Timestamp: 2026-11-29T06-39
Command: from the worktree root, through a scratch `sh` script with an exit-75 retry loop: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest --coverage --coverageReporters=lcov --coverageReporters=text-summary "--testPathPatterns=extensions/drm-copilot/test/(additive-index-|lib/additive-index/|mcp-additive-index-|mcp-handlers/additive-index-|packaging/additive-index-|repo-automation-service-additive-index|mcp-discovery-authority-tool-definitions|mcp-tools[.]workspace-root|mcp-server[.]test|extension[.]test)"`; then `env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py`
EXIT_CODE: 0
Output Summary:
- Reason: the feature-review coverage stop hook reported the root `coverage/lcov.info` absent and `artifacts/python/lcov.info` (06:02:32Z) older than the head commit time (06:13:09Z). No source file changed after the executor's runs; these runs supply the canonical paths only.
- Jest (root config, run 06:35:57Z to 06:36:05Z): 18 suites, 290 tests, 0 failures; no queue timeout. Wrote `coverage/lcov.info`.
- Per-file figures of the 11 new production files equal the final full extension gate exactly: `additive-index-union.ts` 344/346 lines, 74/77 branches; `additive-index-config.ts` 102/102, 33/34; every other new file 100% lines and branches.
- Selection-scoped figures only: `mcp-tools.ts` (387/509) and `repo-automation-service.ts` (237/541) are lower because the selection omits their other suites; the final full gate (`final-qc-jest-coverage.2026-11-29T06-08.md`, 494/509 and 541/541) remains the per-file figure for these modified files. Root totals of this run are not a repo-wide figure.
- pytest (06:36:05Z to 06:36:19Z): 9 passed, 0 failed. Rewrote `artifacts/python/lcov.info`; the branch changes no Python production file, and the repo-wide figure stays that of `final-qc-pytest-coverage.2026-11-29T06-08.md` (98.02% lines, 95.48% branches).
