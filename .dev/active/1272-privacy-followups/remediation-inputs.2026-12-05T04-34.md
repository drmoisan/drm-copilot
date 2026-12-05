# Remediation Inputs: privacy-followups (#1272)

Review-Verdict: REMEDIATION_REQUIRED
Remediation-Path: full
Remediation-Mode: design

Reviewed head: e1b78031004babbbf16011952a3d51f5aecd4ec1

Artifacts:
- .dev/active/1272-privacy-followups/policy-audit.2026-12-05T04-34.md
- .dev/active/1272-privacy-followups/code-review.2026-12-05T04-34.md
- .dev/active/1272-privacy-followups/feature-audit.2026-12-05T04-34.md

## Blocking Findings

### F1 - PD5 normalization diverges between runtimes for text containing U+FFFE

Severity: Blocking

Files: `scripts/ci/PushDownPrivacyScan.psm1` (`ConvertTo-PushDownPrivacyComparableText`, the `Normalize(FormC)` call), `extensions/drm-copilot/src/lib/push-down/push-down-privacy-guard.ts` (`normalizePrivacyComparableText`, the NFC guard), `config/push-down-privacy-patterns.json` (PD5 `normalization` text), `tests/fixtures/push-down-privacy/vectors.json`.

Defect: .NET `String.Normalize` throws `ArgumentException` ("String contains invalid Unicode code points") for any string that contains U+FFFE. JavaScript `String.prototype.normalize` does not throw. The PowerShell function skips NFC only when the text holds an unpaired surrogate, so for text with U+FFFE it writes an error record and keeps the uncomposed text (or terminates under `-ErrorAction Stop`), while the TypeScript function composes the text. Reproduction: name `Ex` U+00E4 `mple Author`, text `written by Exa` U+0308 `mple Author ` U+FFFE. TypeScript `findPrivacyFindings` returns PD5; PowerShell `Find-PushDownPrivacyFinding` returns no finding and one error. Without U+FFFE both return PD5. A reviewer sweep of every Unicode scalar value through `String.Normalize` on .NET 10.0.15 rejected only U+FFFE. A chunked sweep through the shipped PowerShell function showed the scope: one U+FFFE in a 4096-code-point chunk left 494 other code points in that chunk (U+F900 to U+FB4E) un-normalized, all different from the TypeScript output.

Required fix:
1. Define one rule in both functions: skip NFC when the text holds an unpaired surrogate or U+FFFE. Implement it in `Test-PushDownPrivacyUnpairedSurrogate` (or a renamed helper) and in the TypeScript guard regular expression, so neither runtime calls NFC on such text and the PowerShell function has no unhandled exception path.
2. Update the PD5 `normalization` text in `config/push-down-privacy-patterns.json`, the module description, and the TSDoc to state the rule.
3. Add to the shared corpus a normalization vector whose input holds `A`, U+0308, and U+FFFE (expected: lowered and uncomposed, U+FFFE kept) and a PD5 vector with an NFC name, an NFD text, and U+FFFE; both suites run them. Record a fail-before for the PowerShell suite.
4. Re-run the task check and phase-gate selection for the two test files, then the final QA loop per the plan.

Remediability: autonomous
Remediability-Evidence: the change is confined to two functions, one config text, and the shared corpus on this branch and needs no external input or decision.
Finding-Scope: contained

### F2 - PD5 lowering depends on each runtime's Unicode case data

Severity: Blocking

Files: `extensions/drm-copilot/src/lib/push-down/push-down-privacy-guard.ts` (`lowerPrivacyCodePoint`, the `toLowerCase` call), `scripts/ci/PushDownPrivacyScan.psm1` (`ConvertTo-PushDownPrivacyComparableText`, the `Rune.ToLowerInvariant` call), `config/push-down-privacy-patterns.json` (PD5 `normalization` text), `tests/fixtures/push-down-privacy/vectors.json`.

Defect: Node 26.13.0, the version CI pins, carries ICU 78.3 and Unicode 17; .NET 10.0.15 on the review host lowers with older Unicode data. A sweep of every scalar value found 55 code points that the TypeScript function lowers and the PowerShell function keeps: U+1C89, U+A7CB, U+A7CC, U+A7CE, U+A7D2, U+A7D4, U+A7DA, U+A7DC, U+10D50 to U+10D65, U+16EA0 to U+16EB8. No code point lowers in .NET only. Reproduction through the shipped functions: name `Example ` U+10D50 `uthor`, text `written by example ` U+10D70 `uthor`; TypeScript returns PD5, PowerShell returns no finding. NFC of single code points agreed for every scalar value except U+FFFE (F1).

Required fix (recommended option first):
1. Remove the runtime dependence of the lowering: generate one explicit lowercase mapping for non-ASCII code points from a pinned Unicode version, store it as tracked data that both functions read (or embed it identically in both with a pin test), and apply it in place of `toLowerCase` and `Rune.ToLowerInvariant`, keeping the U+0130 rule and the one-code-point rule. Keep the data generator out of Python.
2. Alternative, if the owner chooses to keep runtime data: record that decision in the feature folder, and narrow the PD5 `normalization` text, the module and TSDoc text, and the spec's expected result 3 to code points whose case data both runtimes share.
3. Either way, add normalization and PD5 vectors with at least one Unicode 16 or 17 cased letter (for example U+10D50 and U+1C89) that both suites run, and record a fail-before.

Remediability: autonomous
Remediability-Evidence: both options are changes on this branch that need no external service, and the run's autonomous mode allows the executor to take the recommended option and record it.
Finding-Scope: design

## Non-Blocking Notes

- Minor: `PushDownPrivacyScan.Tests.ps1` reads the PD5 entry by position; select it by id while the file is open.
- AC-3 was reverted to unchecked in `spec.md`; check it off when the new vectors pass in both suites. AC-1 stays pending-CI for S9.
