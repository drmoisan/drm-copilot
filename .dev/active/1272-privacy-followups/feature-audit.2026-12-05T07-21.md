# Feature Audit: privacy-followups (#1272)

**Audit Date:** 2026-12-05
**Feature Folder:** `.dev/active/1272-privacy-followups`
**Base Branch:** `main`
**Head Branch:** `bug/privacy-followups-1272`
**Work Mode:** `full-bug`
**Audit Type:** Re-audit after remediation cycle 1 (R4)

---

## Scope and Baseline

- **Base branch:** `main` (commit `19da8dc70f3b196c5fe9d4885634d00ed98ecee8`; `origin/main` has not moved since the branch point)
- **Head branch/commit:** `bug/privacy-followups-1272` (commit `ff25aa287b93de161c83a2882686373bee154be8`)
- **Merge base:** `19da8dc70f3b196c5fe9d4885634d00ed98ecee8`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt` (Head SHA equals the reviewed head)
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt`
  - Feature evidence: `.dev/active/1272-privacy-followups/evidence/` (baseline, other, qa-gates, regression-testing, remediation-baseline)
  - Additional evidence: reviewer selection coverage runs (`evidence/qa-gates/review-selection-coverage.2026-12-05T07-21.md`), the cross-runtime probe (`evidence/other/review-cross-runtime-probe.2026-12-05T07-21.md`), the generator `-Check`, the evidence-location validator, and a scan of added lines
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
| 1 | AC-1 repro steps produce the expected behavior | FAIL | Expected 1 met: `git ls-files testResults.xml virtual` lists 0 paths; the ignore entries match at the root only. Expected 2 met: the RepoGate header states that the gate reads every file on disk under the payload roots. Expected 3 met for the F1 and F2 inputs (both runtimes agree) but not met for Unicode 16 compositions: name with U+105C9 against text with U+105D2 U+0307 gives PD5 in TypeScript and no finding in PowerShell (F3). | `git ls-files`; `git check-ignore -v`; reviewer cross-runtime probe | Also CI-dependent; stays unchecked |
| 2 | AC-2 regression tests added and passing | PASS | `PushDownPrivacyScan.Tests.ps1` (corpus vectors, 21 normalization vectors, 15 parse violations, pin case); `push-down-privacy-guard.test.ts`, `push-down-privacy-lowercase.test.ts`, `generate-privacy-lowercase-data.test.ts`; fail-before records for both cycles; reviewer selection runs at head: Jest 109 and Pester 99 passed, 0 failed | `review-selection-coverage.2026-12-05T07-21.md`; `fail-before.R1.2026-12-05T05-52.md` | |
| 3 | AC-3 edge cases and invalid inputs handled | FAIL | U+FFFE, unpaired surrogates, malformed data files, and Unicode 16 and 17 cased letters are handled identically; text holding Unicode 16 compositions or combining classes is normalized differently by the two runtimes (F3) | Reviewer probe | Reverted from `[x]` to `[ ]` by this review |
| 4 | AC-4 no unintended behavior change outside scope | PASS | Diff limited to the privacy guards, their data and generator, tests, corpus, config, tsconfig flags, the threshold map, `.gitignore`, and the 17 deletions; ASCII PD5 results unchanged; no mirrored or generated path changed | `git diff --name-status` against the merge base; generator `-Check` | |
| 5 | AC-5 logs and telemetry | PASS | Not applicable: the finding shape is unchanged; the generator reports errors to standard error only | Code read | |
| 6 | AC-6 performance met or waived | PASS | Waived with rationale in `ac-verification.R1.2026-12-05T06-52.md`: linear passes and one map lookup per code point; the data file is parsed once at import | AC verification record | |
| 7 | AC-7 full toolchain pass | PASS | Remediation gate stages 1 to 6 clean in one pass; reviewer selection runs at head 0 failures | `phase-gate.R1-P1.2026-12-05T06-51.md` | |
| 8 | AC-8 docs and config references updated | PASS | PD5 `normalization` text, module help, TSDoc, and data-file description state the pinned lowering and the U+FFFE rule | File reads | The F3 fix will need the text updated again |

---

## Summary

**Overall Feature Readiness:** FAIL

**Criteria summary:**
- **PASS:** 6 criteria
- **PARTIAL:** 0 criteria
- **UNVERIFIED:** 0 criteria
- **FAIL:** 2 criteria (AC-1 and AC-3 from F3; AC-1 is also CI-dependent)

**Top gaps preventing PASS:**

1. F3: the NFC step uses each runtime's normalization data; Node 26.13.0 and .NET 10.0.15 disagree for 22 Unicode 16 compositions and for marks with Unicode 16 and 17 combining classes, so PD5 diverges.

**Recommended follow-up verification steps:**

1. Remove the runtime dependence of NFC in both guards (a pinned skip list, pinned canonical data, or a recorded narrowing decision) and update the config and documentation text.
2. Add a PD5 vector and a normalization vector with a Unicode 16 composition to the shared corpus, record a fail-before, and re-run the task check and remediation gate.
3. Re-review; check off AC-3 when the vectors pass in both suites, and AC-1 at S9 after CI.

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
- Items remaining: AC-1 (repro steps produce the expected behavior in all documented environments; F3 and pending-CI) and AC-3 (edge cases and invalid inputs handled; F3).

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `.dev/active/1272-privacy-followups/spec.md` | 8 | 6 | 2 | Checkbox-backed |

Source-file change made by this review: AC-3 was changed from `[x]` to `[ ]` because it is evaluated FAIL. The six PASS items were already checked. AC-1 stays unchecked.
