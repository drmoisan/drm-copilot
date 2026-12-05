# Feature Audit: privacy-followups (#1272)

**Audit Date:** 2026-12-05
**Feature Folder:** `.dev/active/1272-privacy-followups`
**Base Branch:** `main`
**Head Branch:** `bug/privacy-followups-1272`
**Work Mode:** `full-bug`
**Audit Type:** Initial acceptance review

---

## Scope and Baseline

- **Base branch:** `main` (commit `19da8dc70f3b196c5fe9d4885634d00ed98ecee8`; `origin/main` has not moved since the branch point)
- **Head branch/commit:** `bug/privacy-followups-1272` (commit `e1b78031004babbbf16011952a3d51f5aecd4ec1`)
- **Merge base:** `19da8dc70f3b196c5fe9d4885634d00ed98ecee8`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt` (Head SHA equals the reviewed head)
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt`
  - Feature evidence: `.dev/active/1272-privacy-followups/evidence/` (baseline, other, qa-gates, regression-testing)
  - Additional evidence: reviewer re-runs of the generator `-Check`, the evidence-location validator, a scan of added lines, a root Jest coverage run (`evidence/qa-gates/review-jest-root.2026-12-05T04-39.md`), and a cross-runtime probe of the two normalization functions
- **Feature folder used:** `.dev/active/1272-privacy-followups`
- **Requirements source:** `spec.md` only
- **Work mode resolution note:** `issue.md` carries `- Work Mode: full-bug`, so `spec.md` is the only acceptance-criteria source.
- **Scope note:** the full branch diff against the merge base; no caller narrowing was detected. AC-1 is CI-dependent.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `.dev/active/1272-privacy-followups/spec.md` — only source (8 checkbox items under `## Acceptance Criteria`)

### Acceptance criteria

1. AC-1: Repro steps now produce the expected behavior in all documented environments.
2. AC-2: Regression test(s) added and passing (list file path and test name).
3. AC-3: Edge cases and invalid inputs are handled with correct errors or fallbacks.
4. AC-4: No unintended behavior changes outside the defined scope.
5. AC-5: Required logs/telemetry updated and validated (if applicable).
6. AC-6: Performance constraints met or explicitly waived with rationale.
7. AC-7: Full toolchain pass completed (format → lint → type-check → test).
8. AC-8: Docs/config references updated to match the new behavior.

The expected behavior referenced by AC-1 is the spec's `Expected` list: (1) no tracked file holds a home-directory path and generated outputs are ignored; (2) the test comment describes the scanned file set; (3) both guards report the same PD5 result for the same text and name, including non-ASCII names.

---

## Acceptance Criteria Evaluation

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|-----------|--------|----------|--------------------------|-------|
| 1 | AC-1 repro steps produce the expected behavior | FAIL | Expected 1 met: `git ls-files testResults.xml virtual` lists 0 paths; ignore entries match at the root. Expected 2 met: the RepoGate header states "every file on disk" and no longer "tracked files only". Expected 3 not met: for an NFC name and NFD text containing U+FFFE, TypeScript reports PD5 and PowerShell reports nothing (F1); for a name containing U+10D50 (one of 55 code points that Node 26.13.0 lowers and .NET keeps), TypeScript reports PD5 and PowerShell reports nothing (F2). | `git ls-files`; `git check-ignore -v`; reviewer Node and PowerShell probe | Also CI-dependent; stays unchecked |
| 2 | AC-2 regression tests added and passing | PASS | `PushDownPrivacyScan.Tests.ps1`: 11 new PD5 vector cases, 18 normalization vector cases, the unpaired-surrogate case, "declares the PD5 normalization"; `push-down-privacy-guard.test.ts`: the same vectors plus the unpaired-surrogate and multi-code-point cases; fail-before record; all pass in the final gates | Final Pester and Jest artifacts; `fail-before.2026-12-04T13-01.md` | |
| 3 | AC-3 edge cases and invalid inputs handled | FAIL | Most edge inputs are covered, but U+FFFE makes .NET `Normalize` throw an unhandled exception in `ConvertTo-PushDownPrivacyComparableText`, and the two runtimes then disagree (F1) | Reviewer probe | Reverted from `[x]` to `[ ]` by this review |
| 4 | AC-4 no unintended behavior change outside scope | PASS | Diff limited to the expected set; ASCII PD5 results unchanged; full suites 0 failures; repository gate passes no user name, so its behavior is unchanged | `git diff --name-status` against the merge base | |
| 5 | AC-5 logs and telemetry | PASS | Not applicable: the finding shape (relative path and pattern id) is unchanged; no log output added | Code read | |
| 6 | AC-6 performance met or waived | PASS | Waived with rationale in the AC verification record: three linear passes; gate durations in line with baselines; the PowerShell loop runs only when a name is supplied | `ac-verification.2026-12-05T04-11.md` | |
| 7 | AC-7 full toolchain pass | PASS | Pass 3 static artifacts clean; Pester, pytest, and Jest 0 failures; no coverage drop | `final-qc-*.2026-12-05T03-21.md` to `04-09.md` | |
| 8 | AC-8 docs and config references updated | PASS | Config PD5 `normalization` key, module description, function help, TSDoc, RepoGate header, `.gitignore` comment | File reads | The config text will need the F1 rule added |

---

## Summary

**Overall Feature Readiness:** FAIL

**Criteria summary:**
- **PASS:** 6 criteria
- **PARTIAL:** 0 criteria
- **UNVERIFIED:** 0 criteria
- **FAIL:** 2 criteria (AC-1 from F1 and F2, AC-3 from F1; AC-1 is also CI-dependent)

**Top gaps preventing PASS:**

1. F1: the PD5 normalization diverges between the PowerShell and TypeScript guards for text containing U+FFFE, and the PowerShell function raises an unhandled .NET exception on that input.
2. F2: the per-code-point lowering uses each runtime's Unicode case data; 55 code points lower in Node 26.13.0 and not in .NET, so PD5 diverges for names containing them.

**Recommended follow-up verification steps:**

1. Fix F1 in both normalization functions with one shared rule, document it in the config, and add a U+FFFE normalization vector and a PD5 vector to the shared corpus.
2. Fix F2 by pinning the lowercase mapping to data both runtimes read (or record a decision that narrows the contract), and add vectors for at least one Unicode 16 or 17 cased letter.
3. Re-review; then check off AC-3 when the vectors pass in both suites, and AC-1 at S9 after CI.

---

## Acceptance Criteria Check-off

Per the acceptance-criteria tracking rules:
- Criteria evaluated as **PASS** may be checked off in the authoritative source file(s) if they are represented as markdown checkboxes and are not already checked.
- Criteria evaluated as **PARTIAL**, **FAIL**, or **UNVERIFIED** must remain unchecked.

### AC Status Summary

- Source: `.dev/active/1272-privacy-followups/spec.md`
- Total AC items: 8
- Checked off (delivered): 6
- Remaining (unchecked): 2
- Items remaining: AC-1 (repro steps produce the expected behavior in all documented environments; F1, F2, and pending-CI) and AC-3 (edge cases and invalid inputs handled; F1).

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `.dev/active/1272-privacy-followups/spec.md` | 8 | 6 | 2 | Checkbox-backed |

Source-file change made by this review: AC-3 was changed from `[x]` to `[ ]` because it is evaluated FAIL. The six PASS items were already checked by the executor. AC-1 stays unchecked.
