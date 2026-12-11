# Task check P1-T4 (AC4 scanner)

Timestamp: 2026-12-11T18-59
Command: npx prettier --check, npx eslint, npx tsc -p ./ --noEmit, npx tsc -p tsconfig.jest.json --noEmit (extensions/drm-harness, changed files); sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension "--testPathPatterns=(legacy-name-mapping|integration-legacy-names|integration-detect-legacy|integration-items|claude-gitignore-merge|push-down-apply|push-down-ci-contract|push-down-ci-legacy-paths|push-down-legacy-conversion)"
EXIT_CODE: 0
Output Summary: prettier 0, eslint 0, tsc 0, tsc (jest config) 0, jest selection exit 0: 11 suites passed, 147 tests passed, 0 failed.

Changed files: extensions/drm-harness/src/lib/push-down/legacy-name-mapping.ts, extensions/drm-harness/test/lib/push-down/legacy-name-mapping.test.ts, extensions/drm-harness/test/lib/push-down-integration/integration-legacy-names.test.ts.
Verified: git grep of EXTERNAL_REFERENCE_EXEMPTIONS finds no match in extensions/drm-harness (matches remain only in historical records under .dev and docs/drm-harness-rename-runbook.md, which are records and outside this plan). FROZEN_IDENTIFIER_EXEMPTIONS lists the 14 unqualified literal spans of rename-mapping.json in table order; the old-slug span carries paths and is excluded. Asserting tests: integration-legacy-names.test.ts (reports uses: line naming the old repository; does not report the current repository) and legacy-name-mapping.test.ts (parity with the mapping). Selection rule: the two files plus every file found by searching extensions/drm-harness for legacy-name-mapping and integration-legacy-names; the others import the symbols and are unchanged. The check is repeated after P1-T7. No defect found.
