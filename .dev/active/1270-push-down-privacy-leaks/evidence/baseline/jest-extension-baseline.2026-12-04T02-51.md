# Phase 0 Baseline: Jest (extensions/drm-copilot)

Timestamp: 2026-12-04T02-51
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension --coverage --coverageReporters=json-summary --coverageReporters=text-summary (node run-jest.cjs; normal parallel workers)
EXIT_CODE: 1
Output Summary:
- Pass type: full; Tier: CURRENT; Test Suites 431 passed, 1 failed (432); Tests 7009 passed, 1 failed (7010); 15.65 seconds
- Pre-existing failure (environment-dependent, not caused by this branch): test/lib/validate/orchestration-handoff-materializer-production.test.ts "production independent checkout observation boundary > routes checkout observation through the injected command runner". The test asserts that no recorded git invocation matches the word pattern fetch|ls-remote|pull|push|clone; the recorded invocation embeds the absolute worktree folder, whose name contains the word "push", so the pattern matches. The same test passes in a checkout whose path holds none of those words. Recorded as a baseline failure; the final gate compares against it.
- Repo-wide: statements 97.66 percent (76710/78543); branches 95.11 percent (12305/12937); lines 97.66 percent (76710/78543)
- Per-file (lines; branches) of TypeScript production files the plan edits under extensions/drm-copilot/src/:
  - src/lib/push-down/push-down-apply.ts: 100 percent (211/211); 98.18 percent (54/55)
  - src/lib/push-down/push-down-harness.ts: 100 percent (303/303); 98.46 percent (64/65)
  - src/lib/push-down/push-down-service-call.ts: 100 percent (208/208); 100 percent (22/22)
  - src/repo-automation-service-push-down.ts: 100 percent (233/233); 100 percent (22/22)
  - src/repo-automation-service.ts: 100 percent (541/541); 94.23 percent (49/52)
  - src/lib/push-down/copilot-customizations-engine.ts: 100 percent (314/314); 100 percent (34/34)
  - src/lib/push-down/claude-exclusion-filter.ts: 98.81 percent (333/337); 95.55 percent (43/45)
  - src/lib/new-potential-bug-entry.ts: 97.85 percent (457/467); 87.27 percent (48/55)
  - src/lib/new-potential-bug-entry-service-call.ts: 100 percent (101/101); 100 percent (6/6)
  - src/workflow-command-arguments.ts: 91.46 percent (375/410); 88.40 percent (61/69)
  - src/workflow-command-invocations.ts: 99.24 percent (264/266); 95.45 percent (42/44)
  - src/repo-automation-service-contract.ts: 0 percent (0/351); 0 percent (0/1) (type and interface declarations only)
  - src/mcp-tool-definitions.ts: 100 percent (477/477); no branches
  - src/mcp-repo-automation-tool-definitions.ts: 100 percent (440/440); no branches
  - src/mcp-tool-inputs.ts: 94.91 percent (448/472); 94.73 percent (72/76)
  - src/mcp-handlers/feature-entry-handlers.ts: 71.42 percent (30/42); 100 percent (2/2)
  - src/repo-automation-command-registration-feature-workflows.ts: 100 percent (283/283); 98.14 percent (53/54)
  - src/lib/push-down/push-down-privacy-guard.ts: not present (new file; judged against the thresholds)
- Summary retained at artifacts/p0/jest-coverage-summary.json (gitignored) for the final comparison. The root jest suite is out of scope (no root TypeScript file changes).
