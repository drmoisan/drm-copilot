# Final QC: Jest extension (P3-T5), pass 1 (FAILED acceptance)

Timestamp: 2026-12-05T03-21
Command: sh SCRATCH/issue-1272-retry-suite.sh final-jest jest-extension --coverage --coverageReporters=lcov --coverageReporters=text-summary --coverageReporters=json-summary (re-runs sh <worktree>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension only on exit 75); per-file figures read by node SCRATCH/issue-1272-jest-figures.mjs from extensions/drm-copilot/coverage/coverage-summary.json and lcov.info
EXIT_CODE: 0
Output Summary:
- Pass type: full
- Tier: CURRENT
- Restart reason: none for this gate (first run after the [P3-T3] restart)
- Trigger files: none
- Duration seconds: 35 (attempt 2; attempt 1 exited 75, TEST_EXECUTION_QUEUE_TIMEOUT, recorded as a queue timeout, not a failure)
- Counts: 433 suites passed of 433; 7125 tests passed, 0 failed. Baseline: 433 suites, 7095 tests, 0 failed.
- Repo-wide (extension): lines 97.68% (77093/78922), branches 95.14% (12380/13012; 632 uncovered), functions 93.66%. Baseline: lines 97.68% (77015/78844), branches 95.14% (12369/13000; 631 uncovered).
- push-down-privacy-guard.ts: lines 100% (277/277), branches 93.33% (42/45), functions 100% (8/8). Baseline: lines 100% (199/199), branches 93.93% (31/33).
- Zero-hit branch records of the guard (lcov BRDA): the two nullish-coalescing operands of the RegExp construction in regexFinds (present at baseline) and the "otherwise kept" arm of lowerPrivacyCodePoint (new; under the U+0130 override no current code point reaches it).
- Result: FAIL. The guard is above 85% line and 75% branch, but its branch ratio drops against the baseline.
- Corrective action: a test that stubs String.prototype.toLowerCase for one code point, and restores it, exercises the "otherwise kept" rule of D3 (task-check.P3-T5 evidence); the final QA loop restarts from [P3-T1].
