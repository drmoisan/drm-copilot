# Task Check: R2 P1-T2

Timestamp: 2026-12-05T08-17
Plan: remediation-plan.2026-12-05T07-21.md
Command: sh SCRATCH/issue-1272-r2-ps-static.sh tests/scripts/ci/PushDownPrivacyScan.Tests.ps1; sh SCRATCH/issue-1272-r2-ts-task-static.sh test/lib/push-down/push-down-privacy-guard.test.ts test/lib/push-down/push-down-privacy-lowercase.test.ts; sh SCRATCH/issue-1272-r2-root-format-check.sh tests/fixtures/push-down-privacy/vectors.json; sh SCRATCH/issue-1272-r2-sel.sh r2-t2 (selection below)
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:
- Changed files: tests/fixtures/push-down-privacy/vectors.json (12 entries added, no existing line changed; ASCII only), tests/scripts/ci/PushDownPrivacyScan.Tests.ps1, extensions/drm-copilot/test/lib/push-down/push-down-privacy-guard.test.ts, extensions/drm-copilot/test/lib/push-down/push-down-privacy-lowercase.test.ts.
- Static: PoshQC format check exit 0 (Formatted: 0); PSScriptAnalyzer exit 0 (0 findings); extension Prettier check exit 0 before and after the write pass (both files unchanged); ESLint exit 0; tsc -p ./ exit 0; tsc -p tsconfig.jest.json exit 0; root Prettier check of the fixture exit 0. Non-ASCII lines in the edited files: 0.
- Selection and rule: the mirrored or importing tests of each changed file. Pester: tests/scripts/ci/PushDownPrivacyScan.Tests.ps1 (changed, and reads the fixture). Jest: test/lib/push-down/push-down-privacy-guard.test.ts (changed, and reads the fixture) and push-down-privacy-lowercase.test.ts (changed), in jest-extension and root jest.
- Results: the expect-fail run recorded in evidence/regression-testing/fail-before.R2.2026-12-05T08-24.md: Pester exit 1 (5 expected failures), jest-extension exit 1 (9 expected failures), root jest exit 1 (the same 9); no pre-existing case failed.
