# Feature Audit: epic-child-resume-after-abnormal-stop (#1274)

**Audit Date:** 2026-12-05
**Feature Folder:** `.dev/active/1274-epic-child-resume-after-abnormal-stop`
**Base Branch:** `main`
**Head Branch:** `bug/epic-child-resume-1274`
**Work Mode:** `full-bug`
**Audit Type:** Initial acceptance review

---

## Scope and Baseline

- **Base branch:** `main` (commit `e06d47f8309d8756d4ecae5523040ad90c0eeaa0`; `origin/main` equals the merge base after the branch merged it)
- **Head branch/commit:** `bug/epic-child-resume-1274` (commit `a94909c044f5320408a20f75f502600042e66fb7`)
- **Merge base:** `e06d47f8309d8756d4ecae5523040ad90c0eeaa0`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt` (Head SHA equals the reviewed head)
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt`
  - Feature evidence: `.dev/active/1274-epic-child-resume-after-abnormal-stop/evidence/` (baseline, other, qa-gates)
  - Additional evidence: reviewer real-process probes of the branch gate and recovery entry point against a scratch coordinator and child worktree, a throwaway-repository `git add` probe, three mutants through the parallel launcher, a parse of `artifacts/pester/powershell-coverage.xml`, the tier-classification CLI, the evidence-location validator, bundle `cmp`, and a privacy scan of added lines
- **Feature folder used:** `.dev/active/1274-epic-child-resume-after-abnormal-stop`
- **Requirements source:** `spec.md` only
- **Work mode resolution note:** `issue.md` carries `- Work Mode: full-bug`, so `spec.md` is the only acceptance-criteria source; the checkboxes under `## Test Strategy` are not criteria.
- **Scope note:** the full branch diff against the merge base; no caller narrowing was detected. Three criteria are CI-dependent and are evaluated as pending-CI.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `.dev/active/1274-epic-child-resume-after-abnormal-stop/spec.md` — only source (28 checkbox items under `## Acceptance Criteria`)

### Acceptance criteria

The verbatim text of each criterion is in `spec.md`; the labels below are faithful abbreviations.

1. BC-1 to BC-5: a bound subagent targeting its recorded child's live worktree is admitted by the step-aside.
2. BC-6: a bound call is denied with the single-feature text when the child checkpoint is not ready.
3. BC-7: every refusal case keeps today's verdict and deny text byte for byte.
4. BC-8: the transcript reader is not invoked unless the verdict is `target-mixed` and `agent_id` is present.
5. CR-1 to CR-4: checkpoint read, record selection, worktree resolution by branch, path list.
6. CR-5: privacy scan ids, allowances, exit 3, no matched text, no receipt.
7. CR-6 to CR-8: receipt schema without absolute paths, `wip(` subject, add, commit `-F`, and push lines in order.
8. CR-9: entry point maps outcomes to the exit-code table.
9. RL-1 to RL-8: the leg admits the exact add and commit and denies every listed deviation.
10. RL-10: failure suffix; not-applicable keeps today's text.
11. RL-11 and PA-1: parallel coordinator root not affected.
12. SH-1 to SH-3: branch-labelled owner pass-down resolution among duplicates.
13. SH-4: resume prompt with a `branch:` label resolves the child's stop.
14. GD-4: progress-report rendering variants.
15. Interrupted-child scenario suite.
16. TC-1 to TC-4: executor task-commit paragraph and generated outputs.
17. TC-5 and TC-6: orchestrate section and unchanged #1273 sections.
18. GD-1 to GD-3: rule documentation, generated outputs, orchestrate recording section, vocabulary unchanged.
19. Resume procedure text in `epic-run`, the new skill, and `parallel-orchestrate`.
20. Execution-environment brief bullet and byte-identical copies.
21. Mirrors, `core.json`, parity-matrix entry, generator and push-down checks.
22. Gate file line budget and no excluded file changed.
23. Privacy of committed files.
24. Coverage of new and edited files.
25. Full local toolchain pass.
26. Pending-CI: CI on the PR head is green, including the Linux hook-suite job.
27. Pending-CI: CI file-size check.
28. Pending-CI: push-down manifest dependency-closure check.

---

## Acceptance Criteria Evaluation

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|-----------|--------|----------|--------------------------|-------|
| 1 | BC-1 to BC-5 | PASS | BoundChild bound Edit and bound add rows; reviewer real-process probe: bound Edit allowed with a real transcript at `<session>/subagents/agent-abc.jsonl` | `sh <SCRATCH>/gate.sh p_edit_bound.json` from the scratch coordinator | Transcript layout confirmed on this host |
| 2 | BC-6 | PASS | BoundChild row denies with the single-feature text when the child checkpoint is not ready | Suite read; `pester-final` 0 failed | |
| 3 | BC-7 | PASS | One refusal row per case in both suites; real-process unbound and wrong-`agent_id` Edits denied with today's `target-mixed` text | Reviewer probes `p_edit_unbound`, `p_edit_bound_wrongagent` | Mutant removing the branch comparison killed |
| 4 | BC-8 | PASS | BoundChild rows assert the reader seam is not invoked; code checks verdict and `agent_id` before the candidate and prompt reads | Code read; suite read | |
| 5 | CR-1 to CR-4 | PASS | Module rows per code; real-process plan resolved the child by branch and excluded `.claude/agent-memory/` | `sh <SCRATCH>/recover.sh` | Listing is correct; the add built from it fails for staged deletions and renames (criterion 7) |
| 6 | CR-5 | PASS | Ids `HT1` to `HT6` equal the bash `ids=(...)`; patterns are case-insensitive translations of the bash patterns; allowance and exit-3 rows | Bash library read; suite read | |
| 7 | CR-6 to CR-8 | PARTIAL | Receipt and message hold no absolute path (real-process read); lines printed in order. The printed add exits 128 for a staged deletion or rename source (F1), and the unquoted `-C` and `-F` values break on a path with a space (F2) | Reviewer real-process probe and throwaway `git add` probe | Code review F1, F2; reviewer unchecked this item |
| 8 | CR-9 | PASS | Entry-point rows map every outcome; real-process run exit 0 with three lines | `sh <SCRATCH>/recover.sh` | Uncovered line is the process `exit` |
| 9 | RL-1 to RL-8 | PASS | Gate rows per code; real-process exact add allowed, missing-path add denied `PATHS_MISMATCH`, commit with a mismatched index denied `INDEX_MISMATCH` | Reviewer probes | Mutant removing the index binding killed |
| 10 | RL-10 | PASS | Suffix ` Child recovery leg not applied: CHILD_RECOVERY_<CODE>: <detail>` asserted and reproduced | Reviewer probe output | |
| 11 | RL-11 and PA-1 | PASS | Parallel-root rows in both suites | Suite read | |
| 12 | SH-1 to SH-3 | PASS | Three-worktree rows resolve with the branch and stay ambiguous without it; callers pass `$probe.Branch` from `branch_name` for `features[]` and `items[]` | Diff read; suite read | Info note on records whose branch is checked out nowhere |
| 13 | SH-4 | PASS | Target suite row with a `branch:` label among duplicates | Suite read | |
| 14 | GD-4 | PASS | Rows for both rendered variants and plain `policy_hold` for absent, non-object, and empty `reason_code` | Suite read | |
| 15 | Interrupted-child scenario | PASS | Seven rows compose unbound denial, bound admission, plan, admitted add and commit, single-checkpoint resolution | Suite read; `pester-final` | Scenario porcelain holds only ` M` and `??` entries |
| 16 | TC-1 to TC-4 | PASS | Paragraph directly after the `[expect-fail]` paragraph; `## Toolchain Commands` unchanged; six Codex variants and the Claude agent regenerated and byte-identical to bundles | Diff read; generator checks; `cmp` | |
| 17 | TC-5 and TC-6 | PASS | Both orchestrate trees append the section in one hunk at the end; no other hunk | `git diff` hunk headers | |
| 18 | GD-1 to GD-3 | PASS | Rule source section, generated rule and `.agents` skill identical to bundles; vocabulary files absent from the diff | Diff read; generator check | |
| 19 | Resume procedure | PARTIAL | `epic-run` and `parallel-orchestrate` state the required items; the new skill says to copy a superseded checkpoint where CR-10 and `epic-run` say move (F4) | Diff read | Code review F4; reviewer unchecked this item |
| 20 | Execution-environment brief | PASS | Bullet after the post-fan-in bullet; `.agents` and `.claude` copies and both bundles byte-identical | `cmp` | |
| 21 | Mirrors and listings | PASS | 24 harness files byte-identical to bundles; `core.json` lists the five new Claude files; parity-matrix entry present; generator checks clean | `cmp`; diff read | Tier entry missing is tracked as F3, not part of this criterion |
| 22 | Gate file line budget | PASS | `git diff --numstat` `1 1`; 500 terminators at base and head; no excluded file in the diff | `git diff --numstat`; name list grep | |
| 23 | Privacy | PASS | Added-line scan found only the existing issue URL convention and a fragment-built fixture | Reviewer grep over added lines | |
| 24 | Coverage | PASS | New files 100%, 100%, 100%, 94.12%; edited files no drop; changed lines covered | Reviewer JaCoCo parse | Recorded under `evidence/qa-gates/` rather than `evidence/coverage/` |
| 25 | Full local toolchain | PASS | Format, lint, Pester, generator checks, and leak scan clean in one pass after two recorded restarts | `powershell-final-qc.2026-12-05T10-26.md`, `pester-final`, `generator-and-leak-checks` | |
| 26 | CI on the PR head green | UNVERIFIED | No PR or CI run exists | `gh pr list`, `gh run list` for the branch | Pending-CI; would fail tier classification at this head (F3) |
| 27 | CI file-size check | UNVERIFIED | No CI run; local logical counts max 501 | Reviewer count | Pending-CI |
| 28 | CI push-down manifest dependency closure | UNVERIFIED | No CI run; the P2 phase gate ran the pytest locally with 0 failures | `phase-gate.P2.2026-12-05T07-19.md` | Pending-CI |

---

## Summary

**Overall Feature Readiness:** REMEDIATION REQUIRED

**Criteria summary:**
- **PASS:** 23 criteria
- **PARTIAL:** 2 criteria (7, 19)
- **UNVERIFIED:** 3 criteria (26 to 28, pending-CI)
- **FAIL:** 0 criteria

**Top gaps preventing PASS:**

1. Criterion 7: the printed recovery add fails for staged deletions and renames (F1), and unquoted roots break on spaces (F2).
2. Criterion 19: the new skill's archival instruction says copy, not move (F4).
3. CI tier classification fails for `.claude/lib/child-recovery` (F3), which blocks criterion 26.

**Recommended follow-up verification steps:**

1. After F1, run the entry point and the printed add and commit against a real child worktree with `D  `, `R  `, and ` D` entries, and record exit 0 for the add and an allow decision for the commit.
2. After F2, run the plan with a coordinator and child root containing a space and record that the printed commands run and are admitted.
3. After F3, record `check_quality_tiers` exit 0.
4. Open the pull request, confirm green CI, then check off criteria 26 to 28 at S9.

---

## Acceptance Criteria Check-off

Per the acceptance-criteria tracking rules:
- Criteria evaluated as **PASS** may be checked off in the authoritative source file(s) if they are represented as markdown checkboxes and are not already checked.
- Criteria evaluated as **PARTIAL**, **FAIL**, or **UNVERIFIED** must remain unchecked.

### AC Status Summary

- Source: `.dev/active/1274-epic-child-resume-after-abnormal-stop/spec.md`
- Total AC items: 28
- Checked off (delivered): 23
- Remaining (unchecked): 5
- Items remaining: CR-6 to CR-8 (PARTIAL, F1 and F2); Resume procedure (PARTIAL, F4); CI on the PR head is green; CI file-size check; CI push-down manifest dependency-closure check (all three pending CI).

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `.dev/active/1274-epic-child-resume-after-abnormal-stop/spec.md` | 28 | 23 | 5 | Checkbox-backed |

Source-file change made by this review: CR-6 to CR-8 and Resume procedure were checked by the executor and are evaluated PARTIAL, so the reviewer changed both from `[x]` to `[ ]` in `spec.md` (uncommitted in the worktree). The 23 PASS items were already checked. The remediation cycle re-checks the two items after F1, F2, and F4 are verified; the three pending-CI items stay unchecked for the orchestrator at S9.
