# Feature Audit: privacy-followups (#1272)

**Audit Date:** 2026-12-05
**Feature Folder:** `.dev/active/1272-privacy-followups`
**Base Branch:** `main`
**Head Branch:** `bug/privacy-followups-1272`
**Work Mode:** `full-bug`
**Audit Type:** Re-audit after remediation cycle 2 (R4)

---

## Scope and Baseline

- **Base branch:** `main` (commit `e06d47f8309d8756d4ecae5523040ad90c0eeaa0`; `origin/main` equals the merge base after the branch merged it in `1d98e1619`)
- **Head branch/commit:** `bug/privacy-followups-1272` (commit `1eef84d199ca1dff2331af5e70b630d709a6a755`)
- **Merge base:** `e06d47f8309d8756d4ecae5523040ad90c0eeaa0`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt` (generated 2026-12-05 10:32:02 UTC; Head SHA equals the reviewed head)
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt`
  - Feature evidence: `.dev/active/1272-privacy-followups/evidence/` (baseline, other, qa-gates, regression-testing, remediation-baseline)
  - Additional evidence: the reviewer's independent recomputation of the skip set and cross-runtime probe (`evidence/other/review-cross-runtime-probe.2026-12-05T10-47.md`), the reviewer selection runs (`evidence/qa-gates/review-selection-coverage.2026-12-05T11-07.md`), the generator `-Check`, the evidence-location validator, and a scan of added lines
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
| 1 | AC-1 repro steps produce the expected behavior | PENDING-CI | Locally met. Expected 1: `git ls-files testResults.xml virtual` lists 0 paths; the ignore entries are anchored at the root. Expected 2: the RepoGate header states that the gate reads every file on disk under the payload roots. Expected 3: both F3 reproductions and 14 further designed inputs give equal PD5, PD2, PD3, and PD4 results in both runtimes; the executor sweep shows 0 mismatches across Node 26, Electron, and .NET 10. "All documented environments" includes the `windows-latest` Pester shards, the Node 20 publish jobs, and the Linux Jest leg, which run only in CI. | `git ls-files`; reviewer cross-runtime probe; `nfc-cross-runtime-sweep.R2.2026-12-05T09-38.md` | Stays unchecked; checked off at S9 after CI, where the B-witness case also runs on `windows-latest` |
| 2 | AC-2 regression tests added and passing | PASS | `tests/fixtures/push-down-privacy/vectors.json` (five PD vectors, four normalization vectors, three B-witness vectors added in cycle 2); `PushDownPrivacyScan.Tests.ps1` (`normalizes the B-witness vectors as the shared corpus expects`, the `ConvertFrom-PushDownPrivacyNfcSkipData` Describe, `rejects a key with a trailing line feed`); `push-down-privacy-nfc-skip.test.ts`; generator and guard cases; fail-before for every cycle; cycle 2 gate Jest 285 and Pester 134 passed, 0 failed | `phase-gate.R2-P1.2026-12-05T10-26.md`; `fail-before.R2.2026-12-05T08-24.md` | Already checked |
| 3 | AC-3 edge cases and invalid inputs handled | PASS | Text holding a code point of the skip set, an unpaired surrogate, or U+FFFE skips NFC in both guards; Unicode 16 compositions and reorders, NEL and BOM in path segments, Unicode 15 letters outside the skip set, Hangul jamo, and the U+0130 and U+0131 rules give equal results in both runtimes; each skip-data violation throws with the same prefix in both parsers, and a key-casing variant is rejected by both; the generator refuses a wrong runtime, a missing or wrong-header age source, and a listed-set mismatch | Reviewer probe; gate | Already checked (by P1-T11); confirmed |
| 4 | AC-4 no unintended behavior change outside scope | PASS | Diff limited to the privacy guards, their data files and generator, tests, corpus, config, tsconfig flags, the threshold map, `.gitignore`, the 17 deletions, and feature records; ASCII PD5 results unchanged; the PD2 and PD3 change removes matches only for segments holding a trim-set character; no mirrored or generated harness path changed | `git diff --name-status` against the merge base; generator `-Check` | Already checked |
| 5 | AC-5 logs and telemetry | PASS | Not applicable: the finding shape is unchanged; the generator reports errors to standard error only | Code read | Already checked |
| 6 | AC-6 performance met or waived | PASS | Waived with rationale in `ac-verification.R2.2026-12-05T10-27.md`: one binary search over 748 ranges per code point and linear normalization; data files parsed once at import | AC verification record | Already checked |
| 7 | AC-7 full toolchain pass | PASS | Cycle 2 gate stages 1 to 6 clean in one pass after the restart; reviewer selection runs at head 0 failures | `phase-gate.R2-P1.2026-12-05T10-26.md` | Already checked |
| 8 | AC-8 docs and config references updated | PASS | PD5 `normalization` text names both data files and B; PD2 and PD3 descriptions state the explicit class; module help, TSDoc, and the data-file description state the skip rule | File reads | Already checked |

---

## Summary

**Overall Feature Readiness:** PASS (AC-1 pending-CI)

**Criteria summary:**
- **PASS:** 7 criteria
- **PARTIAL:** 0 criteria
- **UNVERIFIED:** 0 criteria
- **FAIL:** 0 criteria
- **PENDING-CI:** 1 criterion (AC-1)

**Top gaps preventing PASS:**

1. None blocking. AC-1 needs CI on the PR head, including the B-witness case on the `windows-latest` Pester shards.

**Recommended follow-up verification steps:**

1. Open the PR, wait for CI, and confirm that `normalizes the B-witness vectors as the shared corpus expects` passes on the `windows-latest` shards and that the Node 20 publish jobs pass.
2. Check off AC-1 at S9 after the CI green gate.

---

## Acceptance Criteria Check-off

Per the acceptance-criteria tracking rules:
- Criteria evaluated as **PASS** may be checked off in the authoritative source file(s) if they are represented as markdown checkboxes and are not already checked.
- Criteria evaluated as **PARTIAL**, **FAIL**, or **UNVERIFIED** must remain unchecked.

### AC Status Summary

- Source: `.dev/active/1272-privacy-followups/spec.md`
- Total AC items: 8
- Checked off (delivered): 7
- Remaining (unchecked): 1
- Items remaining: AC-1 (Repro steps now produce the expected behavior in all documented environments; pending-CI for S9).

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `.dev/active/1272-privacy-followups/spec.md` | 8 | 7 | 1 | Checkbox-backed; AC-1 pending-CI |

Source-file change made by this review: none. The seven PASS criteria were already checked (AC-3 by P1-T11 of the cycle 2 plan), and AC-1 stays unchecked for the item's orchestrator run to check off at S9.
