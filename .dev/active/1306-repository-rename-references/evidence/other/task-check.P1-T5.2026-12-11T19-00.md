# Task check P1-T5 (AC5 rule V4)

Timestamp: 2026-12-11T19-00
Command: sh SCRATCH/scoped-static.sh <3 changed files> (prettier --check, eslint, tsc -p ./ --noEmit, tsc -p tsconfig.jest.json --noEmit in extensions/drm-harness); sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension "--testPathPatterns=(push-down-integration|push-down-integration-tools)"
EXIT_CODE: 0
Output Summary: prettier 0, eslint 0, tsc 0, tsc (jest config) 0, jest selection exit 0: 20 suites passed, 283 tests passed, 0 failed.

Changed files: extensions/drm-harness/src/lib/push-down-integration/integration-validate-artifacts.ts (HARNESS_REPOSITORY_FORMS = CI_HARNESS_REPOSITORY and toLegacyName(CI_HARNESS_REPOSITORY)); extensions/drm-harness/test/lib/push-down-integration/integration-validate-artifacts.test.ts (accept current via CALLER_TEXT, accept old name, reject unrelated repository); extensions/drm-harness/test/lib/push-down-integration/integration-test-helpers.ts (CALLER_TEXT names the current slug).
Selection rule: asserting tests plus every test importing the helper (integration-detect-legacy, integration-detect, integration-ecosystems, integration-legacy-names, integration-validate, mcp-server.push-down-integration-tools, repo-automation-service-push-down-integration-tools), all matched by the push-down-integration pattern. No defect found.
