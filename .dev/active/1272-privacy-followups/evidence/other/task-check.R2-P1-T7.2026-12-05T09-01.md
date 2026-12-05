# Task Check: R2 P1-T7

Timestamp: 2026-12-05T08-50
Plan: remediation-plan.2026-12-05T07-21.md
Command: sh SCRATCH/issue-1272-r2-ps-static.sh scripts/ci/PushDownPrivacyScan.psm1,tests/scripts/ci/PushDownPrivacyScan.Tests.ps1 (passes below); sh SCRATCH/issue-1272-r2-sel.sh r2-t7 tests/scripts/ci/PushDownPrivacyScan.Tests.ps1,tests/scripts/ci/PushDownPrivacy.RepoGate.Tests.ps1 'test/lib/push-down/push-down-privacy-guard\.test\.ts'
EXIT_CODE: 0
Output Summary:
- Changed files: scripts/ci/PushDownPrivacyScan.psm1 (449 lines, under 500) and tests/scripts/ci/PushDownPrivacyScan.Tests.ps1 (437 lines).
- Module changes:
  - Adds and exports `ConvertFrom-PushDownPrivacyNfcSkipData`, which applies the RD3 checks with `\z` anchors and the `push-down privacy NFC skip data:` prefix.
  - Loads push-down-privacy-nfc-skip.json at import into `$script:PrivacyNfcSkipRange`.
  - `Test-PushDownPrivacyNfcSkipped` now also returns true for a code point inside a range. It reads a supplementary code point through `ConvertToUtf32` and searches the ranges by binary search.
  - The `ConvertFrom-PushDownPrivacyLowercaseData` key pattern is anchored with `\z` (RD7).
  - The module `.DESCRIPTION` and the help of `ConvertTo-PushDownPrivacyComparableText` and `Test-PushDownPrivacyNfcSkipped` are updated.
- Test changes: a new Describe `ConvertFrom-PushDownPrivacyNfcSkipData` with:
  - `returns ranges for a valid document`;
  - `rejects <Label>` over the 19 labels of the Jest `parsePrivacyNfcSkipData` violation list;
  - `pins the NFC skip data facts`: the P1-T5 inclusions are in the skip set, the P1-T5 exclusions are outside it, and `unicode_version` is `17.0`.
- Static pass 1:
  - PoshQC format exit 0, 0 files rewritten.
  - PSScriptAnalyzer exit 0 with 1 finding: PSUseSingularNouns on the test helper `Test-NfcSkipRangeHolds`.
  - The helper was renamed `Test-NfcSkipRangeHold`, and the check restarted from step 1.
- Static pass 2 (clean): PoshQC format exit 0, 0 rewritten; PSScriptAnalyzer exit 0, 0 findings; non-ASCII lines 0 in both files.
- Selection and rule: the task's named check, made up of the Pester files PushDownPrivacyScan.Tests.ps1 and PushDownPrivacy.RepoGate.Tests.ps1 and the Jest file push-down-privacy-guard.test.ts.
- Pester (attempt 3, after two queue timeouts with exit 75):
  - Exit 0; merged JUnit has 134 tests, 0 failures, 0 errors.
  - Shard 1 (RepoGate): 5 passed. Shard 2 (scanner suite): 129 passed.
  - Every P1-T2 Pester case passes: `pd5-skip-list-character-with-ordinary-text`, `unassigned-code-point-skips-nfc`, `rejects a key with a trailing line feed`, `pd3-bom-in-segment`, and the trim-set class assertion.
  - Unchanged and passing: `passes an unpaired surrogate through and leaves the text uncomposed`, `normalizes text holding U+FFFE without an error record`, `lowers without runtime case data`, `pins the lowercase data to Unicode 17.0`, and the `Test-PushDownPrivacyNoreplyAddress` cases.
  - scripts/ci/PushDownPrivacyScan.psm1 line coverage: 178 covered, 0 missed (100.00%).
- jest-extension (attempt 3, after two queue timeouts): exit 0, 1 suite, 86 passed.
- Root jest (attempt 1): exit 0, 86 passed.
