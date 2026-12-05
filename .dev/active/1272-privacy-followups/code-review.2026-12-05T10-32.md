# Code Review: privacy-followups (#1272)

**Review Date:** 2026-12-05
**Reviewer:** feature-review agent
**Feature Folder:** `.dev/active/1272-privacy-followups`
**Feature Folder Selection Rule:** named by the caller; matches issue #1272 and the branch name
**Base Branch:** `main` (merge base `e06d47f8309d8756d4ecae5523040ad90c0eeaa0`, equal to `origin/main`)
**Head Branch:** `bug/privacy-followups-1272` at `1eef84d199ca1dff2331af5e70b630d709a6a755`
**Review Type:** Re-audit after remediation cycle 2 (R4)

---

## Executive Summary

Cycle 2 addressed F3 of the previous review: the PD5 NFC step depended on each runtime's Unicode normalization data. Both guards now skip NFC for text that holds a code point of a pinned skip set S, stored in `push-down-privacy-nfc-skip.json`. S is every code point unassigned in Unicode 17.0, plus every code point newer than B = 14.0 that has a canonical decomposition, a non-zero combining class, or occurs in a decomposition. Under the Unicode normalization stability policies, a runtime with data at B or later then composes identically, and a B-witness Pester case fails on a runtime whose data is older than B. PD2 and PD3 replace `\s`, whose members differ between JavaScript and .NET, with an explicit class equal to the PD5 trim set. I read every production and test hunk of the full branch diff, the data files, the generator, the corpus, and the cycle 2 evidence. I then tested the fix against the whole divergence class: an independent recomputation of S from the UCD text files, 16 designed inputs run through the shipped functions of both runtimes, and a parser key-casing probe.

**What changed in cycle 2:**
- `push-down-privacy-nfc-skip.ts` (new): an age-source parser, a listed-set check, the S builder behind injected Cn and NFD seams, a serializer, a parser with the same checks as the PowerShell parser, `PRIVACY_NFC_SKIP_RANGES` imported from the JSON file, and a binary-search `holdsNfcSkipCodePoint`.
- `generate-privacy-lowercase-data.ts`: writes both data files. It refuses to write for a runtime that is not Unicode 17.0, a missing or wrong-header age source, or a listed-set mismatch, and it records the SHA-256 of the age source.
- `push-down-privacy-guard.ts` and `PushDownPrivacyScan.psm1`: the skip rule is extended with S, and the PD2 and PD3 sources use the explicit class. The PowerShell side adds `ConvertFrom-PushDownPrivacyNfcSkipData`, loads the ranges at import, and anchors both parsers with `\z`.
- Corpus: five PD vectors, four normalization vectors, and three B-witness vectors. Pester normalization cases now compare UTF-16 code units, because Pester string equality treats canonically equivalent texts as equal.

**Top 3 risks:**
1. Parity on the `windows-latest` Pester shards depends on the .NET normalization data there being at Unicode 14.0 or later. This was not probed locally; the B-witness case checks it in CI (AC-1, pending-CI).
2. Text holding any code point of S anywhere in a file skips NFC for the whole file, so a name and a text in different normalization forms are not matched in such a file. This is the RD1 trade-off accepted by the plan, and it is the same in both guards.
3. The PowerShell module reads both data files from the extension source tree at import, so the module cannot be imported outside this repository layout. The module description states this; no other consumer exists.

**PR readiness recommendation:** **Go**, with AC-1 checked off at S9 after CI.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Info | `scripts/ci/PushDownPrivacyScan.psm1` | `ConvertFrom-PushDownPrivacyPatternText` (`[string]$entry['flags'] -match 'i'`, `$kind -eq 'regex'`) | The pattern-file parser reads `flags` with a case-insensitive substring match and compares `kind` with PowerShell's culture-aware `-eq`. The TypeScript guard does not parse the config at run time: it uses constants that a Jest test pins to the config. A malformed config (for example `flags` of `I`, or a `kind` holding an ignorable code point) could therefore be read differently by the two sides. The shipped config is pinned to empty `flags` in both suites, so no current result changes. | None required now. If the parser is touched again, compare `flags` and `kind` ordinally (`-ceq`, `-cmatch`) and reject unknown flag letters. | Parser hardening for malformed input only; this branch did not introduce the lines. | Code read; empty-flags assertions in `push-down-privacy-guard.test.ts` and `PushDownPrivacyScan.Tests.ps1`. |
| Info | `tests/scripts/ci/PushDownPrivacyScan.Tests.ps1` | `It 'normalizes text holding U+FFFE without an error record'` | The case still uses `Should -BeExactly` on a string with a combining mark. The fail-before record shows that this comparison treats canonically equivalent texts as equal. The case still discriminates its target defect, because applying NFC to U+FFFE text throws under `-ErrorAction Stop`. | Optionally compare through `Get-TestCodeUnitText`, as the normalization cases now do. | Consistency of the comparison method across the Describe. | Test read; `fail-before.R2.2026-12-05T08-24.md` deviation note. |
| Info | `scripts/ci/PushDownPrivacyScan.psm1` | module scope, `$script:PrivacyLowercaseMap`, `$script:PrivacyNfcSkipRange` | The module reads both data files from the extension source tree at import, so a module copy outside this repository fails to import. | None now; revisit if the module is ever pushed down or reused. | The module description records the constraint; no bundle copy or other consumer exists. | Code read; `git ls-files` search for consumers. |
| Info | `.dev/active/1272-privacy-followups/evidence/other/nfc-baseline-probe.R2.2026-12-05T08-12.md` | runtime rows for Node 20, Node 18.0.0, Linux PowerShell, `windows-latest` | Plan P1-T1 asked for the official Node 20 and Node 18.0.0 binaries to be checksum-verified and probed. The executor did not probe them, because the delegation constraint barred executing downloads, and capped B at 14.0 as the plan allows for unprobed runtimes. | None. | The cap only enlarges S, so it cannot break parity on runtimes at 14.0 or later; Node 18.0.0 ships Unicode 14.0 and Node 20 ships Unicode 15 data. | Evidence read. |
| Info | `.dev/active/1272-privacy-followups/issue.md`, `spec.md`, `.dev/potential/promoted/2026-12-04-privacy-followups.md` | `Owner:` field and issue URL | The repository owner's public GitHub login appears in the template fields. | None. | Standard template field; not a destination-specific name or a home path. | Reviewer scan of added lines. |

No covered file is at or above 700 logical lines, so there is no Warning row. The largest changed covered file is `push-down-privacy-nfc-skip.ts` at 486 logical lines.

---

## Implementation Audit

### TypeScript implementation audit

#### What changed well

- `PRIVACY_NFC_SKIP_RANGES` is parsed and validated at import from the bundled JSON, so a malformed data file fails at load time.
- `normalizePrivacyComparableText` checks the structural skip (`NFC_SKIPPED`) and then the pinned ranges on the trimmed text, which is the same text that `Test-PushDownPrivacyNfcSkipped` inspects.
- The S builder takes its runtime data through seams and is tested only through stubs. The generator, not the tests, applies the real data, and only under the Unicode 17.0 pin and the listed-set check against `DerivedAge.txt`.
- The combining-class probe (reordering against U+0334, class 1, and U+0345, class 240) detects every non-zero class. A class of 1 reorders before U+0345, a class of 240 reorders after U+0334, and every other class does both. The reviewer's UCD recomputation confirms the result.
- The PD2 and PD3 sources now spell the excluded class out, and Jest and Pester assert that the class excludes exactly the 26 trim code points.

#### Type safety and maintainability

- No `any` and no suppression; read-only range tuples; parse input typed `unknown` and narrowed.
- Every pipeline step is now runtime-independent or pinned. Trim, length, indexing, containment, surrogate handling, the skip rule, lowering, the PD1 to PD4 classes, the noreply rule, and the JSON reads use no runtime Unicode data. NFC uses runtime data only outside S, where the stability policies fix its result for every runtime at B or later.

#### Error handling and logging

- Every skip-data parse violation throws with the prefix `push-down privacy NFC skip data:`; the generator reports the message and returns 1.

### PowerShell implementation audit

#### What changed well

- `ConvertFrom-PushDownPrivacyNfcSkipData` mirrors the TypeScript checks with `\z` anchors and returns the ranges with the unary comma, so a one-range document is not unrolled.
- `Test-PushDownPrivacyNfcSkipped` walks surrogate pairs with `ConvertToUtf32`, returns on the first lone surrogate or U+FFFE, and binary-searches the ranges per code point, which matches the TypeScript `for...of` and `rangesContain`.
- `ConvertFrom-PushDownPrivacyLowercaseData` now anchors with `\z`, closing the trailing line feed note of the previous review.

#### API and safety notes

- Advanced functions with `OutputType`; approved verbs; the export list adds the new parser.
- PD5 containment uses `IndexOf(..., Ordinal)`. The comparison path uses no culture-aware string operator.

#### Error handling and logging

- `Normalize` is never called on text that .NET rejects; the sweep recorded 0 caught exceptions over every scalar value.

---

## Test Quality Audit

The shared corpus now holds Unicode 16 composition, Kirat Rai pair, Unicode 16 reorder, unassigned, NEL, BOM, and B-witness vectors, and both suites run them. The fail-before record `fail-before.R2.2026-12-05T08-24.md` lists nine Jest and five Pester failures before the fix, each with the expected cause. It also records why the Pester normalization cases had to move to code-unit comparison: the earlier `Should -BeExactly` could not fail on an NFC difference. The B-witness case discriminates by construction: on a runtime older than B, U+0898 and U+1AC1 are unassigned starters that block the U+0323 composition, and U+11938 does not compose. The executor sweep (`nfc-cross-runtime-sweep.R2.2026-12-05T09-38.md`) recorded zero mismatches over seven families on three runtimes, and its module hash equals the reviewed module.

### Reviewed test and QA artifacts

- `extensions/drm-copilot/test/lib/push-down/push-down-privacy-nfc-skip.test.ts` — builder through stub seams, age parser, mismatch check, serializer, RD3 violations, binary-search boundaries, committed data facts.
- `extensions/drm-copilot/test/tools/generate-privacy-lowercase-data.test.ts` — version and age-source refusals, both writes, the age-source SHA-256, default readers.
- `extensions/drm-copilot/test/lib/push-down/push-down-privacy-guard.test.ts` — corpus vectors, normalization vectors, empty flags, trim-set class.
- `tests/scripts/ci/PushDownPrivacyScan.Tests.ps1` — corpus vectors, code-unit normalization cases, the B-witness case, both parsers' violations, pin cases.
- `.dev/active/1272-privacy-followups/evidence/regression-testing/fail-before.R2.2026-12-05T08-24.md`, `.dev/active/1272-privacy-followups/evidence/qa-gates/phase-gate.R2-P1.2026-12-05T10-26.md`, `.dev/active/1272-privacy-followups/evidence/other/nfc-cross-runtime-sweep.R2.2026-12-05T09-38.md`, `.dev/active/1272-privacy-followups/evidence/other/review-cross-runtime-probe.2026-12-05T10-47.md`.

### Quality assessment prompts

- **Determinism:** committed data and stub seams; corpus NFC results hold on every runtime at B or later.
- **Isolation:** one vector or violation per case; `node:fs` mocked per case.
- **Speed:** Pester selection 134 tests in 132 s, including shard start-up.
- **Diagnostics:** code-unit renderings in Pester failures; message-prefix checks.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | ✅ PASS | No credential or token added. |
| No personal data or absolute paths in added files | ✅ PASS | Reviewer scan of all 9146 added lines for PD1 to PD4 matches without an `example` segment or domain, drive roots, `AppData`, scratchpad paths, the worktree folder name, the local account name, and host names: no match. |
| No unsafe subprocess or command construction | ✅ PASS | No subprocess change; the generator reads one argument path and writes two fixed paths derived from its own directory. |
| Input validation at boundaries | ✅ PASS | Both parsers validate both data files at import; the key-casing probe shows both reject the same malformed document. |
| Error handling remains explicit | ✅ PASS | Parse violations throw with fixed prefixes; the generator returns 1 on each refusal. |
| Cross-runtime PD5 parity | ✅ PASS | Skip set equal to the independent UCD derivation; 0 mismatches in 16 reviewer inputs and in the executor sweep; B-witness case for the CI runtime. |
| Generated files and mirrors in step | ✅ PASS | Reviewer `Invoke-HarnessGeneration.ps1 -Check`: no drift; no mirrored or generated harness path in the diff; both data files regenerated with equal hashes in the gate. |
| No new Python | ✅ PASS | 0 `.py` paths in the diff; the generator is TypeScript. |

---

## Research Log

The reviewer read three Unicode 17.0.0 UCD text files (`UnicodeData.txt`, `DerivedAge.txt`, `CompositionExclusions.txt`) from unicode.org as data, each in its own new SCRATCH directory. The `DerivedAge.txt` SHA-256 equals the `age_source_sha256` committed in the data file.

---

## Verdict

F3 is resolved. The skip set equals the RD1 rule computed independently from the UCD, the stability argument holds (no new primary composite is formed only from components at or below B), and no further runtime-data divergence was found in PD5, PD2, PD3, or the PD4 allow rule. The remaining items are informational. AC-1 waits for CI on the PR head, where the B-witness case also checks the `windows-latest` .NET normalization data.
