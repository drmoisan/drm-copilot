# Final QA Gate: Jest Extension (P3-T4)

Timestamp: 2026-12-10T17-53
Command: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension --coverage --coverageReporters=json-summary --coverageReporters=text-summary --coverageReporters=lcov
EXIT_CODE: 0
Pass type: full
Tier: CURRENT
Restart reason: none (first pass of the final QA loop)
Trigger files: none (not a restart)
Duration seconds: 13.41 (Jest run time; started 2026-12-10T17-52-58, finished 2026-12-10T17-53-17)
Output Summary:
- An earlier invocation at 2026-12-10T17-51-08 exited 75 (`TEST_EXECUTION_QUEUE_TIMEOUT`, machine lock held by a Pester suite of another worktree) and ran no test. The gate was re-run after the holder exited; this artifact records the re-run.
- `Test Suites: 450 passed, 450 total`; `Tests: 7375 passed, 7375 total`. Failures: 0. Baseline (`jest-extension-baseline.2026-12-10T16-29.md`): 450 suites, 7375 tests, 0 failures.
- Repository coverage: lines 79198 of 81031 = 97.73%; branches 12722 of 13356 = 95.25% (identical to the baseline).
- Per-file coverage of the three in-scope TypeScript files (baseline values in parentheses):
  - `src/lib/push-down/legacy-name-mapping.ts`: lines 167 of 167 = 100% (100%); branches 16 of 17 = 94.11% (94.11%).
  - `src/lib/push-down-integration/integration-legacy-names.ts`: lines 262 of 262 = 100% (100%); branches 60 of 61 = 98.36% (98.36%).
  - `src/migrate-development-docs-cli.ts`: lines 138 of 143 = 96.5% (96.5%); branches 39 of 41 = 95.12% (95.12%).
- No per-file drop; each file meets 85% line and 75% branch coverage.
