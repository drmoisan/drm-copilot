# Task Check: R1 P1-T1 (RD6 vectors and test edits)

Timestamp: 2026-12-05T05-52
Plan: remediation-plan.2026-12-05T04-34.md
Command: sh SCRATCH/issue-1272-r1-ps-static.sh tests/scripts/ci/PushDownPrivacyScan.Tests.ps1; sh SCRATCH/issue-1272-fixture-format.sh; node SCRATCH/issue-1272-escape-fix.mjs tests/fixtures/push-down-privacy/vectors.json; Pester and Jest selections as recorded in evidence/regression-testing/fail-before.R1.2026-12-05T05-52.md
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:
- Changed files: tests/fixtures/push-down-privacy/vectors.json (two vectors, three normalization vectors appended; existing entries unchanged, one separator comma added after each former last entry), tests/scripts/ci/PushDownPrivacyScan.Tests.ps1 (-ErrorAction Stop in the two corpus cases; PD5 selected by id in two schema cases).
- Selection and rule: tests/scripts/ci/PushDownPrivacyScan.Tests.ps1 (the changed test file and a reader of vectors.json) and extensions/drm-copilot/test/lib/push-down/push-down-privacy-guard.test.ts (the other reader of vectors.json).
- Format: PoshQC format check over the test file exit 0, 0 Formatted: lines; prettier --check of vectors.json exit 0 ("All matched files use Prettier code style!"). Lint: PSScriptAnalyzer exit 0, 0 findings. Type check: not applicable (no TypeScript change).
- Fixture: 0 non-ASCII characters (escape-fix reported NON_ASCII 0); JSON parses; 34 vectors and 21 normalization vectors.
- Pester selection: launcher exit 1; 70 passed, 5 failed (the expect-fail cases listed in the fail-before record).
- Jest selection: launcher exit 1; 69 passed, 2 failed (the expect-fail cases listed in the fail-before record).
- No new text matches PD1 to PD4: the Jest run returned exactly ["PD5"] for pd5-added-capital-u10d50 and only PD5 for pd5-nfc-name-nfd-text-noncharacter, so neither new text produced a PD1 to PD4 finding.
