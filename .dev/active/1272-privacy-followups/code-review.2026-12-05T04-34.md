# Code Review: privacy-followups (#1272)

**Review Date:** 2026-12-05
**Reviewer:** feature-review agent
**Feature Folder:** `.dev/active/1272-privacy-followups`
**Feature Folder Selection Rule:** named by the caller; matches issue #1272 and the branch name
**Base Branch:** `main` (merge base `19da8dc70f3b196c5fe9d4885634d00ed98ecee8`)
**Head Branch:** `bug/privacy-followups-1272` at `e1b78031004babbbf16011952a3d51f5aecd4ec1`
**Review Type:** Initial review

---

## Executive Summary

The branch delivers the three follow-ups of #1270. It deletes the 17 tracked output files that held home-directory paths and ignores `/testResults.xml` and `/virtual/`; it rewrites the header of `PushDownPrivacy.RepoGate.Tests.ps1` so it states that the gate reads every file on disk under the payload roots; and it replaces the two different PD5 comparisons with one normalization, `normalizePrivacyComparableText` in TypeScript and `ConvertTo-PushDownPrivacyComparableText` in PowerShell, documented in the PD5 `normalization` key of `config/push-down-privacy-patterns.json` and pinned by 11 PD5 vectors and 18 normalization vectors in the shared corpus. I read every production and test hunk, the corpus, the evidence, and the self-review, and I probed both functions in real processes.

**What changed:**
- Item 1: 17 deletions; two root-anchored `.gitignore` entries with an issue comment.
- Item 2: comment-only change in the RepoGate header; gate code unchanged, as recorded in `repo-gate-file-set-decision.2026-12-04T12-46.md`.
- Item 3: explicit trim set (26 code points), NFC skipped for unpaired surrogates, per-code-point lowering with U+0130 mapped to U+0069 and multi-code-point lowercase results kept as the original; ordinal containment of the normalized name in the normalized text.

**Top 3 risks:**
1. Text containing U+FFFE makes .NET `String.Normalize` throw, so the PowerShell scanner and the TypeScript guard report different PD5 results for the same input (F1).
2. Lowering uses each runtime's Unicode case data; Node 26.13.0 lowers 55 code points (Unicode 16 and 17 additions) that .NET keeps, so PD5 diverges for names containing them (F2).
3. The PowerShell normalization is a script-level loop per UTF-16 unit. No production PowerShell caller passes a git user name today, so the cost is not paid in CI; a future publisher-side PowerShell caller would pay it per file.

**PR readiness recommendation:** **No-Go** until F1 and F2 are fixed. F1 is a contained change; F2 needs a choice of how to pin the case data.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Major | `scripts/ci/PushDownPrivacyScan.psm1`, `extensions/drm-copilot/src/lib/push-down/push-down-privacy-guard.ts` | `ConvertTo-PushDownPrivacyComparableText` (the `Normalize(FormC)` call); `normalizePrivacyComparableText` (the `UNPAIRED_SURROGATE` guard) | F1. .NET `String.Normalize` throws `ArgumentException` for any string containing U+FFFE; JavaScript `normalize` does not. The PowerShell guard skips NFC only for unpaired surrogates, so for text with U+FFFE it writes an error record and leaves the text uncomposed (or terminates under `-ErrorAction Stop`), while the TypeScript guard composes it. Name `Ex` U+00E4 `mple Author` against text `written by Exa` U+0308 `mple Author ` U+FFFE: TypeScript reports PD5, PowerShell reports nothing. | Apply one shared rule in both functions: skip NFC when the text holds an unpaired surrogate or U+FFFE (or, more generally, any code point .NET rejects), and state the rule in the PD5 `normalization` text. Add a normalization vector with U+FFFE and a PD5 vector with an NFC name, NFD text, and U+FFFE, run by both suites. | The spec's expected result 3 and the config text require both guards to report the same PD5 result; the self-review states the function has no error path. | Reviewer probe in Node 26.13.0 and PowerShell 7.6.10 on .NET 10.0.15: a sweep of every scalar value through `String.Normalize` rejected exactly U+FFFE; the direct PD5 probe gave `[PD5]` in TypeScript and `[]` plus one error in PowerShell; the control without U+FFFE gave PD5 in both. |
| Minor | `tests/scripts/ci/PushDownPrivacyScan.Tests.ps1` | `It 'declares the PD5 normalization'` | The case reads the PD5 entry by position (`@($script:Document['patterns'])[4]`) rather than by id. | Select the entry whose `id` is `PD5`. | A reorder of the pattern list would make the case read the wrong entry. | Test read. |
| Major | `extensions/drm-copilot/src/lib/push-down/push-down-privacy-guard.ts`, `scripts/ci/PushDownPrivacyScan.psm1` | `lowerPrivacyCodePoint` (`toLowerCase`); the `Rune.ToLowerInvariant` call | F2. Lowering uses each runtime's Unicode case data. Node 26.13.0 (ICU 78.3, Unicode 17, the version CI pins) lowers 55 code points that .NET 10.0.15 on this host keeps: U+1C89, U+A7CB, U+A7CC, U+A7CE, U+A7D2, U+A7D4, U+A7DA, U+A7DC, U+10D50 to U+10D65, U+16EA0 to U+16EB8. Name `Example ` U+10D50 `uthor` against text `written by example ` U+10D70 `uthor`: TypeScript reports PD5, PowerShell reports nothing. The plan's runtime probe checked nine characters only. | Make the lowering independent of runtime data: for example, ship one explicit lowercase mapping (generated once from a pinned Unicode version) that both functions read, or lower only code points whose mapping is in a shared pinned table. If the owner prefers to keep runtime data, record that decision and narrow the config text and the spec expectation to code points whose case data both runtimes share. Add vectors for at least one Unicode 16 or 17 cased letter. | The spec's expected result 3 requires the same PD5 result including non-ASCII names, and the config states the normalization is applied identically. | Reviewer sweep of every scalar value through the bundled TypeScript function and a .NET replica of the PowerShell steps; shipped-function probe of U+1C89, U+A7CB, U+10D50, U+16EA0 and the PD5 case. NFC of single code points agreed everywhere except U+FFFE. |
| Info | `scripts/ci/PushDownPrivacyScan.psm1` | `ConvertTo-PushDownPrivacyComparableText` | The per-code-point loop runs in PowerShell script, which is slow for large texts. | None now; consider a compiled helper only if a PowerShell caller ever passes a git user name. | `Find-PushDownPrivacyFinding` short-circuits before normalizing the text when the name is empty, which is the only production use (the repository gate). | Code read; search for `-GitUserName` callers. |
| Info | `extensions/drm-copilot/test/lib/push-down/push-down-privacy-guard.test.ts` | `keeps a code point whose lowercase is more than one code point` | The case stubs `String.prototype.toLowerCase` globally for one input to reach a branch that no current code point other than the overridden U+0130 takes. | None. | Restored in `finally`; Jest isolates test files in separate module registries and the stub is synchronous. | Test read. |
| Info | `.dev/active/1272-privacy-followups/issue.md`, `spec.md`, `.dev/potential/promoted/2026-12-04-privacy-followups.md` | `Owner:` field and issue URL | The repository owner's public GitHub login appears in the template fields. | None. | Standard template field carried by 895 tracked records on main; not a destination-specific name or a home path. | Reviewer scan of added lines. |

No covered file is at or above 700 logical lines, so no Warning row.

---

## Implementation Audit

### TypeScript implementation audit

#### What changed well

- `normalizePrivacyComparableText` is pure and linear: an explicit trim over code units of a fixed set, NFC behind a surrogate guard, and a per-code-point loop through `for...of`, which iterates code points and yields lone surrogates as single units.
- Lowering one code point at a time avoids the context-sensitive final-sigma rule of `String.prototype.toLowerCase`, so `Σ` lowers to `σ` in every position, matching .NET `Rune.ToLowerInvariant`.
- `findPrivacyFindings` normalizes the text only when the normalized name is non-empty.

#### Type safety and maintainability

- No `any`, no suppression; `ReadonlySet<number>` for the trim set; exported signature `string -> string`.
- `toLowerCase` takes its mappings from the bundled ICU, so the result depends on the Node version (F2).

#### Error handling and logging

- No throw path in TypeScript. The defect is the asymmetric guard relative to .NET (F1).

### PowerShell implementation audit

#### What changed well

- `Test-PushDownPrivacyUnpairedSurrogate` walks pairs with `IsSurrogatePair` and returns on the first lone surrogate.
- Lowering uses `System.Text.Rune` for supplementary-plane code points, so `U+10400` lowers to `U+10428` as in TypeScript.

#### API and safety notes

- Advanced functions with `OutputType`; approved verbs; no executable call.

#### Error handling and logging

- `$trimmed.Normalize([System.Text.NormalizationForm]::FormC)` is not guarded for U+FFFE and has no handler (F1).

---

## Test Quality Audit

The shared corpus drives both suites, and the normalization vectors pin the trim set, the U+0130 override, U+0131, U+00DF, U+1E9E, NFC in both directions, a supplementary-plane code point, and the empty and whitespace-only inputs. The fail-before record shows the new PD5 vectors failing on the merge-base code. The corpus does not contain U+FFFE or any cased letter added in Unicode 16 or 17, so the suites cannot detect F1 or F2.

### Reviewed test and QA artifacts

- `extensions/drm-copilot/test/lib/push-down/push-down-privacy-guard.test.ts` — normalization vectors, unpaired surrogate, multi-code-point stub, PD5 corpus vectors.
- `tests/scripts/ci/PushDownPrivacyScan.Tests.ps1` — the same vectors in Pester, the unpaired-surrogate case, the config `normalization` key.
- `tests/scripts/ci/PushDownPrivacy.RepoGate.Tests.ps1` — header only.
- `.dev/active/1272-privacy-followups/evidence/regression-testing/fail-before.2026-12-04T13-01.md` — fail-before record.
- `.dev/active/1272-privacy-followups/evidence/other/pd5-runtime-probe.2026-12-04T12-58.md` — runtime probe of the specified characters.

### Quality assessment prompts

- **Determinism:** fixed JSON escapes, no I/O.
- **Isolation:** one vector per case.
- **Speed:** sub-second per file.
- **Diagnostics:** exact-equality assertions per named vector.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | ✅ PASS | No credential or token added. |
| No personal data or absolute paths in added files | ✅ PASS | Reviewer scan of all added lines for drive roots, home and user-profile segments, scratchpad paths, the worktree folder name, and non-example email domains: no match; corpus values are synthetic. |
| No unsafe subprocess or command construction | ✅ PASS | No subprocess change; `readGitUserName` unchanged. |
| Input validation at boundaries | ✅ PASS | Null and empty names skip PD5 in both runtimes. |
| Error handling remains explicit | ❌ FAIL | U+FFFE input raises an unhandled .NET exception in the PowerShell normalization (F1). |
| Configuration / path handling is safe | ✅ PASS | Root-anchored ignore entries; `git check-ignore` does not match `sub/testResults.xml`. |
| Generated files and mirrors in step | ✅ PASS | Reviewer `Invoke-HarnessGeneration.ps1 -Check`: no drift; no mirrored or generated path in the diff. |
| No new Python | ✅ PASS | 0 `.py` paths in the diff. |

---

## Research Log

No external research was required. .NET behavior was established by a reviewer probe on the installed runtime rather than by documentation.

---

## Verdict

The branch is well structured and the shared-corpus approach is sound, but the core goal of item 3, the same PD5 result in both guards, does not hold for text containing U+FFFE (F1, with an unhandled exception in PowerShell) or for names containing 55 recently encoded cased letters (F2). Both are autonomous fixes; F2 requires a design choice for pinning the case data. Re-review after the fixes.
