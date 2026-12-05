# Remediation Inputs: privacy-followups (#1272)

Review-Verdict: REMEDIATION_REQUIRED
Remediation-Path: full
Remediation-Mode: design

Reviewed head: ff25aa287b93de161c83a2882686373bee154be8

Artifacts:
- .dev/active/1272-privacy-followups/policy-audit.2026-12-05T07-21.md
- .dev/active/1272-privacy-followups/code-review.2026-12-05T07-21.md
- .dev/active/1272-privacy-followups/feature-audit.2026-12-05T07-21.md
- .dev/active/1272-privacy-followups/evidence/other/review-cross-runtime-probe.2026-12-05T07-21.md

Prior findings: F1 (U+FFFE NFC divergence) and F2 (runtime lowercase data) of `remediation-inputs.2026-12-05T04-34.md` are resolved at code level; the reproductions agree in both runtimes and a sweep of every scalar value shows no lowering difference.

## Blocking Findings

### F3 - PD5 NFC step depends on each runtime's Unicode normalization data

Severity: Blocking

Files: `extensions/drm-copilot/src/lib/push-down/push-down-privacy-guard.ts` (`normalizePrivacyComparableText`, the `trimmed.normalize("NFC")` call), `scripts/ci/PushDownPrivacyScan.psm1` (`ConvertTo-PushDownPrivacyComparableText`, the `Normalize(FormC)` call), `config/push-down-privacy-patterns.json` (PD5 `normalization` text), `tests/fixtures/push-down-privacy/vectors.json`.

Defect: cycle 1 removed the runtime dependence of the lowering, but NFC still uses the runtime's normalization data. Node 26.13.0 (Unicode 17.0) and .NET 10.0.15 on the review host disagree for characters added in Unicode 16 and 17. Node composes 22 code points from their NFD sequences and .NET leaves them decomposed: U+105C9, U+105E4 (Todhri); U+11383, U+11385, U+1138E, U+11391, U+113C5, U+113C7, U+113C8 (Tulu-Tigalari); U+16121 to U+16128 (Gurung Khema); U+16D68 to U+16D6A (Kirat Rai). The runtimes also order combining marks with combining classes added in Unicode 16 and 17 differently (U+0897 to U+089B, U+1AC1 to U+1ADD, U+1E5EE, U+1E5EF). Reproduction through the shipped functions: name `Example ` U+105C9 `x`, text `written by example ` U+105D2 U+0307 `x`; TypeScript returns PD5, PowerShell returns no finding. The same split occurs for name `Example ` U+16D68 `x` against text `written by example ` U+16D67 U+16D67 `x`. The ASCII control gives PD5 in both. The previous review's NFC sweep passed single code points only, so it could not see composition or reordering differences. The extension's own result also depends on the Node or Electron version that hosts it.

Required fix (recommended option first):
1. Skip NFC in both guards for text holding any code point from a pinned list of code points whose canonical decomposition, composition, or combining class was added after a stated baseline Unicode version (for example 15.0). Generate the list with the existing TypeScript generator under the same version pin, store it in the tracked data file or beside it, validate it in both parsers, and extend `NFC_SKIPPED` and `Test-PushDownPrivacyNfcSkipped` to use it. Keep the generator out of Python.
2. Alternative: pin the Unicode 17.0 canonical data (decompositions, combining classes, composition exclusions) and implement NFC from it in both guards.
3. Alternative, if the owner chooses to keep runtime NFC data: record that decision in the feature folder, and narrow the PD5 `normalization` text, the module and TSDoc text, and the spec's expected result 3 to text whose normalization data both runtimes share.
4. In every option, add to the shared corpus a normalization vector and a PD5 vector with a Unicode 16 composition (for example U+105D2 U+0307 against U+105C9) and one with a reordered Unicode 16 or 17 mark, run by both suites, and record a fail-before for the PowerShell suite. Update the config `normalization` text, the module help, and the TSDoc. Re-run the task checks and one remediation gate over the selection.

Remediability: autonomous
Remediability-Evidence: every option is a change on this branch with no external service, and the run's autonomous mode allows the executor to take the recommended option and record the decision.
Finding-Scope: design

## Non-Blocking Notes

- Minor: `ConvertFrom-PushDownPrivacyLowercaseData` validates keys and values with `-cnotmatch '^[0-9A-F]{4,6}$'`; the .NET `$` also matches before a final line feed, so `"00C0\n"` passes the PowerShell pattern while the TypeScript `CODE_POINT_FORMAT` rejects it. Use `\z` and add the case to both violation lists while the files are open.
- AC-3 was reverted to unchecked in `spec.md`; check it off when the F3 vectors pass in both suites. AC-1 stays pending-CI for S9.
