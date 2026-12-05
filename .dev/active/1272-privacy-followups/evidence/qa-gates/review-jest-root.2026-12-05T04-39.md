# Review Root Jest Coverage Run (feature-review S7)

Timestamp: 2026-12-05T04-39
Command: sh SCRATCH/rootjest.sh (cd into the worktree, then sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest --coverage --coverageReporters=lcov --coverageReporters=json-summary extensions/drm-copilot/test/lib/push-down/push-down-privacy-guard.test.ts, retried only on exit 75)
EXIT_CODE: 0
Output Summary:
- Purpose: produce the canonical root TypeScript report coverage/lcov.info, which was absent; the extension report extensions/drm-copilot/coverage/lcov.info was written before the head commit e1b780310.
- Run window: 2026-12-05T04-38-15 to 2026-12-05T04-39-49 (clock); attempt 1 exited 0.
- Scope: the intended selection was the changed Jest file, but the test path followed the array option --coverageReporters and was read as a third reporter name. Jest printed "Ran all test suites." and ran the whole root population (436 suites, 7143 tests, 0 failed, 17.54 s). The extra reporter name failed to load and was reported by Jest without failing the run; the lcov and json-summary reporters wrote their output.
- extensions/drm-copilot/src/lib/push-down/push-down-privacy-guard.ts: lines 277/277 (100%), branches 44/46 (95.65%). Equal to final-qc-jest-extension.2026-12-05T04-09.md.
- Repository-wide figures from this run are not used; the repository-wide TypeScript figures come from the final-QC artifact.
- Output files: coverage/lcov.info and coverage/coverage-summary.json at the worktree root (gitignored).
