# Phase 0 baseline: jest-extension (tree without the draft)

Timestamp: 2026-12-11T18-44
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension --coverage --coverageReporters=json-summary --coverageReporters=text-summary
EXIT_CODE: 0
Output Summary: Test Suites 450 passed, 450 total; Tests 7375 passed, 0 failed, 7375 total; run time 17.2 s. Repo-wide coverage: lines 97.73% (79198/81031), branches 95.25% (12722/13356), statements 97.73%, functions 93.71%. Tier CURRENT. Pass type: full.

## Per-file coverage of the plan's Jest file set (from coverage-summary.json)

| File | Line % | Branch % |
|---|---|---|
| src/lib/push-down/legacy-name-mapping.ts | 100 | 94.11 |
| src/lib/push-down/push-down-ci-workflows.ts | 100 | 97.46 |
| src/lib/push-down-integration/integration-validate-artifacts.ts | 100 | 93.24 |
