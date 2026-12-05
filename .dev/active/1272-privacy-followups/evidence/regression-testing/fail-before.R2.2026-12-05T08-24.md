# Fail-Before: R2 P1-T2 (expect-fail)

Timestamp: 2026-12-05T08-17
Plan: remediation-plan.2026-12-05T07-21.md
Command: sh SCRATCH/issue-1272-r2-sel.sh r2-t2 tests/scripts/ci/PushDownPrivacyScan.Tests.ps1 'test/lib/push-down/push-down-privacy-(guard|lowercase)\.test\.ts' (launcher `pester -TestPath tests/scripts/ci/PushDownPrivacyScan.Tests.ps1`; launcher `jest-extension --testPathPatterns=<pattern>`; launcher `jest --testPathPatterns=extensions/drm-copilot/<pattern>`; each retried only on exit 75)
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:
- Pester (attempt 1, 143 s): exit 1; shard JUnit 108 tests, 103 passed, 5 failed. The merged `artifacts/pester/pester-junit.xml` was not rewritten by this failed run (it still shows an earlier run of 99 tests), so the counts are read from `artifacts/pester/parallel/shard-1/`.
- jest-extension (attempt 1, 13 s): exit 1; 2 suites, 114 tests, 105 passed, 9 failed.
- root jest (attempt 3 after two queue timeouts, exit 75; 14 s): exit 1; 2 suites, 114 tests, 105 passed, 9 failed (the same 9 cases).
- Every failure is a P1-T2 case named by the plan; every pre-existing case passed.

## Failing Cases, Jest (jest-extension and root jest)

1. `findPrivacyFindings over the shared vector corpus` › vector `pd5-u16-composition-nfc-skipped`
2. vector `pd5-kirat-rai-composition-nfc-skipped`
3. vector `pd5-skip-list-character-with-ordinary-text`
4. vector `pd2-nel-in-segment`
5. `normalizePrivacyComparableText` › normalization vector `u16-composition-nfc-skipped`
6. normalization vector `kirat-rai-pair-nfc-skipped`
7. normalization vector `u16-mark-reorder-nfc-skipped`
8. normalization vector `unassigned-code-point-skips-nfc`
9. `privacy pattern constants` › `exclude exactly the PD5 trim set from the PD2 and PD3 segment class` (the trim-set class assertion; U+0085 is missing from the JavaScript `\s` exclusion)

## Failing Cases, Pester

1. `declares PD1 to PD4 as regex patterns with a source and flags` (failure at the trim-set class assertion: "the PD2 segment class excludes exactly the PD5 trim set", expected 116 characters, actual 110; the empty-flags assertion before it passed)
2. vector `pd5-skip-list-character-with-ordinary-text`
3. vector `pd3-bom-in-segment`
4. normalization vector `unassigned-code-point-skips-nfc`
5. `ConvertFrom-PushDownPrivacyLowercaseData` › `rejects a key with a trailing line feed`

## Other New Cases, Observed Pre-Fix Results

- Jest: `declare empty flags for every regex constant` passed (every shipped `flags` value is empty); `throws for a key with a trailing line feed` (lowercase test) passed (the TypeScript `$` without the `m` flag already rejects it); vectors `pd3-bom-in-segment` and the three `b-witness-*` normalization vectors passed.
- Pester: vectors `pd5-u16-composition-nfc-skipped`, `pd5-kirat-rai-composition-nfc-skipped`, `pd2-nel-in-segment`, normalization vectors `u16-composition-nfc-skipped`, `kirat-rai-pair-nfc-skipped`, `u16-mark-reorder-nfc-skipped`, and the three `b-witness-*` vectors passed; `normalizes the B-witness vectors as the shared corpus expects` passed on .NET 10 on Windows (data 15.1, at or above B 14.0).

## Deviation Recorded (micro-action within P1-T2)

- Pester `Should -BeExactly` and `-ceq` compare strings with a culture-aware comparison that treats canonically equivalent texts as equal (observed: Pester 6.2.0 passes U+00E4 against `a` U+0308). The existing case `ConvertTo-PushDownPrivacyComparableText returns the expected output for normalization vector <Name>` therefore could not fail on an NFC difference, and `unassigned-code-point-skips-nfc` could not fail in Pester as the task's acceptance requires. The case now compares the UTF-16 code units of the actual and expected texts (test helper `Get-TestCodeUnitText`), and the new B-witness case uses the same comparison. Every pre-existing normalization vector passed under the stricter comparison.
