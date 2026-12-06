# Final QC: Jest extension (P3-T5), loop pass 3

Timestamp: 2026-12-05T04-09
Command: sh SCRATCH/issue-1272-retry-suite.sh final-jest-p3 jest-extension --coverage --coverageReporters=lcov --coverageReporters=text-summary --coverageReporters=json-summary (re-runs sh <worktree>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension only on exit 75); per-file figures read by node SCRATCH/issue-1272-jest-figures.mjs from extensions/drm-copilot/coverage/coverage-summary.json and lcov.info (rewritten by this run); git diff origin/main...HEAD -- extensions/drm-copilot/jest.push-down-coverage.json; git status --porcelain -- extensions/drm-copilot/jest.push-down-coverage.json
EXIT_CODE: 0
Output Summary:
- Pass type: full
- Tier: CURRENT
- Restart reason: pass 1 (final-qc-jest-extension.2026-12-05T03-21.md) showed a per-file branch drop of push-down-privacy-guard.ts; fixed by the test "keeps a code point whose lowercase is more than one code point" (task-check.P3-T5.2026-12-05T03-21.md); loop restarted from [P3-T1].
- Trigger files: none
- Queue: attempts 1 to 8 exited 75 (TEST_EXECUTION_QUEUE_TIMEOUT, lock held by other worktrees); recorded as queue timeouts, not failures.
- Duration seconds: 88 (attempt 9)
- Counts: 433 suites passed of 433; 7126 tests passed, 0 failed. Baseline (jest-extension-baseline.2026-12-04T12-28.md): 433 suites, 7095 tests, 0 failed.
- Repo-wide (extension): lines 97.68% (77093/78922), branches 95.15% (12382/13013; 631 uncovered), functions 93.66%. Baseline: lines 97.68% (77015/78844), branches 95.14% (12369/13000; 631 uncovered), functions 93.65%. No drop.
- push-down-privacy-guard.ts: lines 100% (277/277), branches 95.65% (44/46), functions 100% (8/8). Baseline: lines 100% (199/199), branches 93.93% (31/33), functions 100% (6/6). At or above 85% line and 75% branch, no drop.
- Changed-line coverage: every line of the file is covered, and the only zero-hit branch records (lcov BRDA) are the two nullish-coalescing operands of the RegExp construction in regexFinds, unchanged since baseline. normalizePrivacyComparableText, lowerPrivacyCodePoint, and the PD5 branch of findPrivacyFindings: 100% lines and 100% branches.
- jest.push-down-coverage.json: merge-base diff empty (0 lines); git status --porcelain lists no change (0 lines).
- Result: PASS.
