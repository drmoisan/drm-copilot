# Feature Audit: epic-child-resume-after-abnormal-stop (#1274)

**Audit Date:** 2026-12-05
**Feature Folder:** `.dev/active/1274-epic-child-resume-after-abnormal-stop`
**Base Branch:** `main`
**Head Branch:** `bug/epic-child-resume-1274`
**Work Mode:** `full-bug`
**Audit Type:** Re-audit at review cycle 1 exit

---

## Scope and Baseline

- **Base branch:** `main` (commit `8d1e71ce3b8ef7c72499f36fe3d6b798c3b37fda`; `origin/main` equals the merge base after a fetch)
- **Head branch/commit:** `bug/epic-child-resume-1274` (commit `4070144ac711e11bcb3a642bfd5d4e3cd96747b3`: remediation head `4d2e26737` plus a merge of `origin/main`)
- **Merge base:** `8d1e71ce3b8ef7c72499f36fe3d6b798c3b37fda`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt` (generated 2026-12-05 13:38:51 UTC; Head SHA equals the reviewed head)
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt`
  - Feature evidence: `.dev/active/1274-epic-child-resume-after-abnormal-stop/evidence/` (baseline, other, qa-gates, remediation-baseline)
  - Additional evidence: reviewer real-git and real-gate probes in scratch repositories (recreated rename source, apostrophe root, `AD` entry, apostrophe operand), `Read-CommandLineSegment` tokenization of the printed commands, the reviewer launcher Pester selection after the merge (`evidence/qa-gates/review-pester-selection.2026-12-05T13-50.md`), five mutants in a sparse scratch clone, the tier-classification CLI, the evidence-location validator, and bundle `cmp`
- **Feature folder used:** `.dev/active/1274-epic-child-resume-after-abnormal-stop`
- **Requirements source:** `spec.md` only
- **Work mode resolution note:** `issue.md` carries `- Work Mode: full-bug`, so `spec.md` is the only acceptance-criteria source; the checkboxes under `## Test Strategy` are not criteria.
- **Scope note:** the full branch diff against the merge base (114 files, 66 outside the feature folder); no caller narrowing was detected. Three criteria are CI-dependent and are evaluated as pending-CI.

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
5. CR-1 to CR-4: checkpoint read, record selection, worktree resolution by branch, path lists.
6. CR-5: privacy scan ids, allowances, exit 3, no matched text, no receipt.
7. CR-6 to CR-8: receipt schema without absolute paths, `wip(` subject, add (only for a non-empty add operand set), commit `-F`, and push lines in order, with quoted `-C` and `-F` values.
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
| 1 | BC-1 to BC-5 | PASS | BoundChild suite 20/0 and hook-epic-bound-child 29/0 at the head; files unchanged since the prior real-process verification | Reviewer launcher selection | No change in this cycle |
| 2 | BC-6 | PASS | BoundChild row; 0 failures at the head | Reviewer launcher selection | |
| 3 | BC-7 | PASS | Refusal rows in both suites pass at the head | Reviewer launcher selection | |
| 4 | BC-8 | PASS | BoundChild reader-not-invoked rows pass | Reviewer launcher selection | |
| 5 | CR-1 to CR-4 | PASS | Module suite 59/0 including ten 'splits' cases; reviewer real-git plan for a recreated rename source listed `paths` and `add_paths` `src/new.ps1 src/old.ps1` | Reviewer selection; reviewer probe issue 42 | Mutants M2 and M5 killed |
| 6 | CR-5 | PASS | Privacy rows pass; 'scans a rename source that is also an untracked path' passes | Reviewer selection | |
| 7 | CR-6 to CR-8 | PASS | Receipt holds `paths` and `add_paths`, relative `message_file`; add line only for a non-empty `add_paths`; `-C` and `-F` single-quoted. Executor real-git record and reviewer real-git probe: printed add and commit admitted and exit 0 with spaced roots | Reviewer probe issues 42 and 43; `real-git-recovery-check.2026-12-05T13-16.md` | Already checked by the executor in [P1-T12]; verified. Fail-closed limits in code review N1 |
| 8 | CR-9 | PASS | Entry-point suite 10/0; reviewer real-process runs exit 0 | Reviewer selection and probe | |
| 9 | RL-1 to RL-8 | PASS | Gate suite 58/0 including the `add_paths` validity, staged-deletion, rename, and empty `add_paths` rows; reviewer probe: `AD` commit denied `CHILD_RECOVERY_INDEX_MISMATCH` | Reviewer selection; probe issue 44 | Mutants M1 and M4 killed |
| 10 | RL-10 | PASS | Suffix reproduced in reviewer probes (`Child recovery leg not applied: CHILD_RECOVERY_PATHS_MISMATCH: ...`) | Reviewer probe issue 45 | |
| 11 | RL-11 and PA-1 | PASS | Parallel-root rows pass in both suites | Reviewer selection | |
| 12 | SH-1 to SH-3 | PASS | OwnerDirectivePassDown 61/0 | Reviewer selection | |
| 13 | SH-4 | PASS | Output-target suite 32/0 | Reviewer selection | |
| 14 | GD-4 | PASS | Stages suite 23/0 | Reviewer selection | |
| 15 | Interrupted-child scenario | PASS | Scenario suite 8/0 including the five-entry recovery row | Reviewer selection | |
| 16 | TC-1 to TC-4 | PASS | Executor source and generated outputs unchanged since the prior PASS; bundle copies byte-identical | `cmp` over 24 files | |
| 17 | TC-5 and TC-6 | PASS | Orchestrate trees unchanged since the prior PASS | `git diff a94909c044f5..4d2e26737` lists no orchestrate file | |
| 18 | GD-1 to GD-3 | PASS | Rule source and outputs unchanged since the prior PASS | Same diff | |
| 19 | Resume procedure | PASS | Skill `## After the Commit` says "move it to `artifacts/orchestration/handoff/...`"; `SKILL-ARCHIVE` and `SKILL-NOCOPY` rows pass for both copies; `epic-run` and `parallel-orchestrate` unchanged | Diff read; skill-contract suite 79/0 | Already checked by the executor in [P1-T12]; verified |
| 20 | Execution-environment brief | PASS | Brief copies unchanged since the prior PASS (RD3); byte identity holds | `cmp` | |
| 21 | Mirrors and listings | PASS | 24 harness files byte-identical to bundles; `core.json` lists the five new Claude files; parity-matrix entry present | `cmp`; `grep` of `core.json` | |
| 22 | Gate file line budget | PASS | `enforce-orchestration-preimplementation-gate.ps1` numstat `1 1`; no excluded file in the diff | `git diff --numstat` | |
| 23 | Privacy | PASS | Merged #1272 `PushDownPrivacy.RepoGate.Tests.ps1` 5/0 over the five payload roots at the head; skill-contract token check passes | Reviewer selection | |
| 24 | Coverage | PASS | New files 147/0, 94/0, 70/0, 16/1 lines; changed executable lines of the four edited files 24 of 24 covered; repo-wide 96.98% from the final full run | `review-pester-selection.2026-12-05T13-50.md`; `remediation-gate.2026-12-05T13-33.md` | Recorded under `evidence/qa-gates/` rather than `evidence/coverage/` |
| 25 | Full local toolchain | PASS | Remediation gate: format, lint, leak scan, generator checks, tier check, Pester union 2061/0, pytest union 67 passed, one pass | `remediation-gate.2026-12-05T13-33.md` | |
| 26 | CI on the PR head green | UNVERIFIED | No PR or CI run exists for the branch | `gh pr list --head bug/epic-child-resume-1274` (empty) | Pending-CI; tier classification now exits 0 locally |
| 27 | CI file-size check | UNVERIFIED | No CI run; local logical counts max 501 | Reviewer count | Pending-CI |
| 28 | CI push-down manifest dependency closure | UNVERIFIED | No CI run; the remediation gate ran the pytest locally with 0 failures | `remediation-gate.2026-12-05T13-33.md` | Pending-CI |

---

## Summary

**Overall Feature Readiness:** READY

**Criteria summary:**
- **PASS:** 25 criteria
- **PARTIAL:** 0 criteria
- **UNVERIFIED:** 3 criteria (26 to 28, pending-CI)
- **FAIL:** 0 criteria

**Top gaps preventing PASS:**

1. Criteria 26 to 28 require CI on the PR head; no PR exists yet. These are pending-CI, not blocking findings.

**Recommended follow-up verification steps:**

1. Open the pull request, confirm green CI including the Linux hook-suite job and the tier-classification step, then check off criteria 26 to 28 at S9.
2. Optionally address code review N1 (state the two fail-closed limits in the skill) and track N2 (tokenizer handling of `'\''`) as a separate issue.

---

## Acceptance Criteria Check-off

Per the acceptance-criteria tracking rules:
- Criteria evaluated as **PASS** may be checked off in the authoritative source file(s) if they are represented as markdown checkboxes and are not already checked.
- Criteria evaluated as **PARTIAL**, **FAIL**, or **UNVERIFIED** must remain unchecked.

### AC Status Summary

- Source: `.dev/active/1274-epic-child-resume-after-abnormal-stop/spec.md`
- Total AC items: 28
- Checked off (delivered): 25
- Remaining (unchecked): 3
- Items remaining: CI on the PR head is green, including the Linux hook-suite job; CI file-size check passes for every new and changed file; CI push-down manifest dependency-closure check passes (all three pending CI).

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `.dev/active/1274-epic-child-resume-after-abnormal-stop/spec.md` | 28 | 25 | 3 | Checkbox-backed |

Source-file change made by this review: none. The 25 PASS items were already checked (CR-6 to CR-8 and Resume procedure by the executor in [P1-T12], verified here). The three pending-CI items stay unchecked for the orchestrator at S9.
