# Preflight fixes (round 2)

Timestamp: 2026-11-28T23-46
Plan: .dev/active/1245-progress-report-eastern-timestamp-and-next-tasks/plan.2026-11-28T17-43.md

Each fix edits task text or preamble only. No task was added, removed, or reordered. The round-1 record `preflight-fixes.2026-11-28T23-33.md` is unchanged, and its five fixes were confirmed present in the plan.

## Fix 1: [P1-T1] and [P2-T1], culture of the D4 invariant-culture tests

- Defect class: validator-blind; an assertion that cannot fail on some hosts, corrected without changing what is asserted.
- Finding: both D4 tests set the culture to `de-DE`. Under ICU globalization `de-DE` prints the abbreviated January as `Jan.`, but under NLS globalization it prints `Jan`, which equals the invariant text. On an NLS host a culture-dependent implementation would therefore pass both tests.
- Change: both tests now use `fr-FR`, whose abbreviated January is `janv.` under both ICU and NLS. The test names now read `under fr-FR (D4)`. The asserted invariant values (`2027-01-15 12:00 ET (EST)`, `12:00 ET (EST)`, `Jan 15`, `status at 12:00 ET (EST), Jan 15`, `since 09:00 ET (EST).`) are unchanged. The [P1-T1] acceptance text names the fr-FR test.

## Fix 2: [P2-T1], rationale of the Full heading culture test

- Defect class: prose correction; the assertion is unchanged.
- Finding: the rationale stated that the test fails when Render formats "the heading day or the elapsed clock" with the current culture. The elapsed clock `HH:mm` holds no month name and prints the same text under either culture, so only the heading-day clause can fail.
- Change: the rationale now states that a Render edit that formats the heading day with the current culture fails, because `fr-FR` prints `janv.`.

## Fix 3: [P3-T1], expect-fail evidence artifact

- Defect class: evidence location; conformance with `## Expect-Fail Test Tasks` of the atomic-plan-contract skill.
- Finding: [P3-T1] carries the `[expect-fail]` tag but named the EF-1 failure only in its task-check artifact under `evidence/other/`. The contract requires an auditable artifact under `evidence/regression-testing/` for every `[expect-fail]` task.
- Change: the [P3-T1] acceptance also records a new `FEATURE/evidence/regression-testing/expect-fail-bundle-mirror.<timestamp>.md` with `Timestamp:`, `Command:`, `EXIT_CODE:`, `Output Summary:`, and the statement that [P3-T2] makes EF-1 pass. This is the same artifact form as [P1-T1].

## Fix 4: Pre-Mortem and Test Plan, culture wording

- Defect class: prose consistency with Fix 1.
- Change: the `Test isolation` and `CI-only behavior` bullets and the Test Plan `Unit` bullet now name the fr-FR tests. The `CI-only behavior` bullet states that `janv.` differs from the invariant `Jan` under both ICU and NLS, in place of the statement that the tests rely on ICU culture data.
