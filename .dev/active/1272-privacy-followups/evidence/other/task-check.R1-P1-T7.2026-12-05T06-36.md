# Task Check: R1 P1-T7 (PD5 normalization text)

Timestamp: 2026-12-05T06-36
Plan: remediation-plan.2026-12-05T04-34.md
Command: sh SCRATCH/issue-1272-r1-config-check.sh (non-ASCII count, JSON parse, npx prettier --check config/push-down-privacy-patterns.json); sh SCRATCH/issue-1272-r1-ps-static.sh tests/scripts/ci/PushDownPrivacyScan.Tests.ps1; sh SCRATCH/issue-1272-retry-suite.sh r1-t7-pester pester -TestPath tests/scripts/ci/PushDownPrivacyScan.Tests.ps1 tests/scripts/ci/PushDownPrivacy.RepoGate.Tests.ps1; sh SCRATCH/issue-1272-retry-suite.sh r1-t7-jest jest-extension "--testPathPatterns=test/lib/push-down/push-down-privacy-guard\.test\.ts"
EXIT_CODE: 0
Output Summary:
- Changed files: config/push-down-privacy-patterns.json (PD5 normalization text: step (2) skipped for an unpaired surrogate or U+FFFE; step (3) lowering by U+0130 to U+0069, A to Z to a to z, then the pinned Unicode 17.0 data file push-down-privacy-lowercase.json, keeping a code point the file does not list), tests/scripts/ci/PushDownPrivacyScan.Tests.ps1 ("declares the PD5 normalization" also requires U+FFFE and push-down-privacy-lowercase.json).
- Selection and rule: the contract tests that read config/push-down-privacy-patterns.json (PushDownPrivacyScan.Tests.ps1, PushDownPrivacy.RepoGate.Tests.ps1, push-down-privacy-guard.test.ts).
- Config: 0 non-ASCII lines; JSON parses; prettier --check exit 0 ("All matched files use Prettier code style!").
- Test file: PoshQC format 0 Formatted: lines; PSScriptAnalyzer exit 0, 0 findings.
- Pester selection (attempt 4 after three queue timeouts, 191 s): launcher exit 0; 99 passed, 0 failed, including "does not match any of its own source texts" and "declares the PD5 normalization".
- Jest selection (attempt 2 after one queue timeout, 68 s): launcher exit 0; 72 passed, 0 failed, including "privacy pattern constants > equal config/push-down-privacy-patterns.json".
