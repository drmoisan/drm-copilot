# Review Cross-Runtime Probe of the PD5 Normalization (feature-review R4 re-audit)

Timestamp: 2026-12-05T07-21
Command: esbuild bundle of extensions/drm-copilot/src/lib/push-down/push-down-privacy-guard.ts (head ff25aa287) run in Node 26.13.0 (ICU 78.3, Unicode 17.0); scripts/ci/PushDownPrivacyScan.psm1 (same head) imported in PowerShell 7.6.10 on .NET 10.0.15 (Windows); both called with the same inputs, passed as UTF-16 code-unit arrays; outputs compared code unit by code unit (node SCRATCH/cmp.cjs)
EXIT_CODE: 0
Output Summary:
- Inputs: 13800 normalization inputs and 6 PD5 inputs. Sweep A: every scalar value except surrogates and U+FFFE, in 2048-code-point chunks between sentinel letters (539 chunks). Sweep B: every code point whose NFD differs from itself under Node, passed in NFD form between sentinel letters (13253 inputs). Targeted: the F1 and F2 reproductions, U+1C89, U+10D50, and the U+F900 to U+FB4E chunk followed by U+FFFE.
- F1 re-probe: name Ex U+00E4 mple Author, text written by Exa U+0308 mple Author U+FFFE: no finding in both runtimes; no error record in PowerShell. The U+F900 to U+FB4E chunk with U+FFFE normalizes identically in both runtimes. Resolved.
- F2 re-probe: name Example U+10D50 uthor, text written by example U+10D70 uthor: PD5 in both runtimes; U+1C89 and U+10D50 lower identically. Sweep A shows no lowering difference for any scalar value. Resolved.
- New divergence (NFC data): 25 inputs differ, all from Unicode NFC data of the runtimes, none from lowering.
  - Canonical composition of Unicode 16 sequences: Node composes and .NET keeps the decomposed sequence for 22 code points: U+105C9, U+105E4 (Todhri); U+11383, U+11385, U+1138E, U+11391, U+113C5, U+113C7, U+113C8 (Tulu-Tigalari); U+16121 to U+16128 (Gurung Khema); U+16D68 to U+16D6A (Kirat Rai).
  - Canonical reordering by combining classes added in Unicode 16 and 17: chunks starting at U+0800 (U+0897 to U+089B), U+1800 (U+1AC1 to U+1ADD), U+16001, U+16801, and U+1E001 (U+1E5EE, U+1E5EF) order marks differently.
  - PD5 reproduction: name Example U+105C9 x, text written by example U+105D2 U+0307 x gives PD5 in TypeScript and no finding in PowerShell; name Example U+16D68 x, text written by example U+16D67 U+16D67 x gives the same split. The ASCII control gives PD5 in both.
