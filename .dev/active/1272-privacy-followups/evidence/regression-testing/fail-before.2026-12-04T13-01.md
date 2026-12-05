# Fail-Before: PD5 Normalization Vectors (P2-T2, expect-fail)

Timestamp: 2026-12-04T13-01
Command: sh <worktree>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <worktree>/tests/scripts/ci/PushDownPrivacyScan.Tests.ps1; sh <worktree>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension test/lib/push-down/push-down-privacy-guard.test.ts
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:
- State: tests/fixtures/push-down-privacy/vectors.json extended with 11 PD5 vectors and a 17-entry normalization_vectors array; production code unchanged (scripts/ci/PushDownPrivacyScan.psm1 and push-down-privacy-guard.ts are at the merge-base state). The suites do not yet read normalization_vectors.
- Fixture checks: 0 non-ASCII bytes (every non-ASCII character is a JSON \u escape); the diff against the merge base removes 0 lines, so the existing 21 vectors are unchanged; Prettier --check passes after the format step.
- Pester (shard exit 1; 45 passed, 5 failed). Failing cases:
  - returns the expected pattern ids for vector pd5-nfc-name-nfd-text
  - returns the expected pattern ids for vector pd5-nfd-name-nfc-text
  - returns the expected pattern ids for vector pd5-dotted-capital-i
  - returns the expected pattern ids for vector pd5-capital-sharp-s
  - returns the expected pattern ids for vector pd5-edge-trim-nel-bom
- Jest (exit 1; 42 passed, 4 failed). Failing cases:
  - returns the expected pattern ids for vector pd5-nfc-name-nfd-text
  - returns the expected pattern ids for vector pd5-nfd-name-nfc-text
  - returns the expected pattern ids for vector pd5-dotted-capital-i
  - returns the expected pattern ids for vector pd5-edge-trim-nel-bom
- Required confirmations: pd5-nfc-name-nfd-text, pd5-nfd-name-nfc-text, and pd5-edge-trim-nel-bom fail in both suites (confirmed).
- Other new vectors, observed pre-fix: pd5-non-ascii-case, pd5-dotless-i-distinct, pd5-sharp-s-not-expanded, pd5-nbsp-trimmed, pd5-internal-nbsp-distinct, and pd5-whitespace-only-skipped pass in both suites; pd5-capital-sharp-s passes in Jest and fails in Pester (the two guards disagree on it before the fix).
- PD1 to PD4: no new vector reports a PD1 to PD4 id in either suite (every new vector whose expectation is empty or PD5 alone either passed or failed only on the PD5 result).
