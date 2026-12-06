# Fail-Before: remediation R1 vectors (P1-T1)

Timestamp: 2026-12-05T05-52
Plan: remediation-plan.2026-12-05T04-34.md
Command: sh SCRATCH/issue-1272-retry-suite.sh r1-t1-pester pester -TestPath tests/scripts/ci/PushDownPrivacyScan.Tests.ps1; sh SCRATCH/issue-1272-retry-suite.sh r1-t1-jest jest-extension "--testPathPatterns=test/lib/push-down/push-down-privacy-guard\.test\.ts" (both through the test-execution launcher; the retry wrapper re-runs only on exit 75)
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:
- State: the RD6 vectors added to tests/fixtures/push-down-privacy/vectors.json and the PushDownPrivacyScan.Tests.ps1 edits of P1-T1 applied; no production file changed.
- Pester run (attempt 5 after four queue timeouts, exit 75 each; start 2026-12-05T05-28, 113 s): launcher EXIT 1; 70 passed, 5 failed.
  - FAIL (confirmed, named in the plan): returns the expected pattern ids for vector pd5-nfc-name-nfd-text-noncharacter (ArgumentException from String.Normalize under -ErrorAction Stop).
  - FAIL (confirmed, named in the plan): returns the expected pattern ids for vector pd5-added-capital-u10d50 (expected PD5, received none; .NET does not lower U+10D50).
  - FAIL (confirmed, named in the plan): ConvertTo-PushDownPrivacyComparableText returns the expected output for normalization vector noncharacter-skips-nfc (ArgumentException: String contains invalid Unicode code points).
  - FAIL (observed): ConvertTo-PushDownPrivacyComparableText returns the expected output for normalization vector added-capital-u1c89-lowered (U+1C89 kept; .NET case data predates it).
  - FAIL (observed): ConvertTo-PushDownPrivacyComparableText returns the expected output for normalization vector added-capital-u10d50-lowered (U+10D50 kept).
  - Every pre-existing case passed, including the two PD5 schema cases that now select PD5 by id.
- Jest run (attempt 14 after thirteen queue timeouts; start 2026-12-05T05-51, 62 s): launcher EXIT 1; 1 suite; 69 passed, 2 failed, 71 total.
  - FAIL (confirmed, named in the plan): findPrivacyFindings over the shared vector corpus > returns the expected pattern ids for vector pd5-nfc-name-nfd-text-noncharacter (expected [], received ["PD5"]; NFC composed the text).
  - FAIL (confirmed, named in the plan): normalizePrivacyComparableText > normalizePrivacyComparableText returns the expected output for normalization vector noncharacter-skips-nfc (NFC composed A and U+0308).
  - PASS (observed): vector pd5-added-capital-u10d50, normalization vectors added-capital-u1c89-lowered and added-capital-u10d50-lowered (Node 26.13.0 carries Unicode 17 case data).
  - Every pre-existing case passed.
- The queue timeouts were caused by a full Pester suite of another worktree holding the machine test-suite lock; they are recorded as queue timeouts, not failures.
