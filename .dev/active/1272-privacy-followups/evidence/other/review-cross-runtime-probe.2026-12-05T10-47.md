# Review Cross-Runtime Probe (feature-review R4 re-audit, cycle 2 exit)

Timestamp: 2026-12-05T10-47
Command: node SCRATCH/rv-probe/recompute.cjs (independent recomputation of the NFC skip set from the Unicode 17.0.0 UCD files UnicodeData.txt, DerivedAge.txt, and CompositionExclusions.txt, read as data only from their own new directories under SCRATCH); esbuild bundle of `extensions/drm-copilot/src/lib/push-down/push-down-privacy-guard.ts` and `push-down-privacy-nfc-skip.ts` to SCRATCH/rv-probe/guard.cjs; node SCRATCH/rv-probe/cases.cjs (TypeScript side); pwsh -NoProfile -File SCRATCH/rv-probe/run.ps1 (PowerShell side over `scripts/ci/PushDownPrivacyScan.psm1`)
EXIT_CODE: 0
Output Summary:
- Reviewed head: 1eef84d199ca1dff2331af5e70b630d709a6a755.
- Runtimes: Node v26.13.0 (Unicode 17.0); PowerShell 7.6.10 on .NET 10.0.15, Windows.
- Inputs hashed: module SHA-256 65152b7b06953b8831923d5d6a07577a3d6dd0b61f487570707529a38c7f0250 (equal to the module hash in nfc-cross-runtime-sweep.R2.2026-12-05T09-38.md); push-down-privacy-nfc-skip.json SHA-256 4224d0813ec1dcd00674f2b023e92e6349a32b04f19b22480baefaffc6684677 (equal to the P1-T5 hash); DerivedAge.txt SHA-256 f8ecdf768bdc210f201abd271d9bc587825618a86a7046a8146cc816393f1998 (equal to the recorded age_source_sha256); UnicodeData.txt SHA-256 2e1efc1dcb59c575eedf5ccae60f95229f706ee6d031835247d843c11d96470c; bundle SHA-256 96b37af6900d7d929658895086f1b4f3e90a490a81a05448c1253f0ebca4c954; case file SHA-256 8e1e7e956810b812dc74fddc2fc396c4c555740ed77fd109954e28690cfd02b6.

## 1. Independent recomputation of the skip set

- Method: the RD1 rule computed from the UCD text files only, with no runtime normalization or category data. Cn is every code point outside UnicodeData.txt (First/Last ranges expanded), surrogates excluded. Part (b) is every assigned code point whose DerivedAge is later than 14.0 and that has a canonical decomposition mapping (field 5 without a `<tag>`), a non-zero combining class (field 3), or occurs in a single-level or full canonical decomposition of any code point.
- Result: independent set 814822 code points; committed ranges 814822 code points; 0 code points in either set and not the other.
- Stability check: 0 primary composites with Age later than 14.0 whose two components all have Age 14.0 or earlier and that are not listed in CompositionExclusions.txt. A runtime at 14.0 or later therefore composes no new pair from components outside the skip set.

## 2. Shipped-function probe (16 inputs)

| Case | Purpose | TypeScript findings | PowerShell findings | Normalized text equal |
|---|---|---|---|---|
| f3-repro-todhri | F3 reproduction (U+105C9 against U+105D2 U+0307) | none | none | yes |
| f3-repro-kirat | F3 reproduction (U+16D68 against U+16D67 U+16D67) | none | none | yes |
| new-starter-old-mark-reorder | Age 15.0 letter outside the skip set followed by old marks in non-canonical order | PD5 | PD5 | yes |
| new-starter-old-mark-composed | same letter; composed name against decomposed text | PD5 | PD5 | yes |
| hangul-jamo | precomposed Hangul name against conjoining jamo text | PD5 | PD5 | yes |
| trim-mixed | name wrapped in U+0085, U+0020, U+FEFF, U+3000 | PD5 | PD5 | yes |
| greek-sigma | final sigma; no contextual lowering in either guard | none | none | yes |
| greek-iota-subscript-order | U+0345 (class 240) and U+0301 (class 230) in both orders | PD5 | PD5 | yes |
| age15-letter-in-name | U+11F04 (Kawi, Unicode 15.0) in the name | PD5 | PD5 | yes |
| pd2-nel | PD2 segment holding U+0085 | none | none | yes |
| pd3-bom | PD3 segment holding U+FEFF | none | none | yes |
| pd2-mongolian-vs | PD2 segment holding U+180E (whitespace in older Unicode data) | PD2 | PD2 | yes |
| pd2-zwsp | PD2 segment holding U+200B | PD2 | PD2 | yes |
| pd4-kelvin-noreply | U+212A inside a would-be noreply local part | PD4 | PD4 | yes |
| dotless-i | U+0131 in the name against `i` in the text | none | none | yes |
| capital-dotted-i-nfd | U+0130 in the name against `I` U+0307 in the text | PD5 | PD5 | yes |

- Mismatches: 0 of 16.

## 3. Parser key-casing probe

- A data document whose `ranges` key is spelled `Ranges`, and one whose `schema_version` key is spelled `Schema_Version`: `parsePrivacyNfcSkipData` and `ConvertFrom-PushDownPrivacyNfcSkipData` both throw, with the same messages (`ranges must be a non-empty array.`, `schema_version must be 1.`).

## Result

- No runtime-data divergence was found in PD5 normalization, the PD2 and PD3 segment class, or the PD4 noreply rule. The committed skip set equals the RD1 rule computed independently from the Unicode 17.0.0 UCD files.
- The probe scripts, the downloaded UCD files, the bundle, and the case file stay in SCRATCH and are not committed.
