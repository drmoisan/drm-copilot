# Task check P1-T3 (AC2 caller rendering)

Timestamp: 2026-12-11T18-58
Command: npx prettier --check, npx eslint, npx tsc -p ./ --noEmit, npx tsc -p tsconfig.jest.json --noEmit (extensions/drm-harness, changed files); sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension "--testPathPatterns=(push-down-ci-workflows|push-down-ci-contract|push-down-harness.ci-workflows|push-down-ci-harness-inputs)"
EXIT_CODE: 0
Output Summary: prettier 0, eslint 0, tsc 0, tsc (jest config) 0, jest selection exit 0: 5 suites passed, 83 tests passed, 0 failed.

Changed files: extensions/drm-harness/src/lib/push-down/push-down-ci-workflows.ts (CI_HARNESS_REPOSITORY is now drmoisan/drm-harness); tests push-down-ci-workflows.test.ts, push-down-ci-contract.test.ts, push-down-harness.ci-workflows.test.ts (updated to the new slug).
Selection rule: tests asserting the changed behavior (the three files) plus the files found by searching extensions/drm-harness/test for CI_HARNESS_REPOSITORY and harness_repository (push-down-ci-harness-inputs.test.ts, push-down-ci-contract.test-helpers.ts, integration-legacy-names.test.ts); those derive from the constant and are unchanged. Remaining old-slug literals under extensions/drm-harness/test are sample data (potential-to-issue, orchestration-handoff, orchestrator-state fixtures) and stay unchanged by the issue constraint. No defect found.
