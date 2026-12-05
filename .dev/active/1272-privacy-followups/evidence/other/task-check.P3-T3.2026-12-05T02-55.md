# Task Check: P3-T3 coverage fix (final QA loop restart)

Timestamp: 2026-12-05T02-55
Command: sh SCRATCH/issue-1272-fixture-format.sh; sh SCRATCH/issue-1272-retry-suite.sh tc-p3t3-pester pester -TestPath <worktree>/tests/scripts/ci/PushDownPrivacyScan.Tests.ps1 <worktree>/tests/scripts/ci/PushDownPrivacy.RepoGate.Tests.ps1; sh SCRATCH/issue-1272-retry-suite.sh tc-p3t3-jest jest-extension test/lib/push-down/push-down-privacy-guard.test.ts test/lib/push-down/push-down-apply.test.ts test/lib/push-down/push-down-service-call.test.ts test/lib/push-down/push-down-harness.test.ts claude-customizations.test.ts codex-agents-customizations.test.ts copilot-customizations-engine.test.ts
EXIT_CODE: 0
Output Summary:
- Cause: the first full Pester gate of [P3-T3] showed scripts/ci/PushDownPrivacyScan.psm1 at 95.74% against a 100.00% baseline; no corpus vector held a supplementary-plane code point, so the valid surrogate-pair paths were not run.
- Changed file: tests/fixtures/push-down-privacy/vectors.json (one normalization vector, supplementary-code-point-lowered: input U+10400, expected U+10428, written as JSON \u escapes; the file stays ASCII, 0 non-ASCII characters). No production file changed.
- Pre-edit probe (SCRATCH/issue-1272-supp-probe.sh): Node toLowerCase of U+10400 yields the single code point U+10428; .NET Rune.ToLowerInvariant yields U+10428; NFC leaves U+10400 unchanged in both. Result: agree.
- Selection and rule: tests that read the changed fixture (the [P2-T5] union): Pester PushDownPrivacyScan.Tests.ps1 and PushDownPrivacy.RepoGate.Tests.ps1; Jest the seven files named in [P2-T4].
- Format: npx prettier --check on the fixture, exit 0 ("All matched files use Prettier code style!"); JSON parse exit 0. Lint and type check: not applicable to a JSON fixture.
- Pester selection: exit 0; JUnit 75 tests, 0 failures (74 before the change; the new case "returns the expected output for normalization vector supplementary-code-point-lowered" passes). Diagnostic coverage of the selection run (not gate evidence): PushDownPrivacyScan.psm1 94 of 94 lines.
- Jest selection: attempt 1 exit 75 (queue timeout, not a failure); attempt 2 exit 0; 8 suites, 174 tests passed, 0 failed (173 before the change).
