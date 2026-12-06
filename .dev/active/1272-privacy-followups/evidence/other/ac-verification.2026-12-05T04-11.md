# Acceptance Criteria Verification (P3-T6)

Timestamp: 2026-12-05T04-11
Command: git diff --name-status MB (MB = git merge-base origin/main HEAD, equal to origin/main); git status --porcelain --untracked-files=all; sh SCRATCH/issue-1272-ac-scan.sh (runs pwsh -NoProfile -File SCRATCH/issue-1272-ac-scan.ps1); pwsh -NoProfile -File SCRATCH/issue-1272-ac-scan-discrim.ps1
EXIT_CODE: 0
Output Summary:
- Scope: matches the expected set. No path under .dev/active/1270-push-down-privacy-leaks/, extensions/drm-copilot/resources/, .claude/, .agents/, .codex/, or .github/.
- Privacy scan (PD1 to PD4): fileCount 12, addedLineCount 773, matchCount 0, nonSyntheticCount 0 (untracked inputs outside <FEATURE>/evidence/: 0).
- Discrimination check: the same match logic over the 32 corpus vectors returns ids equal to their expected PD1 to PD4 ids for 32 of 32, with counted matches for the 10 positive vectors.
- Criteria: 7 checked (AC-2 to AC-8); AC-1 pending-CI.

## Scope (merge-base diff and porcelain status)

Merge-base diff (`git diff --name-status MB`):

- D: testResults.xml and the 16 files under virtual/ (apply-artifacts-debug/, debug-artifacts/, debug-artifacts-2/, debug-artifacts-3/, each conversion-report.md, mapping-catalog.json, validation-results.json, proposed-tree/AGENTS.md): 17 deletions.
- M: .gitignore, config/push-down-privacy-patterns.json, extensions/drm-copilot/src/lib/push-down/push-down-privacy-guard.ts, extensions/drm-copilot/test/lib/push-down/push-down-privacy-guard.test.ts, scripts/ci/PushDownPrivacyScan.psm1, tests/fixtures/push-down-privacy/vectors.json, tests/scripts/ci/PushDownPrivacy.RepoGate.Tests.ps1, tests/scripts/ci/PushDownPrivacyScan.Tests.ps1.
- A: .dev/potential/promoted/2026-12-04-privacy-followups.md and <FEATURE> files (issue.md, spec.md, the plan, and evidence).

Porcelain status (uncommitted at this point): M on the plan, push-down-privacy-guard.test.ts, and vectors.json (final-QA fixes, all inside the expected set), and ?? on <FEATURE>/evidence/ files only.

## Privacy Scan

- Input (a): the added lines of `git diff -U0 MB -- . ':!.dev/active/1272-privacy-followups/evidence'` (working tree against MB), each line beginning `+` other than `+++`, prefix removed. Input (b): full text of each `??` path outside <FEATURE>/evidence/ (none).
- Method: import scripts/ci/PushDownPrivacyScan.psm1, load config/push-down-privacy-patterns.json through ConvertFrom-PushDownPrivacyPatternText, select PD1 to PD4, call Find-PushDownPrivacyFinding per line without -GitUserName, list each match through the pattern's Regex.Matches, and skip a PD4 match that Test-PushDownPrivacyNoreplyAddress accepts. Allowance: a segment (split on /, \, @, .) equal to example ignoring case, a segment beginning with <, or the domain example.invalid.
- Counts: files 12, added lines 773, matches 0, non-synthetic matches 0.
- Scan-script correction: an earlier unrecorded dry run used `@(Find-PushDownPrivacyFinding ...)`; because the function returns its array with a leading comma, that form wraps the result and no pattern id was read. The discrimination check exposed this (0 of 10 positive vectors detected). The script now assigns the result directly; the discrimination check then detects all 10 positive vectors and matches all 32 expected id sets. The counts above come from the corrected script.

## Criteria

| AC | Criterion | Result | Evidence |
|---|---|---|---|
| AC-1 | Repro steps now produce the expected behavior in all documented environments. | pending-CI | Local: Pester (Windows) and Jest pass every corpus and normalization vector (final-qc-pester.2026-12-05T03-36.md, final-qc-jest-extension.2026-12-05T04-09.md). The ubuntu-latest Jest leg and the CI checkout of the repository gate are verified at S9 by the orchestrator. |
| AC-2 | Regression test(s) added and passing (list file path and test name). | PASS | tests/scripts/ci/PushDownPrivacyScan.Tests.ps1: "returns the expected pattern ids for vector pd5-*" (11 new PD5 vectors), "ConvertTo-PushDownPrivacyComparableText returns the expected output for normalization vector <Name>" (18 vectors), the unpaired-surrogate pass-through case, and "declares the PD5 normalization". extensions/drm-copilot/test/lib/push-down/push-down-privacy-guard.test.ts: the same PD5 vectors, "normalizePrivacyComparableText returns the expected output for normalization vector %s", "passes an unpaired surrogate through and leaves the text uncomposed", and "keeps a code point whose lowercase is more than one code point". Fail-before: fail-before.2026-12-04T13-01.md. All pass in the final gates. |
| AC-3 | Edge cases and invalid inputs are handled with correct errors or fallbacks. | PASS | Corpus vectors cover empty input, whitespace-only names (PD5 skipped), edge trim of U+0085, U+00A0, U+2003, and U+FEFF, internal U+00A0 kept, U+0130, U+0131 distinct, U+00DF not expanded, U+1E9E, a supplementary-plane code point, NFC versus NFD in both directions, and unpaired surrogates; null user name skips PD5 (existing case "skips PD5 for a null user name"). |
| AC-4 | No unintended behavior changes outside the defined scope. | PASS | Scope section above; existing tests named in the plan dispositions pass unchanged (Pester 32651 tests, 0 failures; Jest 7126 tests, 0 failures; pytest 17146 passed, 0 failed); ASCII PD5 results are unchanged. |
| AC-5 | Required logs/telemetry updated and validated (if applicable). | PASS (not applicable) | The finding shape is unchanged: RelativePath and PatternId only, never matched text; no log or telemetry output is added or changed. |
| AC-6 | Performance constraints met or explicitly waived with rationale. | PASS (waived) | Waived with the D3 rationale: the normalization is one trim pass, one NFC pass, and one per-code-point pass, linear in text length; the full gate durations are in line with the baselines. |
| AC-7 | Full toolchain pass completed (format, lint, type-check, test). | PASS | Loop pass 3: final-qc-static-powershell.2026-12-05T03-21.md, final-qc-static-typescript.2026-12-05T03-21.md, final-qc-pester.2026-12-05T03-36.md, final-qc-pytest.2026-12-05T03-55.md, final-qc-jest-extension.2026-12-05T04-09.md; all exit 0 with zero findings and no coverage drop. |
| AC-8 | Docs/config references updated to match the new behavior. | PASS | config/push-down-privacy-patterns.json PD5 `normalization` key (1 occurrence); module .DESCRIPTION and function help in scripts/ci/PushDownPrivacyScan.psm1; guard doc comments; RepoGate .DESCRIPTION now states `every file on disk` (1 match) and no longer states `tracked files only` (0 matches); .gitignore entries /testResults.xml and /virtual/ with a comment line; `git ls-files testResults.xml virtual` lists 0 paths. |
