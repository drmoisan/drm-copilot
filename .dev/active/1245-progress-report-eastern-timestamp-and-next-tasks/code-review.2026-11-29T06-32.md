# Code Review: epic-progress-report Eastern timestamp and next steps (#1245)

---

**Review Date:** 2026-11-29
**Reviewer:** feature-review agent
**Feature Folder:** `.dev/active/1245-progress-report-eastern-timestamp-and-next-tasks`
**Feature Folder Selection Rule:** the only active feature folder changed on the branch; its suffix matches issue 1245 in the branch name.
**Base Branch:** `main` (merge base `839a6b2066485d419a3c3be507712f0914bbede3`)
**Head Branch:** `feature/progress-report-eastern-timestamp-and-next-tasks-1245` (`de72cb696beeaa2725911193c9ad044631cf3f8d`)
**Review Type:** Initial review

---

## Executive Summary

The branch changes three production PowerShell scripts of the epic-progress-report skill (+365/-16 lines), the skill document, the four byte-identical bundle copies, and nine Pester files (three new). It adds a US Eastern timestamp as line 1 of every report, renders the Full heading and elapsed text in Eastern time with independent EST/EDT labels, and lists the next two steps of each running feature in a `**Next:**` line and a Full next-steps table. Evidence reviewed: the PR-context summary and appendix, the full production diff, the modified test diffs, the final-QC static and Pester artifacts, the coverage delta, the coverage XML counters, and the executor self-review.

**What changed:**
- `Get-EpicProgressReport.Logic.ps1`: eight pure functions for the built-in Eastern zone, the resolver fallback chain, UTC instant normalisation, Eastern formatting, task-title shortening, plan title extraction, next-step ranking, and the per-feature next-step map.
- `Get-EpicProgressReport.Render.ps1`: `Get-EpicProgressSummary` gains `Timestamp`, `StartEastern`, and `NextStep`; new `Get-EpicProgressNextQualified`, `Get-EpicProgressNextLine`, and `Get-EpicProgressReportLine`; the Full heading, elapsed line, push text, and next-steps table change.
- `Get-EpicProgressReport.ps1`: the zone seam `Get-EpicProgressTimeZone` (the only `FindSystemTimeZoneById` call) and wiring through `Get-EpicProgressReportLine`.

**Top 3 risks:**
1. Host zone data: on a host where `America/New_York` and `Eastern Standard Time` both resolve, the output depends on the host's tz database; the built-in rule covers only the absent case. Accepted by spec D2; CI on the Windows shards and the Linux devcontainer is the outstanding check.
2. Output format change for downstream readers: the TL;DR grows from five to seven lines and the push text gains a prefix; any external consumer that indexes line 0 must adjust. In-repo consumers and contract tests were updated.
3. CI has not run on this head because no PR exists yet; local evidence only.

**PR readiness recommendation:** **Go** — no Blocker or Major finding; every changed production file has 100% changed-line coverage and the full final-QC run has 0 failures.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Warning | `tests/scripts/claude-skills/epic-progress-report/Get-EpicProgressReport.Tests.ps1` | `whole file` | The file has 706 logical lines (699 before the branch), at or above the 700-line advisory tier. | Consider moving the TLDR-mode and Full-mode expectation blocks into a separate test file in a later change. | File-size advisory tier; no gate fails below 801 lines. | `grep -c '' tests/scripts/claude-skills/epic-progress-report/Get-EpicProgressReport.Tests.ps1` returned 706; coverage-delta.2026-11-29T06-20.md |
| Nit | `tests/scripts/claude-skills/epic-progress-report/Get-EpicProgressReport.Tests.ps1` | `line 298` | The test named `prints the five TL;DR lines in TLDR mode` now asserts a line count of 7. The name no longer matches the behavior it verifies. | Rename to describe the seven-line TLDR output when the file is next edited. | Test names document intent; a stale count misleads readers. | Branch diff of the file, hunk at line 298 |
| Info | `.claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.Logic.ps1` | `Resolve-EpicProgressEasternZone, line 287` | The typed catch relies on PowerShell matching the inner exception of a `MethodInvocationException`. The behavior is proven by the wrapped-zone test and the wrapped-other-type propagation test added in `de72cb696`. | None. | Confirms the removal of the separate catch block did not change behavior. | EasternTime suite: 20 tests, 0 failures in `artifacts/pester/pester-junit.xml`; Logic 150 of 150 lines covered |
| Info | `.claude/skills/epic-progress-report/scripts/Get-EpicProgressReport.Render.ps1` | `Get-EpicProgressSummary` | `ConvertTo-EpicProgressUtcInstant` throws for kind `Local`. Both production callers pass UTC values: `Resolve-EpicProgressBaseline` normalises `StartUtc` with `ToUniversalTime()` or `FromUnixTimeSeconds(...).UtcDateTime`, and `Get-EpicProgressUtcNow` returns `[datetime]::UtcNow`. | None. | Confirms the new kind guard cannot fire on the production path. | `Get-EpicProgressReport.State.ps1` lines 410 to 418 |

No Blocker, Major, or Minor findings.

---

## Implementation Audit

### PowerShell implementation audit

#### What changed well

- The single host zone lookup is isolated in `Get-EpicProgressTimeZone`, and the resolver accepts a scriptblock, so all conversion logic is testable without host zone data.
- `Get-EpicProgressNextStep` sorts on an explicit `Rank, Cycle, Index` key instead of relying on sort stability.
- Title maps are keyed by plan file and task id per item, so titles of different items do not mix.
- `Get-EpicProgressNextQualified` is shared by the Next line and the next-steps table, so the two outputs list the same features.
- Formatting uses the invariant culture throughout, verified by the fr-FR tests.

#### API and safety notes

- Every new function is an advanced function with `CmdletBinding`, `OutputType`, and validation attributes.
- `New-EpicProgressEasternZone` carries a justified `PSUseShouldProcessForStateChangingFunctions` suppression; it builds an in-memory object and changes no state.
- No script parameter was added; the new `Get-EpicProgressSummary` parameters are optional with safe defaults.
- Analyzer: 0 findings (final-qc-powershell-static.2026-11-29T06-02.md).

#### Error handling and logging

- Only `TimeZoneNotFoundException` and `InvalidTimeZoneException` are caught; any other exception propagates.
- A `Local` kind instant raises an `ArgumentException` naming the parameter and the reason.
- No logging was added; the report output is the only channel, consistent with the existing script.

---

## Test Quality Audit

The three new test files and six updated files cover every new function. The full final-QC run passed with 0 failures; changed-line coverage is 100% in each production file.

### Reviewed test and QA artifacts

- `tests/scripts/claude-skills/epic-progress-report/Get-EpicProgressReport.EasternTime.Tests.ps1` — 20 tests: kind handling, resolver order and exceptions, DST boundaries, invariant culture, the seam, and AST guards for clock and zone access. 0 failures.
- `tests/scripts/claude-skills/epic-progress-report/Get-EpicProgressReport.NextStep.Tests.ps1` — 23 tests: title rules, ordering fixtures, Next line, table, push text. 0 failures.
- `tests/scripts/claude-skills/epic-progress-report/Get-EpicProgressReport.Normative.Tests.ps1` — 1 data-driven test over spec Tables A, B, C in both modes. 0 failures.
- `.dev/active/1245-progress-report-eastern-timestamp-and-next-tasks/evidence/qa-gates/final-qc-pester-gate.2026-11-29T06-20.md` — full suite, 30603 passed, 0 failed.
- `.dev/active/1245-progress-report-eastern-timestamp-and-next-tasks/evidence/qa-gates/coverage-delta.2026-11-29T06-20.md` — per-file and changed-line coverage against the Phase 0 baseline.

### Quality assessment prompts

- **Determinism:** clock and zone seams are mocked in entry-level tests; unit tests pass the built-in zone; an AST test rejects wall-clock reads in the test files.
- **Isolation:** one case per `It`, named by case id.
- **Speed:** each new file runs in under 2 seconds.
- **Diagnostics:** row-level `-Because` messages identify the failing table row.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | ✅ PASS | Diff inspection: no credential, token, or key. |
| No unsafe subprocess or command construction | ✅ PASS | No new native command; the seam calls a .NET method. |
| Input validation at boundaries | ✅ PASS | Kind guard, `ValidateRange`, `ValidateSet`, `Mandatory`. |
| Error handling remains explicit | ✅ PASS | Typed catches only; propagation tested. |
| Configuration / path handling is safe | ✅ PASS | No new path handling; plan file basenames split on `[\\/]` only for title-map keys. |

---

## Research Log

No external research was required for the review. The feature research is recorded in `research/research.2026-11-28T22-45.md`.

---

## Verdict

The change is ready for the normal PR flow. The findings are one non-blocking file-size Warning, one Nit on a stale test name, and two informational confirmations; none requires remediation before merge. The CI green gate on the PR head remains the outstanding verification.
