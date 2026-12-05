# Preflight Fixes

Timestamp: 2026-12-04T11-51
Plan: .dev/active/1272-privacy-followups/plan.2026-12-04T06-32.md
Signal: PREFLIGHT: REVISIONS REQUIRED (one substantive defect returned; see the preflight return)

Each entry is a trivial defect fixed in place in task text. No task was added, removed, or reordered.

1. [P0-T1] | literal-formatting (tool has no check mode) | `Invoke-PoshQCFormat` has no check switch and writes through its `-WriteFile` seam, so a "format check" baseline would repair drift before it was recorded. The task now names a non-writing `-WriteFile` seam and reads the drift count from the `Formatted:` log lines.
2. [P3-T1] | literal-formatting (tool has no check mode) | Same correction as entry 1 for the final PowerShell static stage.
3. [P1-T1] | validator-blind ordering | `git status --porcelain` cannot show "no `.dev/` path" because the task writes `tracked-output-references.<timestamp>.md` under `<FEATURE>/evidence/other/` before the status check. The clause now excludes untracked `<FEATURE>/evidence/` files written by this plan; the intent (no historical `.dev/` record changes) is unchanged.
4. [P1-T2] | asserted command that cannot fail | `git diff origin/main...HEAD` shows nothing for the uncommitted edit, and `git status --porcelain` shows no line content, so "shows only comment lines" was vacuous. The check now diffs the merge base of `origin/main` and `HEAD` against the working tree, which shows committed and uncommitted edits alike.
5. [P1-T3] | test-selection citation | The claim "no test reads the root `.gitignore`" is false: `extensions/drm-copilot/test/package-sync-ci-workflows-script.test.ts` reads it (lines containing `resources/ci-workflows` or `harness-ci`). The Jest union, and the [P1-T1] task-check selection, now name that file, and the appended comment line must not contain either token.
6. [P2-T1] | wording ambiguity | "any differing code point" could be read to include the trim rows, which differ by design (Node `trim` omits U+0085; .NET `Trim` omits U+FEFF). The override rule now applies to lowering rows only.
7. [P2-T3] | non-discriminating test input; implementation trap | The unpaired-surrogate case now uses an unpaired surrogate followed by `a` U+0308 with the decomposed pair expected, so the NFC-skip rule has a failing case in TypeScript, where `normalize("NFC")` does not throw and composes around the surrogate (verified in a scratch probe). The Pester case key for the JSON `input` field must not be `Input` (PowerShell automatic variable).
8. [P2-T4] | non-discriminating test input | The Jest unpaired-surrogate case uses the same input and expected output as entry 7.

Empirical checks run in SCRATCH (no repository file changed by them): Node and .NET per-code-point lowering for U+0049, U+00C4, U+00C5, U+00C9, U+00DF, U+0130, U+0131, U+03A3, U+1E9E agree except U+0130 (Node gives two code points, .NET keeps U+0130), so the planned U+0130 override is required and sufficient; NFC of `a` U+0308 is U+00E4 in both; Node `trim` omits U+0085 and .NET `Trim` omits U+FEFF; .NET `Normalize` throws on an unpaired surrogate. The current guards both miss `pd5-nfc-name-nfd-text`, `pd5-nfd-name-nfc-text`, and an edge-trim name with U+0085 and U+FEFF at opposite ends, so the three named `[expect-fail]` cases fail before the fix in both suites.
