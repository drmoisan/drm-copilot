# Remediation Inputs: privacy-followups (#1272)

Review-Verdict: PASS

Reviewed head: 1eef84d199ca1dff2331af5e70b630d709a6a755

Artifacts:
- .dev/active/1272-privacy-followups/policy-audit.2026-12-05T10-32.md
- .dev/active/1272-privacy-followups/code-review.2026-12-05T10-32.md
- .dev/active/1272-privacy-followups/feature-audit.2026-12-05T10-32.md
- .dev/active/1272-privacy-followups/evidence/other/review-cross-runtime-probe.2026-12-05T10-47.md
- .dev/active/1272-privacy-followups/evidence/qa-gates/review-selection-coverage.2026-12-05T11-07.md

Prior finding: F3 of `remediation-inputs.2026-12-05T07-21.md` (PD5 NFC step depends on each runtime's normalization data) is resolved. The committed skip set equals the RD1 rule recomputed independently from the Unicode 17.0.0 UCD text files, both F3 reproductions agree in both runtimes, and the reviewer probe found no further runtime-data divergence in PD5, PD2, PD3, or the PD4 allow rule. Both non-blocking notes of that file are closed: the PowerShell parsers anchor with `\z`, and AC-3 is checked after the new vectors passed in both suites.

## Findings

None. This review records no finding that requires remediation.

## Non-Blocking Notes

- Info: `ConvertFrom-PushDownPrivacyPatternText` reads `flags` with a case-insensitive `-match 'i'` and compares `kind` with culture-aware `-eq`; only a malformed config could be read differently from the pinned TypeScript constants. Optional hardening if the parser is touched again.
- Info: `normalizes text holding U+FFFE without an error record` still compares with `Should -BeExactly`; it discriminates through the throw path, and a code-unit comparison would match the rest of the Describe.
- AC-1 is pending-CI, not a finding: it is checked off at S9 after CI on the PR head, where the B-witness Pester case also checks the `windows-latest` .NET normalization data.
