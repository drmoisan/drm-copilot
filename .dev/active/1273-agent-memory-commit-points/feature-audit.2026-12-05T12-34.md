# Feature Audit: agent-memory-commit-points (#1273)

**Audit Date:** 2026-12-05
**Feature Folder:** `.dev/active/1273-agent-memory-commit-points`
**Base Branch:** `main`
**Head Branch:** `bug/agent-memory-commit-points-1273`
**Work Mode:** `full-bug`
**Audit Type:** Acceptance re-audit after remediation cycle 1

---

## Scope and Baseline

- **Base branch:** `main` (`origin/main` at `8d1e71ce3b8ef7c72499f36fe3d6b798c3b37fda` after a fresh fetch)
- **Head branch/commit:** `bug/agent-memory-commit-points-1273` (commit `f30b8d5361f504e855c7ac17be56d2a689ce3fe8`)
- **Merge base:** `8d1e71ce3b8ef7c72499f36fe3d6b798c3b37fda`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt` (Head SHA equals the reviewed head; range `8d1e71ce3..f30b8d536`)
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt`
  - Feature evidence: `.dev/active/1273-agent-memory-commit-points/evidence/` (baseline, other, qa-gates, regression-testing, remediation-baseline), including the reviewer record `evidence/qa-gates/review-pester-selection.R1.2026-12-05T12-48.md`
  - Additional evidence: reviewer real-process probes of the commit check (non-ASCII note, worktree deletion, locked note, git absent, pointer to the current and the pre-merge canonical pattern file); `check_quality_tiers`; the harness generator and Codex variant checks; the evidence-location validator; bundle and brief hash comparisons; a privacy scan of added lines; numstat equality across the old and new bases; `git merge-tree` against `origin/main`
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
| 1 | AC-01 | PASS | Bookkeeping suites pass in the reviewer selection; no hook file changed after the first review's base-against-head probe | Reviewer Pester selection; `git diff 0f3d15325 f30b8d536 -- .claude/hooks .codex/hooks` (empty) | |
| 2 | AC-02 | PASS | Refusal rows ME-11 to ME-21 pass in the reviewer selection | Same | |
| 3 | AC-03 | PASS | Reader cases pass | Same | |
| 4 | AC-04 | PASS | EpicFanIn and Classification suites and Codex twins pass | Same | |
| 5 | AC-05 | PASS | numstat 1 added, 1 removed for both gate files; the changed line is the index-0 line of `Test-ImplementationCommand` | `git diff --numstat` against the merge base | |
| 6 | AC-06 | PASS | Parity and cross-tree identity suites pass; bundle byte comparison | Reviewer selection; `cmp` | |
| 7 | AC-07 | PASS | ReviewGuard suite passes | Reviewer selection | |
| 8 | AC-08 | PASS | PullRequest suite passes | Reviewer selection | |
| 9 | AC-09 | PASS | Docs-only and MergeExemption suites pass | Reviewer selection | |
| 10 | AC-10 | PASS | Both files present; 0 `PushDownPrivacyScan` matches under `.claude/lib/agent-memory/` | Grep | |
| 11 | AC-11 | PASS | Suite cases; reviewer probe: tracked JSON with `paths` and `scan` | Real-process probe | |
| 12 | AC-12 | PARTIAL | Baseline applied in every probe (HT5 found in `café.md`). A pointer to the current canonical `config/push-down-privacy-patterns.json` is rejected (exit 2, `unknown key 'normalization'`) instead of applied; the pre-merge copy of the same file is applied | Reviewer pointer probe in scratch checkouts | Code review F1; reverted to unchecked |
| 13 | AC-13 | PASS | Suite rows pass; reviewer probe with the default `ibm437` console: exit 3, `AGENT_MEMORY_PRIVACY_FINDING: .claude/agent-memory/ex/café.md HT5`, no matched text in either stream; cycle 1 probe record shows `EXIT_CODE: 3` and the finding line with no host path | Real-process probe; `evidence/qa-gates/probe-non-ascii-note.R1.2026-12-05T12-10.md` | Stays checked |
| 14 | AC-14 | PASS | Negative cases pass; an unknown `extra` entry key is still refused | Reviewer selection | |
| 15 | AC-15 | FAIL | The parity case fails at the head: `Expected $true, because patterns entry 4 has the unknown key 'normalization', but got $false` (`AgentMemoryCommit.Tests.ps1:303`). The #1272 files are not in the branch diff | Reviewer Pester selection (`review-pester-selection.R1.2026-12-05T12-48.md`); `git diff --name-only` | Code review F1; reverted to unchecked |
| 16 | AC-16 | PASS | Registration case passes; matcher in both settings copies | Reviewer selection | |
| 17 | AC-17 | PASS | Stop hook suite passes | Reviewer selection | |
| 18 | AC-18 | PASS | Stop hook suite passes | Reviewer selection | |
| 19 | AC-19 | PASS | bats final-QC run; no bash file changed after it | `final-qc-bats.2026-12-05T11-05.md`; numstat equality | |
| 20 | AC-20 | PASS | Same | Same | |
| 21 | AC-21 | PASS | Same | Same | |
| 22 | AC-22 | PASS | Planner removal suite passes | Reviewer selection | |
| 23 | AC-23 | PASS | No added `.py` file | `git diff --diff-filter=A --name-only` | |
| 24 | AC-24 | PASS | Skill contract suite passes; skill text unchanged since the first review | Reviewer selection; numstat equality | |
| 25 | AC-25 | PASS | Same | Same | |
| 26 | AC-26 | PASS | Same; generator `-Check` no drift | Reviewer generator run | |
| 27 | AC-27 | PASS | Unchanged since the first review; parallel run-closing suite passes | Reviewer selection | |
| 28 | AC-28 | PASS | SkillText suite passes | Reviewer selection | |
| 29 | AC-29 | PASS | Contract suites pass | Reviewer selection | |
| 30 | AC-30 | PASS | Unchanged since the first review | Numstat equality | |
| 31 | AC-31 | PASS | `owner-directives-skill-contract.Tests.ps1` passes; pins unchanged since the final-QC pytest run | Reviewer selection | |
| 32 | AC-32 | PASS | Unchanged since the final-QC Jest run; resolver source not in the diff | `git diff --name-only` | |
| 33 | AC-33 | PASS | `.gitattributes` not in the diff | `git diff` | |
| 34 | AC-34 | PASS | Unchanged since the first review; generator `-Check` no drift | Reviewer generator run | |
| 35 | AC-35 | PASS | Contract suite passes | Reviewer selection | |
| 36 | AC-36 | PASS | Generator `-Check` no drift | Reviewer generator run | |
| 37 | AC-37 | PASS | `harness-generation: no drift` exit 0; Codex variant `--check` exit 0 at the head | Reviewer runs | |
| 38 | AC-38 | PASS | Four brief copies share SHA-256 `0b26b5fd...`; the bullet names both exit 1 causes and the UTF-8 decoding | `sha256sum` | |
| 39 | AC-39 | PASS | 49 byte-identical bundle pairs; no file added by cycle 1 | `cmp` | |
| 40 | AC-40 | PASS | Destination statement and schema present; the disposition sentence is corrected; no destination name; `config/agent-memory.json` absent | CHANGELOG read; `git diff --name-only` | |
| 41 | AC-41 | PASS | Reviewer scan of added lines: synthetic values only; cycle 1 records use `SCRATCH` and placeholder tokens | Added-line scan | |
| 42 | AC-42 | FAIL | Coverage thresholds met (new files 100.00%, 97.30%, 92.45%; every changed line covered), `check_quality_tiers` exit 0, but the unit stage fails at the head (AC-15 parity case) | Reviewer Pester selection | Code review F1; CI-dependent and unchecked |

---

## Summary

**Overall Feature Readiness:** REMEDIATION REQUIRED

**Criteria summary:**
- **PASS:** 39 criteria
- **PARTIAL:** 1 criterion (AC-12)
- **UNVERIFIED:** 0 criteria
- **FAIL:** 2 criteria (AC-15, AC-42)

**Top gaps preventing PASS:**

1. F1: accept the `normalization` entry key in `ConvertFrom-AgentMemoryPatternText` so the canonical pattern file parses again.

**Recommended follow-up verification steps:**

1. Re-run `AgentMemoryCommit.Tests.ps1` and the branch Pester selection through the launcher at the new head; the AC-15 parity case passes.
2. Repeat the pointer probe: a checkout pointing `config/agent-memory.json` at the current canonical file exits 0 with `pattern_source` `baseline+config/push-down-privacy-patterns.json`.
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
- Items remaining: AC-12 (PARTIAL, F1), AC-15 (FAIL, F1), AC-42 (FAIL, F1; CI-dependent)

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `.dev/active/1273-agent-memory-commit-points/spec.md` | 42 | 39 | 3 | Checkbox-backed |

Source-file change made by this review: AC-12 and AC-15 were checked at the reviewed head and are evaluated PARTIAL and FAIL, so the reviewer changed them from `[x]` to `[ ]` in `spec.md` (uncommitted in the worktree). AC-13 was re-verified after R2 and stays checked. The other 38 PASS items were already checked; no new item was checked. AC-12 and AC-15 are re-checked by the remediation cycle after the F1 fix is verified; AC-42 stays unchecked for the orchestrator at S9.
