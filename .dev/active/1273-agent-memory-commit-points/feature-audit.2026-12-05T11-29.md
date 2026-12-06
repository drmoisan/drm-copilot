# Feature Audit: agent-memory-commit-points (#1273)

**Audit Date:** 2026-12-05
**Feature Folder:** `.dev/active/1273-agent-memory-commit-points`
**Base Branch:** `main`
**Head Branch:** `bug/agent-memory-commit-points-1273`
**Work Mode:** `full-bug`
**Audit Type:** Initial acceptance review

---

## Scope and Baseline

- **Base branch:** `main` (`origin/main` at `e06d47f8309d8756d4ecae5523040ad90c0eeaa0` after a fresh fetch)
- **Head branch/commit:** `bug/agent-memory-commit-points-1273` (commit `0f3d15325890d25efeda62f8481f52e55d034768`)
- **Merge base:** `e06d47f8309d8756d4ecae5523040ad90c0eeaa0`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt` (Head SHA equals the reviewed head; range `e06d47f83..0f3d15325`)
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt`
  - Feature evidence: `.dev/active/1273-agent-memory-commit-points/evidence/` (baseline, other, qa-gates, regression-testing)
  - Additional evidence: reviewer real-process probes of the commit check, the stop hook, and `Test-ImplementationCommand` (base against head); `check_quality_tiers`; the harness generator and Codex variant checks; the evidence-location validator; bundle byte comparisons; a privacy scan of added lines; `git merge-tree` against `origin/main` and the branches of issues #1272 and #1274
- **Feature folder used:** `.dev/active/1273-agent-memory-commit-points`
- **Requirements source:** `spec.md` only
- **Work mode resolution note:** `spec.md` and `issue.md` carry `Work Mode: full-bug`, so `spec.md` is the only acceptance-criteria source.
- **Scope note:** the full branch diff against the merge base; no caller narrowing was detected. AC-42 is CI-dependent.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `.dev/active/1273-agent-memory-commit-points/spec.md` — only source (42 checkbox items under `## Acceptance Criteria`)

### Acceptance criteria

The verbatim text of each criterion is in `spec.md`; the labels below are faithful abbreviations.

1. AC-01: `-AdditionalTree` with the declared root makes the three memory staging shapes exempt.
2. AC-02: refused shapes keep today's decision.
3. AC-03: `Get-OrchestrationBookkeepingDeclaredRoot` returns configured, default, or empty roots.
4. AC-04: memory staging allowed in epic scope with merge-in-progress, single-feature without a checkpoint, and a ready item worktree.
5. AC-05: each gate file changes only its index-0 line and gains no line.
6. AC-06: helpers, bookkeeping, review-guard, and docs-only hook files byte-identical in four copies.
7. AC-07: review head stays Current for memory-only changes.
8. AC-08: records-only rule admits memory paths.
9. AC-09: docs-only path rule admits memory paths.
10. AC-10: module and entry point exist with seams and no `PushDownPrivacyScan` import.
11. AC-11: ignored and tracked mode outputs.
12. AC-12: scan always applies the baseline and the pointed pattern file.
13. AC-13: finding exits 3 with path and id only, no staging.
14. AC-14: invalid config or pattern file exits 2.
15. AC-15: parser parity with the push-down pattern file; #1272 files untouched.
16. AC-16: stop hook registered with the five-agent matcher.
17. AC-17: stop hook resolves the worktree and blocks on uncommitted memory.
18. AC-18: stop hook silent in ignored mode, allows on git failure and `stop_hook_active`.
19. AC-19: `AGENT_MEMORY` verdict and `MEMORY_ONLY` aggregate.
20. AC-20: preserve relocates; apply clears only after verification.
21. AC-21: apply refuses without verification.
22. AC-22: planner removal detail names memory paths.
23. AC-23: cleanup changes are bash only; no new Python.
24. AC-24: orchestrate skills define memory commit points in each committing stage.
25. AC-25: memory-only pre-R4 change set is not a remediation candidate.
26. AC-26: epic coordinator commit points on the integration branch.
27. AC-27: parallel coordinator commit points on the plan branch; Run Closing and manifest invariants.
28. AC-28: trunk session uses the `documentationandmemories` branch.
29. AC-29: ignored-mode no-op and privacy halt stated at every commit point.
30. AC-30: additive index pass in the fan-in procedures.
31. AC-31: frozen surface pins updated; no `owner-directives` token in the epic agent.
32. AC-32: Jest case for memory index union; resolver source unchanged.
33. AC-33: no `.gitattributes` union entry.
34. AC-34: agent bodies state the commit duty and target.
35. AC-35: `## Standing Repository Rules` in owner-directives.
36. AC-36: new `agent-memory` rule source renders to three targets.
37. AC-37: generator and Codex variant checks exit 0.
38. AC-38: execution-environment brief bullets and byte-identical copies.
39. AC-39: bundle copies, parity matrix, and pack manifests.
40. AC-40: release note with the destination statement and the config schema; no `config/agent-memory.json` added.
41. AC-41: no personal data, destination-specific name, or absolute host path in committed files.
42. AC-42: full toolchain loop and CI Required Gate green; new-file line coverage at least 85%; no changed-line reduction.

---

## Acceptance Criteria Evaluation

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|-----------|--------|----------|--------------------------|-------|
| 1 | AC-01 | PASS | Rows ME-01 to ME-06 exempt with the declared root; reviewer probe: the three named shapes classify False at the head and True at the base | Bookkeeping suites (Claude and Codex); reviewer `Test-ImplementationCommand` probe | |
| 2 | AC-02 | PASS | Rows ME-11 to ME-21; reviewer probe kept 22 refused shapes classified at the head | Same | `-F` stays allowed only by the existing #1160 leg, as at the base |
| 3 | AC-03 | PASS | Reader cases: valid, absent, invalid, throwing, empty, default seam | Bookkeeping suite | |
| 4 | AC-04 | PASS | EpicFanIn case allows memory staging with merge-in-progress; Classification decision rows; Codex twins | Suites listed in the spec | |
| 5 | AC-05 | PASS | numstat 1/1 for both gate files and both bundle copies; the changed line is the index-0 line | `git diff --numstat` against the merge base | |
| 6 | AC-06 | PASS | `cmp` of `.claude/hooks/` and `.codex/hooks/` copies of the five shared files and of every bundle copy | Reviewer byte comparison | |
| 7 | AC-07 | PASS | ReviewGuard cases; code read of the strictly-longer prefix rule | Pester ReviewGuard suite | |
| 8 | AC-08 | PASS | PullRequest suite cases | Pester | |
| 9 | AC-09 | PASS | Docs-only and MergeExemption cases; bare root rejected | Pester | Cleanup suite fixture adjusted (recorded deviation) |
| 10 | AC-10 | PASS | Files present; no `PushDownPrivacyScan` match under `.claude/lib/agent-memory/` | Grep | |
| 11 | AC-11 | PASS | Suite cases; reviewer real-process probe: ignored JSON and tracked JSON with `paths` and `scan` | Real-process probe in a scratch repository | |
| 12 | AC-12 | PARTIAL | The baseline and pointed patterns apply to every note the check can read (probe: HT1, HT5, and the `git-user-name` pointer pattern found). A note with a non-ASCII file name is not scanned under a Bash-launched `pwsh` and the result is `clean` | Reviewer real-process probe with `café.md` | Code review F2; reverted to unchecked |
| 13 | AC-13 | PARTIAL | For an ASCII-named note: exit 3, path and id only, no matched text (probe). For a non-ASCII-named note with an email address: exit 0 and `result: clean` | Same probe | Code review F2; reverted to unchecked |
| 14 | AC-14 | PASS | Negative cases for config and pattern files | Pester | |
| 15 | AC-15 | PASS | Parity case; #1272 files absent from the diff | `git diff --name-only` | |
| 16 | AC-16 | PASS | Matcher in both `settings.json` copies; registration case; pack manifest lists the hook | Read; Pester; pytest closure test | |
| 17 | AC-17 | PASS | Suite cases; reviewer probe with the scratch repository as session root: exit 2 with `AGENT_MEMORY_UNCOMMITTED: 1 file(s): ...` | Real-process probe | |
| 18 | AC-18 | PASS | Suite cases; probe: `stop_hook_active` true printed the finding and exited 0; this repository (ignored mode) exited 0 with no output | Real-process probe | |
| 19 | AC-19 | PASS | Bats classify and agent-memory cases, including sibling, nested, and case-variant refusals | bats | |
| 20 | AC-20 | PASS | Preserve plan to the integration worktree; verified clear with reset then clean | bats | Verification is by content at the home, not by a manifest record (code review F4, Info) |
| 21 | AC-21 | PASS | Refusal without the memory library and with an absent home | bats | |
| 22 | AC-22 | PASS | Pester case for the planner removal detail | Pester | |
| 23 | AC-23 | PASS | No added `.py` file | `git diff --diff-filter=A --name-only` | |
| 24 | AC-24 | PASS | `## Agent Memory Commit Points` and references at each stage in both orchestrate skills | Read; skill contract suite | |
| 25 | AC-25 | PASS | Pre-R4 sentence in both skills and the ledger Current text | Read | |
| 26 | AC-26 | PASS | Epic skills and the generator check | Read; generator `-Check` | |
| 27 | AC-27 | PASS | Parallel skills; surface contract tests | Read; pytest | |
| 28 | AC-28 | PASS | Orchestrate and cleanup skill text | SkillText suite | |
| 29 | AC-29 | PASS | Ignored no-op and halt sentences in the commit point sequence | Contract suites | |
| 30 | AC-30 | PASS | Fan-in procedure text in epic-plan and epic-orchestrate | Read | |
| 31 | AC-31 | PASS | Pins updated; `owner-directives` count 0 in `.claude/agents/epic-orchestrator.md` | Grep; pytest | |
| 32 | AC-32 | PASS | Jest case; resolver source not in the diff | Jest full run; `git diff --name-only` | |
| 33 | AC-33 | PASS | `.gitattributes` not in the diff | `git diff` | |
| 34 | AC-34 | PASS | Agent sources and native parallel agents state the duty and target | Read; generator `-Check` | |
| 35 | AC-35 | PASS | Section at line 14, after `## Framing (normative)` | Read; contract suite | |
| 36 | AC-36 | PASS | Source and descriptor render to the three targets | Generator `-Check`; frontmatter test | |
| 37 | AC-37 | PASS | Reviewer runs at the head: `harness-generation: no drift`; Codex variant `--check` exit 0 | Commands named | |
| 38 | AC-38 | PASS | Four copies byte-identical | Reviewer byte comparison | |
| 39 | AC-39 | PASS | Bundle copies present and identical; parity matrix entries; pack manifests list the new files | Read; pytest contract tests | |
| 40 | AC-40 | PASS | Destination statement and schema present; `config/agent-memory.json` absent | CHANGELOG read | One sentence misdescribes the cleanup disposition (code review F3, non-blocking) |
| 41 | AC-41 | PASS | Reviewer scan of 6168 added lines: synthetic email and paths only | Added-line scan | |
| 42 | AC-42 | FAIL | Local loop green and coverage thresholds met (new files 100.00%, 94.00%, 92.45%), but the repository contract check `check_quality_tiers` fails with QT008, which the CI quality job runs | Reviewer `check_quality_tiers` run | Code review F1; CI-dependent and unchecked |

---

## Summary

**Overall Feature Readiness:** REMEDIATION REQUIRED

**Criteria summary:**
- **PASS:** 39 criteria
- **PARTIAL:** 2 criteria (AC-12, AC-13)
- **UNVERIFIED:** 0 criteria
- **FAIL:** 1 criterion (AC-42)

**Top gaps preventing PASS:**

1. F1: add the `.claude/lib/agent-memory` entry to `quality-tiers.yml`.
2. F2: decode git output as UTF-8 in the commit check and fail closed on an unreadable listed note.

**Recommended follow-up verification steps:**

1. Run `check_quality_tiers --repo-root <worktree>` and record exit 0.
2. Run the commit check in a real process from a Bash-launched `pwsh` against a scratch repository holding a non-ASCII-named note with a synthetic email; record exit 3 and the finding line.
3. After CI on the PR head is green, check off AC-42 at S9.

---

## Acceptance Criteria Check-off

Per the acceptance-criteria tracking rules:
- Criteria evaluated as **PASS** may be checked off in the authoritative source file(s) if they are represented as markdown checkboxes and are not already checked.
- Criteria evaluated as **PARTIAL**, **FAIL**, or **UNVERIFIED** must remain unchecked.

### AC Status Summary

- Source: `.dev/active/1273-agent-memory-commit-points/spec.md`
- Total AC items: 42
- Checked off (delivered): 39
- Remaining (unchecked): 3
- Items remaining: AC-12 (PARTIAL, F2), AC-13 (PARTIAL, F2), AC-42 (FAIL, F1; CI-dependent)

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `.dev/active/1273-agent-memory-commit-points/spec.md` | 42 | 39 | 3 | Checkbox-backed |

Source-file change made by this review: AC-12 and AC-13 were checked by the executor and are evaluated PARTIAL, so the reviewer changed them from `[x]` to `[ ]` in `spec.md` (uncommitted in the worktree). The 39 PASS items were already checked; no new item was checked. AC-12 and AC-13 are re-checked by the remediation cycle after the F2 fix is verified; AC-42 stays unchecked for the orchestrator at S9.
